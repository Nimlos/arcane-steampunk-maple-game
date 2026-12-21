package menu

import (
	"strings"
	"testing"

	"arcanesteampunk/internal/hud"
	"arcanesteampunk/internal/sim"
)

// Card 306's capture, through scenarios/restart-combat-choice.json: after a
// restart and a fresh level 1 the learned starter is bound to ZR + X in the
// live Skills tab at 640x360, the strip shows the assignment, only that
// chord uses the skill, and the binding is locked while it swings.
func TestLiveBindingScenario(t *testing.T) {
	replayLive = true
	defer func() { replayLive = false }()
	_, s := replayScenario(t, "restart-combat-choice")
	const zrX = 3
	for _, n := range []string{"bind-dialog-zr-x", "skills-bound-zr-x", "skills-bind-locked"} {
		if v := s[n]; !v.Menu.Open || v.Menu.Tab != 2 || v.Skills == nil {
			t.Fatalf("%s: open %t tab %d, want the live Skills tab (2)", n, v.Menu.Open, v.Menu.Tab)
		}
	}
	d := s["bind-dialog-zr-x"]
	if !d.Menu.Open || d.Menu.Modal == nil || d.Menu.Modal.Kind != ModalBind || d.Menu.Modal.Selected != zrX {
		t.Fatalf("bind-dialog-zr-x: %+v, want the bindings dialog on ZR + X", d.Menu.Modal)
	}
	if d.World.Progress.Skill == sim.NoSkill || d.World.Progress.Chord != 0 {
		t.Errorf("bind-dialog-zr-x: %+v, want a learned skill, still unbound", d.World.Progress)
	}
	b := s["skills-bound-zr-x"]
	if b.Menu.Modal != nil || b.World.ChordSkillSlot() != zrX || b.Skills == nil || b.Skills.Slots[zrX] == "" {
		t.Fatalf("skills-bound-zr-x: modal %+v progress %+v", b.Menu.Modal, b.World.Progress)
	}
	h := s["hud-bound-zr-x"]
	w := h.World
	if h.Menu.Open || hud.Build(&w).Skill.Button != "ZR+X" || !hud.Build(&w).Skill.Ready {
		t.Fatalf("hud-bound-zr-x: menu open %t, skill slot %+v", h.Menu.Open, hud.Build(&w).Skill)
	}
	if idle := s["wrong-chord-idle"]; idle.World.Player.Swing.Active || idle.World.Player.MP != idle.World.Body.MaxMP {
		t.Errorf("wrong-chord-idle: swing %+v MP %d, want ZR + Y to do nothing", idle.World.Player.Swing, idle.World.Player.MP)
	}
	c := s["chord-swing"].World
	if !c.Player.Swing.Active || c.Player.Swing.Skill != c.Progress.Skill || c.Player.MP != c.Body.MaxMP-c.SkillBody(c.Progress.Skill).MPCost {
		t.Fatalf("chord-swing: swing %+v MP %d, want one use of the skill", c.Player.Swing, c.Player.MP)
	}
	l := s["skills-bind-locked"]
	if !l.Menu.Open || l.Skills == nil || l.World.BindLocked() == nil {
		t.Fatalf("skills-bind-locked: open %t skills %v locked %v", l.Menu.Open, l.Skills != nil, l.World.BindLocked())
	}
	if l.Menu.Modal != nil {
		t.Errorf("skills-bind-locked: a dialog opened over the lock: %+v", l.Menu.Modal)
	}
	if !strings.Contains(l.World.BindLocked().Error(), "swinging") {
		t.Errorf("lock %v", l.World.BindLocked())
	}
}
