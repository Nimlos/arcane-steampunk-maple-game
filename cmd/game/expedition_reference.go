package main

import (
	"fmt"
	"image"
	"strings"

	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/invscreen"
	"arcanesteampunk/internal/menu"
	"arcanesteampunk/internal/menu/settings"
	"arcanesteampunk/internal/quest"
	"arcanesteampunk/internal/uiparts/fonts"

	"github.com/hajimehoshi/ebiten/v2"
)

type referenceEntry struct{ title, detail string }

type referencePage struct {
	title, pose string
	frame       int
	rows        [3]referenceEntry
}

// Derive the pages from the current run. In particular, seeing an area
// doesn't imply speaking to someone, filing a report or finding a vein.
func expeditionReference(s *expedition.Session, m *menu.Menu, pad bool) referencePage {
	tab := m.Tab
	switch tab {
	case 1:
		letter := referenceEntry{"Letters", "No letters in your satchel."}
		if s.Quests.Status(expedition.SluiceContractID) == quest.Completed {
			letter = referenceEntry{"From the orchard pickers", "“" + expedition.PickersNote + "”"}
		}
		return referencePage{"Travelling kit", "Walk", 2, [3]referenceEntry{
			{"Equipped", "Blue cape and travelling boots.\nYou fight with your bare hands."},
			{"Commission journal", fmt.Sprintf("Active contracts   %d     ·     Reports filed   %d", len(s.Quests.Flat(quest.Active)), len(s.Quests.Flat(quest.Completed)))},
			letter,
		}}
	case 5:
		return fieldReference(s)
	case 6:
		return localReference(s)
	case 7:
		state := func(on bool) string {
			if on {
				return "On"
			}
			return "Off"
		}
		minimap, effects := "C", settings.Keyboard.Glyph[settings.ZR]
		controls := "Space jumps. J talks or attacks. Up travels or inspects. Enter chooses a skill. L uses it."
		if pad {
			minimap, effects = "ZL", settings.Controller.Glyph[settings.ZR]
			controls = "A jumps. X talks or attacks. Up travels or inspects. Start chooses a skill. " + expeditionSkillButton(s.World) + " uses it."
		}
		return referencePage{"Trip settings", "PalmWave", 6, [3]referenceEntry{
			{"Controls   ·   Station sound " + state(m.StationSound()), controls},
			{"Quest tracker " + state(m.TrackerVisible()) + "   ·   Minimap " + state(m.MinimapVisible()),
				minimap + " toggles the minimap. Hiding the tracker keeps your progress in the Journal."},
			{fmt.Sprintf("Map motion %s   ·   Your effects %d%%", state(m.MapMotion()), m.SelfEffects()),
				effects + " cycles skill effects. Enemy warnings stay visible.\nMap motion animates paths. Settings reset on quit."},
		}}
	}
	return referencePage{}
}

func fieldReference(s *expedition.Session) referencePage {
	p := referencePage{"Field notes", "Jump", 2, [3]referenceEntry{
		{"Reedbank Trail", "Look for ledges high above the riverbank."},
		{"Bellfruit", "The pickers send baskets of bellfruit across Glasswater on the koi ferry."},
		{"Survey tip", "Explore the high paths as well as the ground. Look for outcrops you can land on."},
	}}
	if s.Visited["reedbank"] {
		p.rows[0].detail = "Climb above the bank and walk across the highest shelf. Watch the rock underfoot."
	}
	if s.Vein {
		p.rows[0] = referenceEntry{"Vein discovered", "A hidden vein lies on the high shelf above Reedbank Trail."}
	}
	j := s.Quests
	switch {
	case j.Status(expedition.OrchardContractID) == quest.Completed:
		p.rows[1].detail = "The dormice ate bellfruit tainted with corrupted aether. The shipment stayed at the pier."
	case j.Checked(expedition.OrchardContractID, 0):
		p.rows[1].detail = "A fork of violet sap wells up between two tooth marks on the bitten core."
	case j.Status(expedition.ContractID) == quest.Completed:
		p.rows[1].detail = "Look for a purple fork in the fruit under the orchard shelves."
	}
	switch {
	case s.GateClosed():
		p.rows[2] = referenceEntry{"Orchard feeder", "The gate is shut. Violet beads still rise below the broken iris."}
	case j.Checked(expedition.SluiceContractID, 0):
		p.rows[2] = referenceEntry{"Orchard feeder", "Follow the tainted current to the far arch. A leaf marks the orchard gate."}
	case j.Status(expedition.OrchardContractID) == quest.Completed:
		p.rows[2] = referenceEntry{"Orchard feeder", "The orchard draws water from Hollow Sluice. Follow the roots east."}
	}
	return p
}

