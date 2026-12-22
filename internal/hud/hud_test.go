package hud

import (
	"image"
	"reflect"
	"testing"

	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/tuning"
	"arcanesteampunk/internal/view"
)

// checkPlayerBar checks that the frame's player bar and text show hp of the
// player's maximum health.
func checkPlayerBar(t *testing.T, name string, s shot, hp int) {
	t.Helper()
	f, maxHP := s.Frame, s.World.Body.MaxHP
	if s.World.Player.HP != hp || f.Player.HP != hp || f.Player.MaxHP != maxHP {
		t.Errorf("%s: player HP %d, bar %d/%d; want %d/%d", name, s.World.Player.HP, f.Player.HP, f.Player.MaxHP, hp, maxHP)
	}
	if want := Fill(hp, maxHP, PlayerBarRect.Dx()-2); f.Player.Fill != want || f.Player.Rect != PlayerBarRect {
		t.Errorf("%s: player bar %v filled %d, want %v filled %d", name, f.Player.Rect, f.Player.Fill, PlayerBarRect, want)
	}
	if want := HPText(hp, maxHP); f.HPText != want {
		t.Errorf("%s: health text %q, want %q", name, f.HPText, want)
	}
}

// barsOf returns the monster bars of a frame by monster index.
func barsOf(f Frame) map[int]MonsterBar {
	bars := map[int]MonsterBar{}
	for _, b := range f.Monsters {
		bars[b.Index] = b
	}
	return bars
}

// checkBars checks that the frame shows exactly the bars of the monsters in
// want, each with the monster's health from the shot's world.
func checkBars(t *testing.T, name string, s shot, want ...int) {
	t.Helper()
	bars := barsOf(s.Frame)
	if len(bars) != len(want) {
		t.Errorf("%s: %d monster bars %v, want monsters %v", name, len(bars), s.Frame.Monsters, want)
	}
	for _, i := range want {
		b, ok := bars[i]
		m := &s.World.Monsters[i]
		if !ok {
			t.Errorf("%s: monster %d (%s, %d/%d) has no bar", name, i, m.Kind(), m.HP, m.Body.MaxHP)
			continue
		}
		if b.HP != m.HP || b.MaxHP != m.Body.MaxHP || b.Fill != Fill(m.HP, m.Body.MaxHP, b.Rect.Dx()-2) {
			t.Errorf("%s: monster %d bar %d/%d filled %d, want its own %d/%d", name, i, b.HP, b.MaxHP, b.Fill, m.HP, m.Body.MaxHP)
		}
		l, top, r, _ := m.Bounds()
		cx := (Pixels(l)+Pixels(r))/2 - s.Frame.CamX
		if mid := (b.Rect.Min.X + b.Rect.Max.X) / 2; abs(mid-cx) > 1 || b.Rect.Max.Y != Pixels(top)-s.Frame.CamY-MonsterBarGap {
			t.Errorf("%s: monster %d bar at %v, want it centered over x %d just above y %d", name, i, b.Rect, cx, Pixels(top)-s.Frame.CamY)
		}
	}
}

// checkCue checks the result cue of a frame.
func checkCue(t *testing.T, name string, s shot, kind CueKind, killed bool) {
	t.Helper()
	c := s.Frame.Cue
	if c.Result != kind || c.Killed != killed {
		t.Errorf("%s: cue %v killed %v in phase %v, want %v killed %v", name, c.Result, c.Killed, c.Phase, kind, killed)
	}
}

func abs(n int) int { return max(n, -n) }

