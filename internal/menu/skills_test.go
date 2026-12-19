package menu

import (
	"slices"
	"strings"
	"testing"

	"arcanesteampunk/internal/skills"
)

func jobNames(f Frame) string {
	var b strings.Builder
	for _, r := range f.Jobs {
		b.WriteString(r.Text + "|")
	}
	return b.String()
}

// toSkills opens the menu on the Skills tab, focus on the job history.
func toSkills(t *testing.T) *Menu {
	t.Helper()
	m := openMenu(t)
	tap(m, Buttons{NextTab: true})
	tap(m, Buttons{NextTab: true})
	if m.Tabs[m.Tab].Name != "Skills" {
		t.Fatalf("on %s", m.Tabs[m.Tab].Name)
	}
	return m
}

// Criterion 1: six jobs scroll, oldest first, with no position counter; the
// scrollbar is gold when they scroll and disabled grey with two jobs. Also
// through scenarios/melee-defeat.json (skills-jobs-*).
func TestSixJobsScrollOldestFirstAndTwoJobsDisableTheScrollbar(t *testing.T) {
	m := toSkills(t)
	f := Layout(m)
	if jobNames(f) != "Beginner|Vanguard|Lancer|Holy Knight|" || !f.JobBar.Active {
		t.Fatalf("first view %s active=%v", jobNames(f), f.JobBar.Active)
	}
	for range 5 {
		tap(m, Buttons{Down: true})
	}
	f = Layout(m)
	if jobNames(f) != "Lancer|Holy Knight|Dawnwarden|Sun Marshal|" || m.Category() != 5 {
		t.Errorf("last view %s cat %d", jobNames(f), m.Category())
	}
	if f.JobBar.Thumb.Max.Y != f.JobBar.Track.Inset(1).Max.Y || !f.JobBar.Active {
		t.Errorf("thumb %v not at the bottom of %v", f.JobBar.Thumb, f.JobBar.Track)
	}
	for _, o := range f.Ops {
		if o.Kind == OpText && (strings.Contains(o.Text, "1/6") || strings.Contains(o.Text, " of 6")) {
			t.Errorf("position counter %q", o.Text)
		}
	}
	two := toSkills(t)
	two.SetSkills(skills.Sample(2))
	f = Layout(two)
	if f.JobBar.Active || f.JobBar.Thumb != f.JobBar.Track.Inset(1) || len(f.Jobs) != 2 {
		t.Errorf("two jobs: active=%v thumb=%v rows=%d", f.JobBar.Active, f.JobBar.Thumb, len(f.Jobs))
	}
	for _, o := range f.Ops {
		if o.Kind == OpThumb && o.Rect == f.JobBar.Thumb && o.Role != RoleGrey {
			t.Error("the two-job thumb must be grey")
		}
	}
}

func TestSkillsScenarioSnapshots(t *testing.T) {
	_, s := replayScenario(t, "melee-defeat")
	if first := s["skills-jobs-first"]; jobNames(first.Frame) != "Beginner|Vanguard|Lancer|Holy Knight|" {
		t.Errorf("first: %s", jobNames(first.Frame))
	}
	if last := s["skills-jobs-last"]; !strings.HasSuffix(jobNames(last.Frame), "Sun Marshal|") {
		t.Errorf("last: %s", jobNames(last.Frame))
	}
	pv := s["skills-spend-preview"].Menu.Modal
	if pv == nil || pv.Kind != ModalSpend || pv.Options[pv.Selected] != OptionCancelSpend || !slices.Contains(pv.Lines, "Rank 2 -> 3") || !slices.Contains(pv.Lines, "Points 3 -> 2 (cost 1)") {
		t.Errorf("preview %+v", pv)
	}
	if c := s["skills-spend-cancelled"]; c.Menu.Modal != nil || !hasLine(c.Frame, "Points left: 3") || !hasLine(c.Frame, "Active - rank 2 of 5") {
		t.Errorf("cancelled %v", c.Frame.Detail)
	}
	if c := s["skills-spend-confirmed"]; c.Menu.Modal != nil || !hasLine(c.Frame, "Points left: 2") || !hasLine(c.Frame, "Active - rank 3 of 5") {
		t.Errorf("confirmed %v", c.Frame.Detail)
	}
	p := s["skills-passive-no-bind"].Menu.Modal
	if p == nil || slices.Contains(p.Options, OptionBind) || !slices.Contains(p.Lines, "Passives cannot be bound.") {
		t.Errorf("passive dialog %+v", p)
	}
	_, mm := replayScenario(t, "melee-moving")
	b := mm["skills-bindings-swapped"]
	if b.Menu.Modal == nil || b.Menu.Modal.Kind != ModalSlots || b.Menu.Modal.Options[0] != "ZL + X: Heavy Strike" || b.Menu.Modal.Options[1] != "ZL + Y: Palm Wave" {
		t.Errorf("swapped %+v", b.Menu.Modal)
	}
}

