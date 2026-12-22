//go:build ignore

// Build one standalone studio page using the game's own patrol and pose clocks.
// Run in this folder with go run review.go dormouse (or ram) and redirect stdout.
package main

import (
	"bytes"
	"encoding/base64"
	"encoding/json"
	"fmt"
	"image/png"
	"os"
	"strings"

	"arcanesteampunk/internal/creatureview"
	"arcanesteampunk/internal/hud"
	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/travellerframes"
	"arcanesteampunk/internal/travellerview"
	"arcanesteampunk/internal/tuning"
)

type sample struct {
	X, Y, Face, Frame, HP int
	Wave                  int
	Animals               [][3]int // camera X, frame in the study, remaining health
}

func capture(ram, action bool) []sample {
	t, err := tuning.Default()
	if err != nil {
		panic(err)
	}
	atlas, _, err := travellerframes.Load()
	if err != nil {
		panic(err)
	}
	// The camera is fixed at x320. Both traces exercise only the lower path.
	kind, xs, lo, width, player, end := level.KindOrdinary, []int{480, 640}, 352, 416, 832, 800
	if ram {
		kind, xs, lo, width, player, end = level.KindTough, []int{640}, 528, 224, 496, 610
	}
	if action {
		if ram {
			end = 251
		} else {
			player, end = 96, 220
		}
	}
	m := &level.Map{W: 80, H: 23, TileSize: 16, Solid: make([]bool, 80*23),
		Spawn: level.Point{X: player, Y: 256}, Areas: []level.Area{{Name: "bank", Rect: level.Rect{X: lo, Y: 0, W: width, H: 368}}}}
	for n := 80 * 16; n < len(m.Solid); n++ {
		m.Solid[n] = true
	}
	for i, x := range xs {
		m.Monsters = append(m.Monsters, level.Monster{ID: i + 1, At: level.Point{X: x, Y: 256}, Kind: kind, Area: "bank"})
	}
	w := sim.New(t, m)
	if ram && action {
		w.Monsters[0].Dir = -1
	}
	if !ram {
		if action {
			w.Progress = sim.Progress{Level: 1, Skill: sim.Sweep}
		} else {
			w.Player.Facing = -1
		}
	}
	a := travellerview.New(atlas, w)
	h := creatureview.New(w)
	var frames []sample
	for step := 0; step <= end; step++ {
		if step > 0 {
			var c sim.Command
			if action && ram && step > 123 {
				c = sim.Command{Jump: step == 124, Move: 1}
			}
			if action && !ram {
				c.Move = 1
				c.Skill = step == 156
				if step > 164 {
					c.Move = -1
				}
				if step > 190 {
					c.Move = 0
				}
			}
			w.Step(c)
			a.Observe(w, c)
			h.Observe(w)
		}
		if action && !ram && step < 104 {
			continue
		}
		f := sample{X: hud.Pixels(w.Player.X) - 320, Y: hud.Pixels(w.Player.Y), Face: a.Facing(), Frame: a.Frame(), HP: w.Player.HP, Wave: -1}
		if fx, pose := a.Effect(); fx != nil {
			f.Wave = pose
		}
		for i, b := range w.Monsters {
			f.Animals = append(f.Animals, [3]int{hud.Pixels(b.X) - 320, h.Pose(i).Frame, b.HP})
		}
		if !ram && !action && step == 136 && f.Animals[1][0]-f.Animals[0][0] != 24 {
			panic("spacing changed")
		}
		if action && step == 164 {
			if ram && (f.X != 279 || f.Y != 256 || f.HP != 100) {
				panic("ram clearance changed")
			}
			if !ram && (f.Animals[0][2] != 20 || f.Animals[1][2] != 20) {
				panic("Sweep changed")
			}
		}
		frames = append(frames, f)
	}
	return frames
}

func read(path string) []byte {
	b, err := os.ReadFile(path)
	if err != nil {
		panic(err)
	}
	return b
}

func checkCells(blob []byte, ram bool) {
	im, err := png.Decode(bytes.NewReader(blob))
	if err != nil {
		panic(err)
	}
	if im.Bounds().Dx() != 2048 || im.Bounds().Dy() != 64 {
		panic("expected 32 poses")
	}
	w, h := 20, 16
	if ram {
		w, h = 40, 32
	}
	for i := range 32 {
		foot := false
		for x := range 64 {
			for y := range 64 {
				_, _, _, a := im.At(64*i+x, y).RGBA()
				if a == 0 {
					continue
				}
				if x < 32-w/2 || x >= 32+w/2 || y < 56-h || y >= 56 {
					panic(fmt.Sprintf("frame %d outside body (%d,%d)", i+1, x, y))
				}
				foot = foot || y == 55
			}
		}
		if !foot {
			panic(fmt.Sprintf("frame %d floats", i+1))
		}
	}
}

func main() {
	if len(os.Args) != 2 || (os.Args[1] != "dormouse" && os.Args[1] != "ram") {
		panic("choose dormouse or ram")
	}
	name := os.Args[1]
	ram := name == "ram"
	const studies = "../../art/studies/"
	actor := "bellfruit-dormouse/dormouse"
	portrait := "../../art/targets/bellfruit-dormouse-v3"
	if ram {
		actor = "sluice-river-ram/ram"
		portrait = "ram-v1"
	}
	files := map[string]string{
		"portrait": portrait,
		"actor":    studies + actor,
		"sky":      studies + "glasswater-morning-sky/morning-sky",
		"horizon":  studies + "glasswater-distant-wetland/distant-wetland",
		"lake":     studies + "motion-20/water-surface",
		"flow":     studies + "motion-20/violet-current",
		"reeds":    studies + "motion-20/bank-vegetation-cluster",
		"stage":    studies + "glasswater-field-guide/setting",
		"hero":     "../../../internal/travellerframes/atlas",
	}
	if !ram {
		files["fruit"] = studies + "bellfruit-dormouse/bellfruit"
		files["wave"] = "../../../internal/travellerframes/fx-palm-wave"
	}
	for key, file := range files {
		b := read(file + ".png")
		if key == "actor" {
			checkCells(b, ram)
		}
		files[key] = "data:image/png;base64," + base64.StdEncoding.EncodeToString(b)
	}
	data, err := json.Marshal(map[string]any{"ram": ram, "files": files, "patrol": capture(ram, false), "action": capture(ram, true)})
	if err != nil {
		panic(err)
	}
	fmt.Print(strings.Replace(string(read("review.html")), "/*STUDY*/", string(data), 1))
}