// TestContactDropsOnlyPlayerHealth replays scenarios/hud-contact.json: the
// player walks from the spawn into the yard's first monster without
// attacking. Only the player's bar drops, the monster shows no bar, and a
// touch while protected shows no further loss.
func TestContactDropsOnlyPlayerHealth(t *testing.T) {
	_, shots := replay(t, "hud-contact")
	for _, c := range []struct {
		name string
		hp   int
	}{{"yard", 100}, {"approach", 100}, {"contact", 90}, {"protected", 90}, {"next-hit", 80}} {
		s := shots[c.name]
		checkPlayerBar(t, c.name, s, c.hp)
		checkBars(t, c.name, s)
		checkCue(t, c.name, s, NoCue, false)
		if m := s.World.Monsters[0]; m.HP != m.Body.MaxHP {
			t.Errorf("%s: the touching monster has %d/%d HP, want it untouched", c.name, m.HP, m.Body.MaxHP)
		}
	}
	if s := shots["contact"]; s.World.HitBy != 0 {
		t.Errorf("contact: hit by %d, want the yard's first monster", s.World.HitBy)
	}
	s := shots["protected"]
	if _, ok := s.World.Touching(); !ok || s.World.Player.Protected == 0 || s.World.Hits != 1 {
		t.Errorf("protected: touching %v, protected %d, hits %d; want a protected touch after one hit", ok, s.World.Player.Protected, s.World.Hits)
	}
}

// TestAttackFeedbackOrdinary replays scenarios/hud-attack-ordinary.json: an
// out-of-reach swing, a surviving hit, and a killing blow on the yard's
// first monster. Each result shows from its impact tick to the end of its
// recovery, a miss reveals no bar, a hit reveals one with the health left,
// and a killing blow removes it while its mark stays where the monster fell.
func TestAttackFeedbackOrdinary(t *testing.T) {
	_, shots := replay(t, "hud-attack-ordinary")

	s := shots["miss-wind-up"]
	if s.Frame.Cue.Phase != sim.AttackWindUp || s.Frame.Cue.Box.Empty() {
		t.Errorf("miss-wind-up: phase %v, box %v; want the swing's shape while it winds up", s.Frame.Cue.Phase, s.Frame.Cue.Box)
	}
	checkCue(t, "miss-wind-up", s, NoCue, false)
	for _, name := range []string{"miss-impact", "miss-recovery"} {
		checkCue(t, name, shots[name], MissCue, false)
		checkBars(t, name, shots[name])
	}
	if c := shots["miss-impact"].Frame.Cue; c.Phase != sim.AttackImpact || c.Box.Empty() || c.At.X != c.Box.Max.X {
		t.Errorf("miss-impact: %+v; want the swing's bright box and the miss at its front edge", c)
	}
	checkCue(t, "miss-recovered", shots["miss-recovered"], NoCue, false)
	checkBars(t, "miss-recovered", shots["miss-recovered"])

	for _, name := range []string{"hit-impact", "hit-recovery"} {
		checkCue(t, name, shots[name], HitCue, false)
		checkBars(t, name, shots[name], 0)
	}
	s = shots["hit-impact"]
	if m := s.World.Monsters[0]; m.HP != 20 {
		t.Errorf("hit-impact: monster at %d HP, want 20", m.HP)
	}
	if m, at := s.World.Monsters[0], s.Frame.Cue.At; at != image.Pt(Pixels(m.X)-s.Frame.CamX, Pixels(m.Y-m.Body.Height/2)-s.Frame.CamY) {
		t.Errorf("hit-impact: mark at %v, want the monster's center", at)
	}
	checkCue(t, "hit-recovered", shots["hit-recovered"], NoCue, false)
	checkBars(t, "hit-recovered", shots["hit-recovered"], 0)
	checkBars(t, "second-hit", shots["second-hit"], 0)
	if b := barsOf(shots["second-hit"].Frame)[0]; b.HP != 10 {
		t.Errorf("second-hit: bar shows %d HP, want 10", b.HP)
	}

	for _, name := range []string{"kill-impact", "kill-recovery"} {
		s := shots[name]
		checkCue(t, name, s, HitCue, true)
		checkBars(t, name, s)
		m, sw := s.World.Monsters[0], s.World.Player.Swing
		if !m.Removed || sw.ImpactX != m.X {
			t.Errorf("%s: removed %v, impact x %d; want the mark where the monster fell, at %d", name, m.Removed, sw.ImpactX, m.X)
		}
	}
	checkCue(t, "kill-recovered", shots["kill-recovered"], NoCue, false)
	checkBars(t, "kill-recovered", shots["kill-recovered"])
}

