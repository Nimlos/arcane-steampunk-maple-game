package hud

import (
	"image"
	"slices"
	"strconv"
	"strings"
	"testing"

	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/view"
)

// level1 gives w's player level 1 with its points, as the yard training does.
func level1(w *sim.World) {
	w.Progress = sim.Progress{Level: 1, XP: w.Progression.Level1XP, SkillPoints: sim.Level1SkillPoints, AttributePoints: sim.Level1AttributePoints}
}

// TestSkillSlotFollowsTheChoice checks the strip's skill slot through the
// choice: empty at level 0, the menu prompt with Start and Enter at level 1,
// the panel with both effects while the choice is open and the menu prompt
// still showing, and then the learned skill with its button and key, READY,
// a countdown after a use, and READY again on the tick a press would start it.
func TestSkillSlotFollowsTheChoice(t *testing.T) {
	w := wideWorld(t)
	if f := Build(w); f.Skill != nil || f.Choice != nil {
		t.Fatalf("level 0: skill slot %+v, choice %+v; want neither", f.Skill, f.Choice)
	}
	level1(w)
	f := Build(w)
	if p := f.Skill; p == nil || p.Label != ChoosePromptLabel || p.Button != ChooseButtonLabel || p.Key != ChooseKeyLabel || !p.Ready {
		t.Fatalf("level 1: skill slot %+v, want the menu prompt", p)
	}
	if f.Choice != nil {
		t.Fatal("level 1: the choice shows before the menu press")
	}

	w.Step(sim.Command{Menu: true})
	f = Build(w)
	p := f.Choice
	if p == nil || len(p.Options) != 2 {
		t.Fatalf("open: choice %+v, want two options", p)
	}
	for k, sk := range sim.Skills {
		o := p.Options[k]
		if o.Skill != sk || o.Selected != (k == 0) || !slices.Equal(o.Lines, Effects(w, sk)) {
			t.Errorf("option %d: %+v, want %v with its effects, selected %v", k, o, sk, k == 0)
		}
	}
	w.Step(sim.Command{})
	w.Step(sim.Command{Move: 1})
	if f = Build(w); !f.Choice.Options[1].Selected || f.Choice.Options[0].Selected {
		t.Error("after a move right the sweep isn't the only one selected")
	}
	w.Step(sim.Command{})
	w.Step(sim.Command{Confirm: true})
	f = Build(w)
	if f.Choice != nil {
		t.Fatal("the choice shows after the confirm")
	}
	want := func(label, status string, ready bool) {
		t.Helper()
		f := Build(w)
		p := f.Skill
		if p == nil || p.Label != label || p.Button != SkillButtonLabel || p.Key != SkillKeyLabel || p.Status != status || p.Ready != ready {
			t.Fatalf("skill slot %+v, want %s %s/%s %q ready %v", p, label, SkillButtonLabel, SkillKeyLabel, status, ready)
		}
	}
	want("SWEEP", ReadyStatus, true)

	// A use spends the cost; with too little MP left the slot says what is
	// needed, with no timer, and READY returns when the MP does.
	cost := w.Skills.Sweep.MPCost
	w.Player.MP = cost
	w.Step(sim.Command{Skill: true})
	if w.Player.MP != 0 {
		t.Fatalf("MP %d after the use, want 0", w.Player.MP)
	}
	want("SWEEP", "NEED "+strconv.Itoa(cost)+" MP", false)
	if f := Build(w); f.MPText != "MP 0/"+strconv.Itoa(w.Body.MaxMP) {
		t.Errorf("MP text %q", f.MPText)
	}
	w.Player.MP = cost
	for w.Player.Swing.Active {
		w.Step(sim.Command{})
		w.Player.MP = cost
	}
	want("SWEEP", ReadyStatus, true)
	w.Step(sim.Command{Skill: true})
	if s := w.Player.Swing; !s.Active || s.Skill != sim.Sweep || s.Tick != 0 {
		t.Errorf("the press on the READY tick swung %+v, want a sweep", s)
	}
}

// TestSkillStatusWaitsForASwing checks that a learned skill with enough MP
// reads WAIT while a basic swing must end first.
func TestSkillStatusWaitsForASwing(t *testing.T) {
	w := wideWorld(t)
	level1(w)
	if err := w.Learn(sim.HeavyStrike); err != nil {
		t.Fatal(err)
	}
	w.Step(sim.Command{Attack: true})
	if s := SkillStatus(w); s != "WAIT" || w.SkillReady() {
		t.Errorf("during a basic swing the status is %q, ready %v; want WAIT", s, w.SkillReady())
	}
	for w.Player.Swing.Active && !w.SkillReady() {
		w.Step(sim.Command{})
	}
	if p := Build(w).Skill; p.Label != "HEAVY STRIKE" || p.Status != ReadyStatus {
		t.Errorf("after the swing: %+v, want HEAVY STRIKE READY", p)
	}
}

