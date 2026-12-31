package machinist

import (
	"testing"

	"arcanesteampunk/internal/machinist/trial"
	"arcanesteampunk/internal/sim"
)

type testVoice struct {
	starts int
	volume float64
	live   bool
}

func (v *testVoice) SetVolume(gain float64) { v.volume = gain }
func (v *testVoice) Play()                  { v.starts++; v.live = true }
func (v *testVoice) Pause()                 { v.live = false }
func (v *testVoice) Rewind() error          { return nil }

func TestTrialAudioEvents(t *testing.T) {
	r, err := trial.New()
	if err != nil {
		t.Fatal(err)
	}
	r.Reset(trial.Escape, sim.Command{})
	s := &trialSound{score: &testVoice{}, cues: map[string]trialVoice{}}
	for _, name := range []string{"throw", "fuse", "swap", "shock", "burst", "flight", "bite1", "bite4", "miss", "recall", "ordinary-defeat", "ordinary-hurt", "contact"} {
		s.cues[name] = &testVoice{}
	}
	voice := func(name string) *testVoice { return s.cues[name].(*testVoice) }
	when := map[int]string{1: "throw", 30: "fuse", 54: "swap", 66: "shock", 102: "burst", 114: "flight", 125: "bite1"}
	for tick := 1; tick <= 125; tick++ {
		c := sim.Command{Wheel: tick == 1 || tick == 54, Grenade: tick == 30, Drop: tick == 30, Skill: tick == 114}
		if tick >= 72 && tick <= 81 {
			c.Move = -1
		}
		r.Step(c)
		s.update(r)
		for at, name := range when {
			want := 0
			if tick >= at {
				want = 1
			}
			if voice(name).starts != want {
				t.Fatalf("tick %d, %s started %d times", tick, name, voice(name).starts)
			}
		}
	}
	if voice("fuse").live || voice("flight").live || voice("contact").live || voice("ordinary-defeat").starts != 1 {
		t.Fatal("wrong mix after double catch")
	}
	s.toggle()
	if s.enabled() || voice("bite1").live || s.score.(*testVoice).live {
		t.Fatal("mute left voices running")
	}
	s.toggle()
	r.Reset(trial.PickOne, sim.Command{})
	r.World.Player.X = 80 * sim.Unit
	for i := range 3 {
		r.Step(sim.Command{Skill: i == 0})
		s.update(r)
	}
	if voice("miss").starts != 1 || s.take != 1 {
		t.Fatal("miss consumed a take")
	}
	r.Reset(trial.CatchBoth, sim.Command{})
	r.Step(sim.Command{Skill: true})
	s.update(r)
	r.Step(sim.Command{Guard: true})
	s.update(r)
	if voice("recall").starts != 1 || voice("flight").live || s.take != 1 {
		t.Fatal("guard did not recall silently")
	}
}

func TestTrialSoundDisabled(t *testing.T) {
	s, err := loadSound(Options{}, nil)
	if err != nil || s.enabled() {
		t.Fatal("silent mode unavailable", err)
	}
	s.toggle()
	s.pause()
	s.update(nil)
}

func listeningMix() *trialSound {
	s := &trialSound{score: &testVoice{}, cues: map[string]trialVoice{}, revised: true}
	for _, name := range commonCues {
		s.cues[name] = &testVoice{}
	}
	for _, name := range revisedCues {
		s.cues["fresh-"+name] = &testVoice{}
	}
	return s
}

func TestListeningComparison(t *testing.T) {
	r, err := trial.New()
	if err != nil {
		t.Fatal(err)
	}
	s := listeningMix()
	voice := func(name string) *testVoice { return s.cues[name].(*testVoice) }
	cast := func(mode trial.Mode, ticks int) {
		r.Reset(mode, sim.Command{})
		for i := range ticks {
			r.Step(sim.Command{Skill: i == 0})
			s.update(r)
		}
	}
	s.toggleMusic()
	cast(trial.PickOne, 3)
	if voice("fresh-close").starts != 1 || voice("fresh-bite1").starts != 1 || s.running {
		t.Fatal("expected a single dry close catch")
	}
	s.toggleMusic()
	cast(trial.CatchBoth, 12)
	if !s.running || voice("fresh-flight").starts != 1 || voice("fresh-bite4").starts != 1 || s.take != 2 {
		t.Fatal("pair should advance one take")
	}
	cast(trial.CatchBoth, 1)
	r.Step(sim.Command{Guard: true})
	s.update(r)
	if voice("fresh-flight").live || voice("fresh-recall").starts != 1 || s.take != 2 {
		t.Fatal("recall should interrupt the revised flight without consuming a catch")
	}
	s.compare()
	if !s.running || voice("fresh-recall").live || s.take != 0 || s.revised {
		t.Fatal("comparison should clear tails and reset the rotation without stopping the score")
	}
	cast(trial.CatchBoth, 12)
	if voice("flight").starts != 1 || voice("bite1").starts != 1 {
		t.Fatal("missing previous throw or catch")
	}
	s.compare()
	cast(trial.CatchBoth, 12)
	if voice("fresh-bite1").starts != 2 || s.score.(*testVoice).starts != 1 {
		t.Fatal("expected the matching first take over uninterrupted music")
	}
}

