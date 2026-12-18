package licpad

// Ownership decides whether the HID reader or a standard engine mapping
// supplies the pad's actions. The HID reader needs an exact single match, so
// an engine listing is optional: a missing or delayed entry never blocks it.
// It yields only when the engine lists a standard mapping for the pad.
type Ownership struct {
	Focused       bool
	Listed, Exact int
	Mapped        bool
}

// Observe records one engine gamepad entry. Duplicate entries only raise the
// counts; they never add a second owner.
func (o *Ownership) Observe(name, guid string, standard bool) {
	o.Listed++
	if name == Name && guid == GUID {
		o.Exact++
	}
	if standard && (name == Name || guid == GUID) {
		o.Mapped = true
	}
}

// BlockReason is empty when the HID reader may supply input.
func (o Ownership) BlockReason() string {
	if !o.Focused {
		return "click the game window"
	}
	if o.Mapped {
		return "standard pad owns input"
	}
	return ""
}