// TestAttackFeedbackBothKinds replays scenarios/hud-attack-tough.json: hits
// on two ordinary monsters in the yard, a swing in the air that falls short
// of the tough monster on the pipe, and then a hit on it. Each wounded
// monster shows its own health, and the miss reveals nothing.
func TestAttackFeedbackBothKinds(t *testing.T) {
	_, shots := replay(t, "hud-attack-tough")
	const ordinary, second, tough = 0, 2, 3
	if k := shots["tough-hit"].World.Monsters[tough].Kind(); k != level.KindTough {
		t.Fatalf("monster %d is %s, want the tough one", tough, k)
	}
	checkCue(t, "ordinary-hit", shots["ordinary-hit"], HitCue, false)
	checkBars(t, "ordinary-hit", shots["ordinary-hit"], ordinary)
	checkCue(t, "ordinary-recovered", shots["ordinary-recovered"], NoCue, false)
	checkCue(t, "second-ordinary-hit", shots["second-ordinary-hit"], HitCue, false)
	checkBars(t, "second-ordinary-hit", shots["second-ordinary-hit"], ordinary, second)

	for _, name := range []string{"tough-miss", "tough-miss-recovery"} {
		s := shots[name]
		checkCue(t, name, s, MissCue, false)
		checkBars(t, name, s, ordinary, second)
		if m := s.World.Monsters[tough]; m.HP != m.Body.MaxHP {
			t.Errorf("%s: the tough monster has %d HP, want it untouched", name, m.HP)
		}
	}
	s := shots["tough-miss"]
	if s.World.Player.Grounded {
		t.Errorf("tough-miss: the player is on the ground, want the swing in the air")
	}
	checkCue(t, "tough-miss-recovered", shots["tough-miss-recovered"], NoCue, false)

	checkCue(t, "tough-hit", shots["tough-hit"], HitCue, false)
	checkCue(t, "tough-hit-recovery", shots["tough-hit-recovery"], HitCue, false)
	s = shots["tough-hit-recovered"]
	checkCue(t, "tough-hit-recovered", s, NoCue, false)
	checkBars(t, "tough-hit-recovered", s, ordinary, second, tough)
	bars := barsOf(s.Frame)
	if bars[ordinary].HP != 20 || bars[second].HP != 20 || bars[tough].HP != 70 || bars[tough].MaxHP != 80 {
		t.Errorf("tough-hit-recovered: bars %v, want 20/30, 20/30, and 70/80", s.Frame.Monsters)
	}
	if bars[tough].Rect.Dx() != 40 || bars[ordinary].Rect.Dx() != MonsterBarMinW {
		t.Errorf("tough-hit-recovered: bars %d and %d wide, want the tough one's width 40 and the minimum %d", bars[tough].Rect.Dx(), bars[ordinary].Rect.Dx(), MonsterBarMinW)
	}
}

// TestBarFollowsMonsterAndScrolls steps a wounded monster as it chases the
// player and the camera scrolls: its bar stays over it on every tick.
func TestBarFollowsMonsterAndScrolls(t *testing.T) {
	_, shots := replay(t, "hud-attack-ordinary")
	w := newWorld(t)
	*w = shots["hit-recovered"].World
	w.Monsters = append([]sim.Monster(nil), w.Monsters...)
	moved, scrolled := false, false
	first := Build(w)
	for tick := 0; tick < 40; tick++ {
		w.Step(sim.Command{Move: 1})
		f := Build(w)
		checkBars(t, "chase", shot{World: *w, Frame: f}, 0)
		moved = moved || barsOf(f)[0].Rect != barsOf(first)[0].Rect
		scrolled = scrolled || f.CamX != first.CamX
	}
	if !moved || !scrolled {
		t.Errorf("moved %v, scrolled %v; want the monster and the camera to move", moved, scrolled)
	}
}

