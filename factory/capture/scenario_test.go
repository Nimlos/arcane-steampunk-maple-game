package main

import (
	"fmt"
	"strings"
	"testing"

	"github.com/hajimehoshi/ebiten/v2"
)

// specExample is the scenario from the design doc's "Scenarios" section, verbatim.
const specExample = `{
  "card": 21,
  "criterion": "Tap and hold give the same jump arc",
  "screen": [640, 360],
  "steps": [
    {"advance": 30},
    {"press": "gamepad:A"},
    {"advance": 1},
    {"release": "gamepad:A"},
    {"advance": 20},
    {"snapshot": "tap-peak"}
  ]
}`

func TestParseScenarioAcceptsTheSpecExample(t *testing.T) {
	s, err := ParseScenario([]byte(specExample))
	if err != nil {
		t.Fatalf("ParseScenario: %v", err)
	}
	if s.Card != 21 || s.Criterion != "Tap and hold give the same jump arc" {
		t.Errorf("card, criterion = %d, %q", s.Card, s.Criterion)
	}
	if s.Screen != [2]int{640, 360} {
		t.Errorf("screen = %v, want [640 360]", s.Screen)
	}
	want := []Step{
		{Advance: 30},
		{Press: "gamepad:A"},
		{Advance: 1},
		{Release: "gamepad:A"},
		{Advance: 20},
		{Snapshot: "tap-peak"},
	}
	if len(s.Steps) != len(want) {
		t.Fatalf("got %d steps, want %d: %+v", len(s.Steps), len(want), s.Steps)
	}
	for i := range want {
		if s.Steps[i].Stick != nil || s.Steps[i] != want[i] {
			t.Errorf("step %d = %+v, want %+v", i, s.Steps[i], want[i])
		}
	}
}

func TestParseScenarioAcceptsKeysAndSticks(t *testing.T) {
	s, err := ParseScenario([]byte(`{"screen":[320,180],"steps":[
		{"press":"key:Space"},
		{"stick":{"stick":"left","x":1,"y":-0.5}},
		{"advance":3600},
		{"release":"key:ArrowRight"},
		{"snapshot":"end-2"}]}`))
	if err != nil {
		t.Fatalf("ParseScenario: %v", err)
	}
	st := s.Steps[1].Stick
	if st == nil || *st != (Stick{Stick: "left", X: 1, Y: -0.5}) {
		t.Errorf("stick step = %+v", st)
	}
}

func TestParseScenarioRejects(t *testing.T) {
	scenario := func(steps string) string {
		return `{"screen":[640,360],"steps":[` + steps + `]}`
	}
	cases := []struct {
		name, json, want string
	}{
		{"no snapshot", scenario(`{"advance":1}`), "no snapshot"},
		{"two actions", scenario(`{"advance":1,"snapshot":"a"}`), "exactly one action"},
		{"no action", scenario(`{},{"snapshot":"a"}`), "exactly one action"},
		{"unknown button", scenario(`{"press":"gamepad:Z"},{"snapshot":"a"}`), "unknown gamepad button"},
		{"unknown key", scenario(`{"press":"key:NotAKey"},{"snapshot":"a"}`), "unknown key"},
		{"unknown input kind", scenario(`{"release":"mouse:Left"},{"snapshot":"a"}`), "unknown input"},
		{"too many ticks", scenario(`{"advance":3600},{"advance":1},{"snapshot":"a"}`), "more than 3600 ticks"},
		{"huge advance", scenario(`{"advance":9223372036854775807},{"advance":9223372036854775807},{"snapshot":"a"}`), "more than 3600 ticks"},
		{"zero advance", scenario(`{"advance":0},{"snapshot":"a"}`), "at least 1"},
		{"duplicate snapshot", scenario(`{"snapshot":"a"},{"snapshot":"a"}`), "duplicate snapshot"},
		{"path in snapshot", scenario(`{"snapshot":"../x"}`), "snapshot name"},
		{"upper case snapshot", scenario(`{"snapshot":"Peak"}`), "snapshot name"},
		{"unknown field", scenario(`{"wait":3},{"snapshot":"a"}`), "unknown field"},
		{"unknown top-level field", `{"screen":[640,360],"fps":60,"steps":[{"snapshot":"a"}]}`, "unknown field"},
		{"not JSON", `not json`, "invalid"},
		{"trailing data", scenario(`{"snapshot":"a"}`) + `{}`, "invalid"},
		{"no screen", `{"steps":[{"snapshot":"a"}]}`, "screen"},
		{"zero screen", `{"screen":[0,360],"steps":[{"snapshot":"a"}]}`, "screen"},
		{"short screen", `{"screen":[640],"steps":[{"snapshot":"a"}]}`, "screen"},
		{"long screen", `{"screen":[640,360,1],"steps":[{"snapshot":"a"}]}`, "screen"},
		{"unknown stick", scenario(`{"stick":{"stick":"middle","x":0,"y":0}},{"snapshot":"a"}`), "stick"},
		{"too many snapshots", scenario(manySnapshots(maxSnapshots + 1)), "more than 24 snapshots"},
		{"stick out of range", scenario(`{"stick":{"stick":"left","x":1.5,"y":0}},{"snapshot":"a"}`), "stick"},
	}
	for _, c := range cases {
		t.Run(c.name, func(t *testing.T) {
			_, err := ParseScenario([]byte(c.json))
			if err == nil {
				t.Fatalf("ParseScenario(%s) = nil error, want one containing %q", c.json, c.want)
			}
			if !strings.Contains(err.Error(), c.want) {
				t.Errorf("error = %q, want it to contain %q", err, c.want)
			}
			if strings.Contains(err.Error(), "\n") {
				t.Errorf("error %q spans several lines; the host prints it as one", err)
			}
		})
	}
}

