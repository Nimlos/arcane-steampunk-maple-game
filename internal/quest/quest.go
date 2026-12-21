// Package quest is the Quest Journal's logic: quests grouped by region, the
// three-slot HUD tracker, and abandonment. It never imports Ebitengine and
// reads no device or clock. The quests are sample data for the UI, not new
// gameplay rules.
package quest

import (
	"errors"
	"fmt"
	"sort"
)

// Slots is the number of numbered HUD tracker positions.
const Slots = 3

// Status is where a quest stands.
type Status int

// The statuses, in the order the journal lists them.
const (
	Active Status = iota
	Available
	Completed
)

// String is the category name the journal shows.
func (s Status) String() string { return [...]string{"Active", "Available", "Completed"}[s] }

// Quest is one quest's fixed description.
type Quest struct {
	ID, Title, Region string
	// Giver is the NPC who gives the quest, and Location a general place.
	Giver, Location  string
	Story, Objective string
	// Goal is the progress needed to finish.
	Goal   int
	Reward string
	// Secret quests stay hidden from Available until Found.
	Secret bool
}

// Errors the journal returns.
var (
	ErrUnknown    = errors.New("unknown quest")
	ErrNotActive  = errors.New("quest is not active")
	ErrSlot       = errors.New("no such tracker slot")
	ErrNotOffered = errors.New("quest is not offered")
)

type state struct {
	status   Status
	progress int
	found    bool
	// abandoned is set from Abandon until the quest is accepted again.
	abandoned bool
}

// Journal is the character's quest state.
type Journal struct {
	quests     []Quest
	st         map[string]*state
	discovered map[string]bool
	// slots holds the quest ID in each tracker position, or "". A position
	// keeps its number when others empty, so numbers never shift.
	slots [Slots]string
	// springSeen is set once the expedition's spring arrival was counted.
	springSeen bool
}

// New returns a journal over quests, all Available, with no region
// discovered and no secret quest found.
func New(quests []Quest) *Journal {
	j := &Journal{quests: quests, st: map[string]*state{}, discovered: map[string]bool{}}
	for _, q := range quests {
		j.st[q.ID] = &state{status: Available}
	}
	return j
}

// Discover marks a region as discovered.
func (j *Journal) Discover(region string) { j.discovered[region] = true }

// Find marks a secret quest as found.
func (j *Journal) Find(id string) {
	if s := j.st[id]; s != nil {
		s.found = true
	}
}

// Quest returns the quest's description.
func (j *Journal) Quest(id string) (Quest, bool) {
	for _, q := range j.quests {
		if q.ID == id {
			return q, true
		}
	}
	return Quest{}, false
}

// Status returns the quest's status.
func (j *Journal) Status(id string) Status { return j.st[id].status }

// Progress returns the quest's progress.
func (j *Journal) Progress(id string) int { return j.st[id].progress }

// offered reports whether the Available list may show q: its region is
// discovered and it is not a secret that is still hidden.
func (j *Journal) offered(q Quest) bool {
	return j.discovered[q.Region] && (!q.Secret || j.st[q.ID].found)
}

// Accept starts an offered quest.
func (j *Journal) Accept(id string) error {
	q, ok := j.Quest(id)
	if !ok {
		return ErrUnknown
	}
	s := j.st[id]
	if s.status != Available || !j.offered(q) {
		return ErrNotOffered
	}
	s.status, s.abandoned = Active, false
	return nil
}

// Advance adds n progress to an active quest, completing it at its goal.
// A completed quest leaves the tracker.
func (j *Journal) Advance(id string, n int) error {
	q, ok := j.Quest(id)
	if !ok {
		return ErrUnknown
	}
	s := j.st[id]
	if s.status != Active {
		return ErrNotActive
	}
	s.progress = min(s.progress+n, q.Goal)
	if s.progress >= q.Goal {
		s.status = Completed
		if sl := j.Slot(id); sl >= 0 {
			j.slots[sl] = ""
		}
	}
	return nil
}

// Entry is one journal line.
type Entry struct {
	ID    string
	Quest Quest
}

// Group is one region's entries.
type Group struct {
	Region  string
	Entries []Entry
}

