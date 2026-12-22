package menu

var tripEffects = [...]int{100, 50, 0}

// SelfEffects is the intensity of the Traveller's skill effects. Trip
// settings take effect immediately. In the pumping station only the last
// applied setting counts. Enemy warnings use neither value.
func (m *Menu) SelfEffects() int {
	if m.liveJournal {
		return tripEffects[m.tripEffectStep]
	}
	if m.Settings == nil {
		return 100
	}
	return m.Settings.M.AppliedValue("interface.self")
}
