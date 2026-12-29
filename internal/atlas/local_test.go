package atlas

import (
	"testing"

	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/tuning"
)

func TestLocalDiscovery(t *testing.T) {
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	s, err := expedition.NewLanding(tu)
	if err != nil {
		t.Fatal(err)
	}
	s.Room("reedbank").Exits[0].Secret = true
	c, err := Load(s.Route())
	if err != nil {
		t.Fatal(err)
	}
	page := func(offset int) *Local { return c.Browse(s.Discovery, s.Map.ID, "reedbank", offset).Local(s, "") }
	l := page(0)
	if page(1) != nil || l.Points[1].Kind != NPC || l.Points[4].Name != "East exit" || l.Points[4].Preview != nil || l.Points[4].Follow {
		t.Fatal("contract revealed local route or lost steward")
	}
	s.World.Player.X = 592 * sim.Unit
	s.Step(sim.Command{Up: true})
	l = page(0)
	if l.Count() != 4 || l.Points[0].Name != "Grotto" || l.Points[3].Preview != nil {
		t.Fatalf("secret entrance or vein exposed: %+v", l)
	}
	s.World.Player.X = 1216 * sim.Unit
	s.World.Player.Y = 128 * sim.Unit
	s.Step(sim.Command{})
	if !s.Vein || page(0).Points[1].Label() != "Hidden vein" {
		t.Fatal("missing discovery")
	}
	s.World.Player.X = 48 * sim.Unit
	s.World.Player.Y = s.Map.Floor * sim.Unit
	s.Step(sim.Command{Up: true})
	l = page(1)
	if s.Map.ID != "landing" || l.Count() != 6 || !l.Points[0].Follow || l.Points[0].Preview.ID != "landing" {
		t.Fatal("missing discovered secret exit on remote map")
	}
	s.Visited["orchard"] = true
	if page(1).Points[5].Preview != nil {
		t.Fatal("two visits do not chart an unused connection")
	}
}
