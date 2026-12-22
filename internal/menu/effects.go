package menu

import "arcanesteampunk/internal/menu/settings"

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

// TripVolumes returns the music and sound effect percentages displayed on
// the expedition's Settings tab. Changes last for the current trip.
func (m *Menu) TripVolumes() (music, effects int) {
	return m.tripMusic, m.tripSFX
}

func (m *Menu) volume(slider string, trip int) float64 {
	master, channel := settings.DefaultMaster, trip
	if !m.liveJournal && m.Settings != nil {
		master = m.Settings.M.AppliedValue("audio.master")
		channel = m.Settings.M.AppliedValue(slider)
	}
	return float64(master*channel) / 10000
}

// SoundVolume combines the master and effects sliders as linear gains.
// The pump's full Settings page only changes the mix on Apply.
func (m *Menu) SoundVolume() float64 { return m.volume("audio.effects", m.tripSFX) }

// MusicVolume follows the same Apply boundary as the effects bus.
func (m *Menu) MusicVolume() float64 { return m.volume("audio.music", m.tripMusic) }