// Criterion 2: a point spend is previewed, cancelled and then confirmed on a
// second attempt, with the confirm dialog defaulting to Cancel.
func TestSpendPreviewCancelThenConfirm(t *testing.T) {
	m := toSkills(t)
	tap(m, Buttons{Right: true})
	for attempt := range 2 {
		tap(m, Buttons{Confirm: true})
		if m.Modal.Kind != ModalSkill || m.Modal.Options[0] != OptionSpend {
			t.Fatalf("skill dialog %+v", m.Modal)
		}
		tap(m, Buttons{Confirm: true})
		d := m.Modal
		if d.Kind != ModalSpend || d.Selected != 0 || d.Options[0] != OptionCancelSpend {
			t.Fatalf("preview %+v", d)
		}
		if m.Skills.Points != 3 || m.Skills.Rank("palm-wave") != 2 {
			t.Fatal("the preview spent points")
		}
		if attempt == 0 {
			tap(m, Buttons{Cancel: true})
			if m.Modal != nil || m.Skills.Points != 3 || m.Skills.Rank("palm-wave") != 2 || m.Focus != List {
				t.Fatalf("cancel: modal %v points %d focus %v", m.Modal, m.Skills.Points, m.Focus)
			}
			continue
		}
		tap(m, Buttons{Down: true})
		tap(m, Buttons{Confirm: true})
	}
	if m.Modal != nil || m.Skills.Points != 2 || m.Skills.Rank("palm-wave") != 3 {
		t.Errorf("confirm: points %d rank %d", m.Skills.Points, m.Skills.Rank("palm-wave"))
	}
	if it := m.Selected(); it.Name != "Palm Wave 3/5" {
		t.Errorf("list shows %q", it.Name)
	}
}

func TestCancellingFromThePreviewWithConfirmOnCancelKeepsPoints(t *testing.T) {
	m := toSkills(t)
	tap(m, Buttons{Right: true})
	tap(m, Buttons{Confirm: true})
	tap(m, Buttons{Confirm: true})
	tap(m, Buttons{Confirm: true}) // the default option is Cancel
	if m.Modal != nil || m.Skills.Points != 3 {
		t.Errorf("modal %v points %d", m.Modal, m.Skills.Points)
	}
}

// Criterion 2: passives never reach the bind dialog.
func TestPassivesOfferNoBinding(t *testing.T) {
	m := toSkills(t)
	tap(m, Buttons{Right: true})
	for range 3 {
		tap(m, Buttons{Down: true})
	}
	tap(m, Buttons{Confirm: true})
	d := m.Modal
	if d == nil || slices.Contains(d.Options, OptionBind) || !slices.Contains(d.Lines, "Passives cannot be bound.") {
		t.Fatalf("passive dialog %+v", d)
	}
}

