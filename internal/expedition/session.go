package expedition

import (
	"fmt"

	"arcanesteampunk/data"
	"arcanesteampunk/internal/quest"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/tuning"
	"arcanesteampunk/internal/view"
)

const (
	CountdownTicks = 3 * sim.TicksPerSecond
	ArrivalTick    = CountdownTicks + 10*sim.TicksPerSecond
)

// Session advances one room at a time. Inactive hunts retain all their
// local state, including respawn clocks. The traveller moves between them.
type Session struct {
	Map   *Map
	World *sim.World
	Discovery
	Quests   *quest.Journal
	Dialogue *Dialogue

	// Origin is the departure shore while aboard. Elapsed saturates at docking.
	Origin                  string
	Elapsed                 int
	sailingClock, departure int

	route        []*Map
	maps         map[string]*Map
	worlds       map[string]*sim.World
	prev, hidden sim.Command
	start        string
	practice     string
	skill        sim.Skill
	gateClosed   bool
	hoistTicks   int // remaining in the local practice signal
	tea          teaLift
}

func New(t tuning.Tuning) (*Session, error) {
	return newSession(t, "", sim.NoSkill)
}

// NewTerminal starts at the quay. Boarding and the return trip use the
// normal station route and keep its initial level and equipment.
func NewTerminal(t tuning.Tuning) (*Session, error) {
	return newSession(t, "terminal", sim.NoSkill)
}

// NewLanding starts a fresh practice run at the pier with the first
// report already filed. It leaves combat progress and all patrols fresh.
func NewLanding(t tuning.Tuning) (*Session, error) {
	return newSession(t, "landing", sim.NoSkill)
}

// NewCurrent starts at Glasswater Landing after the two basket reports.
// Combat progress and patrols are fresh, as in NewLanding.
func NewCurrent(t tuning.Tuning) (*Session, error) {
	return newSession(t, "current", sim.NoSkill)
}

// NewReedbank skips the voyage and starts before the first Dewclaw.
// The traveller still earns the first skill by hunting.
func NewReedbank(t tuning.Tuning) (*Session, error) {
	return newSession(t, "reedbank", sim.NoSkill)
}

// NewOrchard starts a separate practice run with Sweep already learned.
func NewOrchard(t tuning.Tuning) (*Session, error) {
	return newSession(t, "orchard", sim.Sweep)
}

// NewSluice starts a separate practice run with Heavy Strike already learned.
func NewSluice(t tuning.Tuning) (*Session, error) {
	return newSession(t, "sluice", sim.HeavyStrike)
}

func newSession(t tuning.Tuning, practice string, skill sim.Skill) (*Session, error) {
	r, err := loadRoute(data.FS, t)
	if err != nil {
		return nil, err
	}
	return r.newSession(t, practice, skill)
}

// Only practice starts can grant a skill or file reports in advance.
// A normal start at Landing is still a fresh expedition.
func (r *route) newSession(t tuning.Tuning, practice string, skill sim.Skill) (*Session, error) {
	start := r.start
	if practice != "" {
		start = practice
		if practice == "current" {
			start = "landing"
		}
		if r.byID[start] == nil || start == "cabin" {
			return nil, fmt.Errorf("%s: invalid practice start %q for %s", routeFile, start, practice)
		}
	}
	s := &Session{start: start, practice: practice, skill: skill, route: r.rooms, maps: r.byID}
	s.reset(t)
	return s, nil
}

