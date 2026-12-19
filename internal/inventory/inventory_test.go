package inventory

import (
	"slices"
	"strings"
	"testing"

	"arcanesteampunk/internal/character"
)

func ringStack(b *Bag) (int, Stack) {
	for i, s := range b.Stacks(Gear) {
		if s.Slot == character.Ring1 {
			return i, s
		}
	}
	panic("no ring")
}

// Criterion 1: either ring can be compared, including an empty slot.
func TestCompareEitherRingIncludingEmptySlot(t *testing.T) {
	b, sh := Sample(), character.New()
	i, r := ringStack(b)
	if got := Compare(r); !slices.Equal(got, []character.Slot{character.Ring1, character.Ring2}) {
		t.Fatalf("slots %v, want both rings", got)
	}
	d1 := strings.Join(b.Detail(Gear, i, sh, 0), "|")
	if !strings.Contains(d1, "Compare with Ring 1: empty") || !strings.Contains(d1, "Attack +2") {
		t.Errorf("empty Ring 1: %s", d1)
	}
	d2 := strings.Join(b.Detail(Gear, i, sh, 1), "|")
	if !strings.Contains(d2, "Compare with Ring 2: Copper Ring") {
		t.Errorf("worn Ring 2: %s", d2)
	}
	// A worn ring's own bonuses are subtracted.
	sh.Worn[character.Ring2] = character.Item{Name: "Heavy Ring", Attack: 3, Defence: 1}
	d2 = strings.Join(CompareLines(r, sh, character.Ring2), "|")
	if !strings.Contains(d2, "Attack -1") || !strings.Contains(d2, "Defence no change") {
		t.Errorf("deltas: %s", d2)
	}
}

// Criterion 2: Safe to sell and prices show only for sale-only Junk.
func TestSafeToSellOnlyForJunk(t *testing.T) {
	b, sh := Sample(), character.New()
	for c := Category(0); c < CategoryCount; c++ {
		for i := range b.Stacks(c) {
			d := strings.Join(b.Detail(c, i, sh, 0), "|")
			has := strings.Contains(d, "Safe to sell") || strings.Contains(d, "Unit value") || strings.Contains(d, "Stack value")
			if has != (c == Junk) {
				t.Errorf("%s stack %d: sale lines present = %v", c, i, has)
			}
		}
	}
	d := strings.Join(b.Detail(Junk, 0, sh, 0), "|")
	for _, want := range []string{"Safe to sell: yes", "Unit value 3", "Stack value 12"} {
		if !strings.Contains(d, want) {
			t.Errorf("Junk detail %q lacks %q", d, want)
		}
	}
}

// Criterion 2: favourites stay out of the bulk-sale preview.
func TestBulkSaleSkipsFavourites(t *testing.T) {
	b := Sample()
	sold, total := b.BulkSale()
	for _, s := range sold {
		if s.Favourite {
			t.Errorf("%s is a favourite in the bulk sale", s.Name)
		}
	}
	if len(sold) != 3 || total != 4*3+2*8+6*2 {
		t.Errorf("sold %d stacks for %d, want 3 for 40", len(sold), total)
	}
	b.Toggle(Junk, 0)
	if sold, total = b.BulkSale(); len(sold) != 2 || total != 28 {
		t.Errorf("after favouriting Bent Spoon: %d stacks for %d, want 2 for 28", len(sold), total)
	}
	if SafeToSell(Junk, b.Stacks(Junk)[0]) {
		t.Error("a favourite is safe to sell")
	}
}

func TestSortFavouritesFirstKeepsSelection(t *testing.T) {
	b := Sample()
	i := b.ToggleSort(Junk, 3) // Chipped Saucer
	if b.Stacks(Junk)[0].Name != "Tarnished Locket" || b.Stacks(Junk)[i].Name != "Chipped Saucer" {
		t.Errorf("sorted %v, selection moved to %d", b.Stacks(Junk), i)
	}
	if b.FavouritesFirst[Gear] {
		t.Error("sorting Junk sorted Gear")
	}
	b.ToggleSort(Junk, 0)
	if b.Stacks(Junk)[0].Name != "Bent Spoon" {
		t.Error("turning the sort off did not restore the order")
	}
}
