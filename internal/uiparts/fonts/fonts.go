// Package fonts embeds the Settings typeface, Liberation Serif Bold from
// fonts-liberation 1:2.1.5-3build1 (SIL OFL 1.1), with its copyright notice, and
// measures it without Ebitengine. Nothing here looks up a host font. The game
// loads Bold() through text/v2 in cmd/game; layout tests use Metrics.
package fonts

import (
	"crypto/sha256"
	_ "embed"
	"encoding/hex"
	"fmt"
)

// Recorded SHA-256 sums of the packaged files (Technical 1 and the handoff).
const (
	FontSHA256      = "bb033fae52dcbf67a55494a08829aaa788324624d72a195af7f93da3061c928f"
	CopyrightSHA256 = "f32df582a2aab128c07b2f7e36e7b928dc5f6bd82657b905c04f91459f9e5cf9"
)

//go:embed LiberationSerif-Bold.ttf
var fontData []byte

//go:embed COPYRIGHT-fonts-liberation.txt
var copyrightData []byte

// Bold returns the embedded TrueType file. Callers must not modify it.
func Bold() []byte { return fontData }

// Copyright returns the package copyright file with the full SIL OFL 1.1 text.
// Distributions ship it next to the font.
func Copyright() []byte { return copyrightData }

// Verify checks both embedded files against the recorded sums.
func Verify() error {
	for _, c := range []struct {
		name, want string
		data       []byte
	}{
		{"LiberationSerif-Bold.ttf", FontSHA256, fontData},
		{"copyright", CopyrightSHA256, copyrightData},
	} {
		sum := sha256.Sum256(c.data)
		if got := hex.EncodeToString(sum[:]); got != c.want {
			return fmt.Errorf("fonts: %s has SHA-256 %s, want %s", c.name, got, c.want)
		}
	}
	return nil
}
