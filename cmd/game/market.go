package main

import (
	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/scenestudy"
	"arcanesteampunk/internal/sim"
)

// The field and the atlas replay the studio's 6.4 second crossing from
// the same signal. The street behind the delivery keeps its own clock.
func (a *landscape) market(ps []scenestudy.Placement, cam, tick int, s *expedition.Session) {
	ms := max(tick, 0) * 1000 / sim.TicksPerSecond
	idle := (a.tick - a.hoistRest + scenestudy.AmbientTicks) % scenestudy.AmbientTicks
	for i, p := range ps {
		id := a.study.Scene.Layers[p.Layer].ID
		switch id {
		case "Tea lift":
			// A traveller can board while the previous delivery is still
			// in motion. Keep the two machines on independent clocks.
			ps[i].Y = s.TeaY() - 44
			ps[i].Frame = max(0, s.TeaTick()) / poseTicks
		case "NPC tea seller":
			ps[i].Frame = a.tick / poseTicks % 12
			if s.TeaTick() >= 0 {
				ps[i].Frame = s.TeaTick() / poseTicks
			}
		case "NPC Edda":
			ps[i].X += a.guide.shift
			// The hand comes down on pose 44, then releases the load.
			// Resume breathing while the next cart rolls into position.
			switch {
			case tick < 0 && a.speaker.near:
				ps[i].Frame = 56 + idle/poseTicks%8
			case tick < 0:
				ps[i].Frame = idle / poseTicks % 32
			case tick < 24*poseTicks:
				ps[i].Frame = 32 + tick/poseTicks
			default:
				ps[i].Frame = (tick/poseTicks - 24) % 32
			}
		case "Freight platform", "Apple cart", "NPC porter", "Next cart", "NPC next porter", "Next apples":
			ps[i] = a.study.PlaceLayer(p.Layer, cam, ms)
			if id == "NPC porter" || id == "NPC next porter" {
				if tick < 0 {
					ps[i].Frame = 16 + idle/3%16
				} else {
					ps[i].Frame %= 16
				}
			}
			if id == "Freight platform" && tick >= 24*poseTicks {
				ps[i].Frame = 0
			}
		case "Claw", "Apples":
			// Keep the charge alive above the waiting cart. On release,
			// the crate stays on board and the two plates rise clear.
			q := a.study.PlaceLayer(p.Layer, cam, ms)
			if tick < 0 {
				q.Frame = p.Frame
				q.Y += [...]int{0, -1, -2, -2, -2, -1, 0, 1, 2, 2, 2, 1}[idle/8%12]
			}
			ps[i] = q
		}
	}
}
