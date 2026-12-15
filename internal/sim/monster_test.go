package sim

import (
	"testing"

	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/tuning"
)

// TestMonstersAppearAtTheirMarkers checks that every marker on the map gives
// one monster of its kind, standing on the marker's ground, and that both
// kinds appear with their own tuned bodies.
func TestMonstersAppearAtTheirMarkers(t *testing.T) {
	w := newWorld(t)
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	if len(w.Monsters) != len(w.Map.Monsters) || len(w.Monsters) == 0 {
		t.Fatalf("%d monsters for %d markers", len(w.Monsters), len(w.Map.Monsters))
	}
	kinds := map[string]int{}
	for i := range w.Monsters {
		m := &w.Monsters[i]
		mk := w.Map.Monsters[i]
		kinds[m.Kind()]++
		if m.Marker != mk || m.Removed {
			t.Errorf("monster %d: marker %+v, removed %v; want marker %+v, present", i, m.Marker, m.Removed, mk)
		}
		if m.X != mk.At.X*Unit || m.Y != mk.At.Y*Unit {
			t.Errorf("monster %d at (%d, %d), want its marker (%d, %d)", mk.ID, m.X, m.Y, mk.At.X*Unit, mk.At.Y*Unit)
		}
		want := NewMonsterBody(tu.Monsters.Ordinary)
		if mk.Kind == level.KindTough {
			want = NewMonsterBody(tu.Monsters.Tough)
		}
		if m.Body != want {
			t.Errorf("monster %d (%s) body %+v, want %+v", mk.ID, mk.Kind, m.Body, want)
		}
		if m.MinX >= m.MaxX {
			t.Errorf("monster %d has no room to roam: %d to %d", mk.ID, m.MinX, m.MaxX)
		}
	}
	for _, k := range level.MonsterKinds {
		if kinds[k] == 0 {
			t.Errorf("no %s monster appears", k)
		}
	}
	if NewMonsterBody(tu.Monsters.Ordinary) == NewMonsterBody(tu.Monsters.Tough) {
		t.Error("the two kinds have the same body, so their boxes look alike")
	}
}

// TestMonstersRoamTheirGround runs the world for a minute and checks that each
// monster walks, turns on its patrol, and never leaves solid
// ground, enters a wall, or leaves its area.
func TestMonstersRoamTheirGround(t *testing.T) {
	w := newWorld(t)
	const ticks = 60 * TicksPerSecond
	type seen struct{ minX, maxX, turns int }
	got := make([]seen, len(w.Monsters))
	for i := range w.Monsters {
		got[i] = seen{w.Monsters[i].X, w.Monsters[i].X, 0}
	}
	tile := w.tile()
	for tick := 1; tick <= ticks; tick++ {
		before := make([]Monster, len(w.Monsters))
		copy(before, w.Monsters)
		w.Step(Command{})
		for i := range w.Monsters {
			m, b := &w.Monsters[i], before[i]
			if dx := abs(m.X - b.X); dx > m.Body.WalkSpeed || m.Y != b.Y {
				t.Fatalf("tick %d: monster %d moved (%d, %d)", tick, m.Marker.ID, m.X-b.X, m.Y-b.Y)
			}
			if m.Dir != b.Dir {
				got[i].turns++
			}
			got[i].minX, got[i].maxX = min(got[i].minX, m.X), max(got[i].maxX, m.X)

			l, top, r, bottom := m.Bounds()
			a, _ := w.Map.Area(m.Marker.Area)
			if l < a.Rect.X*Unit || r > (a.Rect.X+a.Rect.W)*Unit {
				t.Fatalf("tick %d: monster %d left its area %s", tick, m.Marker.ID, a.Name)
			}
			for col := floorDiv(l, tile); col <= floorDiv(r-1, tile); col++ {
				if !w.solid(col, bottom/tile) {
					t.Fatalf("tick %d: monster %d walked off a ledge at column %d", tick, m.Marker.ID, col)
				}
				if w.solidColumn(col, floorDiv(top, tile), floorDiv(bottom-1, tile)) {
					t.Fatalf("tick %d: monster %d walked into a wall at column %d", tick, m.Marker.ID, col)
				}
			}
		}
	}
	for i, s := range got {
		m := &w.Monsters[i]
		shared := false
		for j, other := range w.Monsters {
			if i != j && m.MinX == other.MinX && m.MaxX == other.MaxX && m.Y == other.Y {
				shared = true
			}
		}
		if shared {
			if s.turns < 2 || s.maxX-s.minX < m.Body.Width {
				t.Errorf("monster %d stalled on a shared patrol: %+v", m.Marker.ID, s)
			}
		} else if s.minX != m.MinX || s.maxX != m.MaxX || s.turns < 2 {
			t.Errorf("monster %d roamed %d to %d with %d turns, want its whole patrol %d to %d and turns at both ends",
				m.Marker.ID, s.minX, s.maxX, s.turns, m.MinX, m.MaxX)
		}
	}
}

