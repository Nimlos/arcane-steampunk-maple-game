package licpad

import (
	"encoding/hex"
	"strings"
	"testing"
	"time"
)

func fromHex(t *testing.T, s string, size int) []byte {
	t.Helper()
	b, err := hex.DecodeString(s)
	if err != nil {
		t.Fatal(err)
	}
	out := make([]byte, size)
	copy(out, b)
	return out
}

// Owner captures. The full-report log kept nine bytes, so the tail is zero.
func full(t *testing.T, prefix string) []byte { return fromHex(t, prefix, 49) }

func simple(t *testing.T, x, y uint16, b1, b2 byte) []byte {
	b := make([]byte, 12)
	b[0], b[1], b[2], b[3] = 0x3f, b1, b2, 8
	b[4], b[5], b[6], b[7] = byte(x), byte(x>>8), byte(y), byte(y>>8)
	return b
}

func TestDecodeOwnerFullReports(t *testing.T) {
	for _, row := range []struct {
		prefix string
		want   Sample
	}{
		{"30298000000027987e", Sample{2087, 2025, 0}},
		{"300d8000000004fe6b", Sample{3588, 1727, 0}},
		{"30788000000029b294", Sample{553, 2379, 0}},
		{"30648004000034587c", Sample{2100, 1989, ButtonBottom}},
		{"30698000000032387c", Sample{2098, 1987, 0}},
	} {
		if got, ok := Decode(ReportFull, full(t, row.prefix)); !ok || got != row.want {
			t.Fatalf("%s: %+v %t", row.prefix, got, ok)
		}
	}
}

func TestDecodeOwnerSimpleReport(t *testing.T) {
	b := fromHex(t, "3f01000860e03f9220840f80", 12)
	got, ok := Decode(ReportSimple, b)
	if !ok || got.X != 3590 || got.Y >= 2048 || got.Buttons&ButtonBottom == 0 {
		t.Fatalf("right + jump: %+v %t", got, ok)
	}
	if x, _ := got.Axis(); x < 0.7 {
		t.Fatal("not right", x)
	}
}

func TestSimpleAndFullAgreeOnPhysicalPositions(t *testing.T) {
	left, _ := Decode(ReportSimple, simple(t, 0x2000, 0x8000, 0, 0))
	right, _ := Decode(ReportSimple, simple(t, 0xe000, 0x8000, 0, 0))
	down, _ := Decode(ReportSimple, simple(t, 0x8000, 0xe000, 0, 0))
	up, _ := Decode(ReportSimple, simple(t, 0x8000, 0x2000, 0, 0))
	if left.X >= 1024 || right.X <= 3072 || down.Y >= 1024 || up.Y <= 3072 {
		t.Fatal(left, right, down, up)
	}
	b, _ := Decode(ReportSimple, simple(t, 0x8000, 0x8000, 1, 0))
	r, _ := Decode(ReportSimple, simple(t, 0x8000, 0x8000, 2, 0))
	m, _ := Decode(ReportSimple, simple(t, 0x8000, 0x8000, 0, 1))
	if b.Buttons != ButtonBottom || r.Buttons != ButtonRight || m.Buttons != ButtonMinus {
		t.Fatal(b, r, m)
	}
	fb, _ := Decode(ReportFull, full(t, "30648004000034587c"))
	if fb.Buttons != b.Buttons {
		t.Fatal("bottom differs across formats", fb, b)
	}
	fr := full(t, "30648008000034587c")
	fm := full(t, "30648000010034587c")
	if s, _ := Decode(ReportFull, fr); s.Buttons != ButtonRight {
		t.Fatal(s)
	}
	if s, _ := Decode(ReportFull, fm); s.Buttons != ButtonMinus {
		t.Fatal(s)
	}
	if c, _ := Decode(ReportSimple, simple(t, 0x8000, 0x8000, 0, 0)); !c.Neutral() {
		t.Fatal("simple centre", c)
	}
}

func TestRejectUnknownIDsAndMalformedReports(t *testing.T) {
	p := full(t, "30648004000034587c")
	for n := 0; n < len(p); n++ {
		if _, ok := Decode(ReportFull, p[:n]); ok {
			t.Fatal("short full", n)
		}
	}
	if _, ok := Decode(ReportFull, append(p, 0)); ok {
		t.Fatal("long full")
	}
	s := simple(t, 0x8000, 0x8000, 0, 0)
	if _, ok := Decode(ReportSimple, s[:11]); ok {
		t.Fatal("short simple")
	}
	if _, ok := Decode(ReportSimple, append(s, 0)); ok {
		t.Fatal("long simple")
	}
	if _, ok := Decode(ReportSimple, p); ok {
		t.Fatal("callback ID and header disagree")
	}
	p[0] = 0x21
	if _, ok := Decode(0x21, p); ok {
		t.Fatal("unknown ID")
	}
	if _, ok := Decode(ReportFull, nil); ok {
		t.Fatal("empty")
	}
}