// TestEffectsComeFromTuning checks the choice's effects against the tuned
// skills: Heavy Strike's damage beside the basic attack's on one target, the
// sweep's damage on every target in its wider reach, and their MP costs.
func TestEffectsComeFromTuning(t *testing.T) {
	w := wideWorld(t)
	hs, sw, b := w.Skills.HeavyStrike, w.Skills.Sweep, w.Attack
	for _, tt := range []struct {
		sk   sim.Skill
		want []string
	}{
		{sim.HeavyStrike, []string{"HEAVY STRIKE", "ONE TARGET", "DAMAGE " + strconv.Itoa(hs.Damage) + " (BASIC " + strconv.Itoa(b.Damage) + ")", "REACH " + strconv.Itoa(Pixels(hs.Reach)) + " PX (BASIC " + strconv.Itoa(Pixels(b.Reach)) + ")", "COST " + strconv.Itoa(hs.MPCost) + " MP"}},
		{sim.Sweep, []string{"SWEEP", "EVERY TARGET IN REACH", "DAMAGE " + strconv.Itoa(sw.Damage) + " EACH", "REACH " + strconv.Itoa(Pixels(sw.Reach)) + " PX (BASIC " + strconv.Itoa(Pixels(b.Reach)) + ")", "COST " + strconv.Itoa(sw.MPCost) + " MP"}},
	} {
		if got := Effects(w, tt.sk); !slices.Equal(got, tt.want) {
			t.Errorf("Effects(%v) = %q, want %q", tt.sk, got, tt.want)
		}
	}
}

// TestSkillLayoutFits checks that both prompts of the skill slot lie in the
// strip's right third, apart from each other's parts and from the basic
// attack's prompt, and that the choice panel, its options, and every line of
// text lie inside the world viewport, the options apart, each line in its box.
func TestSkillLayoutFits(t *testing.T) {
	w := wideWorld(t)
	level1(w)
	right := image.Rect(view.Width*2/3, Strip.Min.Y, view.Width, Strip.Max.Y)
	basic := TextRect(PromptAt, PromptLabel).Union(PromptButton).Union(TextRect(PromptKeyAt, PromptKeyLabel))
	check := func(p *Prompt) {
		t.Helper()
		rects := p.Rects()
		if p.Status == "" {
			delete(rects, "status")
		}
		for name, r := range rects {
			if !r.In(right) || r.Overlaps(basic) {
				t.Errorf("%s prompt's %s at %v, want it in the right third %v", p.Label, name, r, right)
			}
			for other, o := range rects {
				if other != name && r.Overlaps(o) {
					t.Errorf("%s prompt's %s %v overlaps its %s %v", p.Label, name, r, other, o)
				}
			}
		}
	}
	check(Build(w).Skill)

	w.Step(sim.Command{Menu: true})
	p := Build(w).Choice
	if !p.Rect.In(World) {
		t.Errorf("the panel %v leaves the world viewport %v", p.Rect, World)
	}
	for _, r := range []image.Rectangle{TextRect(p.TitleAt, p.Title), TextRect(p.HintAt, p.Hint)} {
		if !r.In(p.Rect) {
			t.Errorf("text at %v leaves the panel %v", r, p.Rect)
		}
	}
	if p.Options[0].Rect.Overlaps(p.Options[1].Rect) {
		t.Error("the options overlap")
	}
	for _, o := range p.Options {
		if !o.Rect.In(p.Rect) || o.Rect.Overlaps(TextRect(p.TitleAt, p.Title)) || o.Rect.Overlaps(TextRect(p.HintAt, p.Hint)) {
			t.Errorf("option %v at %v, want it inside the panel apart from the title and hint", o.Skill, o.Rect)
		}
		for k, line := range o.Lines {
			if r := TextRect(o.LinesAt.Add(image.Pt(0, k*GlyphH)), line); !r.In(o.Rect.Inset(1)) {
				t.Errorf("option %v line %q at %v leaves its box %v", o.Skill, line, r, o.Rect)
			}
		}
	}
	for _, sk := range []sim.Skill{sim.HeavyStrike, sim.Sweep} {
		w := wideWorld(t)
		level1(w)
		if err := w.Learn(sk); err != nil {
			t.Fatal(err)
		}
		w.Player.MP = w.SkillBody(sk).MPCost
		w.Step(sim.Command{Skill: true})
		if p := Build(w).Skill; !strings.HasPrefix(p.Status, "NEED ") {
			t.Fatalf("after a use the status is %q", p.Status)
		} else {
			check(p)
		}
		mp := TextRect(MPTextAt, Build(w).MPText)
		if mp.Overlaps(Build(w).Skill.ButtonBox) || mp.Max.X >= SkillPromptX || mp.Min.X <= PromptKeyAt.X+len(PromptKeyLabel)*GlyphW {
			t.Errorf("MP text %v crowds the prompts", mp)
		}
	}
}

