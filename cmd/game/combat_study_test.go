//go:build combatstudy

package main

import (
	"reflect"
	"testing"

	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/playtest"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/travellerframes"
	"arcanesteampunk/internal/tuning"
	"arcanesteampunk/spikes/02-combat"
)

// Exercise the live clocks without a window or an audio device.
func studyRig(t *testing.T) *attackStudy {
	t.Helper()
	tune, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	ground, err := level.Default()
	if err != nil {
		t.Fatal(err)
	}
	atlas, _, err := travellerframes.Load()
	if err != nil {
		t.Fatal(err)
	}
	impact, _ := atlas.Tag("Impact")
	return &attackStudy{game: &game{look: &traveller{atlas: atlas, scene: &sceneView{}}, sound: &gameSound{mix: &fieldMix{}}}, ground: ground, tune: tune, impact: impact}
}

// Five minutes at 60 Hz. Alternate directions, jump the ledges and mix
// fresh taps with held basics. This checks stability, not player fatigue.
func TestStudyLongHunt(t *testing.T) {
	a, b := studyRig(t), studyRig(t)
	a.effects = 100
	b.muted, b.original = true, true
	for move := range combat.Moves {
		a.resetRound(move, combat.Hunt)
		b.resetRound(move, combat.Hunt)
		casts, contacts, backs := 0, 0, 0
		for i := range 5 * 60 * sim.TicksPerSecond {
			c := sim.Command{Move: 1 - (i/480%2)*2, Jump: i%83 == 61, Skill: i%48 == 0, Attack: i%96 >= 24 && i%96 < 48}
			var full, quiet soundTick
			a.advance(c, &full)
			b.advance(c, &quiet)
			r := a.round
			if r.Cast.Dir != 0 && r.Cast.Tick == 0 {
				casts++
			}
			if r.World.AttackPhase() == sim.AttackImpact {
				contacts += len(r.World.Player.Swing.Hits)
			}
			contacts += len(r.Disc.Hits)
			if r.Disc.Returning {
				backs += len(r.Disc.Hits)
			}
			if quiet != (soundTick{}) || r.Cast != b.round.Cast || r.World.Player.HP != b.round.World.Player.HP || r.World.Player.MP != b.round.World.Player.MP {
				t.Fatal("presentation changed feedback", move, i)
			}
		}
		w := a.round.World
		if !reflect.DeepEqual(a.round, b.round) || casts == 0 || contacts == 0 || w.Kills == 0 || move == combat.Disc && backs == 0 {
			t.Fatalf("incomplete or divergent hunt for %s", move)
		}
		t.Logf("%s  %d casts, %d contacts including basic, %d on return, %d kills, %d hits taken", move, casts, contacts, backs, w.Kills, w.Hits)
	}
}

func TestStudyFeedback(t *testing.T) {
	g := studyRig(t)
	for move := range combat.Moves {
		for setup := range combat.Setups {
			g.resetRound(move, setup)
			if len(g.sparks) != 0 || g.trailSteps != 0 || g.round.Cast.Dir != 0 {
				t.Fatal("leftover feedback on reset")
			}
			r := g.round
			w := r.World
			for tick := range 180 {
				var sound soundTick
				g.advance(setup.Demo(tick), &sound)
				if tick == 0 && sound.cues[sleeve].id != swingSound {
					t.Fatal("missing acceptance cue", move, setup)
				}
				impact := w.AttackPhase() == sim.AttackImpact && w.Player.Swing.Hit
				hit := impact || len(r.Disc.Hits) > 0
				if (sound.cues[lead].id != noSound) != hit || (sound.cues[jacket].id != noSound) != (w.HitBy >= 0) {
					t.Fatalf("%s %s tick %d cues %+v, hit %v", move, setup, tick, sound.cues, hit)
				}
				if impact && len(g.look.anims[playtest.Expedition].Flashes()) != len(w.Player.Swing.Hits) {
					t.Fatal("one flash per target", move, setup, tick)
				}
				if move == combat.Disc {
					fresh := 0
					for _, s := range g.sparks {
						if s.age == 0 {
							fresh++
						}
					}
					if fresh != len(r.Disc.Hits) || (!r.Disc.Flying && g.trailSteps != 0) {
						t.Fatal("missing or stale disc feedback", setup, tick)
					}
					if r.Disc.Caught && w.HitBy < 0 && sound.cues[sleeve].id != pipeSound {
						t.Fatal("missing catch", setup, tick)
					}
				}
			}
			if len(g.sparks) != 0 {
				t.Fatal("spark did not expire", move, setup)
			}
		}
	}
}

func TestDiscWithSimultaneousBasic(t *testing.T) {
	g := studyRig(t)
	g.resetRound(combat.Disc, combat.Lineup)
	var sound soundTick
	for tick := range 31 {
		g.advance(sim.Command{Skill: tick == 0, Attack: tick == 22}, &sound)
	}
	r := g.round
	s := r.World.Player.Swing
	if !s.Hit || s.Skill != sim.NoSkill || len(r.Disc.Hits) != 1 || r.Cast.Hits != 5 || r.Cast.Back != 1 {
		t.Fatal("mixed skill and basic results", s, r.Disc.Hits, r.Cast)
	}
	if sound.cues[lead].id != smallHurt || sound.cues[answer].id != smallHurt || sound.cues[scuttle].id != noSound {
		t.Fatal("expected exactly two shell responses", sound.cues)
	}
}

func TestMutedStudyStillShowsHits(t *testing.T) {
	g := studyRig(t)
	g.muted = true
	for move := range combat.Moves {
		g.resetRound(move, combat.Lineup)
		for tick := range 10 {
			var sound soundTick
			g.advance(sim.Command{Skill: tick == 0}, &sound)
			if sound.live || sound.cues != (soundFrame{}) {
				t.Fatal("muted trial sent audio", move, tick)
			}
		}
		r := g.round
		if r.Cast.Hits == 0 || len(g.sparks)+len(g.look.anims[playtest.Expedition].Flashes()) != r.Cast.Hits {
			t.Fatal("expected hit sparks even at zero effects and sound", move, r.Cast)
		}
	}
}

func TestStudyConcealsEdgeResults(t *testing.T) {
	g := studyRig(t)
	for _, s := range []combat.Setup{combat.JustIn, combat.JustOut} {
		g.resetRound(combat.Palm, s)
		for tick := range 20 {
			g.advance(s.Demo(tick), &soundTick{})
		}
		g.hideResult = true
		if g.result() != "H   Show result" || g.setupName() == s.String() {
			t.Fatal("gave away the answer", g.result(), g.setupName())
		}
		g.hideResult = false
		if g.setupName() != s.String() || (g.result() == "Miss") != (s == combat.JustOut) {
			t.Fatal("wrong result", g.result(), g.setupName())
		}
	}
}
