package expedition

import (
	"arcanesteampunk/internal/quest"
	"arcanesteampunk/internal/sim"
)

// ContractID identifies the first Commission contract throughout this trip.
const ContractID = "a-clean-cut"

// Keelward is the city under the suspended dry dock.
const Keelward = "city-n03"

const (
	captain = "Captain Iven"
	edda    = "Edda Wren"
	// Veyra's level freight deck is also part of the public street.
	Veyra      = "city-n07"
	DeckStartX = 1664
	DeckEndX   = 2304
)

var firstContract = quest.Quest{
	ID: ContractID, Title: "A Clean Cut", Region: "Caelbridge",
	Giver: "Commission clerk", Location: "Founders’ Plaza",
	Story:     "A bellfruit basket arrived with its strap cut. Could a Dewclaw have done it?",
	Objective: "Hunt a Dewclaw on Reedbank Trail", Goal: 1,
	ReportTo: "Report to the pier steward at Glasswater Landing",
	Outcome:  "A Dewclaw could cut the strap. The steward ordered brass sleeves. Look for a purple fork in the orchard fruit.",
	Reward:   "Bellfruit Orchard lead",
}

func (s *Session) discoverRegion() {
	switch s.Map.ID {
	case "station", "plaza", "terminal":
		s.Quests.Discover(firstContract.Region)
	}
}

// Read the attack result before a possible transfer. A capped traveller
// still earns credit, and a debug removal earns none.
func (s *Session) creditHunt() {
	if len(s.World.KilledAll) == 0 {
		return
	}
	for _, i := range s.World.KilledAll {
		name := s.Map.Patrols[i].Name
		switch {
		case s.Map.ID == "reedbank" && name == "Dewclaw" && s.Quests.Status(ContractID) == quest.Active:
			_ = s.Quests.Advance(ContractID, 1)
			return
		case s.Map.ID == "orchard" && name == "Dormouse" && s.Quests.Status(OrchardContractID) == quest.Active:
			_ = s.Quests.Check(OrchardContractID, huntDormouse)
			return
		}
	}
}

func (s *Session) inReach(l Landmark) bool {
	p := s.World.Player
	reach := 24
	if l.Name == captain || l.Name == edda {
		reach = 28
	}
	left := l.X - reach
	if l.Name == lookoutArch {
		left = GateWheelX - reach
	}
	return p.Grounded && p.Knockback == 0 && p.Y == l.Y*sim.Unit && p.X >= left*sim.Unit && p.X <= (l.X+reach)*sim.Unit && !s.World.Choice.Open
}

// Speaker returns the painted speaker and whether a fresh talk press
// would reach them. Use exact foot positions, like the travel plates.
func (s *Session) Speaker() (name string, worldX, floorY int, nearby bool) {
	var anchor string
	switch s.Map.ID {
	case "station":
		name, anchor = "Conductor", "Conductor"
	case "plaza":
		name, anchor = firstContract.Giver, "Commission"
	case "landing":
		name, anchor = "Pier steward", "Pier steward"
	case Keelward, Veyra:
		if s.hoistTicks > 0 {
			return // Keep the crossing clear until the next signal.
		}
		name, anchor = captain, captain
		if s.Map.ID == Veyra {
			name, anchor = edda, edda
		}
	default:
		return
	}
	for _, l := range s.Map.Landmarks {
		if l.Name != anchor {
			continue
		}
		return name, l.X, l.Y, s.inReach(l)
	}
	return "", 0, 0, false
}

// Dialogue is a single screen. Only the first option follows next.
// Contract and gate decisions require an explicit choice.
type Dialogue struct {
	Speaker, Text string
	Contract      string
	PickersNote   bool
	Choices       []string
	Selected      int
	next          *Dialogue
	action        dialogueAction
}

type dialogueAction int

const (
	acceptContract dialogueAction = iota + 1
	giveReport
	turnGate
	signalHoist
)

func closeLine(name, text string) *Dialogue {
	return &Dialogue{Speaker: name, Text: text, Choices: []string{"Close"}}
}

func line(name, text string, next *Dialogue) *Dialogue {
	return &Dialogue{Speaker: name, Text: text, Choices: []string{"Next"}, next: next}
}

// pages associates the whole exchange with its Journal entry.
func pages(id string, d *Dialogue) *Dialogue {
	for p := d; p != nil; p = p.next {
		p.Contract = id
	}
	return d
}

func (s *Session) greeting(name string) *Dialogue {
	switch {
	case s.Map.ID == Keelward:
		return &Dialogue{
			Speaker: name, Text: "No need to duck. We Vanguards test the catch every shift. Watch the red handle.",
			Choices: []string{"Give signal", "Just watch"}, action: signalHoist,
		}
	case s.Map.ID == Veyra:
		return &Dialogue{
			Speaker: name, Text: "Machinists load on the run. Give me a nod and watch the apples.",
			Choices: []string{"Load the cart", "Just watch"}, action: signalHoist,
		}
	case s.Quests.Status(SluiceContractID) == quest.Completed:
		return pages(SluiceContractID, s.epilogue(name))
	case s.Map.ID == "landing" && s.Quests.Status(OrchardContractID) == quest.Completed:
		return s.sluiceGreeting(name)
	case s.Map.ID == "landing" && s.Quests.Status(ContractID) == quest.Completed:
		return pages(OrchardContractID, s.orchardGreeting(name))
	case s.Map.ID == "plaza" && s.Quests.Status(OrchardContractID) == quest.Completed:
		return pages(OrchardContractID, closeLine(name, "We’ve pulled the bellfruit from every stall. The steward sent your warning on the very next ferry."))
	default:
		return pages(ContractID, s.firstGreeting(name))
	}
}

