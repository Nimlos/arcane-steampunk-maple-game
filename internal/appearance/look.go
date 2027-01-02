// Package appearance holds personal choices shared by the field and the job
// trials. None of these choices participates in the combat simulation.
package appearance

// Feature and its choices are stored in this order. Append new choices at the end.
type Feature int

const (
	Body Feature = iota
	Hair
	HairColor
	Face
	Skin
	Outfit
	Count
)

// Look's zero value is the copper-haired Traveller in each job's original dyes.
type Look [Count]uint8

var features = [Count]struct {
	label   string
	options []string
}{
	Body:      {"Body", []string{"Female", "Male"}},
	Hair:      {"Hair", []string{"Ponytail", "Crop", "Curls"}},
	HairColor: {"Hair colour", []string{"Copper", "Raven", "Chestnut", "Honey", "Silver", "Plum"}},
	Face:      {"Face", []string{"Bright", "Stern"}},
	Skin:      {"Skin tone", []string{"Amber", "Bronze", "Umber", "Ebony", "Rose", "Sand"}},
	Outfit:    {"Outfit", []string{"Job colours", "Indigo", "Pine", "Carmine", "Ochre", "Plum"}},
}

func (f Feature) Label() string       { return features[f].label }
func (f Feature) Options() int        { return len(features[f].options) }
func (l Look) Label(f Feature) string { return features[f].options[l[f]] }

func (l Look) Valid() bool {
	for f := range Count {
		if int(l[f]) >= f.Options() {
			return false
		}
	}
	return true
}

// Cycle changes only the focused feature. Every combination fits every outfit.
func (l *Look) Cycle(f Feature, dir int) {
	n := f.Options()
	l[f] = uint8((int(l[f]) + dir%n + n) % n)
}

// Ramps run from the shadow side to the lit edge. In outfit slot zero
// every artist keeps the original dyes of their own kit.
type Ramp [4]uint32

var ramps = [Count][]Ramp{
	HairColor: {
		{0x3b2330, 0x90323c, 0xda5840, 0xff9345},
		{0x271c36, 0x352741, 0x504269, 0x967ea5},
		{0x381e31, 0x64313c, 0x994535, 0xe68c54},
		{0x6a3441, 0xb85b36, 0xf5a83d, 0xffe491},
		{0x423458, 0x797399, 0xc3bbd1, 0xfff6de},
		{0x392043, 0x742f63, 0xb54886, 0xf693ae},
	},
	Skin: {
		{0x834036, 0xbf623e, 0xf28c54, 0xffc17e},
		{0x65303b, 0x964933, 0xc86a40, 0xffaa64},
		{0x4a2334, 0x71333a, 0x9e4e36, 0xd78251},
		{0x381e31, 0x512638, 0x783c36, 0xb96241},
		{0x9c4949, 0xde7e66, 0xffb997, 0xffe3c2},
		{0x8c403a, 0xc67557, 0xffad73, 0xffdba0},
	},
	Outfit: {
		{},
		{0x28184f, 0x3d3094, 0x535ada, 0x919aff},
		{0x172b42, 0x13515d, 0x17887d, 0x6ae2b0},
		{0x501531, 0x92213d, 0xdd3744, 0xff8662},
		{0x59263b, 0xa14627, 0xd97424, 0xffc848},
		{0x39183f, 0x652561, 0xa34091, 0xf48ec4},
	},
}

func (l Look) Colors(f Feature) Ramp {
	if ramps[f] == nil {
		return Ramp{}
	}
	return ramps[f][l[f]]
}
