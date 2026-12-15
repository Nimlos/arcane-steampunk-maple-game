package hud

import (
	"reflect"
	"testing"
)

// TestContactClipScenarioRestartsBetweenRuns replays
// scenarios/contact-clip.json, which holds card 74's three clipped jumps in
// one run, with a held restart between them: neutral input, then steering
// left, then right after the impact. Each run starts from the restart as from
// a fresh game, so up to the contact the three runs match tick for tick, and
// only the steering after it tells them apart.
func TestContactClipScenarioRestartsBetweenRuns(t *testing.T) {
	_, shots := replay(t, "contact-clip")
	for _, name := range []string{"before-contact", "contact"} {
		n := shots["neutral-"+name]
		for _, run := range []string{"left", "right"} {
			s := shots[run+"-"+name]
			if !reflect.DeepEqual(s.World.Player, n.World.Player) || !reflect.DeepEqual(s.World.Monsters, n.World.Monsters) || !reflect.DeepEqual(s.Frame, n.Frame) {
				t.Errorf("%s-%s differs from neutral-%s: player %+v, want %+v", run, name, name, s.World.Player, n.World.Player)
			}
		}
	}
	before, contact := shots["neutral-before-contact"].World.Player, shots["neutral-contact"].World.Player
	if contact.HP >= before.HP {
		t.Errorf("contact: HP %d, want less than %d", contact.HP, before.HP)
	}
	x := func(run string) int { return shots[run+"-settled"].World.Player.X }
	if !(x("left") < x("neutral") && x("neutral") < x("right")) {
		t.Errorf("settled x: left %d, neutral %d, right %d; want the landing shifted toward the input", x("left"), x("neutral"), x("right"))
	}
	for _, run := range []string{"neutral", "left", "right"} {
		if hp := shots[run+"-settled"].World.Player.HP; hp != contact.HP {
			t.Errorf("%s-settled: HP %d, want the one contact's %d", run, hp, contact.HP)
		}
	}
}