// Criterion 3: swapping occupied slots in the bindings dialog loses no skill,
// and the swap is previewed before it happens.
func TestSwapOccupiedBindingsLosesNoSkill(t *testing.T) {
	m := toSkills(t)
	tap(m, Buttons{Right: true})
	tap(m, pressX)
	d := m.Modal
	if d == nil || d.Kind != ModalSlots || len(d.Options) != len(skills.SlotNames)+1 {
		t.Fatalf("bindings dialog %+v", d)
	}
	tap(m, Buttons{Confirm: true}) // pick slot 0, Palm Wave
	tap(m, Buttons{Down: true})
	if !slices.Contains(d.Lines, "Swaps with Heavy Strike") || m.Skills.Slots[0] != "palm-wave" {
		t.Fatalf("preview %v slots %v", d.Lines, m.Skills.Slots)
	}
	tap(m, Buttons{Cancel: true}) // first cancel drops the pick
	if m.Modal == nil || d.Pick != -1 {
		t.Fatal("cancel closed the dialog instead of the pick")
	}
	tap(m, Buttons{Up: true})
	tap(m, Buttons{Confirm: true})
	tap(m, Buttons{Down: true})
	tap(m, Buttons{Confirm: true})
	if m.Skills.Slots[0] != "heavy-strike" || m.Skills.Slots[1] != "palm-wave" {
		t.Errorf("slots %v", m.Skills.Slots)
	}
	if len(m.Skills.Slots)-countEmpty(m.Skills.Slots) != 4 {
		t.Errorf("a skill was lost: %v", m.Skills.Slots)
	}
}

func countEmpty(s []string) int {
	n := 0
	for _, v := range s {
		if v == "" {
			n++
		}
	}
	return n
}

func TestBindToSlotShowsTheSwapBeforeApplying(t *testing.T) {
	m := toSkills(t)
	tap(m, Buttons{Right: true})
	tap(m, Buttons{Confirm: true}) // Palm Wave dialog
	tap(m, Buttons{Down: true})
	tap(m, Buttons{Confirm: true}) // Bind to slot...
	d := m.Modal
	if d.Kind != ModalBind || d.Selected != 0 {
		t.Fatalf("bind dialog %+v", d)
	}
	tap(m, Buttons{Down: true})
	if !slices.Contains(d.Lines, "Swaps with Heavy Strike (to ZL + X)") {
		t.Errorf("lines %v", d.Lines)
	}
	tap(m, Buttons{Confirm: true})
	if m.Skills.Slots[0] != "heavy-strike" || m.Skills.Slots[1] != "palm-wave" || m.Modal != nil {
		t.Errorf("slots %v modal %v", m.Skills.Slots, m.Modal)
	}
}

// Criterion 3: the demonstration comes from the job, not the player's gear.
func TestJobDemoIgnoresThePlayersOutfit(t *testing.T) {
	m := toSkills(t)
	tap(m, Buttons{Down: true}) // Vanguard
	before := slices.Clone(Layout(m).Detail)
	if !hasLine(Layout(m), "Demo: Vanguard example") || !hasLine(Layout(m), "Outfit: Brass-plated vest") || !hasLine(Layout(m), "Place: Reedbank shallows") {
		t.Fatalf("detail %v", before)
	}
	m.Sheet.NextPreset()
	m.refreshCharacter()
	if after := Layout(m).Detail; !slices.Equal(before, after) {
		t.Errorf("player outfit changed the demo:\n%v\n%v", before, after)
	}
	tap(m, Buttons{Down: true})
	tap(m, Buttons{Right: true})
	if !hasLine(Layout(m), "Plays: palm-wave (shared sample)") {
		t.Errorf("later jobs reuse sample animations: %v", Layout(m).Detail)
	}
}

func TestSkillsDetailFitsThePane(t *testing.T) {
	m := toSkills(t)
	tap(m, Buttons{Right: true})
	for j := range m.Skills.Jobs {
		m.category[m.Tab] = j
		for i := range m.Current().Items {
			m.place().Selected = i
			f := Layout(m)
			if y := DetailTop + headTextY + (len(f.Detail)+1)*GlyphH + 8; y > DetailPane.Max.Y {
				t.Errorf("job %d skill %d: detail ends at %d", j, i, y)
			}
		}
	}
}