// manySnapshots returns n snapshot steps named s1 to sn, comma-separated.
func manySnapshots(n int) string {
	steps := make([]string, n)
	for i := range steps {
		steps[i] = fmt.Sprintf(`{"snapshot":"s%d"}`, i+1)
	}
	return strings.Join(steps, ",")
}

func TestParseScenarioAcceptsTheMostSnapshots(t *testing.T) {
	if _, err := ParseScenario([]byte(`{"screen":[640,360],"steps":[` + manySnapshots(maxSnapshots) + `]}`)); err != nil {
		t.Fatalf("ParseScenario with %d snapshots: %v", maxSnapshots, err)
	}
}

func TestGuestEnvIsOnlyTheGivenListAndTheEndpoint(t *testing.T) {
	t.Setenv("HOST_ONLY_SECRET", "x")
	got := guestEnv([]string{"HOME=/judge/home", "TMPDIR=/judge/tmp"}, "unix:///s", "")
	want := []string{"HOME=/judge/home", "TMPDIR=/judge/tmp", "EBITENGINE_VM_ENDPOINT=unix:///s"}
	if strings.Join(got, "\n") != strings.Join(want, "\n") {
		t.Errorf("guestEnv = %q, want %q", got, want)
	}
}

func TestScenarioRoute(t *testing.T) {
	env := []string{"ARCANE_EXPEDITION=pump", "LC_ALL=C"}
	for _, route := range []string{"caelbridge", "pump", ""} {
		data := specExample
		if route != "" {
			data = strings.Replace(data, "{", fmt.Sprintf(`{"route":%q,`, route), 1)
		}
		sc, err := ParseScenario([]byte(data))
		if err != nil || sc.Route != route {
			t.Fatalf("route %q: parsed %q, err %v", route, sc.Route, err)
		}
		got := strings.Join(guestEnv(env, "unix:///s", sc.Route), " ")
		want := "ARCANE_EXPEDITION=pump LC_ALL=C"
		if route != "" {
			want = "LC_ALL=C ARCANE_EXPEDITION=" + route
		}
		if got != want+" EBITENGINE_VM_ENDPOINT=unix:///s" {
			t.Errorf("route %q: unexpected environment %q", route, got)
		}
	}
	for _, bad := range []string{`null`, `""`, `"unknown"`, `"pump=1"`, `true`, `[]`} {
		data := strings.Replace(specExample, "{", `{"route":`+bad+",", 1)
		if _, err := ParseScenario([]byte(data)); err == nil || !strings.Contains(err.Error(), "route") {
			t.Errorf("route %s: got %v", bad, err)
		}
	}
}

func TestEnvFlagNeedsKeyEqualsValue(t *testing.T) {
	var e envList
	if err := e.Set("HOME=/x"); err != nil {
		t.Fatalf("Set(HOME=/x): %v", err)
	}
	if err := e.Set("HOME"); err == nil {
		t.Error("Set(HOME) = nil error, want one")
	}
	if e.String() != "HOME=/x" {
		t.Errorf("String() = %q", e.String())
	}
}

func TestParseInputMapsGamepadA(t *testing.T) {
	in, err := parseInput("gamepad:A")
	if err != nil {
		t.Fatalf("parseInput: %v", err)
	}
	if !in.isPad || in.button != ebiten.StandardGamepadButtonRightBottom {
		t.Errorf("gamepad:A = %+v, want StandardGamepadButtonRightBottom", in)
	}
}