func localReference(s *expedition.Session) referencePage {
	j := s.Quests
	notes := [3]string{"Knows the way to the Commission clerk, through the arch and past the fountain.", "Offers work investigating a cut basket strap.", "Takes your reports just off the ferry."}
	if j.Status(expedition.ContractID) == quest.Active {
		notes[0] = "Points travellers to the koi pennant and the ferry across Glasswater."
		notes[1] = "Needs a Dewclaw hunt on Reedbank Trail. Report to the pier steward."
		if j.Ready(expedition.ContractID) {
			notes[1] = "Expects your report to go to the steward on the far shore."
		}
	}
	if j.Status(expedition.ContractID) == quest.Completed {
		notes = [3]string{"Saw a basket arrive with brass sleeves on the straps.", "Confirms both handles survived the crossing.", "Has a lead on tooth marks in the bellfruit."}
	}
	if j.Status(expedition.OrchardContractID) == quest.Completed {
		notes[1] = "Pulled the bellfruit from the market stalls."
		notes[2] = "Held the shipment and needs the orchard water checked."
	}
	if j.Status(expedition.SluiceContractID) == quest.Completed {
		notes = [3]string{"The basket with brass sleeves now carries water flasks.", "Marked the feeder on the map for the next crew.", "Has news of the pickers and their song for rolling barrels uphill."}
	}
	p := referencePage{title: "Local contacts", pose: "PalmWave", frame: 6}
	for i, id := range []string{"station", "plaza", "landing"} {
		location := s.Name(id)
		p.rows[i] = referenceEntry{location, "Unvisited"}
		if s.Visited[id] {
			role := [...]string{"Conductor", "Commission clerk", "Pier steward"}[i]
			p.rows[i] = referenceEntry{role + "   ·   " + location, notes[i]}
		}
	}
	return p
}

func (g *game) drawExpeditionReference(screen *ebiten.Image) bool {
	m, s := g.gate.Menu, g.route
	if s == nil || !m.ReferenceActive() {
		return false
	}
	_, device := m.Atlas()
	keys := device.Glyph
	pad := device == settings.Controller
	p := expeditionReference(s, m, pad)
	drawOps(screen, invscreen.Bar(menu.TabNames, m.Tab, keys[settings.L], keys[settings.R]))
	drawOps(screen, invscreen.Panel(image.Rect(4, 34, 227, 314)))
	drawOps(screen, invscreen.Panel(image.Rect(232, 34, 636, 314)))
	drawOps(screen, invscreen.FooterFrame())
	b := blockout{dst: screen}
	b.label(115, 59, 19, gold, p.title)
	b.rect(14, 80, 203, 160, copper)
	r := image.Rect(15, 81, 216, 239)
	g.profileLandscape(screen, r)
	look := g.look
	pose, _ := look.atlas.Tag(p.pose)
	src := look.sheet.SubImage(look.atlas.Rect(pose.First + p.frame)).(*ebiten.Image)
	var op ebiten.DrawImageOptions
	op.GeoM.Translate(float64(-look.atlas.AnchorX), float64(-look.atlas.AnchorY))
	op.GeoM.Scale(3, 3)
	op.GeoM.Translate(115, float64(r.Max.Y-6))
	screen.SubImage(r).(*ebiten.Image).DrawImage(src, &op)
	if m.Tab == 7 {
		music, effects := m.TripVolumes()
		b.label(115, 261, 14, mint, fmt.Sprintf("Left / Right    Music %d%%", music))
		b.label(115, 286, 14, ivory, fmt.Sprintf("Down / Up    SFX %d%%", effects))
	} else {
		b.label(115, 261, 15, mint, s.Map.Name)
		b.label(115, 286, 14, ivory, "Glasswater expedition")
	}
	for i, row := range p.rows {
		y := 60 + 90*i
		b.label(434, y, 16, gold, row.title)
		lines := referenceLines(row.detail)
		for j, line := range lines {
			b.label(434, y+33+(2*j+1-len(lines))*9, 14, ivory, line)
		}
		if i < 2 {
			b.line(254, y+69, 614, y+69, 1, copper)
			b.atlasGoal(434, y+69)
		}
	}
	if g.gate.Holding() {
		b.label(320, 340, 13, gold, "Reconnect the controller and release every button")
		return true
	}
	toggle := "Tab"
	if pad {
		toggle = "Back"
	}
	if m.Tab == 7 {
		b.label(50, 340, 13, ivory, keys[settings.Y]+"   Station")
		b.label(151, 340, 13, ivory, keys[settings.A]+"   Tracker")
		b.label(262, 340, 13, ivory, keys[settings.X]+"   Map motion")
		b.label(374, 340, 13, ivory, keys[settings.B]+"   Character")
		b.label(489, 340, 13, ivory, keys[settings.L]+" / "+keys[settings.R]+"   Tabs")
		b.label(588, 340, 13, ivory, toggle+"   Close")
		return true
	}
	b.label(114, 340, 14, ivory, keys[settings.B]+"   Character")
	b.label(320, 340, 14, ivory, keys[settings.L]+" / "+keys[settings.R]+"   Tabs")
	b.label(526, 340, 14, ivory, toggle+"   Close")
	return true
}

// The two-line entries read best when neither line ends up a lone word.
func referenceLines(text string) []string {
	if strings.Contains(text, "\n") || fonts.Fits(engineMetrics{}, text, 14, 364) {
		return strings.Split(text, "\n")
	}
	width := engineMetrics{}.Advance(text, 14)/2 + 35
	if lines := fonts.Wrap(engineMetrics{}, text, 14, min(width, 364)); len(lines) == 2 {
		return lines
	}
	return fonts.Wrap(engineMetrics{}, text, 14, 364)
}
