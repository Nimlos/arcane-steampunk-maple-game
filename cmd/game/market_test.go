package main

import (
	"slices"
	"testing"

	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/scenestudy"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/travellerview"
	"arcanesteampunk/internal/tuning"
	"arcanesteampunk/internal/uiparts/fonts"
)

func TestVeyraCrossing(t *testing.T) {
	s, a, tr := inCity(t, expedition.Veyra)
	l := a.areas[s.Map.ID]
	step := func(c sim.Command) { a.step(s, c, tr) }
	pose := func(name string) scenestudy.Placement {
		t.Helper()
		for _, p := range l.placed {
			if l.study.Scene.Layers[p.Layer].ID == name {
				return p
			}
		}
		t.Fatalf("no layer %q", name)
		return scenestudy.Placement{}
	}
	place := func() { l.placed = l.place(l.placed, s.Map.ID, 0, s) }
	for range 386 {
		place()
		if p := pose("Apple cart"); p.X != 1704 || p.Frame != 0 || pose("NPC porter").Frame < 16 || pose("NPC Edda").Frame >= 32 {
			t.Fatalf("a cart started without a signal at room tick %d", l.tick)
		}
		step(sim.Command{})
	}
	_, post, _, _ := s.Speaker()
	for _, dx := range []int{28, 0, -28} {
		s.World.Player.X = (post + dx) * sim.Unit
		step(sim.Command{})
		step(sim.Command{Attack: true})
		place()
		edda := pose("NPC Edda")
		if d := s.Dialogue; d == nil || edda.Frame < 56 || edda.X+32 < post+dx+26 || l.speaker.right {
			t.Fatalf("listener lacks room at dx%d, pose %+v", dx, edda)
		}
		if lines, _ := speechLines(s.Dialogue.Text); len(lines) > 2 {
			t.Fatalf("exchange exceeds the panel: %v", lines)
		}
		for _, choice := range s.Dialogue.Choices {
			if !fonts.Fits(engineMetrics{}, choice, 16, 120) {
				t.Fatalf("choice overlaps pointer: %q", choice)
			}
		}
		if dx != -28 {
			step(sim.Command{Cancel: true})
		}
	}
	step(sim.Command{Confirm: true})
	if err := a.prepareScenery(expedition.Veyra, expedition.Keelward, ""); err != nil {
		t.Fatal(err)
	}
	for tick := range 384 {
		place()
		if s.HoistTick() != tick || l.speaker.near {
			t.Fatalf("Edda lost the cart at tick %d", tick)
		}
		cart, porter := pose("Apple cart"), pose("NPC porter")
		if tick < 288 {
			if cart.Frame != tick/3%16 || porter.Frame != cart.Frame || porter.X+6 != cart.X+99 || porter.Y != cart.Y {
				t.Fatalf("lost grip on tick %d: %+v %+v", tick, cart, porter)
			}
			if tick >= 72 {
				if box := pose("Apples"); box.X != cart.X+30 || box.Y+26 != cart.Y+40 {
					t.Fatalf("crate shifted on tick %d: %+v %+v", tick, box, cart)
				}
			}
		}
		if next, person := pose("Next cart"), pose("NPC next porter"); next.Opacity > 0 && (person.X+6 != next.X+99 || person.Y != next.Y || person.Frame != next.Frame) {
			t.Fatalf("the next porter lost the cart at tick %d", tick)
		}
		var f soundFrame
		f.hoist(s)
		var want gesture
		if gain := map[int]float32{48: .32, 72: .74, 96: .26}[tick]; gain != 0 {
			want = gesture{pipeSound, expedition.DeckStartX - pixels(s.World.Player.X), gain}
			if cart.X+20+(tick-48)*5/4 != expedition.DeckStartX || cart.Y+64 != s.Map.Floor || pose("Freight platform").Y != s.Map.Floor {
				t.Fatalf("contact at tick %d missed the level join: %+v", tick, cart)
			}
		}
		if f[answer] != want {
			t.Fatalf("tick %d, sound %+v, want %+v", tick, f[answer], want)
		}
		if tick == 72 {
			if pose("NPC Edda").Frame != 44 || pose("Freight platform").Frame != 12 {
				t.Fatal("cuff and lock must flash together")
			}
			before := slices.Clone(l.placed)
			s.World.Choice.Open = true
			for range 12 {
				if _, advanced := a.step(s, sim.Command{}, tr); advanced {
					t.Fatal("pause replayed the lock")
				}
			}
			step(sim.Command{Cancel: true})
			place()
			if !slices.Equal(l.placed, before) {
				t.Fatal("pause moved the cart")
			}
		}
		if tick == 196 {
			// A market signal would index beyond the captain's strip.
			k := a.areas[expedition.Keelward]
			for _, p := range k.place(nil, expedition.Keelward, 1280, s) {
				if k.study.Scene.Layers[p.Layer].ID == "NPC captain" && p.Frame >= 40 {
					t.Fatal("a remote captain answered Edda's signal")
				}
			}
		}
		step(sim.Command{})
	}
	place()
	if s.HoistTick() != -1 || pose("Apple cart").Frame != 0 || pose("Next cart").Opacity != 0 || pose("NPC porter").Frame < 16 {
		t.Fatal("next cart failed to settle")
	}
}

