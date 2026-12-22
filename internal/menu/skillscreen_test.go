package menu

import (
	"image"
	"image/draw"
	"os"
	"path/filepath"
	"slices"
	"strconv"
	"strings"
	"testing"

	"arcanesteampunk/internal/charscreen"
	"arcanesteampunk/internal/menu/settings"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/skills"
	"arcanesteampunk/internal/skillscreen"
	"arcanesteampunk/internal/travellerframes"
	gameview "arcanesteampunk/internal/view"
)

var (
	pressZR = Buttons{SettingsInput: settings.Input{Held: settings.ZR}}
)

// toScreen opens the menu on the Skills 03 screen.
func toScreen(t *testing.T) *Menu {
	t.Helper()
	m := openMenu(t)
	m.UseSkillsScreen()
	tap(m, Buttons{NextTab: true})
	tap(m, Buttons{NextTab: true})
	if !m.SkillsActive() {
		t.Fatal("not on Skills 03")
	}
	return m
}

func screenTexts(t *testing.T, m *Menu) []string {
	t.Helper()
	ops, err := NewRouter(m).SkillsOps()
	if err != nil {
		t.Fatal(err)
	}
	var out []string
	for _, o := range ops {
		if o.Kind == charscreen.Text {
			out = append(out, o.Text)
		}
	}
	return out
}

func wantTexts(t *testing.T, m *Menu, want ...string) {
	t.Helper()
	got := screenTexts(t, m)
	for _, w := range want {
		if !slices.Contains(got, w) {
			t.Errorf("screen lacks %q in %q", w, got)
		}
	}
}

// Criterion 1: the six-job history scrolls, the two-job scrollbar is disabled,
// and the list shows cost, rank and binding prompts.
func TestScreenSixJobsScrollAndTwoJobsDisableTheScrollbar(t *testing.T) {
	m := toScreen(t)
	wantTexts(t, m, "Palm Wave", "2/5", "Active  ·  ZL + X", "Passive", "6 MP", "Upgrade   ·   1 point", "ZL / ZR", "Bindings", "Beginner", "Holy Knight")
	if m.JobScroll() != 0 || skillscreen.Thumb(6, 0).Dy() >= skillscreen.Track.Dy()-2 {
		t.Fatalf("scroll %d", m.JobScroll())
	}
	for range 5 {
		tap(m, pressZR)
	}
	if m.Category() != 5 || m.JobScroll() != 2 || skillscreen.Thumb(6, 2).Max.Y != skillscreen.Track.Max.Y-1 {
		t.Errorf("job %d scroll %d thumb %v", m.Category(), m.JobScroll(), skillscreen.Thumb(6, 2))
	}
	wantTexts(t, m, "Sun Marshal", "Solar Ward")
	tap(m, pressZR) // wraps to the oldest job
	if m.Category() != 0 || m.JobScroll() != 0 {
		t.Errorf("wrap: job %d scroll %d", m.Category(), m.JobScroll())
	}
	tap(m, Buttons{ZL: true})
	if m.Category() != 5 {
		t.Errorf("ZL: job %d", m.Category())
	}
	tap(m, Buttons{CycleList: true})
	if len(m.Skills.Jobs) != 2 || m.Category() != 0 || skillscreen.Thumb(2, 0) != skillscreen.Track.Inset(1) {
		t.Errorf("two jobs %d, thumb %v", len(m.Skills.Jobs), skillscreen.Thumb(2, 0))
	}
}

// Criterion 3: A previews a spend with Cancel focused; one spend is cancelled
// and a separate one confirmed.
func TestScreenCancelAndConfirmSeparateSpends(t *testing.T) {
	m := toScreen(t)
	tap(m, Buttons{Confirm: true})
	wantTexts(t, m, "Upgrade Palm Wave?", "Skill points   3   →   2")
	tap(m, Buttons{Confirm: true}) // the default is Cancel
	if m.Modal != nil || m.Skills.Points != 3 || m.Skills.Rank("palm-wave") != 2 {
		t.Fatalf("cancel: points %d", m.Skills.Points)
	}
	tap(m, Buttons{Confirm: true})
	tap(m, Buttons{Cancel: true})
	if m.Modal != nil || m.Skills.Points != 3 || !m.SkillsActive() {
		t.Fatal("B must close only the dialog")
	}
	tap(m, Buttons{Confirm: true})
	tap(m, Buttons{Right: true})
	tap(m, Buttons{Confirm: true})
	if m.Modal != nil || m.Skills.Points != 2 || m.Skills.Rank("palm-wave") != 3 {
		t.Fatalf("confirm: points %d rank %d", m.Skills.Points, m.Skills.Rank("palm-wave"))
	}
	wantTexts(t, m, "3/5")
}