func TestMatchesRejectsWrongIdentities(t *testing.T) {
	if !Matches(Name, "Bluetooth", 0, 0) {
		t.Fatal("exact identity")
	}
	for _, c := range []struct {
		name, bus string
		v, p      int32
	}{
		{"Lic Pro ContXYZ", "Bluetooth", 0, 0}, // colliding prefix
		{Name + " 2", "Bluetooth", 0, 0},
		{"Lic Pro", "Bluetooth", 0, 0},
		{Name, "USB", 0, 0},
		{Name, "", 0, 0},
		{Name, "Bluetooth", 1, 0},
		{Name, "Bluetooth", 0, 1},
		{Name, "Bluetooth", -1, -1}, // unreadable property
	} {
		if Matches(c.name, c.bus, c.v, c.p) {
			t.Fatalf("%+v", c)
		}
	}
}

var t0 = time.Unix(1000, 0)

func at(ms int) time.Time { return t0.Add(time.Duration(ms) * time.Millisecond) }

type rig struct {
	t   *testing.T
	rx  *Receiver
	gen uintptr
	now int
	log []string
}

func newRig(t *testing.T) *rig {
	r := &rig{t: t}
	r.rx = NewReceiver(func(f string, a ...any) { r.log = append(r.log, sprintf(f, a...)) })
	r.gen = r.rx.Reset("connected")
	return r
}

// step reports one full packet then ticks 16 ms later.
func (r *rig) full(x, y int, buttons uint32) { r.report(fullReport(x, y, buttons)) }
func (r *rig) report(b []byte)               { r.rx.Report(r.gen, uint32(b[0]), b, at(r.now)) }
func (r *rig) tick(eligible bool) (Sample, string) {
	r.now += 16
	return r.rx.Tick(at(r.now), eligible)
}

func fullReport(x, y int, buttons uint32) []byte {
	b := make([]byte, 49)
	b[0] = 0x30
	b[3], b[4], b[5] = byte(buttons), byte(buttons>>8), byte(buttons>>16)
	b[6], b[7], b[8] = byte(x), byte(x>>8)&15|byte(y&15)<<4, byte(y>>4)
	return b
}

func simpleReport(x, y int, buttons uint32) []byte {
	b := make([]byte, 12)
	b[0], b[3] = 0x3f, 8
	b[1] = byte(buttons&ButtonBottom>>2) | byte(buttons&ButtonRight>>2)
	px, py := uint16(x<<4), ^uint16(y<<4)
	b[4], b[5], b[6], b[7] = byte(px), byte(px>>8), byte(py), byte(py>>8)
	return b
}

func TestConnectWhileUnfocusedWaitsForFocusAndNeutral(t *testing.T) {
	r := newRig(t)
	// Held jump arrives while the window is unfocused: discarded.
	for i := 0; i < 5; i++ {
		r.full(2048, 2048, ButtonBottom)
		if s, st := r.tick(false); s != (Sample{}) || st != StatusInactive {
			t.Fatal(s, st)
		}
		r.now += 4
	}
	// Focus returns while the jump is still held: wait for release.
	r.full(2048, 2048, ButtonBottom)
	if s, st := r.tick(true); s != (Sample{}) || st != StatusRelease {
		t.Fatal(s, st)
	}
	r.full(2048, 2048, 0)
	if s, st := r.tick(true); st != StatusReady || !s.Neutral() {
		t.Fatal(s, st)
	}
	// The next action is accepted on the same connection.
	r.full(3588, 2048, ButtonBottom)
	if s, st := r.tick(true); st != StatusReady || s.Buttons != ButtonBottom || s.X != 3588 {
		t.Fatal(s, st)
	}
}

func TestPressDuringUnfocusedGapIsNotReplayed(t *testing.T) {
	r := newRig(t)
	r.full(2048, 2048, 0)
	r.tick(true)
	r.full(2048, 2048, ButtonBottom)
	r.full(2048, 2048, 0)
	r.tick(false) // the press and release happened while unfocused
	r.full(2048, 2048, 0)
	if s, st := r.tick(true); st != StatusReady || s.Buttons != 0 {
		t.Fatal("replayed stale press", s, st)
	}
}

func TestShortTapIsLatchedOnce(t *testing.T) {
	r := newRig(t)
	r.full(2048, 2048, 0)
	r.tick(true)
	r.full(2048, 2048, ButtonBottom)
	r.full(2048, 2048, 0) // released before the next Update
	if s, _ := r.tick(true); s.Buttons != ButtonBottom {
		t.Fatal("tap lost", s)
	}
	r.full(2048, 2048, 0)
	if s, _ := r.tick(true); s.Buttons != 0 {
		t.Fatal("tap repeated", s)
	}
}

func TestHeldPressRoutesWithoutRepeatedEdges(t *testing.T) {
	r := newRig(t)
	r.full(2048, 2048, 0)
	r.tick(true)
	for i := 0; i < 4; i++ {
		r.full(2048, 2048, ButtonBottom)
		if s, _ := r.tick(true); s.Buttons != ButtonBottom {
			t.Fatal(i, s)
		}
	}
	if len(r.rx.s.edgesList()) != 0 {
		t.Fatal("edges left over")
	}
}