func TestParseInputMapsEveryGamepadButton(t *testing.T) {
	want := map[string]ebiten.StandardGamepadButton{
		"A":     ebiten.StandardGamepadButtonRightBottom,
		"B":     ebiten.StandardGamepadButtonRightRight,
		"X":     ebiten.StandardGamepadButtonRightLeft,
		"Y":     ebiten.StandardGamepadButtonRightTop,
		"LB":    ebiten.StandardGamepadButtonFrontTopLeft,
		"RB":    ebiten.StandardGamepadButtonFrontTopRight,
		"LT":    ebiten.StandardGamepadButtonFrontBottomLeft,
		"RT":    ebiten.StandardGamepadButtonFrontBottomRight,
		"Back":  ebiten.StandardGamepadButtonCenterLeft,
		"Start": ebiten.StandardGamepadButtonCenterRight,
		"Up":    ebiten.StandardGamepadButtonLeftTop,
		"Down":  ebiten.StandardGamepadButtonLeftBottom,
		"Left":  ebiten.StandardGamepadButtonLeftLeft,
		"Right": ebiten.StandardGamepadButtonLeftRight,
	}
	for name, button := range want {
		in, err := parseInput("gamepad:" + name)
		if err != nil || !in.isPad || in.button != button {
			t.Errorf("gamepad:%s = %+v, %v; want button %d", name, in, err, button)
		}
	}
	if len(gamepadButtons) != len(want) {
		t.Errorf("gamepadButtons has %d entries, want %d", len(gamepadButtons), len(want))
	}
}

func TestParseInputMapsKeys(t *testing.T) {
	for name, key := range map[string]ebiten.Key{
		"key:Space":      ebiten.KeySpace,
		"key:ArrowRight": ebiten.KeyArrowRight,
		"key:A":          ebiten.KeyA,
	} {
		in, err := parseInput(name)
		if err != nil || in.isPad || in.key != key {
			t.Errorf("%s = %+v, %v; want key %v", name, in, err, key)
		}
	}
}

func TestPadStartsWithEveryMappedButtonReleasedAndSticksCentered(t *testing.T) {
	p := newPad()
	st := p.state()
	if len(st) != 1 || st[0].ID != 0 {
		t.Fatalf("state = %+v, want one gamepad with ID 0", st)
	}
	for _, b := range gamepadButtons {
		s, ok := st[0].StandardButtons[b]
		if !ok || s.Pressed || s.Value != 0 {
			t.Errorf("button %d = %+v, present %v; want present and released", b, s, ok)
		}
	}
	for a := ebiten.StandardGamepadAxis(0); a <= ebiten.StandardGamepadAxisMax; a++ {
		v, ok := st[0].StandardAxes[a]
		if !ok || v != 0 {
			t.Errorf("axis %d = %v, present %v; want present at 0", a, v, ok)
		}
	}
}

func TestPadPressReleaseAndStick(t *testing.T) {
	p := newPad()
	p.setButton(ebiten.StandardGamepadButtonRightBottom, true)
	p.setStick(Stick{Stick: "right", X: 0.25, Y: -1})
	st := p.state()[0]
	if b := st.StandardButtons[ebiten.StandardGamepadButtonRightBottom]; !b.Pressed || b.Value != 1 {
		t.Errorf("A after press = %+v, want pressed with value 1", b)
	}
	if x, y := st.StandardAxes[ebiten.StandardGamepadAxisRightStickHorizontal], st.StandardAxes[ebiten.StandardGamepadAxisRightStickVertical]; x != 0.25 || y != -1 {
		t.Errorf("right stick = %v, %v; want 0.25, -1", x, y)
	}
	if x := st.StandardAxes[ebiten.StandardGamepadAxisLeftStickHorizontal]; x != 0 {
		t.Errorf("left stick moved to %v", x)
	}
	p.setButton(ebiten.StandardGamepadButtonRightBottom, false)
	if b := p.state()[0].StandardButtons[ebiten.StandardGamepadButtonRightBottom]; b.Pressed || b.Value != 0 {
		t.Errorf("A after release = %+v, want released", b)
	}
}

// Error messages name the step, so a scenario author can find the bad line.
func TestParseScenarioErrorsNameTheStep(t *testing.T) {
	_, err := ParseScenario([]byte(`{"screen":[640,360],"steps":[{"advance":1},{"press":"gamepad:Z"},{"snapshot":"a"}]}`))
	if err == nil || !strings.Contains(err.Error(), fmt.Sprintf("step %d", 2)) {
		t.Errorf("error = %v, want it to name step 2", err)
	}
}