// TestSweepFeedbackMarksEachTarget sweeps two ordinary monsters at once with
// the second's health set to die: the cue marks both on the impact tick, the
// lethal one as killed, and only the survivor gets a bar. The swing's box is
// the sweep's, wider than a basic swing's.
func TestSweepFeedbackMarksEachTarget(t *testing.T) {
	w := gridWorld(t, 120, 20, level.KindOrdinary, level.KindOrdinary)
	level1(w)
	if err := w.Learn(sim.Sweep); err != nil {
		t.Fatal(err)
	}
	half := w.Monsters[0].Body.Width / 2
	front := w.Player.X + w.Body.Width/2
	w.Monsters[0].X, w.Monsters[0].Pause = front+4*sim.Unit+half, 1000
	w.Monsters[1].X, w.Monsters[1].Pause = front+30*sim.Unit+half, 1000
	w.Monsters[1].HP = w.Skills.Sweep.Damage
	w.Step(sim.Command{Skill: true})
	f := Build(w)
	if f.Cue.Skill != sim.Sweep || f.Cue.Phase != sim.AttackWindUp {
		t.Fatalf("wind-up cue %+v, want a sweep winding up", f.Cue)
	}
	if bw, sw := f.Cue.Box.Dx(), Pixels(w.Body.Width/2+w.Skills.Sweep.Reach); abs(bw-sw) > 1 {
		t.Errorf("the box is %d wide, want the sweep's %d", bw, sw)
	}
	for w.AttackPhase() != sim.AttackImpact {
		w.Step(sim.Command{})
	}
	f = Build(w)
	c := f.Cue
	if c.Result != HitCue || len(c.Targets) != 2 || c.Targets[0].Killed || !c.Targets[1].Killed || c.Targets[0].At == c.Targets[1].At {
		t.Fatalf("impact cue %+v, want two marks apart, the second killed", c)
	}
	for k, tg := range c.Targets {
		h := w.Player.Swing.Hits[k]
		if want := image.Pt(Pixels(h.X)-f.CamX, Pixels(h.Y)-f.CamY); tg.At != want {
			t.Errorf("mark %d at %v, want %v", k, tg.At, want)
		}
	}
	bars := barsOf(f)
	if _, ok := bars[0]; !ok || len(bars) != 1 {
		t.Errorf("bars %v, want only the survivor's", f.Monsters)
	}
}

// TestSkillSlotShowsTheRealChordAssignment binds each starter to each of the
// nine chords: the strip shows that chord instead of the fixed Y label, keeps
// keyboard L, follows a reassignment, and every part stays inside the strip
// with the longest status.
func TestSkillSlotShowsTheRealChordAssignment(t *testing.T) {
	for _, sk := range sim.Skills {
		for slot := range sim.ChordSlots {
			w := wideWorld(t)
			level1(w)
			if err := w.Learn(sk); err != nil {
				t.Fatal(err)
			}
			if p := Build(w).Skill; p.Button != SkillButtonLabel || p.Key != SkillKeyLabel {
				t.Fatalf("unbound: %+v, want the fixed label", p)
			}
			if err := w.Bind(sk, slot); err != nil {
				t.Fatal(err)
			}
			for _, mp := range []int{w.Body.MaxMP, 0} {
				w.Player.MP = mp
				p := Build(w).Skill
				want := strings.ReplaceAll(sim.ChordName(slot), " ", "")
				if p.Button != want || p.Key != "L" {
					t.Fatalf("%v slot %d: button %q key %q, want %q and L", sk, slot, p.Button, p.Key, want)
				}
				for name, r := range p.Rects() {
					if !r.In(Strip) {
						t.Errorf("%v slot %d MP %d: %s %v leaves the strip", sk, slot, mp, name, r)
					}
				}
				if p.ButtonBox.Dx() < len(p.Button)*GlyphW {
					t.Errorf("button box %v too small for %q", p.ButtonBox, p.Button)
				}
			}
		}
	}
}