// Criterion 3: a passive cannot be bound, and assigning one bound skill to
// another's slot swaps them.
func TestScreenRejectsPassiveBindingAndSwapsSlots(t *testing.T) {
	m := toScreen(t)
	tap(m, Buttons{Up: true}) // wraps to Trail Sense
	wantTexts(t, m, "Passive  ·  No binding")
	before := slices.Clone(m.Skills.Slots)
	tap(m, pressX)
	if m.Modal != nil || !slices.Equal(before, m.Skills.Slots) {
		t.Fatalf("a passive opened the bindings: %v", m.Modal)
	}
	tap(m, Buttons{Down: true})
	tap(m, pressX)
	tap(m, Buttons{Down: true})
	wantTexts(t, m, "Skill bindings", "Swaps with Heavy Strike, which moves to ZL + X.")
	tap(m, Buttons{Confirm: true})
	if m.Skills.Slots[0] != "heavy-strike" || m.Skills.Slots[1] != "palm-wave" || m.Modal != nil {
		t.Fatalf("slots %v", m.Skills.Slots)
	}
	if len(m.Skills.Slots)-countEmpty(m.Skills.Slots) != 4 {
		t.Errorf("a skill was lost: %v", m.Skills.Slots)
	}
	// Left and Right change layer; Y empties the focused slot.
	tap(m, pressX)
	tap(m, Buttons{Right: true})
	if m.Modal.Selected != 4 {
		t.Errorf("right: slot %d", m.Modal.Selected)
	}
	tap(m, Buttons{Left: true})
	tap(m, Buttons{Left: true}) // wraps to ZL + ZR
	if m.Modal.Selected != 7 {
		t.Errorf("left: slot %d", m.Modal.Selected)
	}
	tap(m, Buttons{Up: true})
	tap(m, pressY)
	if m.Skills.Slots[6] != "" || m.Skills.Rank("second-wind") != 1 {
		t.Errorf("clear: %v", m.Skills.Slots)
	}
}

// Criterion 2: Heavy Strike and Palm Wave show distinct startup, action and
// recovery frames, and the preview follows the selected job's skill.
func TestScreenPreviewPlaysDistinctPhasesAndFollowsTheJob(t *testing.T) {
	s := skills.Sample(6)
	for k, id := range []string{"palm-wave", "heavy-strike"} {
		sk, _, _ := s.Find(id)
		seen := map[int]bool{}
		for i, ticks := range []int{6, 23, 42} {
			p, err := skillscreen.Animate(0, k, sk, ticks)
			if err != nil {
				t.Fatal(err)
			}
			seen[p.Frame] = true
			if (p.Effect == "") != (i == 2) {
				t.Errorf("%s at %d: effect %q", id, ticks, p.Effect)
			}
		}
		if len(seen) != 3 {
			t.Errorf("%s: frames %v", id, seen)
		}
	}
	a, _, err := travellerframes.Load()
	if err != nil {
		t.Fatal(err)
	}
	idle, _ := a.Tag("Idle")
	vault, _, _ := s.Find("vault-step")
	p, _ := skillscreen.Animate(1, 1, vault, 30)
	end, _ := skillscreen.Animate(1, 1, vault, 60)
	if p.X >= end.X || (p.Frame >= idle.First && p.Frame <= idle.Last) {
		t.Errorf("Vault Step does not dash: %+v %+v", p, end)
	}

	m := toScreen(t)
	for range 10 {
		m.Step(Buttons{})
	}
	if id, ticks, _ := m.Preview(); id != "palm-wave" || ticks < 10 {
		t.Fatalf("preview %s %d", id, ticks)
	}
	tap(m, pressZR)
	if id, ticks, _ := m.Preview(); id != "aether-guard" || ticks > 2 {
		t.Errorf("preview after the job change: %s %d", id, ticks)
	}
}

