package skillscreen

import (
	"image"
	"slices"
	"testing"

	"arcanesteampunk/internal/skills"
)

func TestLiveStarterIconsInListAndBindings(t *testing.T) {
	// The expedition lists Heavy Strike first. The approved strip starts
	// with Palm Wave, as does the six-job study.
	s := skills.Sample(1)
	first := s.Jobs[0].Skills
	s.Jobs[0].Skills = []skills.Skill{first[1], first[0]}
	s.Live = true
	s.Slots = make([]string, len(skills.SlotNames))
	wave, strike := image.Rect(0, 0, 24, 24), image.Rect(24, 0, 48, 24)
	for row, sk := range s.Jobs[0].Skills {
		s.Learned = sk.ID
		s.Ranks = map[string]int{sk.ID: 1}
		s.Slots[3] = sk.ID
		v := View{Skills: s, Skill: row, Focus: 3}
		var p painter
		p.list(v)
		p.bind(v)
		var got []image.Rectangle
		for _, op := range p.ops {
			if op.Sheet == Actions {
				got = append(got, op.Src)
			}
		}
		want := []image.Rectangle{strike, wave}
		want = append(want, want[row])
		if !slices.Equal(got, want) {
			t.Errorf("%s bound: list and slot icons %v, want %v", sk.ID, got, want)
		}
	}
}

func TestStudyIconsFollowTheActionStrip(t *testing.T) {
	s := skills.Sample(6)
	for j, job := range s.Jobs {
		for k, sk := range job.Skills {
			if got, want := iconCell(s, j, k), 4*j+k; got != want {
				t.Errorf("%s uses cell %d, want %d", sk.ID, got, want)
			}
		}
	}
}