// Groups lists the entries with status st grouped by region, regions in
// name order and quests in their given order. Available shows only offered
// quests, so undiscovered regions and hidden stories never appear.
func (j *Journal) Groups(st Status) []Group {
	by := map[string][]Entry{}
	for _, q := range j.quests {
		s := j.st[q.ID]
		if s.status != st || (st == Available && !j.offered(q)) {
			continue
		}
		by[q.Region] = append(by[q.Region], Entry{q.ID, q})
	}
	regions := make([]string, 0, len(by))
	for r := range by {
		regions = append(regions, r)
	}
	sort.Strings(regions)
	out := make([]Group, len(regions))
	for i, r := range regions {
		out[i] = Group{r, by[r]}
	}
	return out
}

// Flat returns Groups(st) as one list in display order.
func (j *Journal) Flat(st Status) []Entry {
	var out []Entry
	for _, g := range j.Groups(st) {
		out = append(out, g.Entries...)
	}
	return out
}

// Detail returns the lines the detail pane shows for a quest.
func (j *Journal) Detail(id string) []string {
	q, _ := j.Quest(id)
	s := j.st[id]
	switch s.status {
	case Available:
		return []string{q.Region, "Giver: " + q.Giver, "Where: " + q.Location, "Meet them to hear the request."}
	case Completed:
		return []string{q.Region, "Outcome: " + q.Story, "Rewards: " + q.Reward}
	}
	d := []string{q.Region, q.Story, "Objective: " + q.Objective, fmt.Sprintf("Progress: %d/%d", s.progress, q.Goal), "Rewards: " + q.Reward}
	if sl := j.Slot(id); sl >= 0 {
		d = append(d, fmt.Sprintf("Tracked in slot %d", sl+1))
	}
	return d
}

// Slot returns the zero-based tracker position holding id, or -1.
func (j *Journal) Slot(id string) int {
	for i, s := range j.slots {
		if s == id {
			return i
		}
	}
	return -1
}

// Tracker returns the three HUD slots: each quest ID, or "" when empty.
func (j *Journal) Tracker() [Slots]string { return j.slots }

// TrackerLine is one HUD slot's model.
type TrackerLine struct {
	Number         int
	ID, Title      string
	Progress, Goal int
}

// TrackerModel returns the HUD's three numbered slots. An empty slot has an
// empty ID.
func (j *Journal) TrackerModel() [Slots]TrackerLine {
	var out [Slots]TrackerLine
	for i, id := range j.slots {
		out[i].Number = i + 1
		if id == "" {
			continue
		}
		q, _ := j.Quest(id)
		out[i].ID, out[i].Title, out[i].Progress, out[i].Goal = id, q.Title, j.st[id].progress, q.Goal
	}
	return out
}

// Track puts an active quest into slot (zero-based). It replaces whatever
// the slot held, which stays active with its progress. A quest holds one
// slot, so it leaves its old one.
func (j *Journal) Track(id string, slot int) error {
	if slot < 0 || slot >= Slots {
		return ErrSlot
	}
	if _, ok := j.Quest(id); !ok {
		return ErrUnknown
	}
	if j.st[id].status != Active {
		return ErrNotActive
	}
	if old := j.Slot(id); old >= 0 {
		j.slots[old] = ""
	}
	j.slots[slot] = id
	return nil
}

// Untrack empties a slot. The quest keeps its progress.
func (j *Journal) Untrack(slot int) error {
	if slot < 0 || slot >= Slots {
		return ErrSlot
	}
	j.slots[slot] = ""
	return nil
}

// Warning returns the lines the abandon dialog shows: the reset, the
// affected tracker slot and where to restart.
func (j *Journal) Warning(id string) []string {
	q, _ := j.Quest(id)
	out := []string{fmt.Sprintf("Progress %d/%d resets to 0.", j.st[id].progress, q.Goal)}
	if sl := j.Slot(id); sl >= 0 {
		out = append(out, fmt.Sprintf("Tracker slot %d is cleared.", sl+1))
	}
	return append(out, "Restart with "+q.Giver+".")
}