// Criterion 2: the preview reads no equipment.
func TestScreenPreviewIgnoresEquipment(t *testing.T) {
	m := toScreen(t)
	r := NewRouter(m)
	stage := func() []charscreen.Op {
		ops, err := r.SkillsOps()
		if err != nil {
			t.Fatal(err)
		}
		return slices.DeleteFunc(ops, func(o charscreen.Op) bool { return !o.At.In(skillscreen.Stage) })
	}
	before := stage()
	m.Sheet.NextPreset()
	m.refreshCharacter()
	if !slices.Equal(before, stage()) || len(before) == 0 {
		t.Error("equipment changed the preview")
	}
}

// Criterion 5: controller focus, Y pause, B, the other tabs, and a reconnect
// hold that ignores held buttons until they are released.
func TestScreenControllerFocusReconnectAndHeldRelease(t *testing.T) {
	m := toScreen(t)
	r := NewRouter(m)
	pad := func(b Buttons) Buttons { b.Device = settings.Controller; return b }
	route := func(b Buttons, connected bool) { r.Route(sim.Command{}, b, connected) }
	route(pad(Buttons{Down: true}), true)
	route(pad(Buttons{}), true)
	if m.Selected().Name[:5] != "Heavy" {
		t.Fatalf("focus %s", m.Selected().Name)
	}
	if o := r.Owner(); o.Kind != OwnerTab || o.Prompts[2].Glyph != "ZL/ZR" {
		t.Errorf("owner %+v", o)
	}
	route(pad(pressY), true)
	_, at, paused := m.Preview()
	route(pad(pressY), true) // held: no second toggle
	route(pad(Buttons{}), true)
	if _, now, p := m.Preview(); !paused || !p || now != at {
		t.Errorf("pause: %v %d %d", p, at, now)
	}
	wantTexts(t, m, "Play", "ZL / ZR")

	held := pad(Buttons{Confirm: true})
	route(held, false)
	route(held, true)
	route(held, true)
	if m.Modal != nil || !r.Holding() {
		t.Fatal("a held A acted across the reconnect")
	}
	route(pad(Buttons{}), true)
	route(held, true)
	if m.Modal == nil || m.Modal.Kind != ModalSpend {
		t.Fatalf("after release: %v", m.Modal)
	}
	route(pad(Buttons{}), true)
	route(pad(Buttons{Cancel: true}), true)
	route(pad(Buttons{}), true)
	route(pad(Buttons{PrevTab: true}), true)
	if m.Tabs[m.Tab].Name != "Inventory" {
		t.Errorf("L: %s", m.Tabs[m.Tab].Name)
	}
	route(pad(Buttons{}), true)
	route(pad(Buttons{NextTab: true}), true)
	route(pad(Buttons{}), true)
	route(pad(Buttons{Cancel: true}), true)
	if m.Tabs[m.Tab].Name != "Character" || !m.Open {
		t.Errorf("B: %s", m.Tabs[m.Tab].Name)
	}
}

// Every skill's sprites stay on the screen and inside their sheets through
// the whole preview loop.
func TestScreenDrawsOnlyApprovedSheetsInBounds(t *testing.T) {
	sheets, err := skillscreen.Sheets()
	if err != nil {
		t.Fatal(err)
	}
	m := toScreen(t)
	r := NewRouter(m)
	check := func() {
		ops, err := r.SkillsOps()
		if err != nil {
			t.Fatal(err)
		}
		for _, o := range ops {
			if o.Kind == charscreen.Sprite {
				if img, ok := sheets[o.Sheet]; ok && !o.Src.In(img.Bounds()) {
					t.Errorf("%s %v outside %v", o.Sheet, o.Src, img.Bounds())
				}
				if !o.At.In(image.Rect(0, 0, 640, 360)) {
					t.Errorf("%s at %v", o.Sheet, o.At)
				}
			}
		}
	}
	for j := range m.Skills.Jobs {
		for k := range m.Skills.Jobs[j].Skills {
			m.category[m.Tab], m.place().Selected = j, k
			for ticks := 0; ticks < skillscreen.Period; ticks += 3 {
				m.preview.ticks = ticks
				check()
			}
		}
	}
}

