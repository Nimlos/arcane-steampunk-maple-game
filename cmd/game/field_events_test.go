package main

import (
	"slices"
	"testing"

	"arcanesteampunk/internal/creatureview"
	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/travellerframes"
	"arcanesteampunk/internal/travellerview"
	"arcanesteampunk/internal/tuning"
)

// The first 200 ticks of the expedition skill replay include a miss and
// player contact one tick before a killing blow.
func TestReedbankSound(t *testing.T) {
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	s, err := expedition.NewReedbank(tu)
	if err != nil {
		t.Fatal(err)
	}
	atlas, _, err := travellerframes.Load()
	if err != nil {
		t.Fatal(err)
	}
	tr := &traveller{atlas: atlas}
	a := expeditionArt{areas: map[string]*landscape{"reedbank": {}}, herds: map[*sim.World]*creatureview.Herd{}}
	a.arrive(s.World, tr)
	w := s.World
	var e fieldEvents
	type event struct {
		tick int
		id   soundID
	}
	var got []event
	scuttles, steps := 0, 0
	for tick := range 200 {
		cmd := sim.Command{Move: 1}
		if tick >= 100 {
			cmd = sim.Command{Attack: true}
		}
		from := w.Player.Feet()
		cue, advanced := a.step(s, cmd, tr)
		if !advanced || w != s.World {
			t.Fatal("unexpected pause or transfer", tick)
		}
		f := e.observe(w, s.Map, a.herds[w], cue, from)
		if f[stride].id != noSound {
			steps++
			if f[surface].id != grassSound {
				t.Fatal("missing grass at", tick)
			}
		}
		if f[scuttle].id != noSound {
			scuttles++
			if f[scuttle].dx >= 240 || f[lead].id != noSound || tick >= 155 && tick < 162 {
				t.Fatal("inappropriate scuttle", tick)
			}
		}
		for _, i := range []slot{sleeve, jacket, lead, answer} {
			if f[i].id != noSound {
				got = append(got, event{tick, f[i].id})
			}
		}
		if tick == 108 {
			// A choice holds an impact pose without another audio event.
			w.Choice.Open = true
			if _, advanced := a.step(s, sim.Command{}, tr); advanced || w.AttackPhase() != sim.AttackImpact {
				t.Fatal("choice replayed or lost impact")
			}
			w.Choice.Open = false
		}
	}
	want := []event{{100, swingSound}, {108, smallHurt}, {124, swingSound}, {132, smallHurt}, {148, swingSound}, {155, damageSound}, {156, smallDefeat}, {172, swingSound}, {193, swingSound}}
	if !slices.Equal(got, want) || steps < 5 || scuttles < 2 {
		t.Fatalf("steps %d scuttles %d, events %v", steps, scuttles, got)
	}
}