func (s *stream) edgesList() []uint32 {
	if s.edges == 0 {
		return nil
	}
	return []uint32{s.edges}
}

func TestBothDirectionsAndRelease(t *testing.T) {
	r := newRig(t)
	r.full(2048, 2048, 0)
	r.tick(true)
	for _, c := range []struct{ x, want int }{{3588, 3588}, {553, 553}, {2087, 2087}} {
		r.full(c.x, 2048, 0)
		if s, st := r.tick(true); st != StatusReady || s.X != c.want {
			t.Fatal(c, s, st)
		}
	}
}

func TestFormatChangeWhileHeldRequiresNeutral(t *testing.T) {
	r := newRig(t)
	r.full(2048, 2048, 0)
	r.tick(true)
	r.full(3588, 2048, ButtonBottom)
	if _, st := r.tick(true); st != StatusReady {
		t.Fatal(st)
	}
	r.report(simpleReport(3588, 2048, ButtonBottom))
	if s, st := r.tick(true); s != (Sample{}) || st != StatusRelease {
		t.Fatal("held control survived a format change", s, st)
	}
	r.report(simpleReport(2048, 2048, 0))
	if s, st := r.tick(true); st != StatusSimpleReady || !s.Neutral() {
		t.Fatal(s, st)
	}
	// A simple pad that is silent while held keeps its hold: no timeout.
	r.report(simpleReport(2048, 2048, ButtonBottom))
	for i := 0; i < 40; i++ {
		if s, st := r.tick(true); st != StatusSimpleReady || s.Buttons&ButtonBottom == 0 && i > 0 {
			t.Fatal(i, s, st)
		}
	}
}

func TestStreamStallDisarms(t *testing.T) {
	r := newRig(t)
	r.full(2048, 2048, 0)
	r.tick(true)
	r.full(2048, 2048, ButtonBottom)
	for i := 0; i < 20; i++ { // 320 ms of silence
		r.tick(true)
	}
	if s, st := r.tick(true); s != (Sample{}) || st != StatusStalled {
		t.Fatal(s, st)
	}
	// Reports resume while held: still withheld until neutral.
	r.full(2048, 2048, ButtonBottom)
	if _, st := r.tick(true); st != StatusRelease {
		t.Fatal(st)
	}
	r.full(2048, 2048, 0)
	if _, st := r.tick(true); st != StatusReady {
		t.Fatal(st)
	}
}

func TestPausedUpdatesDisarm(t *testing.T) {
	r := newRig(t)
	r.full(2048, 2048, 0)
	r.tick(true)
	r.now += 1000 // Update stopped, for example while dragging the window
	r.full(2048, 2048, 0)
	r.rx.Report(r.gen, 0x30, fullReport(2048, 2048, ButtonBottom), at(r.now+1))
	if s, st := r.tick(true); s != (Sample{}) || st != StatusRelease {
		t.Fatal(s, st)
	}
}

func TestDisconnectWhileHeldAndStaleCallbacks(t *testing.T) {
	r := newRig(t)
	r.full(2048, 2048, 0)
	r.tick(true)
	r.full(3588, 2048, ButtonBottom)
	if _, st := r.tick(true); st != StatusReady {
		t.Fatal(st)
	}
	old := r.gen
	r.gen = r.rx.Reset("disconnected")
	if s, st := r.tick(true); s != (Sample{}) || st != "disconnected" {
		t.Fatal(s, st)
	}
	// A late callback from the removed device carries the old generation.
	r.rx.Report(old, 0x30, fullReport(3588, 2048, ButtonBottom), at(r.now))
	if s, st := r.tick(true); s != (Sample{}) || st != "disconnected" {
		t.Fatal("stale callback revived the pad", s, st)
	}
	// Reconnect with the control still held: wait for neutral.
	r.gen = r.rx.Reset("waiting")
	r.full(3588, 2048, ButtonBottom)
	if s, st := r.tick(true); s != (Sample{}) || st != StatusRelease {
		t.Fatal(s, st)
	}
	r.full(2048, 2048, 0)
	if _, st := r.tick(true); st != StatusReady {
		t.Fatal(st)
	}
}

func TestDiagnosticsAreOptInAndNamed(t *testing.T) {
	var quiet Receiver
	quiet.Reset("x")
	quiet.Report(1, 0x30, fullReport(2048, 2048, 0), at(0)) // nil Logf must not panic
	r := newRig(t)
	r.full(2048, 2048, 0)
	r.full(2048, 2048, 0) // no change: no second line
	r.full(3000, 2048, ButtonBottom)
	var raw int
	for _, l := range r.log {
		if strings.HasPrefix(l, "RAW ") {
			raw++
		}
	}
	if raw != 2 || !strings.Contains(strings.Join(r.log, "\n"), "PAD generation=") {
		t.Fatal(r.log)
	}
}