// The replays reach each of the screen's states.
func TestScreenScenarioSnapshots(t *testing.T) {
	get := func(scenario string) func(string) (shot, skillShot) {
		screen, s := replayScenario(t, scenario)
		if screen != [2]int{640, 360} {
			t.Fatalf("%s: screen %v", scenario, screen)
		}
		return func(name string) (shot, skillShot) {
			t.Helper()
			if s[name].Skills == nil {
				t.Fatalf("%s/%s is not on Skills", scenario, name)
			}
			return s[name], *s[name].Skills
		}
	}
	defeat := get("melee-defeat")
	if v, k := defeat("skills-jobs-first"); k.Jobs != 6 || k.Scroll != 0 || v.Menu.Cat != 0 {
		t.Errorf("first %+v", k)
	}
	if v, k := defeat("skills-jobs-last"); k.Scroll != 2 || v.Menu.Cat != 5 || k.Skill != "solar-ward" {
		t.Errorf("last %+v", k)
	}
	if v, k := defeat("skills-spend-preview"); v.Menu.Modal == nil || v.Menu.Modal.Kind != ModalSpend || v.Menu.Modal.Selected != 0 || k.Points != 3 {
		t.Errorf("preview %+v %+v", v.Menu.Modal, k)
	}
	if v, k := defeat("skills-spend-cancelled"); v.Menu.Modal != nil || k.Points != 3 || k.Rank != 2 {
		t.Errorf("cancelled %+v", k)
	}
	if v, k := defeat("skills-spend-confirmed"); v.Menu.Modal != nil || k.Points != 2 || k.Rank != 3 {
		t.Errorf("confirmed %+v", k)
	}
	if v, k := defeat("skills-passive-no-bind"); v.Menu.Modal != nil || k.Skill != "trail-sense" || slices.Contains(k.Slots, "trail-sense") {
		t.Errorf("passive %+v %+v", v.Menu.Modal, k)
	}
	if v, k := get("melee-moving")("skills-bindings-swapped"); v.Menu.Modal == nil || v.Menu.Modal.Kind != ModalBind ||
		k.Slots[0] != "heavy-strike" || k.Slots[1] != "palm-wave" {
		t.Errorf("swapped %+v %+v", v.Menu.Modal, k)
	}
	for scenario, c := range map[string]struct{ prefix, skill string }{
		"card-259-palm": {"skills-palm-", "palm-wave"}, "card-259-heavy": {"skills-heavy-", "heavy-strike"},
	} {
		at := get(scenario)
		last := 0
		for _, phase := range []string{"startup", "action", "recovery"} {
			_, k := at(c.prefix + phase)
			if k.Skill != c.skill || k.Paused || k.Ticks <= last {
				t.Errorf("%s%s: %+v", c.prefix, phase, k)
			}
			last = k.Ticks
		}
	}
	// Card 283: rank and binding controls on Heavy Strike.
	heavy := get("card-259-heavy")
	if v, k := heavy("skills-heavy-ranked"); v.Menu.Modal != nil || k.Skill != "heavy-strike" || k.Rank != 2 || k.Points != 2 {
		t.Errorf("ranked %+v %+v", v.Menu.Modal, k)
	}
	if v, k := heavy("skills-heavy-bind-preview"); v.Menu.Modal == nil || v.Menu.Modal.Kind != ModalBind || v.Menu.Modal.Selected != 0 ||
		k.Slots[0] != "palm-wave" || k.Slots[1] != "heavy-strike" {
		t.Errorf("bind preview %+v %+v", v.Menu.Modal, k)
	}
	if v, k := heavy("skills-heavy-bound"); v.Menu.Modal != nil || k.Slots[0] != "heavy-strike" || k.Slots[1] != "palm-wave" {
		t.Errorf("bound %+v %+v", v.Menu.Modal, k)
	}
	if v, k := get("card-259-palm")("skills-two-jobs"); k.Jobs != 2 || k.Skill != "palm-wave" || !k.Paused ||
		k.Ticks != skillscreen.Startup || v.Menu.Cat != 0 || v.Menu.Modal != nil || k.Points != 3 {
		t.Errorf("two jobs %+v", k)
	}
}