func (s *Session) reset(t tuning.Tuning) {
	s.worlds = make(map[string]*sim.World, len(s.maps))
	for id, m := range s.maps {
		s.worlds[id] = sim.New(t, m.Level)
	}
	room := s.start
	s.Map, s.World = s.maps[room], s.worlds[room]
	s.Discovery = Discovery{Visited: map[string]bool{room: true}, crossings: make(map[[2]string]bool)}
	s.Quests = quest.New([]quest.Quest{firstContract, orchardContract, sluiceContract})
	s.gateClosed = false
	s.hoistTicks = 0
	s.tea = teaLift{}
	s.Dialogue, s.hidden = nil, sim.Command{}
	s.discoverRegion()
	if s.practice == "landing" || s.practice == "current" {
		s.Quests.Discover(firstContract.Region)
		_ = s.Quests.Accept(ContractID)
		_ = s.Quests.Advance(ContractID, firstContract.Goal)
		s.fileReport(ContractID)
		if s.practice == "current" {
			_ = s.Quests.Accept(OrchardContractID)
			for i := range orchardContract.Checklist {
				_ = s.Quests.Check(OrchardContractID, i)
			}
			s.fileReport(OrchardContractID)
		}
	}
	if s.skill != sim.NoSkill {
		s.World.Progress = sim.Progress{Level: 1, XP: s.World.Progression.Level1XP, Skill: s.skill, AttributePoints: sim.Level1AttributePoints}
	}
	s.Origin, s.Elapsed = "", 0
	s.sailingClock, s.departure = 0, 0
}

// Route returns the loaded area definitions in manifest order for read-only use.
func (s *Session) Route() []*Map { return s.route }

// Room looks up a read-only area definition by ID, or returns nil if absent.
func (s *Session) Room(id string) *Map { return s.maps[id] }

func (s *Session) Name(id string) string { return s.Room(id).Name }

func (s *Session) hoistDuration() int {
	switch s.Map.ID {
	case Keelward:
		return 2 * sim.TicksPerSecond
	case Veyra:
		return 384 // 6.4 seconds until the next cart is in position
	}
	return 0
}

// HoistTick starts at zero on confirmation and returns -1 while idle.
// The crew, machinery and sound follow the same clock in the current room.
func (s *Session) HoistTick() int {
	if s.hoistTicks == 0 {
		return -1
	}
	return s.hoistDuration() - s.hoistTicks
}

// CameraX rounds once before projecting everything into the same view.
func (s *Session) CameraX() int {
	x := (s.World.Player.X + sim.Unit/2) / sim.Unit
	return min(max(0, x-view.WorldWidth/2), s.Map.Width-view.WorldWidth)
}

// WindowX moves only the landscape visible through the saloon windows.
// Elapsed stops at docking, so the view holds even if the player stays.
func (s *Session) WindowX() int {
	const duration = ArrivalTick - CountdownTicks
	travel := max(0, s.Elapsed-CountdownTicks)
	offset := (view.WorldWidth*travel + duration/2) / duration
	if s.Origin == "landing" {
		return view.WorldWidth - offset
	}
	return offset
}

// The single cabin door cannot reopen on the departure side.
func (s *Session) openExits() []Exit {
	if s.Map.Crossing() {
		if s.DockingTicks() > 0 {
			return nil
		}
		for i, e := range s.Map.Exits {
			if e.To != s.Origin {
				return s.Map.Exits[i : i+1]
			}
		}
		return nil
	}
	if s.Map.ID != "cabin" {
		return s.Map.Exits
	}
	if s.Elapsed >= ArrivalTick {
		for i, e := range s.Map.Exits {
			if e.From == s.Origin {
				return s.Map.Exits[i : i+1]
			}
		}
	}
	return nil
}

// Exits supplies the same set of visible entrances to signs and minimaps.
// Ordinary rooms need no copy. Never remove hidden doors from the route.
func (s *Session) Exits() []Exit {
	exits := s.openExits()
	for i, e := range exits {
		if s.VisibleExit(s.Map.ID, e) {
			continue
		}
		visible := exits[:i:i]
		for _, other := range exits[i+1:] {
			if s.VisibleExit(s.Map.ID, other) {
				visible = append(visible, other)
			}
		}
		return visible
	}
	return exits
}

func (s *Session) AtExit() (Exit, bool) {
	return s.atExit(s.Exits())
}

