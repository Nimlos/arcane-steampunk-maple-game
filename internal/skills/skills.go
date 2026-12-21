// Package skills is the Skills tab's logic: the job history, ranks and point
// spending, and the binding layout. It never imports Ebitengine and reads no
// device or clock. The jobs, costs and slot layout are sample data for the UI,
// not job balance and not the final controller decision: the layout lives in
// one variable, SlotNames, so the final slot count changes in one place.
package skills

import (
	"errors"
	"fmt"
)

// SlotNames is the sample binding layout, one name per slot. It is isolated
// here pending the final controller decision; nothing else assumes its length.
var SlotNames = []string{
	"ZL + X", "ZL + Y", "ZL + A",
	"ZR + X", "ZR + Y", "ZR + A",
	"ZL + ZR + X", "ZL + ZR + Y", "ZL + ZR + A",
}

// Kind says how a skill is used.
type Kind int

// The skill kinds. Only Active and Buff skills can be bound.
const (
	Active Kind = iota
	Buff
	Passive
)

// String is the name the detail pane shows.
func (k Kind) String() string { return [...]string{"Active", "Buff", "Passive"}[k] }

// Skill is one skill's fixed description.
type Skill struct {
	ID, Name string
	Kind     Kind
	// MP and Cooldown (seconds) are zero for a passive. Cooldown is also zero
	// for a skill limited by mana alone, such as the two starting attacks.
	MP, Cooldown int
	// Cost is the points one rank costs, and MaxRank the highest rank.
	Cost, MaxRank int
	// Effect names the value that grows; at rank r it is Base+Step*(r-1)
	// followed by Unit.
	Effect     string
	Base, Step int
	Unit       string
	Summary    string
}

// Bindable reports whether the skill can take a slot.
func (s Skill) Bindable() bool { return s.Kind != Passive }

// UseCost is what using the skill costs, as text: the MP, then sep and the
// cooldown when the skill has one. A passive has no use cost.
func (s Skill) UseCost(sep string) string {
	if s.Cooldown == 0 {
		return fmt.Sprintf("%d MP", s.MP)
	}
	return fmt.Sprintf("%d MP%s%d s cooldown", s.MP, sep, s.Cooldown)
}

// Value is the effect at rank r, as text; rank 0 shows a dash.
func (s Skill) Value(r int) string {
	if r <= 0 {
		return "-"
	}
	return fmt.Sprintf("%d%s", s.Base+s.Step*(r-1), s.Unit)
}

// Job is one job in the history, oldest first, with its four skills.
type Job struct {
	Name, Outfit string
	Skills       []Skill
}

// The errors the rules return.
var (
	ErrPassive   = errors.New("passives cannot be bound")
	ErrNotLearnt = errors.New("skill is not learnt")
	ErrNoPoints  = errors.New("not enough skill points")
	ErrMaxRank   = errors.New("skill is at its top rank")
	ErrNoSkill   = errors.New("no such skill")
	ErrNoSlot    = errors.New("no such slot")
	// ErrAlreadyLearnt rejects a second purchase on an expedition, where one
	// skill point buys one starting skill.
	ErrAlreadyLearnt = errors.New("a starting skill is already learnt")
)

// State is the player's jobs, ranks, points and bindings.
type State struct {
	Jobs   []Job
	Points int
	Ranks  map[string]int
	// Slots holds the skill ID in each slot, or "" when empty.
	Slots []string
	// Live marks the expedition's state: its points and ranks come from the
	// player's progress, a starting skill is bought once with no upgrades,
	// and the sample binding layout does not apply. Learned is the starting
	// skill the player owns, or "". The sample state leaves both zero.
	Live    bool
	Learned string
}

// Sample returns the sample state with n jobs, 1 to 6, oldest first.
func Sample(n int) *State {
	all := sampleJobs()
	n = max(1, min(n, len(all)))
	s := &State{Jobs: all[:n], Points: 3, Ranks: map[string]int{}, Slots: make([]string, len(SlotNames))}
	for i, j := range s.Jobs {
		for k, sk := range j.Skills {
			s.Ranks[sk.ID] = 1
			if i == 0 && k == 0 {
				s.Ranks[sk.ID] = 2
			}
		}
	}
	// Vanguard's Vault Step and Steady Heart are still unlearnt.
	if n > 1 {
		s.Ranks[s.Jobs[1].Skills[1].ID], s.Ranks[s.Jobs[1].Skills[3].ID] = 0, 0
	}
	for slot, id := range map[int]string{0: "palm-wave", 1: "heavy-strike", 6: "second-wind"} {
		s.Slots[slot] = id
	}
	if n > 1 {
		s.Slots[3] = "aether-guard"
	}
	return s
}