// TestMonsterPausesAtEachTurn checks that a monster stands still for its turn
// pause on reaching the end of its patrol, then walks back.
func TestMonsterPausesAtEachTurn(t *testing.T) {
	w := newWorld(t)
	m := &w.Monsters[0]
	m.X, m.Dir = m.MaxX-m.Body.WalkSpeed, 1
	w.Step(Command{})
	if m.X != m.MaxX || m.Dir != -1 || m.Pause != m.Body.TurnPause {
		t.Fatalf("at the end: x %d, dir %d, pause %d; want %d, -1, %d", m.X, m.Dir, m.Pause, m.MaxX, m.Body.TurnPause)
	}
	for range m.Body.TurnPause {
		w.Step(Command{})
		if m.X != m.MaxX {
			t.Fatal("the monster walked during its turn pause")
		}
	}
	w.Step(Command{})
	if m.X != m.MaxX-m.Body.WalkSpeed {
		t.Errorf("after the pause x is %d, want one step back, %d", m.X, m.MaxX-m.Body.WalkSpeed)
	}
}

// TestPatrolStopsAtWallsLedgesAndAreas checks the patrols on the committed
// map: the yard's first monster between the left wall and the crates, the one
// on the crates between their edges, and the pipe's tough monster on the pipe
// within the pipe's area.
func TestPatrolStopsAtWallsLedgesAndAreas(t *testing.T) {
	w := newWorld(t)
	const tile = 16 * Unit
	byID := map[int]*Monster{}
	for i := range w.Monsters {
		byID[w.Monsters[i].Marker.ID] = &w.Monsters[i]
	}
	for _, tt := range []struct {
		id, from, to int
		why          string
	}{
		{5, 1 * tile, 22 * tile, "the yard's left wall to the crates"},
		{6, 22 * tile, 25 * tile, "the crates' edges"},
		{8, 528 * Unit, 896 * Unit, "the pipe's area on the pipe"},
	} {
		m := byID[tt.id]
		if m == nil {
			t.Fatalf("no monster %d", tt.id)
		}
		if m.MinX != tt.from+m.Body.Width/2 || m.MaxX != tt.to-m.Body.Width/2 {
			t.Errorf("monster %d patrols %d to %d, want %s, %d to %d", tt.id, m.MinX, m.MaxX, tt.why,
				tt.from+m.Body.Width/2, tt.to-m.Body.Width/2)
		}
	}
}

// TestRemovedMonsterRespawns removes a monster that has walked from its
// marker and checks that it is gone for exactly its kind's respawn delay, then
// back at its marker.
func TestRemovedMonsterRespawns(t *testing.T) {
	for _, kind := range level.MonsterKinds {
		w := newWorld(t)
		i := -1
		for j := range w.Monsters {
			if w.Monsters[j].Kind() == kind {
				i = j
				break
			}
		}
		if i < 0 {
			t.Fatalf("no %s monster", kind)
		}
		m := &w.Monsters[i]
		for range 100 {
			w.Step(Command{})
		}
		if m.X == m.Marker.At.X*Unit {
			t.Fatalf("%s: the monster never left its marker", kind)
		}
		if !w.RemoveMonster(i) || !m.Removed {
			t.Fatalf("%s: RemoveMonster did not remove it", kind)
		}
		if w.RemoveMonster(i) {
			t.Errorf("%s: removing a removed monster reported true", kind)
		}
		for tick := 1; tick < m.Body.RespawnDelay; tick++ {
			w.Step(Command{})
			if !m.Removed {
				t.Fatalf("%s: back after %d ticks, want %d", kind, tick, m.Body.RespawnDelay)
			}
		}
		w.Step(Command{})
		if m.Removed || m.Respawns != 1 {
			t.Fatalf("%s: removed %v, respawns %d after the delay; want back once", kind, m.Removed, m.Respawns)
		}
		if m.X != m.Marker.At.X*Unit || m.Y != m.Marker.At.Y*Unit || m.Pause != 0 {
			t.Errorf("%s: respawned at (%d, %d), pause %d; want its marker, walking", kind, m.X, m.Y, m.Pause)
		}
		x := m.X
		w.Step(Command{})
		if m.X == x {
			t.Errorf("%s: the respawned monster doesn't roam", kind)
		}
	}
	if newWorld(t).RemoveMonster(-1) || newWorld(t).RemoveMonster(999) {
		t.Error("removing a monster that doesn't exist reported true")
	}
}

// TestRemoveNearestCommand checks the debug command: it removes the monster
// nearest the player, and the same commands always give the same monsters.
func TestRemoveNearestCommand(t *testing.T) {
	run := func() *World {
		w := newWorld(t)
		want, ok := w.NearestMonster()
		if !ok {
			t.Fatal("no monster")
		}
		w.Step(Command{RemoveNearest: true})
		if !w.Monsters[want].Removed {
			t.Errorf("the nearest monster %d was not removed", w.Monsters[want].Marker.ID)
		}
		for range 500 {
			w.Step(Command{Move: 1})
		}
		return w
	}
	a, b := run(), run()
	for i := range a.Monsters {
		if a.Monsters[i] != b.Monsters[i] {
			t.Errorf("monster %d differs between two runs of the same commands", a.Monsters[i].Marker.ID)
		}
	}
	w := newWorld(t)
	for range w.Monsters {
		w.Step(Command{RemoveNearest: true})
	}
	if _, ok := w.NearestMonster(); ok {
		t.Error("a monster is left after removing as many as there are")
	}
}
