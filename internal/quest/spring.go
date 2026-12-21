package quest

// SpringID is the ID of the expedition's own quest, "Reach the spring".
const SpringID = "spring"

// SpringQuest is the expedition's objective. It has no reward: completing it
// only records that the spring was reached.
var SpringQuest = Quest{ID: SpringID, Title: "Reach the spring", Region: "Glasswater",
	Giver: "The expedition", Location: "The sheltered spring",
	Story: "Cross the yard and the pipe to the sheltered spring.", Objective: "Reach the spring", Goal: 1, Reward: "None"}

// BeginExpedition starts a fresh expedition's objective: "Reach the spring"
// is added if the journal lacks it, then Active with no progress, and tracked
// in the first empty slot. A completed or abandoned objective is restored.
// Other quests and their slots are untouched. When every slot is taken the
// objective stays active and untracked.
func (j *Journal) BeginExpedition() {
	if _, ok := j.Quest(SpringID); !ok {
		j.quests = append(j.quests, SpringQuest)
		j.st[SpringID] = &state{status: Available}
	}
	j.Discover(SpringQuest.Region)
	s := j.st[SpringID]
	*s = state{status: Active}
	j.springSeen = false
	if sl := j.Slot(SpringID); sl >= 0 {
		j.slots[sl] = ""
	}
	for i, id := range j.slots {
		if id == "" {
			j.slots[i] = SpringID
			break
		}
	}
}

// ObserveExpedition feeds the journal from the expedition world, once a tick:
// reached is the world's SpringReached and restarted its Restarted. A restart
// begins a fresh expedition. The first tick that reached is true advances the
// objective by one, and later ticks add nothing, so revisits cannot double
// count. An abandoned objective stays Available until the next restart. Call
// it for the expedition only, never for a practice room.
func (j *Journal) ObserveExpedition(reached, restarted bool) {
	if restarted {
		j.BeginExpedition()
	}
	if !reached {
		j.springSeen = false
		return
	}
	if j.springSeen {
		return
	}
	j.springSeen = true
	_ = j.Advance(SpringID, 1)
}
