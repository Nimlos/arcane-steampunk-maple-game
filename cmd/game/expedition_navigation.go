package main

import (
	"fmt"

	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/quest"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/uiparts/fonts"
)

// The left console gap holds the current destination or objective and one
// local cue. Only an action available at the Traveller's feet gets an Up cue.
type fieldNavigation struct {
	title, cue string
	accent     int
}

const navigationWidth = 122

func (h *fieldHUD) drawNavigation(b blockout, s *expedition.Session, focused int) {
	n := navigation(s, focused)
	b.label(157, 318, navigationSize(n.title), ivory, n.title)
	b.label(157, 335, navigationSize(n.cue), n.accent, n.cue)
	if s.Map.ID == "cabin" && s.Elapsed >= expedition.CountdownTicks && s.Elapsed < expedition.ArrivalTick {
		const width = 110
		b.rect(102, 343, width, 2, slate)
		b.rect(102, 343, width*(s.Elapsed-expedition.CountdownTicks)/(expedition.ArrivalTick-expedition.CountdownTicks), 2, mint)
	}
}

func navigationSize(line string) int {
	if fonts.Fits(engineMetrics{}, line, 13, navigationWidth) {
		return 13
	}
	return 12
}

func navigation(s *expedition.Session, focused int) fieldNavigation {
	if s.Dialogue != nil || s.World.Choice.Open {
		return fieldNavigation{s.Map.Name, "Journey paused", mint}
	}
	if s.Map.ID == "cabin" {
		return ferryNavigation(s)
	}

	n := fieldNavigation{s.Map.Name, "", mint}
	goal := navigationGoal(s, focused)
	if goal != "" {
		n.title = goal
	}
	if exit, ok := s.AtExit(); ok {
		dest := s.Name(exit.To)
		if exit.To == "cabin" {
			dest = "Sail to Glasswater"
			if s.Map.ID == "landing" {
				dest = "Sail to Caelbridge"
			}
		}
		return fieldNavigation{n.title, "Up " + dest, gold}
	}

	switch s.Map.ID {
	case "station":
		n.cue = toward(s, "Founders’ Plaza", "")
	case "plaza":
		n.cue = toward(s, "Station", "Ferry")
	case "terminal":
		n.cue = toward(s, "Plaza", "Glasswater")
	case "landing":
		n.cue = toward(s, "Ferry", "Reedbank")
	default:
		if _, _, _, near := s.Core(); near {
			return fieldNavigation{s.Map.Name, "Up   Inspect fruit", gold}
		}
		_, _, target, near := s.SluiceTarget()
		switch {
		case near && target == "Watch":
			return fieldNavigation{s.Map.Name, "Up   Watch current", gold}
		case near && target == "Gate":
			return fieldNavigation{s.Map.Name, "Up   Gate wheel", gold}
		case s.Map.ID == "sluice" && pixels(s.World.Player.X) >= s.Map.Width-160:
			if target == "Watch" {
				return fieldNavigation{s.Map.Name, "← Climb the ledges", mint}
			}
			if target == "Gate" {
				wheel := "Gate wheel →"
				if s.World.Player.X > expedition.GateWheelX*sim.Unit {
					wheel = "← Gate wheel"
				}
				return fieldNavigation{s.Map.Name, wheel, mint}
			}
			if len(s.Exits()) > 0 {
				n.cue = "← Return to orchard"
			}
			if s.GateClosed() && goal == "" {
				n.title = "Feeder shut"
			}
		case s.Map.ID == "reedbank" && s.Vein:
			n.cue = "Hidden vein found"
		case goal != "":
			n.title, n.cue = s.Map.Name, goal
		case len(s.Map.Patrols) != 0:
			n.cue = "Hunt   " + s.Map.Patrols[0].Name
		}
	}
	return n
}

// A player can pass either door. When both are on the same side, list
// the nearest one first and point both arrows in the direction of travel.
func toward(s *expedition.Session, left, right string) string {
	x, exits := s.World.Player.X, s.Exits()
	if len(exits) == 0 {
		return ""
	}
	if len(exits) == 1 {
		if right != "" && exits[0] != s.Map.Exits[0] {
			left = right
		}
		if x > exits[0].X*sim.Unit {
			return "← " + left
		}
		return left + " →"
	}
	if x < exits[0].X*sim.Unit {
		return left + " →  " + right + " →"
	}
	if x > exits[1].X*sim.Unit {
		return "← " + right + "  ← " + left
	}
	return "← " + left + "  " + right + " →"
}

func ferryNavigation(s *expedition.Session) fieldNavigation {
	dest := "Glasswater"
	if s.Origin == "landing" {
		dest = "Caelbridge"
	}
	seconds := func(end int) int { return (end - s.Elapsed + sim.TicksPerSecond - 1) / sim.TicksPerSecond }
	switch {
	case s.Elapsed < expedition.CountdownTicks:
		return fieldNavigation{"To " + dest, fmt.Sprintf("Departure in %d s", seconds(expedition.CountdownTicks)), mint}
	case s.Elapsed < expedition.ArrivalTick:
		return fieldNavigation{"To " + dest, fmt.Sprintf("Docking in %d s", seconds(expedition.ArrivalTick)), mint}
	}
	if _, ok := s.AtExit(); ok {
		return fieldNavigation{"Docked", "Up   " + dest, gold}
	}
	return fieldNavigation{"Docked at " + dest, toward(s, "Exit", ""), mint}
}

// Name the destination before giving local instructions so the Traveller
// can distinguish the watch ledge in Hollow Sluice from the Reedbank shelves.
func navigationGoal(s *expedition.Session, focused int) string {
	if focused < 0 || focused >= quest.Slots {
		return ""
	}
	j := s.Quests
	id := j.Tracker()[focused]
	switch {
	case id == "" || s.Hidden(contractTarget(j, id)):
		return ""
	case j.Ready(id):
		return "Report at the pier"
	case id == expedition.ContractID:
		if s.Map.ID != "reedbank" {
			return "Dewclaw · Reedbank"
		}
		return "Hunt a Dewclaw"
	case id == expedition.OrchardContractID:
		if s.Map.ID != "orchard" {
			return "Find Bellfruit Orchard"
		}
		if j.Checked(id, 0) {
			return "Hunt a dormouse"
		}
		if j.Checked(id, 1) {
			return "Inspect bitten core"
		}
		return "Core and dormouse"
	case id == expedition.SluiceContractID:
		if s.Map.ID != "sluice" {
			return "Reach Hollow Sluice"
		}
		if j.Checked(id, 0) {
			return "Gate at far arch"
		}
		return "Climb both ledges"
	}
	return ""
}