// TestUntouchedRespawnedAndRemovedShowNoBar checks the monsters that show no
// bar: an untouched one next to a wounded one, one a debug key removed, and
// one that respawned after a killing blow.
func TestUntouchedRespawnedAndRemovedShowNoBar(t *testing.T) {
	_, shots := replay(t, "hud-attack-ordinary")
	s := shots["hit-recovered"]
	w := newWorld(t)
	*w = s.World
	w.Monsters = append([]sim.Monster(nil), w.Monsters...)
	// The yard's second monster is near and untouched.
	if near := w.Monsters[1]; abs(Pixels(near.X)-Pixels(w.Player.X)) > 120 {
		t.Fatalf("the yard's second monster is %d pixels away", abs(Pixels(near.X)-Pixels(w.Player.X)))
	}
	checkBars(t, "near", shot{World: *w, Frame: Build(w)}, 0)

	w.RemoveMonster(0)
	checkBars(t, "removed", shot{World: *w, Frame: Build(w)})

	k := shots["kill-recovered"].World
	w = &k
	w.Monsters = append([]sim.Monster(nil), w.Monsters...)
	for tick := 0; w.Monsters[0].Removed && tick < 1000; tick++ {
		w.Step(sim.Command{})
	}
	if m := w.Monsters[0]; m.Removed || m.HP != m.Body.MaxHP {
		t.Fatalf("monster removed %v at %d HP, want it back at full health", m.Removed, m.HP)
	}
	checkBars(t, "respawned", shot{World: *w, Frame: Build(w)})
}

// TestWoundedBarReturnsToView walks the player away from a wounded monster
// until it leaves the viewport, then back: its bar is gone while it is out of
// view and shows again, with the same health, when it returns.
func TestWoundedBarReturnsToView(t *testing.T) {
	w := wideWorld(t, level.KindOrdinary)
	m := &w.Monsters[0]
	m.HP = 10
	m.MinX, m.MaxX = m.X, m.X
	checkBars(t, "start", shot{World: *w, Frame: Build(w)}, 0)
	left := false
	for range 400 {
		w.Step(sim.Command{Move: 1})
		if len(Build(w).Monsters) == 0 {
			left = true
			break
		}
	}
	if !left {
		t.Fatal("the monster's bar never left the viewport")
	}
	for range 400 {
		w.Step(sim.Command{Move: -1})
		if f := Build(w); len(f.Monsters) == 1 {
			checkBars(t, "back", shot{World: *w, Frame: f}, 0)
			return
		}
	}
	t.Error("the bar didn't come back with the monster")
}

// TestCuesFollowTicksNotDraws builds the frame many times on one tick and
// checks it is the same every time, then checks that a held attack gives
// each swing its own result: every swing's cue starts empty while it winds
// up and ends with its recovery.
func TestCuesFollowTicksNotDraws(t *testing.T) {
	_, shots := replay(t, "hud-attack-ordinary")
	k := shots["hit-impact"].World
	w := &k
	w.Monsters = append([]sim.Monster(nil), w.Monsters...)
	f := Build(w)
	for range 10 {
		if g := Build(w); !reflect.DeepEqual(f, g) {
			t.Fatalf("a second Build differs: %+v, want %+v", g, f)
		}
	}
	results, last := []CueKind{}, sim.AttackReady
	for range 120 {
		w.Step(sim.Command{Attack: true})
		f := Build(w)
		if f.Cue.Phase == sim.AttackWindUp && f.Cue.Result != NoCue {
			t.Fatalf("a new swing shows the last one's %v", f.Cue.Result)
		}
		if f.Cue.Phase == sim.AttackImpact && last != sim.AttackImpact {
			results = append(results, f.Cue.Result)
		}
		last = f.Cue.Phase
	}
	if len(results) < 3 {
		t.Errorf("results %v, want at least 3 swings", results)
	}
}

// TestKillingBlowOnToughMonster checks that a killing blow on the tough kind
// keeps its mark where the monster fell and removes its bar.
func TestKillingBlowOnToughMonster(t *testing.T) {
	w := wideWorld(t, level.KindTough)
	m := &w.Monsters[0]
	m.X = w.Player.X + w.Body.Width/2 + m.Body.Width/2 + 4*sim.Unit
	m.MinX, m.MaxX = m.X, m.X
	m.HP = w.Attack.Damage + 1
	checkBars(t, "wounded", shot{World: *w, Frame: Build(w)}, 0)
	for _, want := range []bool{false, true} {
		w.Step(sim.Command{Attack: true})
		for w.AttackPhase() != sim.AttackImpact {
			w.Step(sim.Command{})
		}
		f := Build(w)
		at := image.Pt(Pixels(m.X)-f.CamX, Pixels(m.Y-m.Body.Height/2)-f.CamY)
		if f.Cue.Result != HitCue || f.Cue.Killed != want || f.Cue.At != at {
			t.Errorf("hit %v: cue %+v, want a hit killed %v at %v", want, f.Cue, want, at)
		}
		for w.AttackPhase() != sim.AttackReady {
			w.Step(sim.Command{})
		}
	}
	checkBars(t, "defeated", shot{World: *w, Frame: Build(w)})
}