// Criterion 4: SKILLS_FRAMES (the round's frames), SKILLS_REFERENCE (the 1x
// assembly) and SKILLS_REVIEW_DIR write the game's captures at 1x, 2x and 3x,
// nearest-scaled, alone and beside the assembly.
func TestSkillsReviewScales(t *testing.T) {
	for _, n := range []int{1, 2, 3} {
		if scale, x, y := gameview.Fit(640*n, 360*n); scale != n || x != 0 || y != 0 {
			t.Errorf("Fit %dx: scale %d at %d,%d", n, scale, x, y)
		}
	}
	frames, ref, dir := os.Getenv("SKILLS_FRAMES"), os.Getenv("SKILLS_REFERENCE"), os.Getenv("SKILLS_REVIEW_DIR")
	if frames == "" || ref == "" || dir == "" {
		t.Skip("set SKILLS_FRAMES, SKILLS_REFERENCE and SKILLS_REVIEW_DIR to write the review pictures")
	}
	assembly := readPNG(t, ref)
	if assembly.Bounds().Size() != image.Pt(640, 360) {
		t.Fatalf("reference is %v, want the 640x360 assembly", assembly.Bounds())
	}
	frame := nativeFrame(t, filepath.Join(frames, "card-259-palm", "skills-two-jobs.png"), 1)
	pair := image.NewRGBA(image.Rect(0, 0, 1280, 360))
	draw.Draw(pair, image.Rect(0, 0, 640, 360), frame, image.Point{}, draw.Src)
	draw.Draw(pair, image.Rect(640, 0, 1280, 360), assembly, assembly.Bounds().Min, draw.Src)
	for _, n := range []int{1, 2, 3} {
		scale := strconv.Itoa(n) + "x.png"
		writePNG(t, filepath.Join(dir, "skills-two-jobs-"+scale), enlarge(frame, n))
		writePNG(t, filepath.Join(dir, "skills-beside-assembly-"+scale), enlarge(pair, n))
	}
}

// Card 283: in the Skills screen and the text detail view, Heavy Strike and
// Palm Wave show their MP alone, Second Wind shows its cost and cooldown, and
// Trail Sense shows passive details.
func TestStartingSkillsShowMPWithoutCooldown(t *testing.T) {
	for _, c := range []struct {
		name, screen, text string
	}{
		{"Palm Wave", "6 MP", "6 MP"},
		{"Heavy Strike", "8 MP", "8 MP"},
		{"Second Wind", "10 MP     ·     90 s cooldown", "10 MP - 90 s cooldown"},
		{"Trail Sense", "Passive  ·  No binding", "Always active; cannot be bound."},
	} {
		m := toScreen(t)
		for range 4 {
			if strings.HasPrefix(m.Selected().Name, c.name) {
				break
			}
			tap(m, Buttons{Down: true})
		}
		sk := m.Skills.Jobs[0].Skills[m.place().Selected]
		if sk.Name != c.name {
			t.Fatalf("selected %s, want %s", sk.Name, c.name)
		}
		passive := sk.Kind == skills.Passive
		// The cost is the screen's only line with MP, a cooldown or a passive
		// note, so matching it exactly rules out a timer or a separator.
		var got []string
		for _, s := range screenTexts(t, m) {
			if strings.Contains(s, "MP") || strings.Contains(s, "cooldown") || strings.HasPrefix(s, "Passive  ·") {
				got = append(got, s)
			}
		}
		if !slices.Equal(got, []string{c.screen}) {
			t.Errorf("%s: screen cost %q, want %q", c.name, got, c.screen)
		}
		d := SkillDetail(m.Skills, 0, sk)
		if d[1] != c.text {
			t.Errorf("%s: text cost %q, want %q", c.name, d[1], c.text)
		}
		for _, l := range d {
			if passive && (strings.Contains(l, " MP") || strings.Contains(l, "cooldown")) {
				t.Errorf("%s: passive detail shows %q", c.name, l)
			}
		}
	}
}
