package main

import (
	"fmt"
	"strings"
	"testing"

	"arcanesteampunk/internal/combathud"
	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/hud"
	"arcanesteampunk/internal/menu/settings"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/tuning"
	"arcanesteampunk/internal/uiparts/fonts"
)

func checkedActions(t *testing.T, h *fieldHUD, s *expedition.Session, tracker bool) fieldActions {
	t.Helper()
	a := h.actionLayout(s, hud.BuildAt(s.World, s.CameraX(), 0), tracker)
	for _, line := range []string{a.title, a.detail} {
		if !fonts.Fits(engineMetrics{}, line, 12, 122) {
			t.Errorf("action line %q needs %.1f px", line, (engineMetrics{}).Advance(line, 12))
		}
	}
	for _, k := range a.keys {
		if !fonts.Fits(engineMetrics{}, k.caption, 10, 24) {
			t.Errorf("%q overflows the square well caption", k.caption)
		}
	}
	return a
}

func TestFieldActionLayers(t *testing.T) {
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	tu.Skills.HeavyStrike.MPCost, tu.Skills.Sweep.MPCost = 16, 11
	for _, start := range []func(tuning.Tuning) (*expedition.Session, error){expedition.NewOrchard, expedition.NewSluice} {
		s, err := start(tu)
		if err != nil {
			t.Fatal(err)
		}
		w, h := s.World, fieldHUD{}
		sk := w.Progress.Skill
		cost := w.SkillBody(sk).MPCost
		name := "Palm Wave"
		if sk == sim.HeavyStrike {
			name = "Heavy Strike"
		}
		plain := checkedActions(t, &h, s, true)
		if plain.icon != fieldSkill(w, sk).icon || plain.socket != sim.FaceTop || plain.skillKey != "L" || plain.left != "J" ||
			plain.keys[1].key != "Space" || !plain.journal || !strings.Contains(plain.title, name) ||
			!strings.Contains(plain.title, fmt.Sprint(cost, " MP")) {
			t.Fatalf("wrong keyboard actions for %s: %+v", sk, plain)
		}
		layers := []sim.Command{{}, {ZL: true}, {ZR: true}, {ZL: true, ZR: true}}
		for _, cmd := range layers[1:] {
			h.controls(cmd, settings.Controller)
			if a := checkedActions(t, &h, s, true); a.socket != sim.FaceNone || a.detail != "Release triggers" {
				t.Fatalf("plain skill appears on unbound trigger layer: %+v", a)
			}
		}
		h.controls(sim.Command{}, settings.Controller)
		if a := checkedActions(t, &h, s, true); a.skillKey != "Y" || a.detail != "Y  READY" {
			t.Fatalf("plain skill missing on trigger release: %+v", a)
		}
		for slot := range sim.ChordSlots {
			if err := w.Bind(sk, slot); err != nil {
				t.Fatal(err)
			}
			for i, cmd := range layers {
				h.controls(cmd, settings.Controller)
				a := checkedActions(t, &h, s, true)
				if a.keys[1].key != "A" || a.layer != combathud.Layer(i).String() ||
					!strings.Contains(a.detail, hud.ChordLabel(slot)) {
					t.Fatalf("bad prompts for %s, slot %d, layer %d: %+v", sk, slot, i, a)
				}
				if i == 0 || i == 1+slot/3 {
					mp := w.Player.MP
					w.Player.MP = cost - 1
					short := checkedActions(t, &h, s, true)
					w.Player.MP = mp
					if !strings.HasSuffix(short.detail, "Low MP") || short.title != plain.title || short.socket != a.socket {
						t.Fatalf("low MP changed the assignment or cost: %+v", short)
					}
				}
				if i == 0 {
					if a.socket != sim.FaceTop || a.skillKey != "Y" || a.left != "X" || !a.journal ||
						strings.ReplaceAll(a.detail, " ", "") != "Y/"+hud.ChordLabel(slot)+"READY" {
						t.Fatalf("main controls lost after binding: %+v", a)
					}
					continue
				}
				var want sim.Face
				if i == 1+slot/3 {
					want = []sim.Face{sim.FaceTop, sim.FaceLeft, sim.FaceRight}[slot%3]
					if a.detail != hud.ChordLabel(slot)+"  READY" {
						t.Errorf("missing active chord: %+v", a)
					}
				} else if a.detail != "Bound to "+hud.ChordLabel(slot) {
					t.Errorf("unavailable chord looks playable: %+v", a)
				}
				if a.socket != want || a.left != "" || a.journal {
					t.Fatalf("layer %d slot %d: want only face %d, got %+v", i, slot, want, a)
				}
				if want != sim.FaceNone && a.skillKey != []string{"X", "Y", "A"}[slot%3] {
					t.Errorf("wrong face for slot %d: %+v", slot, a)
				}
			}
			h.controls(sim.Command{}, settings.Keyboard)
			if a := checkedActions(t, &h, s, true); a.skillKey != "L" || a.detail != "L  READY" {
				t.Fatalf("keyboard lost L after binding: %+v", a)
			}
		}
		h.controls(sim.Command{}, nil)
		w.Player.MP = cost - 1
		short := checkedActions(t, &h, s, false)
		if short.detail != "L  Low MP" || short.journal || short.title != plain.title {
			t.Errorf("insufficient MP or hidden tracker: %+v", short)
		}
		w.Player.ManaTicks = w.Body.MPRecoveryTicks - 1
		if a := checkedActions(t, &h, s, false); !strings.HasSuffix(a.detail, "READY") {
			t.Errorf("next tick restores MP: %+v", a)
		}
		w.Player.MP, w.Player.ManaTicks = 2*cost, 0
		s.Step(sim.Command{Skill: true})
		if a := checkedActions(t, &h, s, false); w.Player.MP != cost || !strings.HasSuffix(a.detail, "WAIT") {
			t.Errorf("skill recovery: %+v", a)
		}
	}
}

