package menu_test

import (
	"encoding/json"
	"fmt"
	"os"
	"reflect"
	"slices"
	"strings"
	"testing"

	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/menu"
	"arcanesteampunk/internal/menu/settings"
	"arcanesteampunk/internal/playtest"
	"arcanesteampunk/internal/replay"
	"arcanesteampunk/internal/travellerframes"
	"arcanesteampunk/internal/travellerview"
	"arcanesteampunk/internal/tuning"
)

// side is the direction a snapshot's name says the cast faces.
func side(name string) int {
	if strings.Contains(name, "-left-") {
		return -1
	}
	return 1
}

// held returns the inputs that are down on each tick of the scenario steps.
func held(t *testing.T, b []byte) []map[string]bool {
	t.Helper()
	var sc struct {
		Steps []struct {
			Advance        int
			Press, Release string
		}
	}
	if err := json.Unmarshal(b, &sc); err != nil {
		t.Fatal(err)
	}
	var ticks []map[string]bool
	down := map[string]bool{}
	for _, s := range sc.Steps {
		if s.Press != "" {
			down[s.Press] = true
		}
		delete(down, s.Release)
		for range s.Advance {
			now := map[string]bool{}
			for k := range down {
				now[k] = true
			}
			ticks = append(ticks, now)
		}
	}
	return ticks
}

// Replay matched hits and misses facing both ways at 100%, 30% and zero: the
// card 259 scenarios show the overlay's tick at every level, from the same
// room state, with the intensity applied through the Settings tab.
func TestCard259ScenariosAreMatched(t *testing.T) {
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	m, err := level.Default()
	if err != nil {
		t.Fatal(err)
	}
	atlas, _, err := travellerframes.Load()
	if err != nil {
		t.Fatal(err)
	}
	for _, skill := range []string{"heavy", "palm"} {
		b, err := os.ReadFile("../../scenarios/card-259-" + skill + ".json")
		if err != nil {
			t.Fatal(err)
		}
		script, err := replay.Parse(b)
		if err != nil {
			t.Fatal(err)
		}
		session := playtest.New(tu, m)
		router := menu.NewRouter(menu.New(menu.Fixture()))
		router.Menu.Settings = nil
		var anim *travellerview.Anim
		snaps := map[int]string{}
		for name, n := range script.Snapshots {
			if strings.HasPrefix(name, skill+"-") { // others belong to other cards
				snaps[n] = name
			}
		}
		type shot struct {
			World, Effect any
		}
		shots := map[string]shot{}
		prev := map[string]bool{}
		want, checked := "", 0
		// cmd/game starts on the grey box; each V press moves to the next
		// of its three looks, and only the two others draw the overlay.
		look := 0
		for i, down := range held(t, b) {
			buttons := menu.Buttons{
				Toggle: down["gamepad:Back"] && !prev["gamepad:Back"], PrevTab: down["gamepad:LB"],
				Left: down["gamepad:Left"], Right: down["gamepad:Right"],
				Confirm: down["gamepad:A"], Device: settings.Controller,
			}
			cmd, play := router.Route(script.Commands[i], buttons, true)
			if play && down["key:V"] && !prev["key:V"] {
				look = (look + 1) % 3
			}
			if play && down["key:Digit3"] && !prev["key:Digit3"] {
				session.Current = playtest.Arena
				anim = travellerview.New(atlas, session.World())
			} else if play {
				session.Step(cmd)
				if anim != nil {
					anim.Observe(session.World(), cmd)
				}
			}
			prev = down
			if sw := session.World().Player.Swing; play && want != "" && sw.Active && sw.Resolved {
				if sw.Hit != strings.Contains(want, "-hit-") || sw.Dir != side(want) {
					t.Errorf("%s: swing %+v", want, sw)
				}
				want = ""
				checked++
			}
			name, ok := snaps[i+1]
			if !ok {
				continue
			}
			if look == 0 {
				t.Errorf("%s: grey box view, which draws no overlay", name)
			}
			w := session.World()
			parts := strings.Split(name, "-") // skill, hit or miss, side, level
			sw := w.Player.Swing
			e, pose := anim.Effect()
			if got := fmt.Sprint(router.Menu.SelfEffects()); got != parts[3] {
				t.Errorf("%s: live intensity %s", name, got)
			}
			if e == nil || !sw.Active || sw.Dir != side(name) {
				t.Errorf("%s: overlay %v, swing %+v", name, e != nil, sw)
			}
			// A Heavy Strike miss clears its overlay on impact, so its
			// frame is taken during the charge and resolves afterwards.
			if sw.Resolved {
				if sw.Hit != (parts[1] == "hit") {
					t.Errorf("%s: swing %+v", name, sw)
				}
				checked++
			} else {
				want = name
			}
			snapped := *w
			snapped.Monsters = slices.Clone(w.Monsters)
			fx := &travellerframes.Heavy
			if skill == "palm" {
				fx = &travellerframes.Palm
			}
			if e != fx {
				t.Errorf("%s: not the %s overlay", name, skill)
			}
			shots[name] = shot{snapped, []any{e, pose, anim.Frame(), anim.Flashes()}}
		}
		if len(shots) != 12 || checked != 12 {
			t.Errorf("%s: %d snapshots and %d outcomes, want 12", skill, len(shots), checked)
		}
		for _, kind := range []string{"miss-left", "miss-right", "hit-right", "hit-left"} {
			base := shots[skill+"-"+kind+"-100"]
			for _, lv := range []string{"30", "0"} {
				if !reflect.DeepEqual(base, shots[skill+"-"+kind+"-"+lv]) {
					t.Errorf("%s-%s: %s%% isn't the same state as 100%%", skill, kind, lv)
				}
			}
		}
	}
}
