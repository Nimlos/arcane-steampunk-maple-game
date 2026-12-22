package main

import (
	"image"
	"testing"

	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/hud"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/tuning"
)

func TestFieldBarsAtContact(t *testing.T) {
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	for _, start := range []func(tuning.Tuning) (*expedition.Session, error){
		expedition.NewSluice, expedition.NewOrchard, expedition.NewReedbank,
	} {
		s, err := start(tu)
		if err != nil {
			t.Fatal(err)
		}
		w := s.World
		m := &w.Monsters[0]
		m.HP--
		w.Player.X = m.X - 8*sim.Unit
		w.Player.Grounded = true
		f := hud.BuildAt(w, s.CameraX(), 0)
		before := f.Monsters[0]
		placeFieldBars(w, f)
		after := f.Monsters[0]
		v := pixels(w.Player.Y-w.Body.Height) - 1
		if after.Rect.Max.Y != v || v >= before.Rect.Max.Y {
			t.Errorf("%s: expected bar above head at %d, got %v", s.Map.Name, v, after.Rect)
		}
		after.Rect = after.Rect.Add(image.Pt(0, before.Rect.Max.Y-after.Rect.Max.Y))
		if after != before {
			t.Errorf("%s: changed health or horizontal attachment", s.Map.Name)
		}
		for _, jump := range []bool{true, false} {
			w.Player.Grounded = !jump
			if !jump {
				w.Player.X -= 64 * sim.Unit
			}
			f = hud.BuildAt(w, s.CameraX(), 0)
			before = f.Monsters[0]
			placeFieldBars(w, f)
			if f.Monsters[0] != before {
				t.Errorf("%s: raised a bar away from contact or during a jump", s.Map.Name)
			}
		}
	}
}

func TestFieldBarsStack(t *testing.T) {
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	s, err := expedition.NewOrchard(tu)
	if err != nil {
		t.Fatal(err)
	}
	w := s.World
	w.Player.X = 512 * sim.Unit
	for i := range w.Monsters {
		w.Monsters[i].X = w.Player.X
		w.Monsters[i].HP--
	}
	f := hud.BuildAt(w, s.CameraX(), 0)
	placeFieldBars(w, f)
	a, b := f.Monsters[0].Rect, f.Monsters[1].Rect
	if a.Max.Y >= pixels(w.Player.Y-w.Body.Height) || b.Max.Y != a.Min.Y-1 {
		t.Fatalf("bars %v and %v failed to clear the Traveller or each other", a, b)
	}
}
