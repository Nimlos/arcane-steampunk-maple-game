package menu

// SelfEffects is the committed "Your effects" intensity, 0 to 100, for live
// combat drawing. It is the value of the latest successful Apply, never the
// draft, and 100 before Settings has ever been opened. Party and other
// players' intensities have no live output.
func (m *Menu) SelfEffects() int {
	if m.Settings == nil {
		return 100
	}
	return m.Settings.M.AppliedValue("interface.self")
}

// SoundVolume combines the applied master and effects sliders as linear gains.
func (m *Menu) SoundVolume() float64 {
	if m.Settings == nil {
		return 0.9 * 0.8
	}
	model := m.Settings.M
	return float64(model.AppliedValue("audio.master")*model.AppliedValue("audio.effects")) / 10000
}
