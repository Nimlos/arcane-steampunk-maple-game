package expedition

import (
	"encoding/json/v2"
	"fmt"

	"arcanesteampunk/data"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/tuning"
)

// FernPools is accessible only in the traversal playtest.
const FernPools = "fern-pools"

// HuntSite locates a traversal playtest on the continental chart. Its
// temporary passage is independent of the planned settlement connections.
type HuntSite struct {
	Label  string `json:"label"`
	Region string `json:"region"`
	Code   string `json:"code"`
	Point  [2]int `json:"point"`
	Title  string `json:"title"`
}

func HuntSites() (map[string]HuntSite, error) {
	b, err := data.FS.ReadFile("routes/hunts/index.json")
	if err != nil {
		return nil, err
	}
	var sites map[string]HuntSite
	if err := json.Unmarshal(b, &sites, json.RejectUnknownMembers(true)); err != nil {
		return nil, err
	}
	return sites, nil
}

func NewFernPools(t tuning.Tuning) (*Session, error) {
	return newPassage(t, FernPools, "routes/fern-pools.json", HuntSite{
		Region: "N08", Code: "H3", Point: [2]int{592, 481}, Title: "Pools in the ferns",
	})
}

// NewHunt loads just the selected study alongside the eight ordinary rooms.
func NewHunt(t tuning.Tuning, slug string) (*Session, error) {
	sites, err := HuntSites()
	if err != nil {
		return nil, err
	}
	site, ok := sites[slug]
	if !ok {
		return nil, fmt.Errorf("unknown ARCANE_EXPEDITION %q", slug)
	}
	return newPassage(t, slug, "routes/hunts/"+slug+".json", site)
}

func newPassage(t tuning.Tuning, id, file string, site HuntSite) (*Session, error) {
	r, err := loadRoute(data.FS, t)
	if err != nil {
		return nil, err
	}
	ground, err := loadRoom(data.FS, file, id, t)
	if err != nil {
		return nil, err
	}
	ground.Site = &site
	via := site.Code + " test"
	if id == FernPools {
		via = "Fern pools test"
	} else {
		ground.Name = site.Label
		ground.Exits = append(ground.Exits, Exit{X: 48, To: "landing", At: 384, Via: "Test passage"})
	}
	r.rooms = append(r.rooms, ground)
	r.byID[id] = ground
	landing := r.byID["landing"]
	landing.Exits = append(landing.Exits, Exit{X: 432, To: id, At: ground.Spawn[0], Via: via})
	if err := r.checkLinks(); err != nil {
		return nil, err
	}
	return r.newSession(t, id, sim.NoSkill)
}
