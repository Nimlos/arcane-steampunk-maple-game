package menu

import (
	"fmt"
	"strings"

	"arcanesteampunk/internal/character"
	"arcanesteampunk/internal/inventory"
	"arcanesteampunk/internal/invscreen"
)

// Kit is the part of the expedition's Inventory that comes from the run
// rather than from the bag: the Commission journal's counts and the orchard
// letter, "" until the pickers send it.
type Kit struct {
	Active, Filed int
	Letter        string
}

// LetterName is the Quest Items entry of the orchard pickers' letter.
const LetterName = "From the orchard pickers"

// resetKit gives the run its starting kit: one unequipped Gauge Ring, bare
// hands, no letter. A restart calls it through UseLiveJournal.
func (m *Menu) resetKit() {
	m.Bag, m.Sheet = inventory.Live(), character.Live()
	m.refGear, m.charDeep = gearOf(m.Sheet), false
	m.Compare, m.kit = 0, Kit{}
	for t := range m.places {
		if m.Tabs[t].Name == TabNames[1] {
			for c := range m.places[t] {
				m.places[t][c] = Place{}
			}
		}
	}
	m.Modal = nil
	m.syncLoadout()
}

// SyncKit updates the journal counts and the letter. The game calls it each
// tick, and the lists change only when the kit does.
func (m *Menu) SyncKit(k Kit) {
	if !m.liveJournal || k == m.kit {
		return
	}
	if k.Letter != m.kit.Letter {
		var s []inventory.Stack
		if k.Letter != "" {
			s = []inventory.Stack{{Name: LetterName, Qty: 1, Rarity: "Letter", Note: "“" + k.Letter + "”"}}
		}
		m.Bag.SetQuestItems(s)
		m.refreshInventory()
		for t := range m.places {
			if m.Tabs[t].Name == TabNames[1] {
				m.places[t][inventory.QuestItems] = Place{}
			}
		}
	}
	m.kit = k
}

// liveKit is the expedition's kit for the Inventory screen, or nil.
func (m *Menu) liveKit() *invscreen.Kit {
	if !m.liveJournal {
		return nil
	}
	return &invscreen.Kit{Active: m.kit.Active, Filed: m.kit.Filed}
}

// ringOptions are the dialog's removal choices on the expedition: one for
// each ring slot that holds something.
func (m *Menu) ringOptions() []string {
	if !m.liveJournal {
		return nil
	}
	var out []string
	for _, sl := range []character.Slot{character.Ring1, character.Ring2} {
		if n := m.Sheet.Worn[sl].Name; n != "" {
			out = append(out, fmt.Sprintf("Remove %s: %s", sl, n))
		}
	}
	return out
}

// OptionRemoveRing starts the removal options, "Remove Ring 1: Gauge Ring".
const OptionRemoveRing = "Remove Ring"

func isRemoveOption(o string) bool { return strings.HasPrefix(o, OptionRemoveRing) }

// removeSelected takes the ring an option names off into the bag. It reports
// whether the dialog may close; a full bag keeps it open with the reason.
func (m *Menu) removeSelected(option string) bool {
	for _, sl := range []character.Slot{character.Ring1, character.Ring2} {
		if !strings.HasPrefix(option, fmt.Sprintf("Remove %s:", sl)) {
			continue
		}
		if err := m.Bag.Unequip(m.Sheet, sl); err != nil {
			m.Modal.Lines = []string{err.Error()}
			return false
		}
		m.syncLoadout()
		m.reselect(m.place().Selected)
		m.Modal.Return.Row = m.place().Selected
		return true
	}
	return true
}

// openRings opens the removal dialog over an empty Gear grid on the
// expedition, so a ring stays reachable when the bag holds no gear.
func (m *Menu) openRings() bool {
	if !m.liveJournal || m.Category() != int(inventory.Gear) || len(m.Current().Items) > 0 {
		return false
	}
	opts := m.ringOptions()
	if len(opts) == 0 {
		return true
	}
	m.Modal = &Modal{Title: "Worn rings", Options: append(opts, OptionClose), Return: m.FocusNow()}
	return true
}
