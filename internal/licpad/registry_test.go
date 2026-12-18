package licpad

import (
	"fmt"
	"strings"
	"testing"
)

func sprintf(f string, a ...any) string { return fmt.Sprintf(f, a...) }

type subs struct{ list [][2]uintptr }

func newReg(log Logf) (*Registry, *Receiver, *subs) {
	rx := NewReceiver(log)
	g := NewRegistry(rx, log)
	s := &subs{}
	g.Subscribe = func(d, gen uintptr) { s.list = append(s.list, [2]uintptr{d, gen}) }
	return g, rx, s
}

func TestRegistryDiscoveryAndReconnect(t *testing.T) {
	var log []string
	g, rx, s := newReg(func(f string, a ...any) { log = append(log, sprintf(f, a...)) })
	g.Add(7, "Other Pad", "Bluetooth", 0, 0)
	g.Add(8, Name, "USB", 0, 0)
	g.Add(9, "Lic Pro ContXYZ", "Bluetooth", 0, 0)
	if g.Matching() != 0 || len(s.list) != 0 {
		t.Fatal("matched a wrong identity")
	}
	g.Add(1, Name, "Bluetooth", 0, 0)
	g.Add(1, Name, "Bluetooth", 0, 0) // repeated callback: no duplicate subscription
	if len(s.list) != 1 || s.list[0][0] != 1 {
		t.Fatal(s.list)
	}
	gen := s.list[0][1]
	g.Report(gen, 1, 0, 0x30, fullReport(2048, 2048, 0), at(0))
	if _, st := rx.Tick(at(16), true); st != StatusReady {
		t.Fatal(st)
	}
	// Repeated neutral reconnect: one subscription per connection, new generation each time.
	for i := 0; i < 3; i++ {
		g.Remove(1)
		if _, st := rx.Tick(at(32+i), true); st != "disconnected" {
			t.Fatal(st)
		}
		g.Add(1, Name, "Bluetooth", 0, 0)
	}
	if len(s.list) != 4 || s.list[3][1] <= gen {
		t.Fatal(s.list)
	}
	// Reports for earlier generations, other devices, and failed reads are dropped.
	g.Report(gen, 1, 0, 0x30, fullReport(3588, 2048, 0), at(100))
	g.Report(s.list[3][1], 2, 0, 0x30, fullReport(3588, 2048, 0), at(100))
	g.Report(s.list[3][1], 1, -1, 0x30, fullReport(3588, 2048, 0), at(100))
	if _, st := rx.Tick(at(110), true); Ready(st) {
		t.Fatal("dropped report was routed", st)
	}
	for _, want := range []string{"DISCOVER", "SOURCE hid", "match=true", "match=false"} {
		if !strings.Contains(strings.Join(log, "\n"), want) {
			t.Fatal("missing diagnostic", want)
		}
	}
}

func TestRegistryDeclinesAmbiguousMatches(t *testing.T) {
	g, rx, s := newReg(nil)
	g.Add(1, Name, "Bluetooth", 0, 0)
	g.Add(2, Name, "Bluetooth", 0, 0)
	if len(s.list) != 1 {
		t.Fatal("subscribed to an ambiguous match", s.list)
	}
	if _, st := rx.Tick(at(0), true); st != "multiple matching pads" {
		t.Fatal(st)
	}
	g.Report(s.list[0][1], 1, 0, 0x30, fullReport(2048, 2048, 0), at(1))
	if _, st := rx.Tick(at(20), true); Ready(st) {
		t.Fatal("read an ambiguous pad", st)
	}
	g.Remove(2)
	if len(s.list) != 2 || s.list[1][0] != 1 {
		t.Fatal(s.list)
	}
}

func TestOwnershipHandover(t *testing.T) {
	var o Ownership
	if o.BlockReason() == "" {
		t.Fatal("unfocused")
	}
	o.Focused = true
	if o.BlockReason() != "" {
		t.Fatal("missing engine entry must not block")
	}
	o.Observe("another controller", "other", true)
	o.Observe(Name, GUID, false) // unmapped engine entry
	o.Observe(Name, GUID, false) // duplicate entry
	if o.BlockReason() != "" || o.Exact != 2 || o.Listed != 3 {
		t.Fatal(o)
	}
	for _, c := range []struct{ name, guid string }{{Name, GUID}, {Name, "new GUID"}, {"renamed", GUID}} {
		m := o
		m.Observe(c.name, c.guid, true)
		if m.BlockReason() == "" {
			t.Fatal("standard mapping must own the pad", c)
		}
	}
}
