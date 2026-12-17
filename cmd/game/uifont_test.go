package main

import (
	"math"
	"testing"

	"arcanesteampunk/internal/uiparts/fonts"
)

func TestRecordedMatchesEngine(t *testing.T) {
	e, r := engineMetrics{}, fonts.Recorded
	const eps = 1e-9
	for _, sz := range fonts.RecordedSizes {
		if math.Abs(e.Ascent(sz)-r.Ascent(sz)) > eps || math.Abs(e.Descent(sz)-r.Descent(sz)) > eps ||
			math.Abs(e.LineHeight(sz)-r.LineHeight(sz)) > eps {
			t.Errorf("vertical metrics differ at %v px", sz)
		}
		for _, s := range fonts.SampleStrings {
			if g, w := e.Advance(s, sz), r.Advance(s, sz); math.Abs(g-w) > eps {
				t.Errorf("advance of %q at %v px: engine %v, recorded %v", s, sz, g, w)
			}
		}
	}
}

// Offline: the face comes from the embedded bytes only, so this passes with no
// host fonts and no network.
func TestEmbeddedFaceLoadsOffline(t *testing.T) {
	if err := fonts.Verify(); err != nil {
		t.Fatal(err)
	}
	if _, err := uiFace(12); err != nil {
		t.Fatal(err)
	}
}
