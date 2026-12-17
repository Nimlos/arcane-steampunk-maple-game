package fonts

import (
	"bytes"
	"crypto/sha256"
	"encoding/hex"
	"strings"
	"testing"
)

func TestVerifyMatchesRecordedSHA256(t *testing.T) {
	if err := Verify(); err != nil {
		t.Fatal(err)
	}
}

func TestVerifyDetectsChange(t *testing.T) {
	saved := fontData
	defer func() { fontData = saved }()
	fontData = append([]byte{0}, saved...)
	if Verify() == nil {
		t.Fatal("Verify accepted a modified font")
	}
}

func TestCopyrightShipsFullOFL(t *testing.T) {
	c := string(Copyright())
	for _, want := range []string{"Liberation", "SIL-OFL-1.1", "SIL OPEN FONT LICENSE Version 1.1",
		"PERMISSION & CONDITIONS", "DISCLAIMER", "TERMINATION"} {
		if !strings.Contains(c, want) {
			t.Errorf("copyright lacks %q", want)
		}
	}
	if !bytes.HasPrefix(Bold(), []byte{0, 1, 0, 0}) {
		t.Error("embedded font is not TrueType")
	}
}

func TestStandardLabelFits159AndStressLabelWraps(t *testing.T) {
	for _, sz := range []float64{SizeLabel, SizeLabelAlt} {
		if a := Recorded.Advance("Other players’ effects", sz); a < 109.5 || a > 109.6 || !Fits(Recorded, "Other players’ effects", sz, LabelWidth) {
			t.Errorf("standard label at %v px: advance %v", sz, a)
		}
		stress := "Other players’ skill effect intensity"
		if a := Recorded.Advance(stress, sz); a < 176.2 || a > 176.21 {
			t.Errorf("stress advance at %v px = %v, want 176.20", sz, a)
		}
		if !WrapsLabel(Recorded, stress, sz) {
			t.Errorf("stress label does not request wrapping at %v px", sz)
		}
		// The recorded table holds whole runs only, so break the stress label
		// with a fixture that gives every rune the label's mean advance.
		fx := perRune{Recorded.Advance(stress, sz) / float64(len([]rune(stress)))}
		lines := Wrap(fx, stress, sz, LabelWidth)
		if len(lines) < 2 || strings.Join(lines, " ") != stress {
			t.Errorf("wrap lost or kept text: %q", lines)
		}
		for _, l := range lines {
			if !Fits(fx, l, sz, LabelWidth) {
				t.Errorf("line %q too wide", l)
			}
		}
	}
	if WrapsLabel(Recorded, "Other players’ effects", SizeLabel) {
		t.Error("standard label wraps")
	}
}

// perRune is a fixture Metrics with one advance for every rune.
type perRune struct{ w float64 }

func (p perRune) Advance(s string, _ float64) float64 { return p.w * float64(len([]rune(s))) }
func (perRune) Ascent(float64) float64                { return 10 }
func (perRune) Descent(float64) float64               { return 3 }
func (perRune) LineHeight(float64) float64            { return 14 }

func TestWrapKeepsOverlongWordWhole(t *testing.T) {
	got := Wrap(perRune{5}, "Accessibility", 16, 10)
	if len(got) != 1 || got[0] != "Accessibility" {
		t.Errorf("got %q", got)
	}
	if Wrap(perRune{5}, "", 12, 10) != nil {
		t.Error("empty text gives lines")
	}
}

func TestRecordedMetricsExposed(t *testing.T) {
	if a := Recorded.Advance("100%", SizeValue); a != 27.5 {
		t.Errorf("100%% at 11 = %v, want 27.5", a)
	}
	if got := Recorded.Advance("Accessibility", SizeTab); got < 69.3 || got > 85 {
		t.Errorf("Accessibility at 13 = %v", got)
	}
	for _, sz := range RecordedSizes {
		if Recorded.Ascent(sz) <= 0 || Recorded.Descent(sz) <= 0 ||
			Recorded.LineHeight(sz) < Recorded.Ascent(sz)+Recorded.Descent(sz) {
			t.Errorf("bad vertical metrics at %v", sz)
		}
	}
	// 11.5 shares 12's advances and has a smaller vertical extent.
	if Recorded.Advance("Skills", 11.5) != Recorded.Advance("Skills", 12) || Recorded.Ascent(11.5) >= Recorded.Ascent(12) {
		t.Error("11.5 and 12 relation changed")
	}
}

func TestRecordedPanicsOnUnrecordedRun(t *testing.T) {
	defer func() {
		if recover() == nil {
			t.Fatal("no panic")
		}
	}()
	Recorded.Advance("not recorded", 12)
}

func TestMissingGlyphReporting(t *testing.T) {
	got, err := Missing(strings.Join(SampleStrings, " "))
	if err != nil || len(got) != 0 {
		t.Fatalf("sample strings missing %q, err %v", string(got), err)
	}
	got, err = Missing("a猫b猫🙂 \n")
	if err != nil {
		t.Fatal(err)
	}
	if string(got) != "猫🙂" {
		t.Errorf("missing = %q, want 猫🙂 once each, in order", string(got))
	}
}