// atExit tests exact foot coordinates. Rounding to display pixels would
// allow travel a fraction of a pixel outside the boarding plate.
func (s *Session) atExit(exits []Exit) (Exit, bool) {
	p := s.World.Player
	if p.Grounded && p.Knockback == 0 && p.Y == s.Map.Floor*sim.Unit && !s.World.Choice.Open {
		for _, e := range exits {
			if p.X >= (e.X-ExitHalfWidth)*sim.Unit && p.X <= (e.X+ExitHalfWidth)*sim.Unit {
				return e, true
			}
		}
	}
	return Exit{}, false
}

func (s *Session) enter(id string, x int, held sim.Command) {
	s.Origin, s.Elapsed = "", 0
	s.hoistTicks = 0
	s.tea = teaLift{}
	if s.maps[id].Crossing() {
		s.Origin = s.Map.ID
		s.departure = s.DepartureTicks()
	} else if id == "cabin" {
		s.Origin = s.Map.ID
	}
	dst := s.worlds[id]
	s.Map = s.maps[id]
	dst.Arrive(s.World, x, s.Map.Floor, held)
	s.World = dst
	s.Visited[id] = true
	s.discoverRegion()
}

// Step receives the command after menu and reconnect filtering. A transfer
// consumes the source tick. The next command is the first in the new room.
func (s *Session) Step(c sim.Command) {
	w := s.World
	c = s.hidden.FilterHeld(c)
	prev := s.prev
	s.prev = c
	if s.talk(c, prev) {
		return
	}
	up := c.Up && !prev.Up
	board := up && !c.Jump && !c.Restart && s.AtTeaLift()
	before, eligible := s.atExit(s.openExits())
	choosing, defeats, falls := w.Choice.Open, w.Defeats, w.Respawns
	held := c
	if len(s.Map.Patrols) == 0 {
		c.Attack, c.Skill, c.Face = false, false, sim.FaceNone
	}
	// Between floors the lift has no tile underfoot. Give the usual jump
	// impulse before Step so normal movement handles the entire arc.
	jumpOff := s.tea.rider && c.Jump && !prev.Jump
	if jumpOff {
		w.Player.VY = -w.Body.JumpSpeed
	}
	w.Step(c)
	s.creditHunt()
	switch {
	case w.Restarted:
		s.reset(w.Tuning())
		// Arrive carries held buttons across a reset. Keep the fresh
		// run's initial skill loadout instead of the previous world's.
		start := s.World.Progress
		s.World.Arrive(w, s.Map.Spawn[0], s.Map.Floor, held)
		s.World.Progress = start
		return
	case choosing || w.Choice.Open:
		if jumpOff {
			w.Player.VY = 0
		}
		return
	case w.Defeats != defeats:
		s.enter("plaza", 320, held)
		return
	}
	s.sailingClock = (s.sailingClock + 1) % SailingInterval
	if s.hoistTicks > 0 {
		s.hoistTicks--
	}
	if s.Map.Crossing() && s.DockingTicks() > 0 || s.Map.ID == "cabin" && s.Elapsed < ArrivalTick {
		s.Elapsed++
	}
	if w.Respawns != falls {
		return
	}
	s.stepTea(board, jumpOff)
	p := w.Player
	if s.Map.ID == "reedbank" && p.Grounded && p.Y == 128*sim.Unit && p.X >= 1184*sim.Unit && p.X < 1248*sim.Unit {
		s.Vein = true
	}
	if up && eligible && !c.Jump && w.HitBy < 0 {
		if (before.To == "cabin" || s.maps[before.To].Crossing()) && !s.StationDiscovered(s.Map.ID) {
			return
		}
		if after, ok := s.atExit(s.openExits()); ok && after == before {
			s.crossings[[2]string{s.Map.ID, before.To}] = true
			s.enter(before.To, before.At, held)
		}
	}
}
