package menu

import (
	"testing"

	"arcanesteampunk/internal/menu/settings"
)

func TestMusicAndEffectsMuteAreIndependent(t *testing.T) {
	for _, tc := range []struct {
		key           string
		music, effect float64
	}{{"audio.music", 0, .72}, {"audio.effects", .63, 0}} {
		m := New(Fixture())
		m.Settings = settings.NewSession(settings.Controller)
		if err := m.Settings.M.Set(tc.key, 0); err != nil {
			t.Fatal(err)
		}
		if err := m.Settings.M.Apply(); err != nil {
			t.Fatal(err)
		}
		if m.MusicVolume() != tc.music || m.SoundVolume() != tc.effect {
			t.Fatalf("%s muted: music %v effects %v, want %v and %v", tc.key, m.MusicVolume(), m.SoundVolume(), tc.music, tc.effect)
		}
	}
}