// The 12 and 11.5 px samples share one baseline: ink is measured from it, so
// ascender and descender extents compare directly.
func TestInkAtBaselineAccentsDescendersPercent(t *testing.T) {
	for _, s := range []string{"Élodie", "Søren", "Åsa", "Łukasz", "×", "Other players’ effects", "gjpqy", "0%", "100%"} {
		a, err := Ink(s, SizeLabel)
		if err != nil || a.Empty() {
			t.Fatalf("%q: %v %v", s, a, err)
		}
		b, _ := Ink(s, SizeLabelAlt)
		if b.Dy() > a.Dy() || b.Max.Y > a.Max.Y || b.Min.Y < a.Min.Y {
			t.Errorf("%q: 11.5 ink %v exceeds 12 ink %v", s, b, a)
		}
		// Ink stays within the face's ascent and descent plus 1 px of rounding.
		if float64(-a.Min.Y) > Recorded.Ascent(SizeLabel)+Recorded.Descent(SizeLabel)+1 ||
			float64(a.Max.Y) > Recorded.Descent(SizeLabel)+1.5 {
			t.Errorf("%q: ink %v outside face extents", s, a)
		}
	}
	// Accents rise above plain capitals; descenders fall below the baseline.
	plain, _ := Ink("Elodie", SizeLabel)
	acc, _ := Ink("Élodie", SizeLabel)
	if acc.Min.Y >= plain.Min.Y {
		t.Errorf("É ink %v not above E ink %v", acc, plain)
	}
	if d, _ := Ink("gjpqy", SizeLabel); d.Max.Y < 2 {
		t.Errorf("descenders %v", d)
	}
	if h, _ := Ink("Hx", SizeLabel); h.Max.Y > 0 {
		t.Errorf("flat letters descend: %v", h)
	}
	// Percent signs stay inside their advance box at 11 px.
	for _, s := range []string{"0%", "100%"} {
		in, _ := Ink(s, SizeValue)
		if float64(in.Max.X) > Recorded.Advance(s, SizeValue)+1 || in.Min.X < -1 {
			t.Errorf("%q ink %v vs advance %v", s, in, Recorded.Advance(s, SizeValue))
		}
	}
}

func TestAllTabsFitTheirSeparatedWidth(t *testing.T) {
	tabs := []string{"Character", "Inventory", "Skills", "Journal", "Map", "Professions", "Social", "Settings"}
	total := 0.0
	for _, s := range tabs {
		a := Recorded.Advance(s, SizeTab)
		in, _ := Ink(s, SizeTab)
		if float64(in.Dx()) > a+2 {
			t.Errorf("%s ink %d wider than advance %v", s, in.Dx(), a)
		}
		total += a
	}
	// Eight tabs share the 640 px bar with 7 separators of 1 px and 8 px
	// insets either side; the words alone must leave room.
	if total > 640-16-7-8*8 {
		t.Errorf("tab text totals %v px", total)
	}
}

func TestZRKeycapFits(t *testing.T) {
	const keyW, keyH = 22, 21
	in, _ := Ink("ZR", SizeValue)
	if in.Dx() > keyW-4 || in.Dy() > keyH-6 {
		t.Errorf("ZR ink %v too big for %dx%d keycap", in, keyW, keyH)
	}
	// Keycap, 4 px gap and Pause (the widest of Pause/Play) leave padding in 65 px.
	pad := 65 - (keyW + 4 + Recorded.Advance("Pause", SizeValue))
	if pad < 11 || pad > 12 {
		t.Errorf("padding %v, want about 11.5", pad)
	}
	if Recorded.Advance("Pause", SizeValue) < Recorded.Advance("Play", SizeValue) {
		t.Error("Play is wider than Pause")
	}
}

func TestRenderIsOfflineAndInked(t *testing.T) {
	img, origin, err := Render("Élodie 100%", SizeLabel)
	if err != nil {
		t.Fatal(err)
	}
	lit := 0
	for _, p := range img.Pix {
		if p != 0 {
			lit++
		}
	}
	if lit < 50 || !origin.In(img.Bounds()) {
		t.Errorf("lit=%d origin=%v bounds=%v", lit, origin, img.Bounds())
	}
	// Margin of 1 px is empty.
	b := img.Bounds()
	for x := b.Min.X; x < b.Max.X; x++ {
		if img.AlphaAt(x, b.Min.Y).A != 0 || img.AlphaAt(x, b.Max.Y-1).A != 0 {
			t.Fatal("ink touches the margin")
		}
	}
	if _, _, err := Render(" ", SizeLabel); err == nil {
		t.Error("blank render succeeded")
	}
}

func TestRenderSampleIsReproducible(t *testing.T) {
	a, _, _ := Render("Other players’ effects", SizeLabel)
	b, _, _ := Render("Other players’ effects", SizeLabel)
	if !bytes.Equal(a.Pix, b.Pix) || a.Rect != b.Rect {
		t.Fatal("render differs between runs")
	}
	sum := sha256.Sum256(append(a.Pix, byte(a.Rect.Dx()), byte(a.Rect.Dy())))
	t.Logf("sample hash %x", sum)
	if got := hex.EncodeToString(sum[:]); got != sampleHash {
		t.Errorf("sample render hash %s, want %s", got, sampleHash)
	}
}

const sampleHash = "780f643ce262fe5c0ef70fccad0034eeec9d587b74d11087edd388040469dbdc"
