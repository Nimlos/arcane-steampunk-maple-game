package licpad

import "time"

// Registry tracks the HID devices that match the pad and picks the one to
// read. It runs only on the HID run-loop thread, so it needs no lock. Exactly
// one match is read; several matches are ambiguous and none is read.
type Registry struct {
	rx      *Receiver
	devices map[uintptr]bool
	current uintptr
	gen     uintptr
	// Subscribe registers the input-report callback for dev, tagged with
	// generation. It is called once per selection.
	Subscribe func(dev, generation uintptr)
	log       Logf
}

// NewRegistry returns a registry feeding rx.
func NewRegistry(rx *Receiver, log Logf) *Registry {
	return &Registry{rx: rx, devices: map[uintptr]bool{}, log: log, gen: rx.s.generation}
}

// Add handles a device-matching callback. Devices with the wrong identity and
// repeated callbacks for a known device are ignored.
func (g *Registry) Add(dev uintptr, name, transport string, vendor, product int32) {
	ok := Matches(name, transport, vendor, product)
	if g.log != nil {
		g.log("DISCOVER name=%q transport=%q vid=%d pid=%d match=%t", name, transport, vendor, product, ok)
	}
	if ok && !g.devices[dev] {
		g.devices[dev] = true
		g.reselect()
	}
}

// Remove handles a removal callback.
func (g *Registry) Remove(dev uintptr) {
	if g.devices[dev] {
		delete(g.devices, dev)
		g.reselect()
	}
}

// Matching returns how many matching devices are present.
func (g *Registry) Matching() int { return len(g.devices) }

func (g *Registry) reselect() {
	g.current = 0
	switch len(g.devices) {
	case 0:
		g.gen = g.rx.Reset("disconnected")
	case 1:
		for d := range g.devices {
			g.current = d
		}
		g.gen = g.rx.Reset("waiting for 0x3f or 0x30")
		if g.Subscribe != nil {
			g.Subscribe(g.current, g.gen)
		}
	default:
		g.gen = g.rx.Reset("multiple matching pads")
	}
	if g.log != nil {
		g.log("SOURCE hid generation=%d matching=%d", g.gen, len(g.devices))
	}
}

// Report handles an input-report callback. Reports from a stale generation, a
// device that is not the current one, or with an error code are dropped.
func (g *Registry) Report(token, sender uintptr, status int32, id uint32, data []byte, now time.Time) {
	if token != g.gen || g.current == 0 || sender != g.current {
		return
	}
	if status != 0 || len(data) == 0 {
		return
	}
	g.rx.Report(token, id, data, now)
}
