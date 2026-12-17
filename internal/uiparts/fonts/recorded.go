package fonts

import "fmt"

// Generated from text/v2 with the pinned face by cmd/game's TestRecordedMatchesEngine;
// that test fails when the engine disagrees. Edit by regenerating, never by hand.
// Note the engine shapes 11.5 px runs at the 12 px advances while ascent and
// descent scale, so 11.5 and 12 share one advance and differ only vertically.

type vmetric struct{ size, ascent, descent, line float64 }

type advKey struct {
	s    string
	size float64
}

var recordedVertical = []vmetric{
	{11, 9.80224609375, 2.37939453125, 12.64892578125},
	{11.5, 10.247802734375, 2.487548828125, 13.223876953125},
	{12, 10.693359375, 2.595703125, 13.798828125},
	{13, 11.58447265625, 2.81201171875, 14.94873046875},
	{16, 14.2578125, 3.4609375, 18.3984375},
}

var recordedAdvance = map[advKey]float64{
	{"Other players’ effects", 11}:                  100.34375,
	{"Other players’ effects", 11.5}:                109.546875,
	{"Other players’ effects", 12}:                  109.546875,
	{"Other players’ effects", 13}:                  118.625,
	{"Other players’ effects", 16}:                  146.125,
	{"Other players’ skill effect intensity", 11}:   161.5,
	{"Other players’ skill effect intensity", 11.5}: 176.203125,
	{"Other players’ skill effect intensity", 12}:   176.203125,
	{"Other players’ skill effect intensity", 13}:   190.859375,
	{"Other players’ skill effect intensity", 16}:   235.109375,
	{"100%", 11}:                          27.5,
	{"100%", 11.5}:                        30,
	{"100%", 12}:                          30,
	{"100%", 13}:                          32.5,
	{"100%", 16}:                          40,
	{"0%", 11}:                            16.5,
	{"0%", 11.5}:                          18,
	{"0%", 12}:                            18,
	{"0%", 13}:                            19.5,
	{"0%", 16}:                            24,
	{"70%", 11}:                           22,
	{"70%", 11.5}:                         24,
	{"70%", 12}:                           24,
	{"70%", 13}:                           26,
	{"70%", 16}:                           32,
	{"30%", 11}:                           22,
	{"30%", 11.5}:                         24,
	{"30%", 12}:                           24,
	{"30%", 13}:                           26,
	{"30%", 16}:                           32,
	{"Applied", 11}:                       37.3125,
	{"Applied", 11.5}:                     40.671875,
	{"Applied", 12}:                       40.671875,
	{"Applied", 13}:                       44.078125,
	{"Applied", 16}:                       54.296875,
	{"×", 11}:                             6.265625,
	{"×", 11.5}:                           6.84375,
	{"×", 12}:                             6.84375,
	{"×", 13}:                             7.40625,
	{"×", 16}:                             9.125,
	{"ZR", 11}:                            15.28125,
	{"ZR", 11.5}:                          16.671875,
	{"ZR", 12}:                            16.671875,
	{"ZR", 13}:                            18.0625,
	{"ZR", 16}:                            22.234375,
	{"Pause", 11}:                         27.5,
	{"Pause", 11.5}:                       30,
	{"Pause", 12}:                         30,
	{"Pause", 13}:                         32.5,
	{"Pause", 16}:                         40.03125,
	{"Play", 11}:                          20.78125,
	{"Play", 11.5}:                        22.65625,
	{"Play", 12}:                          22.65625,
	{"Play", 13}:                          24.546875,
	{"Play", 16}:                          30.234375,
	{"Character", 11}:                     48.21875,
	{"Character", 11.5}:                   52.65625,
	{"Character", 12}:                     52.65625,
	{"Character", 13}:                     57.015625,
	{"Character", 16}:                     70.234375,
	{"Inventory", 11}:                     46.4375,
	{"Inventory", 11.5}:                   50.671875,
	{"Inventory", 12}:                     50.671875,
	{"Inventory", 13}:                     54.890625,
	{"Inventory", 16}:                     67.59375,
	{"Skills", 11}:                        25.71875,
	{"Skills", 11.5}:                      28,
	{"Skills", 12}:                        28,
	{"Skills", 13}:                        30.359375,
	{"Skills", 16}:                        37.40625,
	{"Journal", 11}:                       36.6875,
	{"Journal", 11.5}:                     40,
	{"Journal", 12}:                       40,
	{"Journal", 13}:                       43.34375,
	{"Journal", 16}:                       53.375,
	{"Map", 11}:                           22,
	{"Map", 11.5}:                         24,
	{"Map", 12}:                           24,
	{"Map", 13}:                           26,
	{"Map", 16}:                           32.015625,
	{"Professions", 11}:                   52.96875,
	{"Professions", 11.5}:                 57.796875,
	{"Professions", 12}:                   57.796875,
	{"Professions", 13}:                   62.59375,
	{"Professions", 16}:                   77.109375,
	{"Social", 11}:                        28.125,
	{"Social", 11.5}:                      30.65625,
	{"Social", 12}:                        30.65625,
	{"Social", 13}:                        33.21875,
	{"Social", 16}:                        40.921875,
	{"Settings", 11}:                      37.28125,
	{"Settings", 11.5}:                    40.671875,
	{"Settings", 12}:                      40.671875,
	{"Settings", 13}:                      44.0625,
	{"Settings", 16}:                      54.265625,
	{"Accessibility", 11}:                 58.65625,
	{"Accessibility", 11.5}:               63.984375,
	{"Accessibility", 12}:                 63.984375,
	{"Accessibility", 13}:                 69.3125,
	{"Accessibility", 16}:                 85.40625,
	{"Combat preview", 11}:                77.6875,
	{"Combat preview", 11.5}:              84.796875,
	{"Combat preview", 12}:                84.796875,
	{"Combat preview", 13}:                91.828125,
	{"Combat preview", 16}:                113.09375,
	{"Enemy warnings stay visible", 11}:   133.5625,
	{"Enemy warnings stay visible", 11.5}: 145.671875,
	{"Enemy warnings stay visible", 12}:   145.671875,
	{"Enemy warnings stay visible", 13}:   157.828125,
	{"Enemy warnings stay visible", 16}:   194.359375,
	{"Élodie", 11}:                        29.96875,
	{"Élodie", 11.5}:                      32.65625,
	{"Élodie", 12}:                        32.65625,
	{"Élodie", 13}:                        35.390625,
	{"Élodie", 16}:                        43.59375,
	{"Søren", 11}:                         27.3125,
	{"Søren", 11.5}:                       29.796875,
	{"Søren", 12}:                         29.796875,
	{"Søren", 13}:                         32.265625,
	{"Søren", 16}:                         39.75,
	{"Åsa", 11}:                           17.71875,
	{"Åsa", 11.5}:                         19.34375,
	{"Åsa", 12}:                           19.34375,
	{"Åsa", 13}:                           20.953125,
	{"Åsa", 16}:                           25.796875,
	{"Łukasz", 11}:                        34.25,
	{"Łukasz", 11.5}:                      37.34375,
	{"Łukasz", 12}:                        37.34375,
	{"Łukasz", 13}:                        40.46875,
	{"Łukasz", 16}:                        49.828125,
	{"gjpqy", 11}:                         26.90625,
	{"gjpqy", 11.5}:                       29.34375,
	{"gjpqy", 12}:                         29.34375,
	{"gjpqy", 13}:                         31.796875,
	{"gjpqy", 16}:                         39.140625,
}

// Recorded is a Metrics backed by the table above. It is exact for
// SampleStrings at the sizes of the table and panics on anything else, so a
// pure layout test cannot silently measure an unrecorded run.
var Recorded Metrics = recorded{}

type recorded struct{}

func (recorded) Advance(s string, size float64) float64 {
	v, ok := recordedAdvance[advKey{s, size}]
	if !ok {
		panic(fmt.Sprintf("fonts: no recorded advance for %q at %v px", s, size))
	}
	return v
}

func vert(size float64) vmetric {
	for _, v := range recordedVertical {
		if v.size == size {
			return v
		}
	}
	panic(fmt.Sprintf("fonts: no recorded metrics at %v px", size))
}

func (recorded) Ascent(size float64) float64     { return vert(size).ascent }
func (recorded) Descent(size float64) float64    { return vert(size).descent }
func (recorded) LineHeight(size float64) float64 { return vert(size).line }

// RecordedSizes lists the sizes the table covers.
var RecordedSizes = []float64{11, 11.5, 12, 13, 16}