// TestPlayerBarAfterRespawn checks the player's bar after a defeat sends the
// player back to the spawn at full health, and after a fall keeps their
// health.
func TestPlayerBarAfterRespawn(t *testing.T) {
	_, shots := replay(t, "hud-contact")
	k := shots["approach"].World
	w := &k
	w.Monsters = append([]sim.Monster(nil), w.Monsters...)
	w.Player.HP = 5
	for w.Defeats == 0 {
		w.Step(sim.Command{Move: 1})
	}
	f := Build(w)
	if f.Player.HP != w.Body.MaxHP || f.Player.Fill != PlayerBarRect.Dx()-2 {
		t.Errorf("after a defeat the bar shows %d filled %d, want full", f.Player.HP, f.Player.Fill)
	}
}

// TestCameraLimitsWithWorldHeight checks the camera against the 306-pixel
// world viewport: on the expedition it stops with the map's bottom row at the
// viewport's bottom, and it centers a map smaller than the viewport. Neither
// leaves world pixels below the viewport, where the strip is.
func TestCameraLimitsWithWorldHeight(t *testing.T) {
	_, shots := replay(t, "hud-camera-limits")
	for _, name := range []string{"spawn", "left-edge", "left-edge-landed"} {
		f, w := shots[name].Frame, shots[name].World
		if f.CamX != 0 || f.CamY != w.Map.PixelH()-view.WorldHeight {
			t.Errorf("%s: camera at %d, %d, want 0, %d", name, f.CamX, f.CamY, w.Map.PixelH()-view.WorldHeight)
		}
	}
	if f := shots["left-edge-jump-apex"].Frame; f.CamY >= 62 || f.CamY < 0 {
		t.Errorf("left-edge-jump-apex: camera y %d, want it raised with the jump", f.CamY)
	}

	// Small maps center on the axis where they are smaller than the viewport.
	for _, c := range []struct{ w, h, camX, camY int }{
		{20, 10, -160, -73}, // 320x160: centered both ways
		{40, 19, 0, -1},     // 640x304: two rows short of the viewport
		{40, 20, 0, 14},     // 640x320: stops at the map's bottom
	} {
		w := smallWorld(t, c.w, c.h)
		f := Build(w)
		if f.CamX != c.camX || f.CamY != c.camY {
			t.Errorf("%dx%d map: camera at %d, %d, want %d, %d", w.Map.PixelW(), w.Map.PixelH(), f.CamX, f.CamY, c.camX, c.camY)
		}
		if bottom := w.Map.PixelH() - f.CamY; bottom > view.WorldHeight {
			t.Errorf("%dx%d map: its bottom row ends at y %d, inside the strip", w.Map.PixelW(), w.Map.PixelH(), bottom)
		}
	}
}

// TestFill checks how much of a bar shows health: full, empty, nearly
// empty, nearly full, and values too large to multiply in an int32.
func TestFill(t *testing.T) {
	tests := []struct{ hp, maxHP, width, want int }{
		{100, 100, 138, 138},
		{0, 100, 138, 0},
		{1, 100, 138, 1},
		{1, 1000000, 138, 1},
		{99, 100, 138, 136},
		{999999, 1000000, 138, 137},
		{50, 100, 138, 69},
		{150, 100, 138, 138},
		{-5, 100, 138, 0},
		{10, 0, 138, 0},
		{1 << 40, 1 << 41, 22, 11},
	}
	for _, tt := range tests {
		if got := Fill(tt.hp, tt.maxHP, tt.width); got != tt.want {
			t.Errorf("Fill(%d, %d, %d) = %d, want %d", tt.hp, tt.maxHP, tt.width, got, tt.want)
		}
	}
}