// Abandon resets an active quest and returns it to Available, clearing only
// its own tracker slot. keep is the default: when true nothing changes.
func (j *Journal) Abandon(id string, keep bool) error {
	if _, ok := j.Quest(id); !ok {
		return ErrUnknown
	}
	s := j.st[id]
	if s.status != Active {
		return ErrNotActive
	}
	if keep {
		return nil
	}
	if sl := j.Slot(id); sl >= 0 {
		j.slots[sl] = ""
	}
	s.status, s.progress, s.abandoned = Available, 0, true
	return nil
}

// Abandoned reports whether the quest was abandoned and not yet restarted.
func (j *Journal) Abandoned(id string) bool { s := j.st[id]; return s != nil && s.abandoned }

// ReviewSample is Sample with four of its quests under way and none tracked,
// enough to fill the tracker and then replace a position.
func ReviewSample() *Journal {
	const long = "The Ferryfolk's Long-Delayed Lantern Delivery Errand"
	j := sample(Quest{ID: "lamps", Title: long, Region: "Glasswater", Giver: "Mistress Wren Ashcombe",
		Location: "The far landing below the pumps", Story: "The lamps reached the landing.", Objective: "Deliver lamps", Goal: 1, Reward: "Survey lens"})
	_ = j.Accept("lamps")
	_ = j.Advance("lamps", 1)
	_ = j.Untrack(0)
	_ = j.Accept("lantern")
	_ = j.Accept("ferry")
	_ = j.Advance("survey", 2)
	_ = j.Advance("ferry", 1)
	return j
}

// Sample returns the UI's sample quests: three regions, one undiscovered,
// a secret story, and a run of completed errands for the long list.
func Sample() *Journal { return sample() }

// sample is Sample with more quests after its own.
func sample(more ...Quest) *Journal {
	qs := []Quest{
		{ID: "pump", Title: "The Pumping Station", Region: "Caelbridge", Giver: "Foreman Odel", Location: "Lower yard",
			Story: "Restore the pressure.", Objective: "Repair valves", Goal: 3, Reward: "40 coin"},
		{ID: "survey", Title: "Reedbank Survey", Region: "Glasswater", Giver: "Surveyor Mira", Location: "Reedbank Trail",
			Story: "Chart the reeds.", Objective: "Chart markers", Goal: 5, Reward: "Survey lens"},
		{ID: "ferry", Title: "Koi Ferry Fare", Region: "Glasswater", Giver: "Ferryman Tobe", Location: "Landing dock",
			Story: "Carry the post.", Objective: "Deliver parcels", Goal: 2, Reward: "Ferry token"},
		{ID: "lantern", Title: "Lantern Keeper's Request", Region: "Caelbridge", Giver: "Keeper Ansel", Location: "Market square",
			Story: "Relight the lamps.", Objective: "Light lamps", Goal: 4, Reward: "Lamp oil"},
		{ID: "vein", Title: "The Hidden Vein", Region: "Caelbridge", Giver: "Unknown", Location: "Unknown",
			Story: "A secret.", Objective: "Find it", Goal: 1, Reward: "Rare ore", Secret: true},
		{ID: "deep", Title: "Deepworks Rumour", Region: "Undercity", Giver: "Digger Pell", Location: "Foundry stair",
			Story: "Follow the noise.", Objective: "Listen", Goal: 1, Reward: "Ember"},
	}
	for i := 1; i <= 18; i++ {
		qs = append(qs, Quest{ID: fmt.Sprintf("errand%02d", i), Title: fmt.Sprintf("Completed errand %02d", i), Region: "Caelbridge",
			Giver: "Clerk Wick", Location: "Market square", Story: "Reward collected.", Objective: "Done", Goal: 1, Reward: "5 coin"})
	}
	j := New(append(qs, more...))
	j.Discover("Caelbridge")
	j.Discover("Glasswater")
	for _, id := range []string{"pump", "survey"} {
		_ = j.Accept(id)
	}
	for i := 1; i <= 18; i++ {
		id := fmt.Sprintf("errand%02d", i)
		_ = j.Accept(id)
		_ = j.Advance(id, 1)
	}
	_ = j.Advance("pump", 1)
	_ = j.Track("pump", 0)
	return j
}
