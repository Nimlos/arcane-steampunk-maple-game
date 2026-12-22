package main

import (
	"image"
	"strconv"

	"arcanesteampunk/internal/combathud"
	"arcanesteampunk/internal/quest"
)

type fieldSeal struct {
	frame, mark image.Rectangle
	count       string
	focused     bool
}

// Keep the same slot number, row and shortcut after a neighbouring quest
// is untracked. Turning off the map moves the entire stack together.
func fieldSeals(j *quest.Journal, focused int, minimap bool) [quest.Slots]fieldSeal {
	var seals [quest.Slots]fieldSeal
	for i, line := range j.TrackerModel() {
		if line.ID == "" {
			continue
		}
		r := combathud.QuestRow(i)
		if !minimap {
			r = r.Add(image.Pt(0, 8-combathud.QuestRow(0).Min.Y))
		}
		count := strconv.Itoa(line.Progress) + "/" + strconv.Itoa(line.Goal)
		// At 10 px each extra digit adds five pixels in the HUD typeface.
		r.Max.X += 5 * max(0, len(count)-3)
		seals[i] = fieldSeal{
			frame: r, mark: image.Rect(20*i, 0, 20*(i+1), 20),
			count: count, focused: i == focused,
		}
	}
	return seals
}

func (h *fieldHUD) drawSeals(b blockout, j *quest.Journal, focused int, minimap bool) {
	for _, seal := range fieldSeals(j, focused, minimap) {
		if seal.count == "" {
			continue
		}
		r := seal.frame
		x, y := r.Min.X, r.Min.Y
		back := 0x121329
		if seal.focused {
			b.plaque(x-2, y-2, r.Dx()+4, r.Dy()+4, 6, 0xfff1c8)
			b.plaque(x-1, y-1, r.Dx()+2, r.Dy()+2, 5, dialogueShade)
			back = 0x44303a
		}
		b.plaque(x, y, r.Dx(), r.Dy(), 4, 0xffc369)
		b.plaque(x+1, y+1, r.Dx()-2, r.Dy()-2, 3, back)
		b.stamp(h.marks, seal.mark, x-1, y-1)
		b.label(x+(r.Dx()+15)/2, y+9, 10, 0xffefd2, seal.count)
	}
}