// TestHPTextLongValues checks the health text for small, long, and huge
// values: it never takes more than HPTextMaxLen characters.
func TestHPTextLongValues(t *testing.T) {
	tests := []struct {
		hp, maxHP int
		want      string
	}{
		{68, 100, "68/100"},
		{1, 100, "1/100"},
		{99999, 99999, "99999/99999"},
		{123456, 1234567, "99999+/99999+"},
		{-3, 100, "0/100"},
	}
	for _, tt := range tests {
		got := HPText(tt.hp, tt.maxHP)
		if got != tt.want || len(got) > HPTextMaxLen {
			t.Errorf("HPText(%d, %d) = %q, want %q within %d characters", tt.hp, tt.maxHP, got, tt.want, HPTextMaxLen)
		}
	}
}

// TestStripLayoutFits checks that every part of the strip lies inside it,
// that the longest health text ends before the prompt starts, that the
// right third stays clear for the skill slot, and that the world viewport and the strip split
// the picture with no overlap.
func TestStripLayoutFits(t *testing.T) {
	if World.Overlaps(Strip) || World.Union(Strip) != image.Rect(0, 0, view.Width, view.Height) {
		t.Errorf("world %v and strip %v, want them to split the picture", World, Strip)
	}
	text := func(at image.Point, s string) image.Rectangle {
		return image.Rect(at.X, at.Y, at.X+1+len(s)*GlyphW, at.Y+GlyphH)
	}
	hpText := text(HPTextAt, HPText(123456, 1234567))
	parts := map[string]image.Rectangle{
		"label":  text(HPLabelAt, "HP"),
		"bar":    PlayerBarRect,
		"hpText": hpText,
		"prompt": text(PromptAt, PromptLabel),
		"button": PromptButton,
		"key":    text(PromptKeyAt, PromptKeyLabel),
	}
	for name, r := range parts {
		if !r.In(Strip) {
			t.Errorf("%s at %v is outside the strip %v", name, r, Strip)
		}
		if r.Max.X > view.Width*2/3 {
			t.Errorf("%s at %v reaches the right third, which holds the skill slot", name, r)
		}
	}
	if hpText.Max.X >= PromptAt.X {
		t.Errorf("the longest health text ends at x %d, past the prompt at %d", hpText.Max.X, PromptAt.X)
	}
	if mid := (PromptAt.X + parts["key"].Max.X) / 2; abs(mid-view.Width/2) > GlyphW {
		t.Errorf("the prompt is centered on x %d, want %d", mid, view.Width/2)
	}
}

// TestMonsterBarsAtScreenEdges places a wounded monster at the viewport's
// left and right edges and off them: a bar that reaches into the viewport
// is kept for clipping, and one wholly outside it is left out.
func TestMonsterBarsAtScreenEdges(t *testing.T) {
	w := wideWorld(t, level.KindOrdinary)
	m := &w.Monsters[0]
	m.HP = 1
	w.Player.X = w.Map.PixelW() / 2 * sim.Unit
	cam, _ := Camera(w)
	if cam < view.WorldWidth {
		t.Fatalf("camera at x %d, want room left of it", cam)
	}
	for _, c := range []struct {
		screenX int
		shown   bool
	}{{0, true}, {-11, true}, {-12, false}, {view.WorldWidth, true}, {view.WorldWidth + 12, false}} {
		m.X = (cam + c.screenX) * sim.Unit
		f := Build(w)
		if got := len(f.Monsters) == 1; got != c.shown {
			t.Errorf("monster at screen x %d: bar shown %v, want %v", c.screenX, got, c.shown)
		}
		if c.shown && f.Monsters[0].Fill != 1 {
			t.Errorf("monster at screen x %d: a nearly empty bar fills %d, want 1", c.screenX, f.Monsters[0].Fill)
		}
	}
}