func TestFieldActionCostWidth(t *testing.T) {
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	s, err := expedition.NewSluice(tu)
	if err != nil {
		t.Fatal(err)
	}
	w, h := s.World, fieldHUD{}
	if err := w.Bind(sim.HeavyStrike, sim.ChordSlots-1); err != nil {
		t.Fatal(err)
	}
	for _, amount := range []int{8, 16, 100, 1000, 12345, 98999, 99999, 100000, 1000000} {
		w.Skills.HeavyStrike.MPCost = amount
		w.Player.MP = 0
		want := fmt.Sprintf("%d MP", amount)
		if amount > 99999 {
			want = "99999+ MP"
		}
		for _, key := range []string{"L", "Y/ZL+ZR+A"} {
			h.pad = key != "L"
			a := checkedActions(t, &h, s, false)
			if !strings.HasSuffix(a.title, want) || strings.ReplaceAll(a.detail, " ", "") != key+"LowMP" {
				t.Errorf("cost %d or binding %s lost: %+v", amount, key, a)
			}
		}
	}
}

func TestFieldActionOfferRequiresGiver(t *testing.T) {
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	maps, err := expedition.Load()
	if err != nil {
		t.Fatal(err)
	}
	for _, m := range maps {
		s, err := expedition.New(tu)
		if err != nil {
			t.Fatal(err)
		}
		s.Map = m
		name, x, y, _ := s.Speaker()
		if name == "" {
			continue
		}
		s.World.Player.X, s.World.Player.Y, s.World.Player.Grounded = x*sim.Unit, y*sim.Unit, true
		s.Step(sim.Command{Attack: true})
		if s.Dialogue == nil {
			t.Fatalf("no dialogue in %s", m.ID)
		}
		h := fieldHUD{}
		expect := func(title, detail string) {
			t.Helper()
			a := checkedActions(t, &h, s, false)
			if a.title != title || a.detail != detail {
				t.Fatalf("in %s want %q / %q, got %q / %q", m.ID, title, detail, a.title, a.detail)
			}
		}
		if m.ID == "plaza" {
			expect("A Clean Cut", "Available")
		} else {
			expect(name, "Enter   Continue")
			h.pad = true
			expect(name, "A   Continue")
		}
		if err := s.Quests.Accept(expedition.ContractID); err != nil {
			t.Fatal(err)
		}
		expect("A Clean Cut", "Active")
		if err := s.Quests.Advance(expedition.ContractID, 1); err != nil {
			t.Fatal(err)
		}
		expect("A Clean Cut", "Ready to report")
		if err := s.Quests.Report(expedition.ContractID); err != nil {
			t.Fatal(err)
		}
		expect("A Clean Cut", "Completed")
	}
}

func TestFieldActionFerryDoor(t *testing.T) {
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	s, err := expedition.NewTerminal(tu)
	if err != nil {
		t.Fatal(err)
	}
	h := fieldHUD{pad: true}
	s.World.Player.X = s.Exits()[1].X * sim.Unit
	s.Step(sim.Command{})
	if a := checkedActions(t, &h, s, false); a.keys[2].key != "↑" {
		t.Fatal("terminal door hidden")
	}
	s.Step(sim.Command{Up: true})
	if a := checkedActions(t, &h, s, false); s.Map.ID != "cabin" || a.keys[2].key != "" {
		t.Fatal("door still offered while sailing")
	}
	for range expedition.ArrivalTick {
		s.Step(sim.Command{})
	}
	if a := checkedActions(t, &h, s, false); a.keys[2].key != "↑" {
		t.Fatal("door missing after arrival")
	}
}

func TestFieldActionsFollowContext(t *testing.T) {
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	h := fieldHUD{}
	s, err := expedition.New(tu)
	if err != nil {
		t.Fatal(err)
	}
	if a := checkedActions(t, &h, s, false); a.socket != sim.FaceNone || a.left != "" || a.journal || a.keys[3].key != "Tab" {
		t.Fatalf("unexpected action at the train: %+v", a)
	}
	_, x, _, _ := s.Speaker()
	s.World.Player.X = x * sim.Unit
	s.Step(sim.Command{})
	if a := checkedActions(t, &h, s, false); a.left != "J" || !a.talk {
		t.Fatalf("missing speaker action: %+v", a)
	}
	s.Step(sim.Command{Attack: true})
	if a := checkedActions(t, &h, s, true); a.journal || a.left != "" || a.keys[1].key == "Space" || a.keys[3].key != "Esc" {
		t.Fatalf("dialogue lets through gameplay: %+v", a)
	}
	s, err = expedition.NewReedbank(tu)
	if err != nil {
		t.Fatal(err)
	}
	h.controls(sim.Command{}, settings.Controller)
	if a := checkedActions(t, &h, s, false); a.point || a.socket != sim.FaceNone || a.left != "X" {
		t.Fatalf("initial hunt: %+v", a)
	}
	w := s.World
	w.Progress = sim.Progress{Level: 1, XP: w.Progression.Level1XP, SkillPoints: 1}
	if a := checkedActions(t, &h, s, false); !a.point || !strings.Contains(a.detail, "Start") {
		t.Fatalf("unspent point: %+v", a)
	}
	s.Step(sim.Command{Menu: true})
	if a := checkedActions(t, &h, s, true); a.point || a.journal || a.keys[2].key != "A" || a.keys[3].key != "B" || a.left != "" {
		t.Fatalf("choice lets through gameplay: %+v", a)
	}
}