func (s *Session) firstGreeting(name string) *Dialogue {
	status := s.Quests.Status(ContractID)
	ready := s.Quests.Ready(ContractID)
	switch s.Map.ID {
	case "station":
		if status == quest.Available {
			return closeLine(name, "First day? Through the arch, past the fountain. The Commission clerk needs someone who can get a basket home in one piece.")
		}
		if status == quest.Completed {
			return closeLine(name, "A bellfruit basket came in with brass sleeves on the straps. The clerk tells me that was your doing.")
		}
		return closeLine(name, "Heading for Glasswater? Follow the koi pennant across the plaza. The pier steward is on the far shore.")
	case "plaza":
		switch {
		case status == quest.Completed:
			return closeLine(name, "First basket with the brass sleeves came in this morning. Both handles still on. The steward asked me to thank you.")
		case ready:
			return closeLine(name, "Got an answer? Give your report to the pier steward at Glasswater Landing, just off the ferry.")
		case status == quest.Active:
			return closeLine(name, "Follow the koi pennant to the ferry. Hunt one Dewclaw on Reedbank Trail and report to the steward on the far shore.")
		}
		intro := "See this strap? One clean cut. The pickers blame the Dewclaws."
		if s.Visited["reedbank"] {
			intro = "You’ve walked Reedbank already? Then you know those pincers. Could they have cut this basket strap?"
		}
		return line(name, intro, &Dialogue{
			Speaker: name, Text: "Hunt one Dewclaw on Reedbank Trail. Tell the pier steward at Glasswater Landing if its pincers could do this.",
			Choices: []string{"Take contract", "Maybe later"}, action: acceptContract,
			next: closeLine(name, "You’re on the ledger. Take the arch under the koi pennant, then the ferry. The trail starts beyond the pier."),
		})
	case "landing":
		switch {
		case ready:
			clue := closeLine(name, "Those are teeth. And that purple fork runs right through the rind. If you go east past the willow, look for that mark.")
			sleeves := line(name, "Brass sleeves for the straps, then. Now look at this bellfruit. See the two little grooves?", clue)
			return &Dialogue{
				Speaker: name, Text: "Well? Was it the knot?", Choices: []string{"Give report", "Later"}, action: giveReport,
				next: line("Traveller", "Your knot held. A Dewclaw could snip that strap in one go.", sleeves),
			}
		case status == quest.Active:
			return closeLine(name, "I’ve been tying those handles for twenty years. If it’s my knot, you can tell me. Just tell me quietly.")
		default:
			return closeLine(name, "Reedbank Trail is just past the willow. Looking for work? Ask the Commission clerk by the fountain in Caelbridge.")
		}
	}
	return nil
}

// talk consumes the opening and closing ticks as well as the conversation.
// Dialogue stays still until a fresh input, even when A also means Jump.
func (s *Session) talk(c, prev sim.Command) bool {
	d := s.Dialogue
	if d == nil {
		if c.Jump || c.Restart || (c.Menu && s.World.CanChoose()) {
			return false
		}
		if c.Up && !prev.Up && !c.Skill && !s.World.SkillChordPressed(c) {
			if s.inspect() || s.useSluice() {
				return true
			}
		}
		if !c.Attack || prev.Attack {
			return false
		}
		name, _, _, ok := s.Speaker()
		if !ok {
			return false
		}
		s.Dialogue = s.greeting(name)
		return true
	}
	switch {
	case c.Cancel && !prev.Cancel:
		s.Dialogue = nil
	case c.Confirm && !prev.Confirm:
		s.Dialogue = s.chooseReply(d)
	case c.Move < 0 && prev.Move >= 0:
		d.Selected = 0
	case c.Move > 0 && prev.Move <= 0:
		d.Selected = len(d.Choices) - 1
	}
	if s.Dialogue == nil {
		s.hidden = c
	}
	return true
}

func (s *Session) chooseReply(d *Dialogue) *Dialogue {
	if d.action == turnGate {
		return s.tryGate(d.Selected)
	}
	if d.Selected != 0 {
		return nil
	}
	if d.action == 0 {
		return d.next
	}
	name, _, _, nearby := s.Speaker()
	if !nearby {
		return nil
	}
	switch d.action {
	case signalHoist:
		s.hoistTicks = s.hoistDuration()
	case acceptContract:
		q, ok := s.Quests.Quest(d.Contract)
		if !ok || q.Giver != name || s.Quests.Accept(d.Contract) != nil {
			return nil
		}
		for i, slot := range s.Quests.Tracker() {
			if slot == "" {
				_ = s.Quests.Track(d.Contract, i)
				break
			}
		}
	case giveReport:
		if s.Map.ID != "landing" || !s.fileReport(d.Contract) {
			return nil
		}
	}
	return d.next
}

// fileReport reveals the next lead without accepting it. Practice starts
// file the same reports without simulating combat or granting rewards.
func (s *Session) fileReport(id string) bool {
	if s.Quests.Report(id) != nil {
		return false
	}
	switch id {
	case ContractID:
		s.Quests.Discover(orchardContract.Region)
		s.Quests.Find(OrchardContractID)
	case OrchardContractID:
		s.Quests.Find(SluiceContractID)
	}
	return true
}
