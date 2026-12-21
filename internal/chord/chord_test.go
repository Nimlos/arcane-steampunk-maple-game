package chord

import "testing"

func raw(zl, zr bool, faces ...int) Raw {
	r := Raw{ZL: zl, ZR: zr}
	for _, f := range faces {
		r.Face[f] = true
	}
	return r
}

func TestPlainFacePassesWithoutModifiers(t *testing.T) {
	var g Guard
	o := g.Step(raw(false, false, Top, Left))
	if !o.Plain[Top] || !o.Plain[Left] || o.Chord != 0 {
		t.Fatalf("%+v", o)
	}
}

func TestChordFacePressIsOneChordAndNothingPlain(t *testing.T) {
	var g Guard
	g.Step(raw(true, false))
	o := g.Step(raw(true, false, Top))
	if o.Chord != 1 || o.Plain != [Faces]bool{} || !o.ZL {
		t.Fatalf("%+v", o)
	}
	// Held, it stays the chord; letting the modifier go does not turn it into
	// a skill or attack press.
	if o = g.Step(raw(true, false, Top)); o.Chord != 1 {
		t.Fatalf("held %+v", o)
	}
	o = g.Step(raw(false, false, Top))
	if o.Chord != 0 || o.Plain[Top] {
		t.Fatalf("modifier released with face held: %+v", o)
	}
	g.Step(raw(false, false))
	if o = g.Step(raw(false, false, Top)); !o.Plain[Top] {
		t.Fatalf("a fresh press after release: %+v", o)
	}
}

func TestModifierAddedToHeldFaceNeedsFreshPress(t *testing.T) {
	var g Guard
	g.Step(raw(false, false, Left))
	o := g.Step(raw(true, false, Left))
	if o.Chord != 0 || o.Plain[Left] {
		t.Fatalf("%+v", o)
	}
	if o = g.Step(raw(true, true, Left)); o.Chord != 0 || o.Plain[Left] {
		t.Fatalf("second modifier %+v", o)
	}
	g.Step(raw(true, true))
	if o = g.Step(raw(true, true, Left)); o.Chord != 2 {
		t.Fatalf("fresh press %+v", o)
	}
}

func TestChangingModifiersDropsHeldChord(t *testing.T) {
	var g Guard
	g.Step(raw(true, false))
	g.Step(raw(true, false, Right))
	if o := g.Step(raw(true, true, Right)); o.Chord != 0 {
		t.Fatalf("%+v", o)
	}
}

func TestTwoChordFacesTogetherDoNothing(t *testing.T) {
	var g Guard
	g.Step(raw(true, false))
	if o := g.Step(raw(true, false, Top, Left)); o.Chord != 0 || o.Plain != [Faces]bool{} {
		t.Fatalf("%+v", o)
	}
	if o := g.Step(raw(true, false, Left)); o.Chord != 0 {
		t.Fatalf("left over face %+v", o)
	}
}

func TestBlockedTickNeedsFreshPress(t *testing.T) {
	var g Guard
	g.Step(raw(false, false))
	r := raw(true, false, Top)
	r.Blocked = true
	if o := g.Step(r); o.ZL || o.Chord != 0 {
		t.Fatalf("%+v", o)
	}
	if o := g.Step(raw(true, false, Top)); o.Chord != 0 || o.Plain[Top] {
		t.Fatalf("held across the block %+v", o)
	}
	g.Step(raw(true, false))
	if o := g.Step(raw(true, false, Top)); o.Chord != 1 {
		t.Fatalf("%+v", o)
	}
}
