package hud

import (
	"image"

	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/view"
)

// The restart hold's text: the buttons that restart, Start on a gamepad and R
// on the keyboard.
const RestartLabel = "HOLD START / R: RESTART"

// SpringText is the cue the first arrival at the spring shows.
const SpringText = "YOU REACHED THE SPRING"

// The restart meter's layout: it sits at the top right of the world viewport,
// clear of the progress strip at the top left, its label over a bar as wide
// as the label.
const (
	restartMargin = 4
	restartBarH   = 6
)

// RestartMeter is the restart hold's progress, shown while the restart
// button is down and counting.
type RestartMeter struct {
	Label   string
	LabelAt image.Point
	// Bar is the progress bar: HP is the ticks held and MaxHP the ticks a
	// restart takes.
	Bar Bar
}

// Rect is the whole meter, its label and bar.
func (m RestartMeter) Rect() image.Rectangle {
	return TextRect(m.LabelAt, m.Label).Union(m.Bar.Rect)
}

// restartMeter builds the meter while the restart button counts toward a
// restart, and returns nil otherwise.
func restartMeter(w *sim.World) *RestartMeter {
	held, need := w.RestartProgress()
	if held <= 0 {
		return nil
	}
	width := len(RestartLabel)*GlyphW + 1
	x := view.WorldWidth - restartMargin - width
	m := &RestartMeter{Label: RestartLabel, LabelAt: image.Pt(x, restartMargin)}
	top := restartMargin + GlyphH + 2
	r := image.Rect(x, top, x+width, top+restartBarH)
	m.Bar = Bar{Rect: r, HP: held, MaxHP: need, Fill: Fill(held, need, width-2)}
	return m
}

// Banner is a line of text centered near the top of the world viewport.
type Banner struct {
	Text string
	At   image.Point
	// Rect is the dark box behind the text.
	Rect image.Rectangle
}

// springBanner builds the spring's arrival cue while it shows. It never takes
// input or stops the world.
func springBanner(w *sim.World) *Banner {
	if w.SpringCue <= 0 {
		return nil
	}
	tr := TextRect(image.Pt((view.WorldWidth-len(SpringText)*GlyphW)/2, 40), SpringText)
	return &Banner{Text: SpringText, At: tr.Min, Rect: image.Rect(tr.Min.X-6, tr.Min.Y-3, tr.Max.X+6, tr.Max.Y+3)}
}
