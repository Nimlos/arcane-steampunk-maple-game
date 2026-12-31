package machinist

import (
	"slices"

	"arcanesteampunk/internal/machinist/trial"
	"arcanesteampunk/internal/sim"
)

// Both edits use the same playback path and gains. Shared cues have
// one player. Only the changed cuts need a second recording.
var commonCues = []string{
	"flight", "bite1", "bite2", "bite3", "bite4", "bite5", "miss", "recall",
	"throw", "swap", "shock", "lob", "fuse", "burst", "ready",
	"contact", "ordinary-hurt", "ordinary-defeat", "swing",
}

var revisedCues = []string{
	"flight", "close", "bite1", "bite2", "bite3", "bite4", "bite5", "miss", "recall",
	"throw", "swap", "shock", "lob", "early",
	"deploy", "deploy2", "deploy3", "clamp", "clamp2", "clamp3", "clamp-empty",
}

// One player per cut keeps simultaneous voices bounded. A fresh event always
// rewinds its own player, so an interruption cannot resume an old attack.
type trialVoice interface {
	Play()
	Pause()
	Rewind() error
	SetVolume(float64)
}

type trialSound struct {
	score                  trialVoice
	cues                   map[string]trialVoice
	take                   int
	deployTake, clampTake  int
	muted, running         bool
	lastCooldown, lastFuse int
	revised, musicOff      bool
}

// The stand-alone comparison also loads the previous takes. The game
// reads just the final edit of each cue and shares its existing field audio.
func loadSound(options Options, load voiceLoader) (*trialSound, error) {
	if options.Audio == nil {
		return nil, nil
	}
	ogg, err := options.Audio("reedbank.ogg")
	if err != nil {
		return nil, err
	}
	score, err := load(ogg, .28, true)
	if err != nil {
		return nil, err
	}
	s := &trialSound{score: score, cues: map[string]trialVoice{}, revised: true}
	for _, bank := range []struct {
		prefix string
		cues   []string
	}{{"", commonCues}, {"fresh-", revisedCues}} {
		for _, name := range bank.cues {
			if !options.Standalone && bank.prefix == "" && slices.Contains(revisedCues, name) {
				continue
			}
			key := bank.prefix + name
			raw, err := options.Audio(key + ".wav")
			if err != nil {
				return nil, err
			}
			if raw == nil {
				// A checkout without the optional local effects still
				// has the expedition score and creature responses.
				continue
			}
			v, err := load(raw, cueGain(key), false)
			if err != nil {
				return nil, err
			}
			s.cues[key] = v
		}
	}
	return s, nil
}

func cueGain(name string) float64 {
	switch name {
	case "ordinary-hurt", "ordinary-defeat", "swing":
		return .21
	case "contact":
		return .56
	}
	return .72
}

func (s *trialSound) start(music, effects float64) {
	s.muted, s.musicOff = false, false
	s.lastCooldown, s.lastFuse = 0, 0
	s.take, s.deployTake, s.clampTake = 0, 0, 0
	// Match the reviewed mix at the expedition defaults.
	s.score.SetVolume(.28 * music / .63)
	for name, v := range s.cues {
		v.SetVolume(cueGain(name) * effects / .72)
	}
}

type voiceLoader func(data []byte, gain float64, music bool) (trialVoice, error)

func (s *trialSound) mixName() string {
	if s == nil {
		return "No audio"
	}
	if s.revised {
		return "Revised"
	}
	return "Previous"
}

func (s *trialSound) compare() {
	if s == nil {
		return
	}
	for _, v := range s.cues {
		v.Pause()
	}
	s.revised = !s.revised
	s.take, s.deployTake, s.clampTake = 0, 0, 0 // restart each audition
}

func (s *trialSound) toggleMusic() {
	if s == nil {
		return
	}
	s.musicOff = !s.musicOff
	if s.musicOff {
		s.score.Pause()
		s.running = false
	}
}

func (s *trialSound) cue(name string) trialVoice {
	if s.revised {
		if v := s.cues["fresh-"+name]; v != nil {
			return v
		}
	}
	return s.cues[name]
}