func TestDewclawSkillEncounters(t *testing.T) {
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	for _, tc := range []struct {
		start      string
		skill      sim.Skill
		taps       []int
		hurt, kill soundID
	}{
		{"pipe", sim.HeavyStrike, []int{91, 130, 154, 178}, bigHurt, bigDefeat},
		{"sweep", sim.Sweep, []int{82, 119, 161, 185, 209}, smallHurt, smallDefeat},
	} {
		t.Run(tc.start, func(t *testing.T) {
			room, err := level.Default()
			if err != nil {
				t.Fatal(err)
			}
			// Start at striking distance in the populated pump. Exercise a
			// tough patrol and a group containing several ordinary targets.
			room.Spawn = level.Point{X: 625, Y: 256}
			area, gap, count := level.AreaPipe, 122, 1
			if tc.skill == sim.Sweep {
				room.Spawn = level.Point{X: 935, Y: 288}
				area, gap, count = level.AreaSpring, 77, 3
			}
			w := sim.New(tu, room)
			w.Progress = sim.Progress{Level: 1, XP: w.Progression.Level1XP, Skill: tc.skill, AttributePoints: sim.Level1AttributePoints}
			for i := range w.Monsters {
				m := &w.Monsters[i]
				if m.Marker.Area == area && count > 0 {
					m.X = w.Player.X + gap*sim.Unit
					m.Dir = -1
					gap += 30
					count--
				}
			}
			herd := creatureview.New(w)
			var e fieldEvents
			var hurt, fall, both, contact bool
			for tick := range 240 {
				from := w.Player.Feet()
				w.Step(sim.Command{Skill: slices.Contains(tc.taps, tick)})
				herd.Observe(w)
				f := e.observe(w, nil, herd, travellerview.Silent, from)
				hurt = hurt || f[lead].id == tc.hurt
				fall = fall || f[lead].id == tc.kill
				both = both || (f[lead].id == tc.kill && f[answer].id == tc.hurt)
				contact = contact || f[jacket].id == damageSound
				if f[answer].id != noSound && (f[answer].gain >= .1 || f[answer].id != tc.hurt) {
					t.Fatalf("answer at %d: %+v", tick, f[answer])
				}
			}
			if !hurt || !fall || !contact || (tc.skill == sim.Sweep && !both) {
				t.Fatalf("recoil %t, defeat %t, mixed %t, damage %t", hurt, fall, both, contact)
			}
		})
	}
}

func TestSelectConfirmedReactions(t *testing.T) {
	w := &sim.World{HitBy: -1, Monsters: make([]sim.Monster, 4)}
	for i := range w.Monsters {
		w.Monsters[i].Marker.Kind = level.KindOrdinary
	}
	w.Monsters[2].Marker.Kind = level.KindTough
	a := &w.Player.Swing
	a.Active, a.Resolved, a.ResolvedAt, a.Tick = true, true, 8, 8
	a.Hits = []sim.SwingHit{{Target: 0, X: 7 * sim.Unit}, {Target: 1, X: 13 * sim.Unit}, {Target: 2, Killed: true}, {Target: 3, Killed: true}}
	query := func(area *expedition.Map) soundFrame { var f soundFrame; f.reactions(w, area, level.Point{}); return f }
	if f := query(nil); f[lead].id != bigDefeat || f[answer].dx != 7 || f[answer].id != smallHurt {
		t.Fatal(f)
	}
	if f := query(&expedition.Map{Patrols: []expedition.Patrol{{Name: "Dormouse"}, {Name: "River ram"}}}); f != (soundFrame{}) {
		t.Fatal("borrowed a Dewclaw voice", f)
	}
	a.Hits = a.Hits[:2]
	if f := query(nil); f[lead].dx != 7 || f[answer].dx != 13 {
		t.Fatal(f)
	}
	a.Hits[0].Killed, a.Hits[1].Killed = true, true
	if f := query(nil); f[lead].id != smallDefeat || f[answer].id != noSound {
		t.Fatal("stacked defeats", f)
	}
	a.Tick++
	w.Monsters[0].Removed = true
	if f := query(nil); f != (soundFrame{}) {
		t.Fatal("stale or debug kill", f)
	}
	a.Active = false
	w.HitBy, w.KilledAll = 0, []int{2, 3}
	if f := query(nil); f[lead].id != bigDefeat || f[answer].id != noSound {
		t.Fatal("lethal contact lost the kill", f)
	}
}

const (
	bootPeakLimit    = .4
	contactPeakLimit = .2
)

