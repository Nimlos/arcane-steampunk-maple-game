package licpad

import (
	"sync"
	"time"
)

// Status strings returned by Tick.
const (
	StatusReady       = "ready 0x30"
	StatusSimpleReady = "ready 0x3f"
	StatusInactive    = "inactive"
	StatusRelease     = "release controls"
	StatusStalled     = "stream stopped"
)

// Timeout is how long a full-report stream may be silent before the pad is
// treated as stalled. Full reports stream continuously, even idle. Simple
// reports may arrive only on change, so silence alone never releases a hold.
const Timeout = 250 * time.Millisecond

// Logf receives opt-in diagnostics. A nil Logf discards them.
type Logf func(format string, args ...any)

type stream struct {
	generation           uintptr
	status               string
	format               uint32
	lastReport, lastTick time.Time
	held                 Sample
	logged               Sample
	edges                uint32
	armed                bool
}

// Receiver synchronizes the HID thread with Update. Only Reset changes the
// generation, so callbacks from a removed device cannot revive the pad.
type Receiver struct {
	mu  sync.Mutex
	s   stream
	log Logf
}

// NewReceiver returns a receiver with no connection.
func NewReceiver(log Logf) *Receiver {
	r := &Receiver{log: log}
	r.Reset("waiting for Bluetooth")
	return r
}

func (r *Receiver) logf(format string, args ...any) {
	if r.log != nil {
		r.log(format, args...)
	}
}

// Reset drops all state, starts a new connection generation and returns it.
func (r *Receiver) Reset(status string) uintptr {
	r.mu.Lock()
	r.s = stream{generation: r.s.generation + 1, status: status}
	g := r.s.generation
	r.mu.Unlock()
	r.logf("PAD generation=%d %s", g, status)
	return g
}

func (s *stream) disarm() {
	s.armed = false
	s.edges = 0
}

// Report feeds one callback report from connection generation token. Stale
// generations, unknown IDs and malformed lengths are ignored.
func (r *Receiver) Report(token uintptr, id uint32, b []byte, now time.Time) {
	sample, ok := Decode(id, b)
	if !ok {
		return
	}
	r.mu.Lock()
	s := &r.s
	if token != s.generation {
		r.mu.Unlock()
		return
	}
	if s.format != id || (id == ReportFull && now.Sub(s.lastReport) > Timeout) {
		s.disarm()
		s.format = id
	}
	if s.armed {
		s.edges |= sample.Buttons &^ s.held.Buttons
	}
	s.held = sample
	s.lastReport = now
	changed := sample.Buttons != s.logged.Buttons || abs(sample.X-s.logged.X) > 256 || abs(sample.Y-s.logged.Y) > 256
	if changed {
		s.logged = sample
	}
	r.mu.Unlock()
	if changed {
		r.logf("RAW id=0x%02x x=%d y=%d buttons=%06x", id, sample.X, sample.Y, sample.Buttons)
	}
}

func abs(n int) int {
	if n < 0 {
		return -n
	}
	return n
}

// Tick drains presses once per Update. Held controls and short taps appear in
// the returned sample's Buttons. Input is withheld, and the pad disarmed, until
// a fresh neutral sample follows a disconnect, stall, format change, tick gap
// or any tick where eligible is false (no focus, or another source owns the
// pad). The returned status is StatusReady or StatusSimpleReady only when the
// sample may be routed.
func (r *Receiver) Tick(now time.Time, eligible bool) (Sample, string) {
	r.mu.Lock()
	defer r.mu.Unlock()
	s := &r.s
	if !s.lastTick.IsZero() && now.Sub(s.lastTick) > Timeout {
		s.disarm()
	}
	s.lastTick = now
	if !eligible {
		s.disarm()
		return Sample{}, StatusInactive
	}
	if s.lastReport.IsZero() {
		return Sample{}, s.status
	}
	if s.format == ReportFull && now.Sub(s.lastReport) > Timeout {
		s.disarm()
		return Sample{}, StatusStalled
	}
	if !s.armed {
		if !s.held.Neutral() {
			return Sample{}, StatusRelease
		}
		s.armed = true
	}
	out := s.held
	out.Buttons |= s.edges
	s.edges = 0
	if s.format == ReportSimple {
		return out, StatusSimpleReady
	}
	return out, StatusReady
}

// Ready reports whether a Tick status carries a routable sample.
func Ready(status string) bool { return status == StatusReady || status == StatusSimpleReady }
