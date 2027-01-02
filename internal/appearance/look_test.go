package appearance

import "testing"

func TestIndependentFeatures(t *testing.T) {
	l := Look{1, 2, 4, 0, 3, 5}
	for f := range Count {
		old := l
		for i := range f.Options() {
			if !l.Valid() || l.Label(f) == "" || f.Label() == "" {
				t.Fatalf("missing choice %d of %v", i, f)
			}
			if f == Skin || f == HairColor || f == Outfit && l[f] != 0 {
				if l.Colors(f) == (Ramp{}) {
					t.Fatalf("missing %s colours", l.Label(f))
				}
			}
			l.Cycle(f, 1)
			copy := l
			copy[f] = old[f]
			if copy != old {
				t.Fatalf("changing %s also changed other features", f.Label())
			}
		}
		if l != old {
			t.Fatal("cycle did not wrap")
		}
		l.Cycle(f, -1)
		l.Cycle(f, 1)
		if l != old {
			t.Fatal("inverse cycle changed the look")
		}
		invalid := old
		invalid[f] = uint8(f.Options())
		if invalid.Valid() {
			t.Fatalf("accepted out-of-range %s", f.Label())
		}
	}
}
