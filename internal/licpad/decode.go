// Package licpad reads the Bluetooth "Lic Pro Controller" through passive
// reports. It has no dependency on the engine, routing or simulation: callers
// pass the clock in, and callbacks only feed a Receiver that Update samples
// once per tick.
package licpad

import "encoding/binary"

const (
	// Name is the exact product string. The fallback SDL GUID below encodes
	// only a name prefix, so it can collide and never identifies the pad.
	Name = "Lic Pro Controller"
	GUID = "050000004c69632050726f20436f6e74"

	// ReportSimple and ReportFull are the two numbered report formats.
	ReportSimple = 0x3f
	ReportFull   = 0x30
)

// Physical button bits in a Sample, in the full report's layout.
const (
	ButtonLeftFace = 1 << 0
	ButtonTop      = 1 << 1
	ButtonR        = 1 << 6
	ButtonZR       = 1 << 7
	ButtonPlus     = 1 << 9
	ButtonDown     = 1 << 16
	ButtonUp       = 1 << 17
	ButtonEast     = 1 << 18
	ButtonWest     = 1 << 19
	ButtonL        = 1 << 22
	ButtonZL       = 1 << 23
	ButtonBottom   = 1 << 2 // bottom face button
	ButtonRight    = 1 << 3 // right face button
	ButtonMinus    = 1 << 8 // minus

	ButtonRightStick = 1 << 10
	ButtonLeftStick  = 1 << 11
)

// Matches reports whether a HID device is the Lic Pro Controller: exact
// product name, Bluetooth transport, and vendor and product ID both 0.
func Matches(name, transport string, vendor, product int32) bool {
	return name == Name && transport == "Bluetooth" && vendor == 0 && product == 0
}

// Sample is one normalized report. X and Y are 12-bit with centre 2048 and Y
// positive up. Buttons holds held controls, plus presses latched since the
// last tick once a Receiver has drained them.
type Sample struct {
	X, Y    int
	Buttons uint32
}

// Neutral reports a centred stick with no control held.
func (s Sample) Neutral() bool {
	return s.X >= 1536 && s.X <= 2560 && s.Y >= 1536 && s.Y <= 2560 && s.Buttons == 0
}

// Axis returns the stick as -1 to 1, with Y positive up.
func (s Sample) Axis() (x, y float64) {
	return float64(s.X-2048) / 2048, float64(s.Y-2048) / 2048
}

// Decode normalizes a numbered report, including its ID byte. id is the ID the
// platform callback reported and must equal the first byte. Unknown IDs and
// wrong lengths are rejected.
func Decode(id uint32, b []byte) (Sample, bool) {
	if len(b) == 0 || uint32(b[0]) != id {
		return Sample{}, false
	}
	switch id {
	case ReportSimple:
		if len(b) != 12 {
			return Sample{}, false
		}
		// Hat, 16 button bits and unsigned little-endian axes with Y down.
		x := binary.LittleEndian.Uint16(b[4:6])
		y := binary.LittleEndian.Uint16(b[6:8])
		// Map the face buttons and minus to the full report's bits. Keep the
		// other controls distinct so a held control blocks rearming.
		buttons := uint32(b[1]&3)<<2 | uint32(b[1]&12)>>2 | uint32(b[2]&0x3f)<<8
		if b[1]&0x10 != 0 {
			buttons |= 1 << 22
		}
		if b[1]&0x20 != 0 {
			buttons |= 1 << 6
		}
		if b[1]&0x40 != 0 || b[2]&0x40 != 0 {
			buttons |= 1 << 23
		}
		if b[1]&0x80 != 0 || b[2]&0x80 != 0 {
			buttons |= 1 << 7
		}
		// Clockwise from up; 8 is centred.
		hat := [8]uint32{2, 6, 4, 5, 1, 9, 8, 10}
		if b[3] < 8 {
			buttons |= hat[b[3]] << 16
		}
		return Sample{int(x >> 4), int((^y) >> 4), buttons}, true
	case ReportFull:
		if len(b) != 49 {
			return Sample{}, false
		}
		return Sample{
			X:       int(b[6]) | int(b[7]&15)<<8,
			Y:       int(b[7]>>4) | int(b[8])<<4,
			Buttons: uint32(b[3]) | uint32(b[4])<<8 | uint32(b[5])<<16,
		}, true
	}
	return Sample{}, false
}
