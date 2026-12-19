package menu

import (
	"fmt"

	"arcanesteampunk/internal/character"
	"arcanesteampunk/internal/uiparts"
)

// Tab is one of the menu's screens: its name on the tab bar and its
// categories.
type Tab struct {
	Name       string
	Categories []Category
}

// Category is one category of a tab and the entries it lists.
type Category struct {
	Name  string
	Items []Item
	// Meters are globes drawn in the detail pane, six at most.
	Meters []Meter
}

// Meter is one globe sample: a meter kind with a value out of a maximum.
type Meter struct {
	Kind     uiparts.Kind
	Cur, Max int
}

// Text is the value the globe's plate shows, such as "60/120".
func (m Meter) Text() string { return fmt.Sprintf("%d/%d", m.Cur, m.Max) }

// Item is one entry of a list: its name and the detail pane's lines.
type Item struct {
	Name   string
	Detail []string
	// Marked reports whether the player marked the entry through its dialog.
	Marked bool
	// MarkLabel names the mark in the detail pane; empty means "Marked".
	MarkLabel string
}

// The tab order, the same on every screen.
var TabNames = []string{"Character", "Inventory", "Skills", "Journal", "Map", "Professions", "Social", "Settings"}

// LongName is the fixture's long entry name, longer than any list row.
const LongName = "Aetherwrought Chronometric Gyroscope of the Seventh Undercity Foundry"

// Fixture returns the study's sample data: eight tabs in the approved order,
// with lists that are empty, that fit, and that overflow, and some long
// names. It is the same on every call. The names and numbers are samples,
// not game rules.
func Fixture() []Tab {
	note := "Sample data for the UI study."
	items := func(names ...string) []Item {
		out := make([]Item, len(names))
		for i, n := range names {
			out[i] = Item{Name: n, Detail: []string{note}}
		}
		return out
	}
	materials := []string{
		"Brass Cog", "Copper Rivet", "Glass Lens", "Aether Shard", "Reed Fibre",
		"Koi Scale", "Iron Spring", "Tin Plate", "Lamp Oil", "Silk Thread",
		"Quartz Chip", "Coal Lump", "Tar Resin", "Bone Dust", "Salt Crystal",
		"Moss Tuft", "Wax Seal", "Pearl Grit", "Steam Valve", "Fern Spore",
		"Clay Bead", "Ash Powder", "Rust Flake", "Mica Sheet",
	}
	matItems := make([]Item, len(materials))
	for i, n := range materials {
		matItems[i] = Item{Name: n, Detail: []string{fmt.Sprintf("Quantity %d", 3+i*7%20), "Used in crafting.", note}}
	}
	quests := make([]Item, 18)
	for i := range quests {
		quests[i] = Item{Name: fmt.Sprintf("Completed errand %02d", i+1), Detail: []string{"Reward collected.", note}}
	}

	return []Tab{
		{Name: TabNames[0], Categories: []Category{
			{Name: "Equipment", Items: EquipmentItems(character.New())},
			{Name: "Attributes", Items: AttributeItems(character.New())},
			{Name: "Effects", Items: EffectItems(character.New())},
			{Name: "Meters", Items: items("HP and MP frames"), Meters: []Meter{
				{uiparts.HP, 0, 120}, {uiparts.HP, 60, 120}, {uiparts.HP, 120, 120},
				{uiparts.MP, 0, 80}, {uiparts.MP, 40, 80}, {uiparts.MP, 80, 80},
			}},
		}},
		{Name: TabNames[1], Categories: []Category{
			{Name: "Gear", Items: []Item{
				{Name: "Riveted Goggles", Detail: []string{"Head", "Common", note}},
				{Name: LongName, Detail: []string{"Trinket", "Rare", "A long name that must wrap in the detail pane and shorten in the list.", note}},
				{Name: "Copper Ring", Detail: []string{"Ring", "Common", note}},
				{Name: "Canvas Coat", Detail: []string{"Chest", "Common", note}},
				{Name: "Pipe Wrench", Detail: []string{"Main hand", "Common", note}},
			}},
			{Name: "Consumables", Items: items("Mint Tonic", "Ferry Biscuit", "Lamp Oil Flask")},
			{Name: "Materials", Items: matItems},
			{Name: "Quest Items"},
			{Name: "Junk", Items: items("Bent Spoon", "Cracked Lens")},
		}},
		{Name: TabNames[2], Categories: []Category{
			{Name: "Traveller", Items: items("Basic Strike", "Heavy Strike", "Sweep")},
			{Name: "Passives", Items: items("Steady Footing")},
			{Name: "Bindings", Items: items("Main 1", "Main 2", "Main 3", "Main 4")},
		}},
		{Name: TabNames[3], Categories: []Category{
			{Name: "Active", Items: items("The Pumping Station", "Reedbank Survey")},
			{Name: "Available", Items: items("Lantern Keeper's Request")},
			{Name: "Completed", Items: quests},
		}},
		{Name: TabNames[4], Categories: []Category{
			{Name: "World", Items: items("Caelbridge", "Glasswater Landing", "Reedbank Trail")},
			{Name: "Region", Items: items("Koi Ferry", "Return Ferry")},
			{Name: "Local", Items: items("Yard Exit", "Spring")},
		}},
		{Name: TabNames[5], Categories: []Category{
			{Name: "Gathering", Items: items("Reed Cutting", "Ore Picking")},
			{Name: "Alchemist", Items: items("Mint Tonic")},
			{Name: "Artificer"},
		}},
		{Name: TabNames[6], Categories: []Category{
			{Name: "Friends", Items: items("Sora", "Wren Ashcombe-Thistlewood-Vanderhoven of Glasswater")},
			{Name: "Party"},
			{Name: "Party Finder", Items: items("Reedbank hunting, 2 of 4")},
			{Name: "Guild", Items: items("Brass Lantern Society")},
			{Name: "Blocked"},
		}},
		{Name: TabNames[7], Categories: []Category{
			{Name: "Display", Items: items("Window scale", "Fullscreen")},
			{Name: "Audio", Items: items("Master volume", "Music", "Effects")},
			{Name: "Controls", Items: items("Bindings", "Vibration")},
			{Name: "Gameplay", Items: items("Self effects 100%", "Party effects 70%", "Other effects 30%")},
			{Name: "Interface", Items: items("Text size")},
			{Name: "Accessibility", Items: items("Reduced flashing", "Reduced motion")},
		}},
	}
}

// markLabel is the name of the entry's mark.
func (it Item) markLabel() string {
	if it.MarkLabel != "" {
		return it.MarkLabel
	}
	return "Marked"
}
