package fonts

import "strings"

// Sizes the Settings screen uses, in logical pixels.
const (
	SizeLabel     = 12.0
	SizeLabelAlt  = 11.5 // compared with SizeLabel at one baseline
	SizeValue     = 11.0
	SizePrompt    = 12.0
	SizeTab       = 13.0
	SizePaneTitle = 16.0
)

// LabelWidth is the row-label budget of a 175 px card after 8 px side insets.
const LabelWidth = 159

// Metrics measures runs of text. cmd/game implements it with text/v2 and the
// pinned face; pure layout tests use Recorded or their own fixture. All values
// are in pixels at the given size.
type Metrics interface {
	Advance(s string, size float64) float64
	Ascent(size float64) float64
	Descent(size float64) float64
	LineHeight(size float64) float64
}

// Fits reports whether s fits on one line of width px.
func Fits(m Metrics, s string, size, width float64) bool { return m.Advance(s, size) <= width }

// Wrap breaks s at spaces into lines no wider than width. A single word wider
// than width stays whole on its own line. It never drops or truncates text.
func Wrap(m Metrics, s string, size, width float64) []string {
	var lines []string
	cur := ""
	for _, w := range strings.Fields(s) {
		try := w
		if cur != "" {
			try = cur + " " + w
		}
		if cur != "" && m.Advance(try, size) > width {
			lines = append(lines, cur)
			cur = w
			continue
		}
		cur = try
	}
	if cur != "" {
		lines = append(lines, cur)
	}
	return lines
}

// WrapsLabel reports whether a row label needs more than one line at LabelWidth.
// A single overlong word cannot wrap and so reports false.
func WrapsLabel(m Metrics, s string, size float64) bool {
	return !Fits(m, s, size, LabelWidth) && len(strings.Fields(s)) > 1
}

// SampleStrings are the runs the Settings screen must fit: row labels, values,
// tabs, the keycap row, the preview captions and the accents of the review.
var SampleStrings = []string{
	"Other players’ effects",
	"Other players’ skill effect intensity",
	"100%", "0%", "70%", "30%", "Applied", "×",
	"ZR", "Pause", "Play",
	"Character", "Inventory", "Skills", "Journal", "Map", "Professions", "Social", "Settings",
	"Accessibility", "Combat preview",
	"Enemy warnings stay visible",
	"Élodie", "Søren", "Åsa", "Łukasz", "gjpqy",
}