func TestRevisedDeviceSounds(t *testing.T) {
	r, err := trial.New()
	if err != nil {
		t.Fatal(err)
	}
	s := listeningMix()
	voice := func(name string) *testVoice { return s.cues[name].(*testVoice) }
	r.Reset(trial.Escape, sim.Command{})
	for tick := 1; tick <= 125; tick++ {
		r.Step(trial.Demo(tick, true))
		s.update(r)
	}
	for _, name := range []string{"fresh-throw", "fresh-swap", "fresh-shock", "fuse", "burst", "fresh-flight", "fresh-bite1"} {
		if voice(name).starts != 1 {
			t.Errorf("%s played %d times", name, voice(name).starts)
		}
	}
	if !voice("fresh-swap").live || voice("fresh-early").starts != 0 || voice("shock").starts != 0 {
		t.Fatal("wave must layer over the clean swap and the automatic fuse must supply its own intake")
	}
	for _, delay := range []int{0, 6, 71} {
		s = listeningMix()
		r.Reset(trial.CatchBoth, sim.Command{})
		trigger := r.Kit.Tuning.Grenade.Flight + delay
		for i := 0; i <= trigger; i++ {
			r.Step(sim.Command{Grenade: i == 0 || i == trigger})
			s.update(r)
		}
		if voice("fresh-lob").starts != 1 || voice("fuse").live || voice("fresh-early").starts+voice("burst").starts != 1 || voice("fresh-early").live != (delay < 71) {
			t.Fatalf("wrong burst edit at delay %d", delay)
		}
	}
}

func TestCatchBothWheelChoices(t *testing.T) {
	r, err := trial.New()
	if err != nil {
		t.Fatal(err)
	}
	r.Kit.Full = true
	for _, build := range []bool{false, true} {
		r.Reset(trial.CatchBoth, sim.Command{})
		s := listeningMix()
		starts := func(name string) int { return s.cue(name).(*testVoice).starts }
		step := func(c sim.Command) { r.Step(c); s.update(r) }
		step(sim.Command{Jump: true})
		for range 7 {
			step(sim.Command{})
		}
		step(sim.Command{Wheel: true})
		for range r.Kit.Tuning.Wheel.Flight {
			step(sim.Command{})
		}
		if r.World.Player.Grounded || !r.Kit.Wheel.CanSwap(r.World) || starts("throw") != 1 {
			t.Fatal("wheel should land beside the pair while the player is still jumping")
		}
		if !build {
			step(sim.Command{Wheel: true})
			if !r.Kit.Wheel.Swapped || r.World.Player.HP != 90 || starts("swap") != 1 || starts("contact") != 1 || starts("shock") != 0 {
				t.Fatal("expected a swap and normal shell contact at the destination")
			}
			continue
		}
		for range r.Kit.Recovery {
			step(sim.Command{})
		}
		for range r.Kit.Tuning.Assembly.Hold {
			step(sim.Command{Assembly: true})
		}
		if !r.Kit.Assembly.Remote || starts("swap") != 0 || starts("deploy") != 1 || starts("ordinary-hurt")+starts("clamp")+starts("clamp-empty") != 0 {
			t.Fatal("spending the wheel should launch the crab without a swap or early hit")
		}
		for tick := 1; tick <= r.Kit.Tuning.Assembly.StrikeDelay+1; tick++ {
			step(sim.Command{})
			want := 0
			if tick >= r.Kit.Tuning.Assembly.StrikeDelay {
				want = 1
			}
			if starts("ordinary-hurt") != want || starts("clamp") != want || starts("clamp-empty") != 0 || starts("deploy") != 1 {
				t.Fatalf("expected a single loaded strike and shell response at closure, tick +%d", tick)
			}
		}
	}
}