func sampleJobs() []Job {
	mk := func(id string, k Kind, mp, cd int, name, eff string, base, step int, unit, sum string) Skill {
		return Skill{ID: id, Name: name, Kind: k, MP: mp, Cooldown: cd, Cost: 1, MaxRank: 5, Effect: eff, Base: base, Step: step, Unit: unit, Summary: sum}
	}
	jobs := []Job{
		{Name: "Beginner", Outfit: "Plain travelling coat", Skills: []Skill{
			mk("palm-wave", Active, 6, 0, "Palm Wave", "Damage", 110, 15, "%", "Push back a group with a wave of aether."),
			mk("heavy-strike", Active, 8, 0, "Heavy Strike", "Damage", 160, 25, "%", "Focus an uppercut on a single foe."),
			mk("second-wind", Buff, 10, 90, "Second Wind", "HP per second", 2, 1, "", "Recover health over 60 seconds."),
			mk("trail-sense", Passive, 0, 0, "Trail Sense", "Move speed", 3, 2, "%", "Move faster outside combat."),
		}},
		{Name: "Vanguard", Outfit: "Brass-plated vest", Skills: []Skill{
			mk("aether-guard", Active, 9, 12, "Aether Guard", "Absorption", 30, 10, " HP", "Raise a barrier for three seconds."),
			mk("vault-step", Active, 5, 5, "Vault Step", "Distance", 3, 1, " m", "Dash forward in a flash of light."),
			mk("rally", Buff, 14, 120, "Rally", "Defence", 5, 3, "%", "Bolster party defence for 90 seconds."),
			mk("steady-heart", Passive, 0, 0, "Steady Heart", "Max HP", 10, 5, "", "Increase maximum health."),
		}},
	}
	later := []struct {
		job, outfit string
		names       [4]string
	}{
		{"Lancer", "Riveted lancer jacket", [4]string{"Lance Ward", "Sky Step", "Rallying Call", "Firm Stance"}},
		{"Holy Knight", "Gilded surcoat", [4]string{"Halo Ward", "Light Step", "Sanctuary", "Devotion"}},
		{"Dawnwarden", "Dawn-grey cloak", [4]string{"Dawn Guard", "Daybreak", "Radiance", "First Light"}},
		{"Sun Marshal", "Sunbrass mantle", [4]string{"Solar Ward", "Flare Step", "Sun Chorus", "Bright Heart"}},
	}
	for _, l := range later {
		j := Job{Name: l.job, Outfit: l.outfit}
		for k, base := range jobs[1].Skills {
			sk := base
			sk.Name = l.names[k]
			sk.ID = slug(l.names[k])
			j.Skills = append(j.Skills, sk)
		}
		jobs = append(jobs, j)
	}
	return jobs
}

func slug(s string) string {
	b := []byte(s)
	for i, c := range b {
		if c == ' ' {
			b[i] = '-'
		} else if c >= 'A' && c <= 'Z' {
			b[i] = c + 32
		}
	}
	return string(b)
}

// Find returns a skill by ID, with the index of its job.
func (s *State) Find(id string) (Skill, int, error) {
	for i, j := range s.Jobs {
		for _, sk := range j.Skills {
			if sk.ID == id {
				return sk, i, nil
			}
		}
	}
	return Skill{}, -1, ErrNoSkill
}

// Rank is the skill's current rank.
func (s *State) Rank(id string) int { return s.Ranks[id] }

// SlotOf returns the slot the skill is bound to, or -1.
func (s *State) SlotOf(id string) int {
	for i, v := range s.Slots {
		if v == id {
			return i
		}
	}
	return -1
}

// Spend is the preview of raising one skill by a rank: the before and after
// of everything it changes.
type Spend struct {
	Skill                     Skill
	From, To                  int
	Cost                      int
	PointsBefore, PointsAfter int
	// Before and After are the effect's value at From and To.
	Before, After string
}