func (s *trialSound) enabled() bool { return s != nil && !s.muted }
func (s *trialSound) pause() {
	if s == nil {
		return
	}
	s.score.Pause()
	s.running = false
	for _, v := range s.cues {
		v.Pause()
	}
}

func (s *trialSound) toggle() {
	if s == nil {
		return
	}
	s.muted = !s.muted
	if s.muted {
		s.pause()
	}
}

func (s *trialSound) stop(name string) {
	if v := s.cue(name); v != nil {
		v.Pause()
	}
}

func (s *trialSound) play(name string) {
	v := s.cue(name)
	if v == nil {
		return
	}
	v.Pause()
	if v.Rewind() == nil {
		v.Play()
	}
}

// Each action has its own rotation. An empty close uses a deployment
// take but leaves the next catch intact.
func (s *trialSound) rotate(order []string, next *int) {
	s.play(order[*next])
	*next = (*next + 1) % len(order)
}

// Read event flags once per advancing simulation tick. In particular neither
// the number of bodies hit nor the old illustration's timing triggers a bite.
func (s *trialSound) update(r *trial.Trial) {
	if s == nil {
		return
	}
	// Track the fuse even while muted so a late unmute cannot trigger
	// the wrong edit when the grenade expires.
	g := &r.Kit.Grenade
	early := g.Armed || s.lastFuse > 2
	ready := s.lastCooldown == 1 && g.Cooldown == 0 && r.Kit.Tick > 1
	s.lastCooldown, s.lastFuse = g.Cooldown, g.Fuse
	if s.muted {
		return
	}
	if !s.running && !s.musicOff {
		s.score.Play()
		s.running = true
	}
	k, snap := &r.Kit, &r.Snap
	if snap.Age == 1 {
		if snap.Flying() {
			s.play("flight")
		} else if s.revised {
			s.play("close")
		}
	}
	if snap.Recalled || (!s.revised && snap.Close != nil) {
		s.stop("flight")
		if s.revised {
			s.stop("close")
		}
	}
	if snap.Recalled {
		s.play("recall")
	}
	bite := snap.Close != nil && len(snap.Close.Hits) > 0
	if bite {
		s.rotate([]string{"bite1", "bite4", "bite2", "bite5", "bite3"}, &s.take)
	} else if snap.Close != nil {
		s.play("miss")
	}

	if k.Wheel.Thrown {
		s.play("throw")
	}
	if k.Wheel.Swapped {
		s.play("swap")
	}
	if k.Wheel.Shock {
		// The revised shock contains only the wave. Let the swap ring out.
		if !s.revised {
			s.stop("swap")
		}
		s.play("shock")
	}
	// A held cast can still be cancelled. Launch only on commitment,
	// then answer both claws with one sound on the actual strike.
	if s.revised && k.Assembly.Built {
		s.rotate([]string{"deploy", "deploy2", "deploy3"}, &s.deployTake)
	}
	if s.revised && k.Assembly.Strike {
		if len(k.Assembly.Hits) > 0 {
			s.rotate([]string{"clamp", "clamp3", "clamp2"}, &s.clampTake)
		} else {
			s.play("clamp-empty")
		}
	}
	if g.Thrown && g.Flight > 0 {
		s.play("lob")
	}
	if g.Armed && !g.Burst {
		s.play("fuse")
	}
	if g.Burst {
		s.stop("fuse")
		// Near expiry the intake is already in the fuse. An early
		// collapse needs its own short intake, even on the landing tick.
		if s.revised && early {
			s.play("early")
		} else {
			s.play("burst")
		}
	}
	if ready {
		s.play("ready")
	}

	w := r.World
	if w.Player.Swing.Active && w.Player.Swing.Tick == 0 {
		s.play("swing")
	}
	if k.PressHit || w.HitBy >= 0 {
		s.play("contact")
	}
	if len(w.KilledAll) > 0 {
		s.play("ordinary-defeat")
	} else if bite || len(k.Wheel.Hits)+len(g.Hits)+len(k.Assembly.Hits) > 0 || w.AttackPhase() == sim.AttackImpact && w.Player.Swing.Hit {
		s.play("ordinary-hurt")
	}
}
