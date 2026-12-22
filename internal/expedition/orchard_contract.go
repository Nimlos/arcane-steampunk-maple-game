package expedition

import "arcanesteampunk/internal/quest"

const OrchardContractID = "under-the-rind"

const (
	inspectCore = iota
	huntDormouse
)

var orchardContract = quest.Quest{
	ID: OrchardContractID, Title: "Under the Rind", Region: "Glasswater", Secret: true,
	Giver: "Pier steward", Location: "Glasswater Landing",
	Story:     "A bitten bellfruit leaked violet sap. Follow Reedbank east to Bellfruit Orchard.",
	Objective: "Inspect the core with Up and hunt one dormouse",
	Checklist: []string{
		inspectCore:  "Press Up by the bitten core on the orchard floor",
		huntDormouse: "Hunt one dormouse in Bellfruit Orchard",
	},
	ReportTo: firstContract.ReportTo,
	Outcome:  "The dormice ate fruit full of corrupted aether. The steward stopped the shipment. Follow the water east to Hollow Sluice.",
	Reward:   "Hollow Sluice lead",
}

func (s *Session) orchardGreeting(name string) *Dialogue {
	switch {
	case s.Quests.Ready(OrchardContractID):
		lead := closeLine(name, "The pickers water those trees from Hollow Sluice. East past the roots. Might be worth a look.")
		hold := line(name, "Corrupted aether. In the fruit we send to market every morning. I’ll hold the whole shipment.", lead)
		proof := line("Traveller", "The dormice have been eating it. The same violet fork runs from the bitten core right up their cheeks.", hold)
		return &Dialogue{Speaker: name, Text: "Have you found what’s been eating our bellfruit?", Choices: []string{"Give report", "Later"}, action: giveReport, next: proof}
	case s.Quests.Checked(OrchardContractID, inspectCore):
		return closeLine(name, "Violet sap, you say? Hunt a dormouse in the orchard. Look closely at its cheek.")
	case s.Quests.Checked(OrchardContractID, huntDormouse):
		return closeLine(name, "A mark on its cheek? Look under the picking shelves for a bitten core. Press Up to inspect it.")
	case s.Quests.Status(OrchardContractID) == quest.Active:
		return closeLine(name, "Follow Reedbank east. Under the orchard shelves, inspect the bitten core with Up and hunt a dormouse.")
	}
	return line(name, "Remember the two tooth marks? The sap from that bite stained my gloves violet.", &Dialogue{
		Speaker: name, Text: "Check the bitten core under the orchard shelves and hunt one dormouse. See if the marks match.",
		Choices: []string{"Take contract", "Maybe later"}, action: acceptContract,
		next: closeLine(name, "Take Reedbank east past the willow. Press Up beside the bitten core. Mind those teeth."),
	})
}

// Core returns the investigation marker and whether the traveller is in
// reach on the orchard floor. Upper shelves pass directly over the fruit.
func (s *Session) Core() (x, y int, visible, nearby bool) {
	if s.Map.ID != "orchard" || s.Quests.Status(OrchardContractID) != quest.Active || s.Quests.Checked(OrchardContractID, inspectCore) {
		return
	}
	for _, l := range s.Map.Landmarks {
		if l.Name == "Bitten core" {
			return l.X, l.Y, true, s.inReach(l)
		}
	}
	return
}

func (s *Session) inspect() bool {
	if _, _, _, near := s.Core(); !near {
		return false
	}
	if s.Quests.Check(OrchardContractID, inspectCore) != nil {
		return false
	}
	text := "Two grooves cut into the rind. Violet sap wells up in a fork between them. Check the dormouse’s cheek."
	if s.Quests.Ready(OrchardContractID) {
		text = "Violet sap wells up between two tooth marks. The fork matches the streak on the dormouse’s cheek."
	}
	s.Dialogue = closeLine("Bitten bellfruit", text)
	s.Dialogue.Contract = OrchardContractID
	return true
}

// OrchardHint fits the single tracker row under the current location.
func (s *Session) OrchardHint() string {
	switch {
	case s.Quests.Checked(OrchardContractID, inspectCore):
		return "Orchard   Hunt a dormouse"
	case s.Quests.Checked(OrchardContractID, huntDormouse):
		return "Orchard   Inspect bitten core"
	default:
		return "Orchard   Core + dormouse"
	}
}