func TestAssemblyAudio(t *testing.T) {
	r, err := trial.New()
	if err != nil {
		t.Fatal(err)
	}
	r.Kit.Full = true
	for _, tc := range []struct {
		name              string
		mode              trial.Mode
		deploy, hit, miss int
	}{
		{"local hit", trial.PickOne, 1, 1, 0},
		{"empty", trial.CatchBoth, 1, 0, 1},
		{"previous", trial.PickOne, 0, 0, 0},
		{"muted", trial.PickOne, 0, 0, 0},
		{"reset", trial.PickOne, 1, 0, 0},
	} {
		t.Run(tc.name, func(t *testing.T) {
			r.Reset(tc.mode, sim.Command{})
			s := listeningMix()
			if tc.name == "previous" {
				s.compare()
			}
			if tc.name == "muted" {
				s.toggle()
			}
			step := func(c sim.Command) { r.Step(c); s.update(r) }
			deploy := s.cues["fresh-deploy"].(*testVoice)
			clamp := s.cues["fresh-clamp"].(*testVoice)
			empty := s.cues["fresh-clamp-empty"].(*testVoice)
			step(sim.Command{Assembly: true})
			step(sim.Command{CancelAssembly: true})
			step(sim.Command{Assembly: true})
			if deploy.starts != 0 {
				t.Fatal("priming or cancelling the latch played the release")
			}
			step(sim.Command{})
			if !r.Kit.Assembly.Built || deploy.starts != tc.deploy {
				t.Fatal("wrong deployment on local release")
			}
			if tc.name == "reset" {
				s.pause()
				r.Reset(tc.mode, sim.Command{})
				if deploy.live {
					t.Fatal("reset left deployment playing")
				}
			}
			for age := 1; age <= assemblyTicks; age++ {
				step(sim.Command{})
				if age < r.Kit.Tuning.Assembly.StrikeDelay && clamp.starts+empty.starts != 0 {
					t.Fatalf("early pincer sound at +%d", age)
				}
			}
			if deploy.starts != tc.deploy || clamp.starts != tc.hit || empty.starts != tc.miss {
				t.Fatalf("deploy %d, hit %d, empty %d", deploy.starts, clamp.starts, empty.starts)
			}
		})
	}
}

func TestAssemblyTakeRotation(t *testing.T) {
	r, err := trial.New()
	if err != nil {
		t.Fatal(err)
	}
	r.Kit.Full = true
	s := listeningMix()
	step := func(c sim.Command) { r.Step(c); s.update(r) }
	// Retry keeps the listening order. Intersperse misses over two
	// complete catch cycles and check the first take across the join.
	for i, want := range []string{"clamp", "clamp-empty", "clamp3", "clamp2", "clamp", "clamp3", "clamp-empty", "clamp2", "clamp"} {
		mode := trial.PickOne
		if want == "clamp-empty" {
			mode = trial.CatchBoth
		}
		s.pause()
		r.Reset(mode, sim.Command{})
		step(sim.Command{Assembly: true})
		step(sim.Command{})
		for range r.Kit.Tuning.Assembly.StrikeDelay {
			step(sim.Command{})
		}
		launch := []string{"deploy", "deploy2", "deploy3"}[i%3]
		for _, name := range []string{"deploy", "deploy2", "deploy3", "clamp", "clamp2", "clamp3", "clamp-empty"} {
			if s.cue(name).(*testVoice).live != (name == launch || name == want) {
				t.Fatalf("cast %d: unexpected state for %s, expected %s and %s", i+1, name, launch, want)
			}
		}
	}
	if s.take != 0 {
		t.Fatal("crab casts changed the Snap Shut rotation")
	}
	s.compare()
	if s.deployTake != 0 || s.clampTake != 0 {
		t.Fatal("audition did not restart from the first takes")
	}
}

func TestGameMixWithoutComparison(t *testing.T) {
	for _, local := range []bool{false, true} {
		read := func(name string) ([]byte, error) {
			switch name {
			case "reedbank.ogg", "contact.wav", "ordinary-hurt.wav", "ordinary-defeat.wav", "swing.wav":
			case "flight.wav", "bite1.wav", "throw.wav", "swap.wav", "lob.wav":
				t.Fatalf("requested previous edit %q", name)
			default:
				if !local {
					return nil, nil
				}
			}
			return []byte(name), nil
		}
		s, err := loadSound(Options{Audio: read}, func(data []byte, gain float64, music bool) (trialVoice, error) {
			return &testVoice{volume: gain}, nil
		})
		if err != nil {
			t.Fatal(err)
		}
		s.start(.63, .72)
		if s.score.(*testVoice).volume != .28 || (s.cue("flight") != nil) != local {
			t.Fatal("wrong effect bank or music gain")
		}
		r, err := trial.New()
		if err != nil {
			t.Fatal(err)
		}
		r.Reset(trial.Escape, sim.Command{})
		for i := 1; i <= 125; i++ {
			r.Step(trial.Demo(i, true))
			s.update(r)
		}
		if s.cue("ordinary-defeat").(*testVoice).starts != 1 {
			t.Fatal("missing field audio")
		}
		if local && (s.cue("bite1").(*testVoice).volume != .72 || s.cue("bite1").(*testVoice).starts != 1) {
			t.Fatal("missing catch")
		}
		s.pause()
		s.start(0, 0)
		if s.score.(*testVoice).volume != 0 {
			t.Fatal("ignored muted music")
		}
		for name, v := range s.cues {
			if v.(*testVoice).volume != 0 || v.(*testVoice).live {
				t.Fatalf("%s leaked through pause or muted slider", name)
			}
		}
	}
}
