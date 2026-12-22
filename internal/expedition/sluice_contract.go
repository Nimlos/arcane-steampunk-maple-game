package expedition

import "arcanesteampunk/internal/quest"

// GateWheelX is the wheel's centre on the causeway. The operator can
// stand at the mechanism or under the arch just to its right.
const GateWheelX = 1158

const SluiceContractID = "against-the-flow"

const PickersNote = "Thank you for giving us time to save the trees."

const (
	watchCurrent = iota
	checkGate
)

const (
	watchLedge  = "Watch ledge"
	lookoutArch = "Lookout arch"
)

var sluiceContract = quest.Quest{
	ID: SluiceContractID, Title: "Against the Flow", Region: "Glasswater", Secret: true,
	Giver: "Pier steward", Location: "Glasswater Landing",
	Story:     "The orchard draws water from Hollow Sluice. Follow the roots east past the trees.",
	Objective: "Press Up on the high ledge at Hollow Sluice",
	Checklist: []string{
		watchCurrent: "Press Up on the high ledge at Hollow Sluice",
		checkGate:    "Check the leaf gate at the far arch with Up",
	},
	ReportTo: firstContract.ReportTo,
	Outcome:  "The orchard gate is shut. The pickers sent a note. “" + PickersNote + "”",
	Reward:   "Pickers’ thanks",
}

// GateClosed is a change to the world, independent of the job's checklist.
// A new run resets it. Abandoning the paperwork cannot reopen the feeder.
func (s *Session) GateClosed() bool { return s.gateClosed }

func (s *Session) sluiceGreeting(name string) *Dialogue {
	switch {
	case s.Quests.Ready(SluiceContractID):
		thanks := closeLine("Orchard pickers", PickersNote)
		thanks.PickersNote = true
		plan := line(name, "The ferry will bring clean water. We’ll water by hand. Here, the pickers left you a note.", thanks)
		proof := line("Traveller", "The orchard gate is shut. Violet beads still rise below the broken iris. I couldn’t see where they start.", plan)
		return pages(SluiceContractID, &Dialogue{
			Speaker: name, Text: "The orchard ditch has gone quiet. Did you find the trouble?",
			Choices: []string{"Give report", "Later"}, action: giveReport, next: proof,
		})
	case s.Quests.Checked(SluiceContractID, watchCurrent):
		return pages(SluiceContractID, closeLine(name, "You can jump past the ram. At the far arch, look for a leaf on the orchard gate."))
	case s.Quests.Status(SluiceContractID) == quest.Active:
		return pages(SluiceContractID, closeLine(name, "Go east through Reedbank and the orchard. At Hollow Sluice, climb the two ledges and press Up."))
	}

	offer := "Find the tainted channel at Hollow Sluice. Shut its gate at the far arch, then tell me what you saw."
	if s.gateClosed {
		offer = "You shut the gate. Can you check the current from the ledge and make sure the seal still holds?"
	}
	desk := pages(SluiceContractID, &Dialogue{
		Speaker: name, Text: offer, Choices: []string{"Take contract", "Maybe later"}, action: acceptContract,
		next: closeLine(name, "East through Reedbank and the orchard. Climb both ledges at Hollow Sluice. Press Up to watch the water."),
	})
	// Start with the outcome of the orchard report. The next page is the
	// new offer, so closing the reminder still leaves the lead available.
	intro := line(name, "The baskets are staying here. But tomorrow the pickers will draw water from that same channel.", desk)
	if s.gateClosed {
		intro.Text = "The baskets are staying here until we know the feeder is safe. I could use a second look."
	}
	intro.Contract = OrchardContractID
	return intro
}

func (s *Session) epilogue(name string) *Dialogue {
	switch s.Map.ID {
	case "station":
		return closeLine(name, "See that basket with the brass sleeves? It carries water flasks now. Both handles still on.")
	case "plaza":
		return closeLine(name, "I’ve marked the feeder on our map. The next crew will know where to look for the source, thanks to you.")
	default:
		return closeLine(name, "See those barrels? The pickers have a song for rolling them uphill. They saved a verse for you.")
	}
}

// SluiceHint names the next field action in the tracker.
func (s *Session) SluiceHint() string {
	if s.Quests.Checked(SluiceContractID, watchCurrent) {
		return "Sluice   Gate at far arch"
	}
	return "Sluice   Climb both ledges"
}

// SluiceTarget returns the sole pending marker. It follows the route's
// landmarks, not the scrolling artwork behind the walkable causeway.
func (s *Session) SluiceTarget() (x, y int, label string, near bool) {
	if s.Map.ID != "sluice" || s.Quests.Status(SluiceContractID) != quest.Active || s.Quests.Ready(SluiceContractID) {
		return
	}
	target, action := watchLedge, "Watch"
	if s.Quests.Checked(SluiceContractID, watchCurrent) {
		target, action = lookoutArch, "Gate"
	}
	for _, l := range s.Map.Landmarks {
		if l.Name == target {
			return l.X, l.Y, action, s.inReach(l)
		}
	}
	return
}

func (s *Session) useSluice() bool {
	_, _, label, near := s.SluiceTarget()
	if label == "" {
		return false
	}
	if !near {
		// A traveller can walk on the lower path and miss the upper ledge.
		if label == "Watch" {
			for _, l := range s.Map.Landmarks {
				if l.Name == lookoutArch && s.inReach(l) {
					s.Dialogue = pages(SluiceContractID, closeLine(lookoutArch, "Two gates. Which way does the current run? Climb the high ledge west of the ram to get a better view."))
					return true
				}
			}
		}
		return false
	}
	if label == "Watch" {
		if s.Quests.Check(SluiceContractID, watchCurrent) != nil {
			return false
		}
		text := "Below the broken iris, violet beads climb against the flow. They enter the channel marked with a leaf."
		if s.gateClosed {
			text = "The west spillway is dry. Water still falls to the east. Check the leaf seal at the far arch."
		}
		s.Dialogue = pages(SluiceContractID, closeLine(watchLedge, text))
	} else {
		text := "A leaf marks the orchard feeder. Waves mark the river. Which gate should you shut?"
		if s.gateClosed {
			text = "A leaf for the orchard. Waves for the river. Which seal should you check?"
		}
		s.Dialogue = pages(SluiceContractID, &Dialogue{Speaker: lookoutArch, Text: text, Choices: []string{"Orchard gate", "River gate"}, action: turnGate})
	}
	return true
}

func (s *Session) tryGate(choice int) *Dialogue {
	if _, _, label, near := s.SluiceTarget(); label != "Gate" || !near {
		return nil
	}
	if choice != 0 {
		return pages(SluiceContractID, closeLine(lookoutArch, "Waves mark the river gate. Leave it open. Look for the leaf. Press Up to try again."))
	}
	if s.Quests.Check(SluiceContractID, checkGate) != nil {
		return nil
	}
	text := "The wheel turns. A brass tooth clicks into place. The orchard feeder falls silent."
	if s.gateClosed {
		text = "The brass tooth is still in place. The orchard gate holds tight."
	}
	s.gateClosed = true
	return pages(SluiceContractID, closeLine(lookoutArch, text))
}