func TestContactSurface(t *testing.T) {
	m, err := level.Default()
	if err != nil {
		t.Fatal(err)
	}
	cfg, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	w := sim.New(cfg, m)
	for _, tc := range []struct {
		x, y int
		want footing
	}{
		{80, 288, firm}, {360, 256, firm},
		{518, 256, brassPipe}, {528, 256, brassPipe}, {700, 256, brassPipe},
		{896, 256, brassPipe}, {911, 256, brassPipe}, {923, 256, brassPipe},
		{926, 288, grass}, {1070, 192, grass},
	} {
		w.Player.X, w.Player.Y = tc.x*sim.Unit, tc.y*sim.Unit
		if got := contactSurface(w, travellerview.RunStep, level.Point{}); got != tc.want {
			t.Errorf("feet at (%d,%d) gave %q, want %q", tc.x, tc.y, got, tc.want)
		}
	}
	// A real running jump from the last bridge tile lands on the bank.
	w.Monsters = nil
	w.Player.X, w.Player.Y = 904*sim.Unit, 256*sim.Unit
	from := w.Player.Feet()
	w.Step(sim.Command{Jump: true, Move: 1})
	if w.Player.Grounded || contactSurface(w, travellerview.Takeoff, from) != brassPipe {
		t.Fatal("takeoff lost its supporting tile")
	}
	for range 60 {
		w.Step(sim.Command{Move: 1})
		if w.Player.Grounded {
			break
		}
	}
	if !w.Player.Grounded || contactSurface(w, travellerview.Touchdown, from) != grass {
		t.Fatal("landing missed the grass")
	}
	m.Areas = nil
	if got := contactSurface(w, travellerview.WalkStep, from); got != firm {
		t.Fatalf("unmapped ground gave %q", got)
	}
}

func TestSurfaceMix(t *testing.T) {
	for _, cue := range []travellerview.Cue{travellerview.WalkStep, travellerview.RunStep, travellerview.Takeoff, travellerview.Touchdown, travellerview.HardLanding} {
		if boot, layer := firm.mix(cue); boot != 1 || layer != 0 {
			t.Fatal("yard sound changed")
		}
		for _, surface := range []footing{grass, brassPipe} {
			boot, layer := surface.mix(cue)
			if boot <= 0 || boot >= 1 || layer <= 0 || boot*bootPeakLimit+layer*contactPeakLimit >= 1 {
				t.Errorf("unexpected mix on %s for %v: boot %v contact %v", surface, cue, boot, layer)
			}
		}
	}
}

func TestKeelwardFooting(t *testing.T) {
	tune, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	s, err := expedition.NewWorld(tune, expedition.Keelward)
	if err != nil {
		t.Fatal(err)
	}
	if !fieldAudio(s.Map) || fieldAudio(s.Room("shipyard-shelves")) || fieldAudio(s.Room("road-n03-n02")) {
		t.Fatal("city footsteps should stop at the edge of town")
	}
	var events fieldEvents
	w := s.World
	at := w.Player.Feet()
	if f := events.observe(w, s.Map, nil, travellerview.WalkStep, at); f[stride].id != walkSound || f[surface].id != noSound {
		t.Fatal("expected a firm step on the quay")
	}
	span := s.Map.Shelves[0]
	w.Player.X, w.Player.Y = (span[0]+32)*sim.Unit, span[2]*sim.Unit
	if f := events.observe(w, s.Map, nil, travellerview.Touchdown, at); f[landing].id != landSound || f[surface].id != pipeSound {
		t.Fatal("the brass walk needs a different landing")
	}
	from := w.Player.Feet()
	w.Player.Y = at.Y * sim.Unit
	if f := events.observe(w, s.Map, nil, travellerview.Takeoff, from); f[jump].id != jumpSound || f[surface].id != pipeSound {
		t.Fatal("takeoff should use the last supporting surface")
	}
}

func TestKeelwardCatch(t *testing.T) {
	tune, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	s, err := expedition.NewWorld(tune, expedition.Keelward)
	if err != nil {
		t.Fatal(err)
	}
	_, x, _, _ := s.Speaker()
	s.World.Player.X = (x - 24) * sim.Unit
	s.Step(sim.Command{Attack: true})
	s.Step(sim.Command{Confirm: true})
	for tick := range 3 * sim.TicksPerSecond {
		var f soundFrame
		f.hoist(s)
		if got := f[answer].id == pipeSound; got != (tick == 48) {
			t.Fatalf("catch sounded at tick %d = %t", tick, got)
		}
		s.Step(sim.Command{})
	}
}