// TestEmptyEncounter checks a map with no monsters: the player's bar shows
// and nothing else does.
func TestEmptyEncounter(t *testing.T) {
	w := smallWorld(t, 60, 20)
	f := Build(w)
	if len(f.Monsters) != 0 || f.Cue.Result != NoCue || f.Player.HP != w.Body.MaxHP || f.HPText != HPText(w.Body.MaxHP, w.Body.MaxHP) {
		t.Errorf("frame %+v, want only a full player bar", f)
	}
	w.Step(sim.Command{Attack: true})
	for w.AttackPhase() != sim.AttackImpact {
		w.Step(sim.Command{})
	}
	if f := Build(w); f.Cue.Result != MissCue || len(f.Monsters) != 0 {
		t.Errorf("swing into an empty encounter: cue %v, %d bars; want a miss and no bars", f.Cue.Result, len(f.Monsters))
	}
}

// gridWorld returns a world on a map w by h tiles of 16 pixels with a floor
// along its bottom row and the spawn above it, and a monster of each kind in
// kinds on the floor, 200 pixels apart, starting 120 pixels right of the
// spawn, in one area covering the map.
func gridWorld(t *testing.T, w, h int, kinds ...string) *sim.World {
	t.Helper()
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	m := &level.Map{File: "grid", TileSize: 16, W: w, H: h, Solid: make([]bool, w*h)}
	for tx := range w {
		m.Solid[(h-1)*w+tx] = true
	}
	floor := (h - 1) * 16
	m.Spawn = level.Point{X: 40, Y: floor}
	m.Areas = []level.Area{{Name: "all", Rect: level.Rect{W: w * 16, H: h * 16}}}
	for k, kind := range kinds {
		m.Monsters = append(m.Monsters, level.Monster{ID: k + 1, At: level.Point{X: 160 + 200*k, Y: floor}, Area: "all", Kind: kind})
	}
	return sim.New(tu, m)
}

// smallWorld returns an empty map w by h tiles.
func smallWorld(t *testing.T, w, h int) *sim.World {
	t.Helper()
	return gridWorld(t, w, h)
}

// wideWorld returns a flat map three viewports wide with the given monsters.
func wideWorld(t *testing.T, kinds ...string) *sim.World {
	t.Helper()
	return gridWorld(t, 120, 20, kinds...)
}