func TestVeyraSurfaces(t *testing.T) {
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	s, err := expedition.NewWorld(tu, expedition.Veyra)
	if err != nil {
		t.Fatal(err)
	}
	if !fieldAudio(s.Map) {
		t.Fatal("silent market")
	}
	for _, e := range s.Map.Exits {
		if fieldAudio(s.Room(e.To)) {
			t.Errorf("market audio leaked onto %s", e.To)
		}
	}
	var events fieldEvents
	for _, test := range []struct {
		x, y  int
		sound soundID
	}{
		{1663, 256, noSound}, {1664, 256, pipeSound}, {2303, 256, pipeSound}, {2304, 256, noSound}, {960, 128, pipeSound},
	} {
		for _, cue := range []travellerview.Cue{travellerview.RunStep, travellerview.Takeoff, travellerview.Touchdown} {
			w := s.World
			from := level.Point{X: 1664, Y: 256}
			if test.sound == pipeSound {
				from.X--
			}
			to := level.Point{X: test.x, Y: test.y}
			if cue == travellerview.Takeoff {
				from, to = to, from
			}
			w.Player.X, w.Player.Y = to.X*sim.Unit, to.Y*sim.Unit
			f := events.observe(w, s.Map, nil, cue, from)
			if f[surface].id != test.sound {
				t.Fatalf("cue %v at (%d,%d) used %v", cue, test.x, test.y, f[surface].id)
			}
		}
	}
}

// Keep the Traveller and the little tray on the same row throughout
// the ascent. A deck passing the balcony must not sound like a landing.
func TestVeyraTeaPlatform(t *testing.T) {
	s, a, tr := inCity(t, expedition.Veyra)
	l := a.areas[s.Map.ID]
	// Give the signal, then hurry to the tea hatch. Both clocks are
	// running when the seller reaches for the chipped cup.
	left := sim.Command{Move: -1}
	for range 24 {
		a.step(s, left, tr)
	}
	a.step(s, sim.Command{Attack: true}, tr)
	a.step(s, sim.Command{Confirm: true}, tr)
	for range 232 {
		a.step(s, left, tr)
	}
	a.step(s, sim.Command{}, tr)
	if s.HoistTick() != 233 || s.World.Player.X != expedition.TeaX*sim.Unit {
		t.Fatal("could not reach the tea lift during the delivery")
	}
	if n := navigation(s, a.chart, -1); n.cue != "Up   Ride lift" || n.accent != gold {
		t.Fatal("missing lift direction")
	}
	for tick := range 253 {
		cue, advanced := a.step(s, sim.Command{Up: true}, tr)
		if !advanced || cue != travellerview.Silent || a.player.State() != travellerview.Idle {
			t.Fatalf("unexpected step at tick %d: %v", tick, cue)
		}
		l.placed = l.place(l.placed, s.Map.ID, s.CameraX(), s)
		tray, seller := -1, -1
		for _, p := range l.placed {
			switch l.study.Scene.Layers[p.Layer].ID {
			case "NPC tea seller":
				seller = p.Frame
			case "Tea lift":
				tray = p.Frame
				if p.X+48+s.CameraX() != expedition.TeaX || p.Y+44 != s.TeaY() {
					t.Fatalf("tray lost its rails at tick %d: %+v", tick, p)
				}
				if tick <= 96 && (p.Y+44)*sim.Unit != s.World.Player.Y {
					t.Fatalf("lost rider on tick %d", tick)
				}
			}
		}
		if tray != tick/poseTicks%42 || seller < 0 || tick < 252 && seller != tray || tick == 252 && seller >= 12 {
			t.Fatalf("tick %d, tray %d and seller %d out of step", tick, tray, seller)
		}
		if tick == 120 && s.HoistTick() != 354 {
			t.Fatal("the tray interrupted the next delivery")
		}
	}
	if s.TeaTick() != -1 || s.World.Player.Y != 128*sim.Unit || s.AtTeaLift() {
		t.Fatal("rider returned with the deck")
	}
}

func TestVeyraAmbientLoop(t *testing.T) {
	s, a, _ := inCity(t, expedition.Veyra)
	l := a.areas[s.Map.ID]
	cam := s.CameraX()
	start := l.place(nil, s.Map.ID, cam, s)
	l.tick = scenestudy.AmbientTicks
	for i, p := range l.place(nil, s.Map.ID, cam, s) {
		if start[i] != p {
			t.Errorf("%s jumps at the ambient loop: %+v to %+v", l.study.Scene.Layers[i].ID, start[i], p)
		}
	}
	if n := testing.AllocsPerRun(100, func() {
		l.tick++
		start = l.place(start, s.Map.ID, cam, s)
	}); n != 0 {
		t.Fatalf("positioning the market allocated %v times per frame", n)
	}
}
