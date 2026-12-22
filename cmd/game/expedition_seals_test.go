package main

import (
	"image"
	"testing"

	"arcanesteampunk/internal/combathud"
	"arcanesteampunk/internal/quest"
	"arcanesteampunk/internal/uiparts/fonts"
)

func TestFieldSealsFollowJournal(t *testing.T) {
	j := quest.New([]quest.Quest{
		{ID: "one", Region: "Glasswater", Goal: 1, ReportTo: "Pier"},
		{ID: "two", Region: "Glasswater", Goal: 2},
		{ID: "three", Region: "Glasswater", Goal: 3},
	})
	j.Discover("Glasswater")
	must := func(err error) {
		t.Helper()
		if err != nil {
			t.Fatal(err)
		}
	}
	check := func(focus int, counts [quest.Slots]string) {
		t.Helper()
		for _, minimap := range []bool{false, true} {
			seals := fieldSeals(j, focus, minimap)
			for i, seal := range seals {
				if counts[i] == "" {
					if seal != (fieldSeal{}) {
						t.Errorf("empty slot %d painted %+v", i+1, seal)
					}
					continue
				}
				r := combathud.QuestRow(i)
				if !minimap {
					r = image.Rect(7, 8+20*i, 46, 25+20*i)
				}
				if seal.frame != r || seal.mark != image.Rect(20*i, 0, 20*i+20, 20) ||
					seal.count != counts[i] || seal.focused != (i == focus) {
					t.Errorf("slot %d with map %v, focus %d and counts %v got %+v", i+1, minimap, focus, counts, seal)
				}
			}
		}
	}

	check(-1, [quest.Slots]string{})
	for _, id := range []string{"one", "two", "three"} {
		must(j.Accept(id))
	}
	must(j.Track("one", 2))
	check(2, [quest.Slots]string{"", "", "0/1"})
	must(j.Track("two", 0))
	must(j.Track("three", 1))
	must(j.Advance("two", 1))
	must(j.Advance("three", 2))
	check(1, [quest.Slots]string{"1/2", "2/3", "0/1"})
	must(j.Untrack(1))
	must(j.Advance("one", 1))
	// A ready contract stays visible until the report is actually filed.
	check(2, [quest.Slots]string{"1/2", "", "1/1"})
	must(j.Report("one"))
	check(0, [quest.Slots]string{"1/2"})
	must(j.Track("two", 2))
	check(2, [quest.Slots]string{"", "", "1/2"})
	must(j.Advance("two", 1))
	check(-1, [quest.Slots]string{})
}

func TestFieldSealLongCount(t *testing.T) {
	j := quest.New([]quest.Quest{{ID: "long", Region: "Quay", Goal: 100}})
	j.Discover("Quay")
	if err := j.Accept("long"); err != nil {
		t.Fatal(err)
	}
	if err := j.Track("long", 2); err != nil {
		t.Fatal(err)
	}
	if err := j.Advance("long", 99); err != nil {
		t.Fatal(err)
	}
	seal := fieldSeals(j, 2, true)[2]
	if seal.count != "99/100" || !fonts.Fits(engineMetrics{}, seal.count, 10, float64(seal.frame.Dx()-24)) ||
		seal.frame.Inset(-2).Overlaps(combathud.Combat) {
		t.Errorf("progress escaped its seal or reached combat: %+v", seal)
	}
}
