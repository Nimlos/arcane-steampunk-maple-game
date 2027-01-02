package expedition

import "arcanesteampunk/internal/sim"

const (
	TeaX         = 960 // centre of both serving hatches in Veyra
	teaHalfWidth = 20
	teaStreet    = 256
	teaHatch     = 128
	teaTravel    = 96
	teaCycle     = 2*teaTravel + sim.TicksPerSecond
)

type teaLift struct {
	remaining int
	rider     bool
}

// TeaTick is zero on boarding and -1 between trips.
func (s *Session) TeaTick() int {
	if s.tea.remaining == 0 {
		return -1
	}
	return teaCycle - s.tea.remaining
}

// TeaY gives the deck height in pixels for both the rider and the scenery.
// Ease both ends with 3t² - 2t³, rounding once to the nearest pixel.
func (s *Session) TeaY() int {
	const n = teaTravel
	const scale = n * n * n
	t := max(0, min(s.TeaTick(), n, s.tea.remaining))
	return teaStreet - ((teaStreet-teaHatch)*t*t*(3*n-2*t)+scale/2)/scale
}

func onTeaDeck(x int) bool {
	return x >= (TeaX-teaHalfWidth)*sim.Unit && x <= (TeaX+teaHalfWidth)*sim.Unit
}

// AtTeaLift reports whether a fresh Up can board at the lower hatch.
func (s *Session) AtTeaLift() bool {
	if s.Map.ID != Veyra || s.tea.remaining != 0 || s.Dialogue != nil || s.World.Choice.Open {
		return false
	}
	p := &s.World.Player
	return p.Grounded && p.Knockback == 0 && p.Y == teaStreet*sim.Unit && onTeaDeck(p.X)
}

// Follow the deck only while riding up. The static shelf takes over on
// arrival. Stepping off or jumping leaves the lift to finish its trip.
func (s *Session) stepTea(board, jump bool) {
	if s.tea.remaining == 0 {
		if board && s.AtTeaLift() {
			s.tea = teaLift{remaining: teaCycle, rider: true}
		}
		return
	}
	s.tea.remaining--
	if !s.tea.rider {
		return
	}
	p := &s.World.Player
	if jump || !onTeaDeck(p.X) {
		s.tea.rider = false
		return
	}
	p.Y, p.VY, p.Grounded = s.TeaY()*sim.Unit, 0, true
	s.tea.rider = s.TeaTick() < teaTravel
}
