package skillscreen

import (
	"bytes"
	"os"
	"testing"
)

// The embedded art is the approved studies' files, byte for byte.
func TestArtIsTheApprovedStudies(t *testing.T) {
	for study, got := range map[string][]byte{"skills-03-actions/actions": actionsPNG, "hud-06-reedbank/reedbank": reedbankPNG} {
		want, err := os.ReadFile("../../docs/art/studies/" + study + ".png")
		if err != nil {
			t.Fatal(err)
		}
		if !bytes.Equal(got, want) {
			t.Errorf("%s differs from the study", study)
		}
	}
}