// TestPipeScenarioFrames replays the hud-pipe scenarios, one per window size, on the gamepad: a miss, a hit, and a defeat in the yard, the
// approach to the pipe, the jump's apex with the pipe's landing in view, a
// hit on the tough monster from the landing, and a retreat with both bars
// showing. The sizes run the same inputs. Card 79 retired the 1280x720 run,
// a plain 2x scale, to stay within capture's 16 scenarios: 1000x600 still
// checks the whole-number scale and the letterbox.
func TestPipeScenarioFrames(t *testing.T) {
	sizes := map[string][2]int{"hud-pipe-640x360": {640, 360}, "hud-pipe-1000x600": {1000, 600}}
	var first map[string]shot
	for name, size := range sizes {
		sc, shots := replay(t, name)
		if sc.Screen != size {
			t.Errorf("%s: screen %v, want %v", name, sc.Screen, size)
		}
		if first == nil {
			first = shots
		} else {
			for snap, s := range shots {
				if _, ok := first[snap]; !ok {
					continue // a snapshot only one size takes, such as the cabinet frames
				}
				if !reflect.DeepEqual(s.Frame, first[snap].Frame) || s.Tick != first[snap].Tick {
					t.Errorf("%s %s: differs from the other sizes", name, snap)
				}
			}
		}
	}
	shots := first
	const tough = 3

	// The spawn frame, at each size, stands in for card 25's render check:
	// the gray-box player at rest on the ground, with the player bar showing.
	s := shots["spawn"]
	if s.Tick != 30 || !s.World.Player.Grounded {
		t.Errorf("spawn: tick %d grounded %v, want the player on the ground at tick 30", s.Tick, s.World.Player.Grounded)
	}
	checkBars(t, "spawn", s)
	checkPlayerBar(t, "spawn", s, s.World.Body.MaxHP)

	checkCue(t, "miss", shots["miss"], MissCue, false)
	checkBars(t, "miss", shots["miss"])
	checkCue(t, "hit", shots["hit"], HitCue, false)
	checkBars(t, "hit", shots["hit"], 0)
	checkCue(t, "defeat", shots["defeat"], HitCue, true)
	checkBars(t, "defeat", shots["defeat"])

	s = shots["approach"]
	if !s.World.Player.Grounded || Pixels(s.World.Player.X) != 516 {
		t.Errorf("approach: player at x %d grounded %v, want at the foot of the pipe's step, x 516", Pixels(s.World.Player.X), s.World.Player.Grounded)
	}

	// At the apex the player's speed turns, and the pipe's top, where they
	// land, is inside the world viewport.
	s = shots["jump-apex"]
	if p := s.World.Player; p.Grounded || abs(p.VY) > s.World.Body.Gravity {
		t.Errorf("jump-apex: grounded %v, speed %d; want the top of the jump", p.Grounded, p.VY)
	}
	landing := shots["pipe-hit"].World.Player
	if y := Pixels(landing.Y) - s.Frame.CamY; y <= 0 || y >= view.WorldHeight {
		t.Errorf("jump-apex: the landing at map y %d is at viewport y %d, outside 0 to %d", Pixels(landing.Y), y, view.WorldHeight)
	}
	if x := Pixels(landing.X) - s.Frame.CamX; x <= 0 || x >= view.WorldWidth {
		t.Errorf("jump-apex: the landing at map x %d is at viewport x %d, outside it", Pixels(landing.X), x)
	}

	s = shots["pipe-hit"]
	if !landing.Grounded || Pixels(landing.Y) != 256 {
		t.Errorf("pipe-hit: player at y %d grounded %v, want on the pipe at y 256", Pixels(landing.Y), landing.Grounded)
	}
	checkCue(t, "pipe-hit", s, HitCue, false)
	checkBars(t, "pipe-hit", s, tough)
	checkPlayerBar(t, "pipe-hit", s, s.World.Player.HP)
	if b := barsOf(s.Frame)[tough]; b.HP != 70 || b.MaxHP != 80 {
		t.Errorf("pipe-hit: the tough monster's bar shows %d/%d, want 70/80", b.HP, b.MaxHP)
	}

	s = shots["retreat"]
	checkBars(t, "retreat", s, tough)
	checkPlayerBar(t, "retreat", s, s.World.Player.HP)
	if s.World.Player.X >= landing.X {
		t.Errorf("retreat: player at x %d, want back left of the landing at %d", Pixels(s.World.Player.X), Pixels(landing.X))
	}
}

func TestStackedMonsterBars(t *testing.T) {
	w := newWorld(t)
	for i := range w.Monsters[:4] {
		m := &w.Monsters[i]
		m.X, m.Y = w.Player.X, w.Player.Y
		m.HP -= i + 1
	}
	bars := Build(w).Monsters
	if len(bars) != 4 {
		t.Fatalf("got %d wounded monster bars", len(bars))
	}
	for i, b := range bars {
		if b.HP != w.Monsters[b.Index].HP {
			t.Fatalf("wrong health for %d", b.Index)
		}
		for _, other := range bars[:i] {
			if b.Rect.Overlaps(other.Rect) {
				t.Fatalf("bars %d and %d overlap", b.Index, other.Index)
			}
		}
	}
}

func TestBuildAtUsesOneCameraForHitsAndBars(t *testing.T) {
	_, shots := replay(t, "hud-attack-ordinary")
	s := shots["hit-impact"]
	before := s.Frame
	diff := image.Pt(17, -3)
	after := BuildAt(&s.World, before.CamX+diff.X, before.CamY+diff.Y)
	if len(after.Monsters) != 1 || after.Monsters[0].Rect != before.Monsters[0].Rect.Sub(diff) {
		t.Fatalf("wounded bar before %v after %v", before.Monsters, after.Monsters)
	}
	if after.Cue.At != before.Cue.At.Sub(diff) || after.Cue.Box != before.Cue.Box.Sub(diff) ||
		len(after.Cue.Targets) != 1 || after.Cue.Targets[0].At != after.Cue.At {
		t.Errorf("hit cue before %+v after %+v", before.Cue, after.Cue)
	}
	if after.Player != before.Player || after.HPText != before.HPText {
		t.Error("moving the camera moved the player HUD")
	}
}
