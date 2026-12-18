// Package settingsqa replays the Settings review-checklist cases through the
// production packages: the Session in internal/menu/settings, the layout in
// internal/menu and the preview compositor in internal/uiparts/settings/preview.
// It reads no device, window or clock, so a recorded case always gives the same
// outputs. #119 reuses the same Cases against the integrated game by feeding the
// same Steps to the real input path and comparing Facts.
package settingsqa

import (
	"sort"
	"strings"

	"arcanesteampunk/internal/menu"
	"arcanesteampunk/internal/menu/settings"
)

// Step is one recorded span of input. Press holds the semantic buttons for
// Ticks ticks; Disconnected drops the device for the span. A step with Mark set
// records an observation after its ticks and checks Want against it.
type Step struct {
	Press        settings.Buttons
	Ticks        int
	Disconnected bool
	Apply        ApplyMode // changes how the next Apply behaves, before the ticks run
	Mark         string
	Want         map[string]string
	DangerOnly   bool // hash only the opaque warning pixels of the mark's preview
}

// ApplyMode simulates the platform write behind Apply.
type ApplyMode int

const (
	ApplyKeep ApplyMode = iota // leave as it is
	ApplyFail                  // Apply returns an error
	ApplyOK                    // Apply succeeds
)

// ApplyIs is a zero-tick step that switches the simulated Apply result.
func ApplyIs(m ApplyMode) Step { return Step{Apply: m} }

// Case is one named replayable sequence. Set is "functional" or "capture".
// Categories and Unavailable set up states the standard fixture never reaches.
type Case struct {
	ID          string
	Set         string
	Steps       []Step
	Categories  []settings.Category // nil is the standard fixture
	Unavailable map[string]string   // row ID to the reason shown
}

// session opens the case's Settings under profile p.
func (c Case) session(p *settings.Profile) *settings.Session {
	cats := c.Categories
	if cats == nil {
		cats = settings.Fixture()
	}
	s := settings.NewSessionWith(settings.NewWith(cats), p)
	for id, why := range c.Unavailable {
		s.SetUnavailable(id, why)
	}
	return s
}

// Wait is n neutral ticks, Hold holds b for n ticks, Tap presses b for one tick
// and releases it for one, and Disc drops the device for n ticks.
func Wait(n int) Step                     { return Step{Ticks: n} }
func Hold(b settings.Buttons, n int) Step { return Step{Press: b, Ticks: n} }
func Tap(b settings.Buttons) []Step       { return []Step{{Press: b, Ticks: 1}, {Ticks: 1}} }
func Disc(n int) Step                     { return Step{Ticks: n, Disconnected: true} }

// Mark records state name after a neutral tick and expects the given facts, as
// key, value pairs.
func Mark(name string, want ...string) Step {
	w := map[string]string{}
	for i := 0; i+1 < len(want); i += 2 {
		w[want[i]] = want[i+1]
	}
	return Step{Ticks: 1, Mark: name, Want: w}
}

// At records a mark on the current tick, so a held button is still held.
func At(name string, want ...string) Step {
	m := Mark(name, want...)
	m.Ticks = 0
	return m
}

// DangerOnly makes a mark the isolated warning pass: its preview hash covers
// only the opaque warning pixels of the composite.
func DangerOnly(s Step) Step {
	s.DangerOnly = true
	return s
}

// toPhase appends the wait that puts a following Mark on preview phase p. The
// steps must never pause the preview, and start from a fresh session.
func toPhase(p int, steps []Step) []Step {
	n := 2 // the idle tick Run opens with, and the Mark's own tick
	for _, s := range steps {
		n += s.Ticks
	}
	wait := ((p-n)%settings.PreviewLoop + settings.PreviewLoop) % settings.PreviewLoop
	return append(steps, Wait(wait))
}

func seq(parts ...any) []Step {
	var out []Step
	for _, p := range parts {
		switch v := p.(type) {
		case Step:
			out = append(out, v)
		case []Step:
			out = append(out, v...)
		case settings.Buttons:
			out = append(out, Tap(v)...)
		}
	}
	return out
}

// rawNames returns, for each semantic button, the one raw device name the
// profile binds to it (the first in sorted order), so a replay goes through
// Profile.Mask like a real device would.
func rawNames(p *settings.Profile) map[settings.Buttons]string {
	names := make([]string, 0, len(p.Bind))
	for n := range p.Bind {
		names = append(names, n)
	}
	sort.Strings(names)
	out := map[settings.Buttons]string{}
	for _, n := range names {
		if _, ok := out[p.Bind[n]]; !ok {
			out[p.Bind[n]] = n
		}
	}
	return out
}

func raw(p *settings.Profile, b settings.Buttons) []string {
	r := rawNames(p)
	var out []string
	for bit := settings.Buttons(1); bit != 0 && bit <= settings.Close; bit <<= 1 {
		if b&bit != 0 {
			out = append(out, r[bit])
		}
	}
	return out
}

// Facts reads the observable Settings state a case can assert on.
func Facts(s *settings.Session) map[string]string {
	f := map[string]string{
		"focus":    s.FocusID(),
		"category": s.Category(),
		"level":    itoa(int(s.Level())),
		"dirty":    btoa(s.M.Dirty()),
		"canundo":  btoa(s.M.CanUndo()),
		"modal":    itoa(int(s.Modal().Kind)),
		"modalsel": itoa(s.Modal().Selected),
		"paused":   btoa(s.Paused()),
		"still":    btoa(s.M.Still()),
		"pending":  itoa(int(s.Pending())),
		"manual":   btoa(s.M.ManualPause),
		"phase":    itoa(s.Preview().Phase),
	}
	for _, c := range s.M.Categories() {
		f["dirty:"+c.ID] = btoa(s.M.DirtyCategory(c.ID))
		for _, r := range c.Rows {
			f["value:"+r.ID] = itoa(s.M.Value(r.ID))
			f["applied:"+r.ID] = itoa(s.M.AppliedValue(r.ID))
		}
	}
	return f
}

// addFrameFacts adds what only the layout shows: the list offset, the empty
// plate, the Adjust prompt, and the focused card's label lines and reason.
func addFrameFacts(f map[string]string, fr *menu.SettingsFrame) {
	f["offset"] = itoa(fr.Scroll.Offset)
	f["empty"] = btoa(fr.Empty && len(fr.EmptyText) > 0)
	f["adjust"] = btoa(fr.Dialog == nil && len(fr.Footer) > 1 && fr.Footer[1].Enabled)
	for _, c := range fr.Cards {
		if c.ID == f["focus"] {
			f["labellines"] = itoa(len(c.Labels))
			f["unavailable"] = btoa(c.Unavailable && len(c.Reason) > 0)
		}
	}
}

func btoa(b bool) string {
	if b {
		return "true"
	}
	return "false"
}

func itoa(n int) string {
	neg := n < 0
	if neg {
		n = -n
	}
	var b [20]byte
	i := len(b)
	for {
		i--
		b[i] = byte('0' + n%10)
		n /= 10
		if n == 0 {
			break
		}
	}
	if neg {
		i--
		b[i] = '-'
	}
	return string(b[i:])
}

func joinKey(parts ...string) string { return strings.Join(parts, "/") }