// Preview returns what raising the skill one rank would change, without
// changing anything. It fails when the skill is at its top rank or the
// points do not cover the cost.
func (s *State) Preview(id string) (Spend, error) {
	sk, _, err := s.Find(id)
	if err != nil {
		return Spend{}, err
	}
	r := s.Rank(id)
	p := Spend{Skill: sk, From: r, To: r + 1, Cost: sk.Cost, PointsBefore: s.Points, PointsAfter: s.Points - sk.Cost, Before: sk.Value(r), After: sk.Value(r + 1)}
	switch {
	case r >= sk.MaxRank:
		return p, ErrMaxRank
	case s.Live && s.Learned != "":
		return p, ErrAlreadyLearnt
	case s.Points < sk.Cost:
		return p, ErrNoPoints
	}
	return p, nil
}

// Spend raises the skill one rank and pays for it. A failed spend changes
// nothing.
func (s *State) Spend(id string) error {
	p, err := s.Preview(id)
	if err != nil {
		return err
	}
	s.Points = p.PointsAfter
	s.Ranks[id] = p.To
	return nil
}

// BindPreview says what binding a skill to a slot would do.
type BindPreview struct {
	Slot int
	// Displaced is the skill now in the slot, or "" when it is empty.
	Displaced string
	// From is the slot the skill leaves, or -1 when it was unbound. When
	// Displaced is set and From is not -1 the two skills swap; when From is
	// -1 the displaced skill becomes unbound, and keeps its rank.
	From int
}

// Swaps reports whether the bind exchanges two bound skills.
func (b BindPreview) Swaps() bool { return b.Displaced != "" && b.From >= 0 }

func (s *State) checkBindable(id string) error {
	sk, _, err := s.Find(id)
	switch {
	case err != nil:
		return err
	case !sk.Bindable():
		return ErrPassive
	case s.Rank(id) == 0:
		return ErrNotLearnt
	}
	return nil
}

// PreviewBind returns what binding id to slot would do, changing nothing.
func (s *State) PreviewBind(id string, slot int) (BindPreview, error) {
	if slot < 0 || slot >= len(s.Slots) {
		return BindPreview{}, ErrNoSlot
	}
	if err := s.checkBindable(id); err != nil {
		return BindPreview{}, err
	}
	return BindPreview{Slot: slot, Displaced: s.Slots[slot], From: s.SlotOf(id)}, nil
}

// Bind puts the skill in the slot. A skill never sits in two slots: when it
// was bound elsewhere and the target is occupied the two swap, and when it
// was bound elsewhere and the target is empty it moves. A skill the bind
// displaces from a slot it did not come from stays learnt, only unbound.
func (s *State) Bind(id string, slot int) error {
	p, err := s.PreviewBind(id, slot)
	if err != nil {
		return err
	}
	if p.From == slot {
		return nil
	}
	if p.From >= 0 {
		s.Slots[p.From] = p.Displaced
	}
	s.Slots[slot] = id
	return nil
}

// Swap exchanges what two slots hold; either may be empty.
func (s *State) Swap(a, b int) error {
	if a < 0 || b < 0 || a >= len(s.Slots) || b >= len(s.Slots) {
		return ErrNoSlot
	}
	s.Slots[a], s.Slots[b] = s.Slots[b], s.Slots[a]
	return nil
}

// Clear empties a slot; the skill stays learnt.
func (s *State) Clear(slot int) error {
	if slot < 0 || slot >= len(s.Slots) {
		return ErrNoSlot
	}
	s.Slots[slot] = ""
	return nil
}

// Demo is a job's demonstration: an example character for the job in a
// common environment. It takes no player data, so it cannot depend on the
// player's outfit or cosmetics.
type Demo struct {
	Figure, Outfit, Environment, Animation string
	// Reused is true when the animation is a sample shared with earlier jobs.
	Reused bool
}

// DemoEnvironment is the common environment every job demonstrates in.
const DemoEnvironment = "Reedbank shallows"

// Demo returns the job's demonstration of a skill.
func (s *State) Demo(job int, id string) Demo {
	j := s.Jobs[job]
	d := Demo{Figure: j.Name + " example", Outfit: j.Outfit, Environment: DemoEnvironment, Animation: "palm-wave", Reused: job >= 2}
	if id == "heavy-strike" {
		d.Animation = "heavy-aether"
	}
	if job >= 1 && id != "heavy-strike" {
		d.Reused = true
	}
	return d
}
