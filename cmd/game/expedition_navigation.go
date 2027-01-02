package main

import (
	"cmp"
	"fmt"
	"slices"

	"arcanesteampunk/internal/atlas"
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

func (h *fieldHUD) drawNavigation(b blockout, s *expedition.Session, n fieldNavigation) {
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
	if fonts.Fits(engineMetrics{}, line, 12, navigationWidth) {
		return 12
	}
	// The longest pair (Orchard and Reedbank) fits at 11 px.
	return 11
}

func navigation(s *expedition.Session, chart *atlas.Chart, focused int) fieldNavigation {
	if s.Dialogue != nil || s.World.Choice.Open {
		return fieldNavigation{s.Map.Name, "Journey paused", mint}
	}
	if s.Map.ID == "cabin" {
		return ferryNavigation(s)
	}

	if s.Map.Crossing() && s.DockingTicks() > 0 {
		return fieldNavigation{s.Map.Name, sailingCue(s), mint}
	}
	n := fieldNavigation{s.Map.Name, "", mint}
	goal := navigationGoal(s, focused)
	if goal != "" {
		n.title = goal
	}
	if exit, ok := s.AtExit(); ok {
		return fieldNavigation{n.title, "Up " + exitName(s, chart, exit, false), gold}
	}
	if s.AtTeaLift() {
		return fieldNavigation{s.Map.Name, "Up   Ride lift", gold}
	}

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
		n.cue = toward(s, chart)
		if s.GateClosed() && goal == "" {
			n.title = "Feeder shut"
		}
	case s.Map.ID == "reedbank" && s.Vein:
		n.cue = "Hidden vein found"
	case s.Map.Location != nil && s.Map.Location.Authored:
		n.cue = streetDirection(s, chart)
	case compactSigns(s.Map) || len(s.Exits()) > 2:
		n.cue = toward(s, chart)
	case goal != "":
		n.title, n.cue = s.Map.Name, goal
	case len(s.Map.Patrols) != 0:
		n.cue = "Hunt   " + s.Map.Patrols[0].Name
	}
	return n
}

// On a long street a single full name is more useful than two road codes.
// The action panel already names the speaker within talking distance.
func streetDirection(s *expedition.Session, chart *atlas.Chart) string {
	x := pixels(s.World.Player.X)
	distance := s.Map.Width + 1
	var cue string
	consider := func(at int, name string) {
		dx := at - x
		if d := max(dx, -dx); d < distance {
			distance = d
			cue = name
			if dx < 0 {
				cue = "← " + name
			} else if dx > 0 {
				cue = name + " →"
			}
		}
	}
	for _, e := range s.Exits() {
		consider(e.X, exitName(s, chart, e, false))
	}
	if s.Map.ID == expedition.Veyra && s.TeaTick() < 0 && s.World.Player.Y == s.Map.Floor*sim.Unit {
		consider(expedition.TeaX, "Tea lift")
	}
	if name, at, _, near := s.Speaker(); name != "" && !near {
		consider(at, name)
	}
	return cue
}

// A name on a contract identifies the goal, never the path to it. Only
// a published or travelled link can name the destination on a sign.
func exitName(s *expedition.Session, chart *atlas.Chart, e expedition.Exit, short bool) string {
	dest := chart.KnownDestination(s.Discovery, s.Map.ID, e.To)
	if dest == nil {
		if short {
			return atlas.ExitPosition(s, s.Map, e)
		}
		return atlas.ExitLabel(s, s.Map, e)
	}
	if s.Room(e.To).Location != nil {
		if short {
			return s.Room(e.To).Site.Code
		}
		if s.Room(e.To).Crossing() {
			return "Board ferry"
		}
		return e.Via
	}
	if e.To == "cabin" {
		if s.Map.ID == "landing" {
			if short {
				return "Ferry"
			}
			return "Sail to Caelbridge"
		}
		if short {
			return "Glasswater"
		}
		return "Sail to Glasswater"
	}
	if short && s.Map.ID != "station" {
		if e.To == "terminal" {
			return "Ferry"
		}
		return dest.Label
	}
	return s.Name(e.To)
}

// Choose neighbours in screen order without rearranging the route. Beyond
// either end of the row, put the nearer door first. Local retains them all.
func toward(s *expedition.Session, chart *atlas.Chart) string {
	var row [3]expedition.Exit
	exits := append(row[:0], s.Exits()...)
	if len(exits) == 0 {
		return ""
	}
	slices.SortFunc(exits, func(a, b expedition.Exit) int { return cmp.Compare(a.X, b.X) })
	x := s.World.Player.X
	cue := func(e expedition.Exit) string {
		name := exitName(s, chart, e, true)
		if x > e.X*sim.Unit {
			return "← " + name
		}
		return name + " →"
	}
	if len(exits) == 1 {
		return cue(exits[0])
	}
	i := slices.IndexFunc(exits, func(e expedition.Exit) bool { return e.X*sim.Unit >= x })
	switch i {
	case -1:
		n := len(exits)
		return cue(exits[n-1]) + "  " + cue(exits[n-2])
	case 0:
		return cue(exits[0]) + "  " + cue(exits[1])
	default:
		return cue(exits[i-1]) + "  " + cue(exits[i])
	}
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
	cue := ""
	if exits := s.Exits(); len(exits) != 0 {
		cue = "← Exit"
		if s.World.Player.X < exits[0].X*sim.Unit {
			cue = "Exit →"
		}
	}
	return fieldNavigation{"Docked at " + dest, cue, mint}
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
