package expedition

import (
	"arcanesteampunk/data"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/tuning"
)

// FernPools is accessible only in the traversal playtest.
const FernPools = "fern-pools"

// NewFernPools attaches a temporary two-way passage to a fresh copy of the
// expedition. The production route and the proposed forest exits stay separate.
func NewFernPools(t tuning.Tuning) (*Session, error) {
	r, err := loadRoute(data.FS, t)
	if err != nil {
		return nil, err
	}
	ground, err := loadRoom(data.FS, "routes/fern-pools.json", FernPools, t)
	if err != nil {
		return nil, err
	}
	r.rooms = append(r.rooms, ground)
	r.byID[FernPools] = ground
	landing := r.byID["landing"]
	landing.Exits = append(landing.Exits, Exit{X: 432, To: FernPools, At: ground.Spawn[0], Via: "Fern pools test"})
	if err := r.checkLinks(); err != nil {
		return nil, err
	}
	return r.newSession(t, FernPools, sim.NoSkill)
}
