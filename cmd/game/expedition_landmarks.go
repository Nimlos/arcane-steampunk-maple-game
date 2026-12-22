package main

import (
	"arcanesteampunk/internal/expedition"

	"github.com/hajimehoshi/ebiten/v2/vector"
)

// These are landmarks only. Always draw them behind the tested surfaces.
func (b blockout) backdrop(s *expedition.Session) {
	id := s.Map.ID
	pan := -b.x / 5
	if id == "cabin" {
		pan = s.WindowX()
	}
	bg := blockout{dst: b.dst, x: -pan}
	sky, haze := 0x81bce5, 0xffdbb0
	if id == "station" {
		sky, haze = 0xe5969d, 0xffca8b
	}
	if id == "orchard" {
		sky, haze = 0xeccb87, 0xffe6aa
	}
	if id == "sluice" {
		sky, haze = 0x798db9, 0xc0c0d3
	}
	b.dst.Fill(pigment(sky))
	bg.rect(0, 104, 1280, 98, haze)
	bg.dot(148, 78, 32, ivory)
	for x := pan/96*96 - 96; x <= pan+736; x += 96 {
		bg.dot(x, 198, 62+(x/96*13)%44, 0x8999bd)
		bg.dot(x+32, 209, 46+(x/96*31)%39, 0x647ea4)
	}
	switch id {
	case "station", "plaza", "terminal", "cabin":
		bg.city()
	}
	bg.rect(0, 199, 1280, 107, lake)
	for i := range 28 {
		bg.rect(i*47, 205+(i*29)%44, 28+i%5*7, 2, 0x93d4d8)
	}
	if id == "cabin" || id == "landing" || id == "reedbank" || id == "orchard" {
		// The violet current and floating banks replace the city in the windows.
		start := 0
		if id == "cabin" {
			start = 640
		}
		for x := start + 61; x < 1280; x += 210 {
			if x < pan-64 || x > pan+705 {
				continue
			}
			y := 96 + x%71
			bg.dot(x, y, 18, 0x68a1ac)
			bg.dot(x+16, y+5, 10, 0x68a1ac)
			bg.shape(0x67788c, x-16, y+8, x+20, y+10, x, y+34)
			// Keep distant islands rounded so they cannot suggest a one-way top.
			bg.dot(x, y+9, 15, 0x68a1ac)
			bg.rect(x, y+34, 2, 22, lilac)
			bg.dot(x, y+60, 3, lilac)
		}
		for x := start; x < 1280; x += 170 {
			bg.line(x, 218, x+88, 206, 3, lilac)
			bg.line(x+88, 206, x+170, 218, 3, lilac)
		}
	}
	switch id {
	case "station":
		for x := 0; x < 650; x += 128 {
			b.dot(x, 0, 85, slate)
			b.dot(x, 0, 80, copper)
		}
		b.rect(0, 0, 640, 25, ink)
		for x := 64; x < 640; x += 128 {
			b.line(x, 30, x, 100, 2, slate)
			b.dot(x, 105, 14, slate)
			b.dot(x, 105, 10, gold)
		}
		b.rect(0, 135, 138, 137, slate)
		b.rect(0, 142, 138, 5, gold)
		b.rect(0, 170, 138, 43, 0x7fb8ce)
		b.arch(80, 272, 74, 26, ink)
		b.arch(576, 272, 94, 42, ivory)
	case "plaza":
		b.arch(48, 272, 90, 42, slate)
		b.arch(592, 272, 90, 42, slate)
		for i := range 6 {
			b.rect(93+i*9, 217+i*9, 9, 55-i*9, 0x8c6680)
		}
		b.rect(580, 55, 24, 61, slate)
		b.dot(592, 87, 7, gold)
		b.shape(gold, 586, 87, 582, 80, 582, 94)
	case "terminal":
		b.ferry()
		b.rect(0, 183, 86, 105, slate)
		b.rect(0, 177, 90, 8, copper)
	case "cabin":
		b.cabin(s.Elapsed >= expedition.ArrivalTick)
	case "landing":
		ship := b
		ship.x -= 448
		ship.y -= 32
		ship.ferry()
	case "reedbank", "orchard":
		for i := -b.x / 79 * 79; i < 655-b.x; i += 79 {
			for j := -2; j <= 2; j++ {
				b.line(i, s.Map.Floor, i+j*6, s.Map.Floor-14-(i+j*7+20)%28, 4, fern)
			}
		}
	case "sluice":
		cx := 528 - b.x/2
		b.dot(cx, 144, 131, slate)
		b.dot(cx, 144, 120, copper)
		b.dot(cx, 144, 111, 0x8292ae)
		for _, x := range []int{cx - 110, cx + 74} {
			b.rect(x, 89, 36, 167, 0x67b1c6)
			b.rect(x+9, 89, 4, 167, 0xa0ddea)
		}
		b.rect(cx-59, 143, 118, 113, 0x8292ae)
		b.rect(0, 210, s.Map.Width, 46, 0x435979)
	}
	for _, l := range s.Map.Landmarks {
		b.landmark(l, s.Vein)
	}
}

func (b blockout) city() {
	for x := 0; x < 640; x += 48 {
		top := 92 + x/48*29%64
		b.rect(x, top, 40, 198-top, 0x6a668c)
		b.dot(x+20, top, 20, 0x6a668c)
		b.rect(x+14, top+6, 10, 19, 0xe5ad81)
	}
	b.rect(334, 80, 40, 117, slate)
	b.dot(354, 80, 20, slate)
	b.rect(352, 27, 4, 48, slate)
	b.clock(354, 96)
	b.rect(0, 168, 649, 9, slate)
	for x := 0; x < 640; x += 62 {
		b.rect(x, 176, 12, 24, slate)
	}
}

func (b blockout) clock(x, y int) {
	b.dot(x, y, 18, copper)
	b.dot(x, y, 14, ivory)
	b.line(x, y, x, y-10, 2, ink)
	b.line(x, y, x+7, y+3, 2, ink)
}

func (b blockout) arch(x, y, h, r, fill int) {
	b.dot(x, y-h, r+6, copper)
	b.rect(x-r-6, y-h, 2*r+12, h, copper)
	b.dot(x, y-h, r, fill)
	b.rect(x-r, y-h, 2*r, h, fill)
}

func (b blockout) shape(c int, xy ...int) {
	var path vector.Path
	path.MoveTo(float32(b.x+xy[0]), float32(b.y+xy[1]))
	for i := 2; i < len(xy); i += 2 {
		path.LineTo(float32(b.x+xy[i]), float32(b.y+xy[i+1]))
	}
	path.Close()
	var op vector.DrawPathOptions
	op.ColorScale.ScaleWithColor(pigment(c))
	vector.FillPath(b.dst, &path, nil, &op)
}

// The two piers share a hull at the same scale. Only the terminal camera
// can see the fork, and only after walking past it can one see the eye.
func (b blockout) ferry() {
	b.shape(0x8550a4, 76, 45, 158, 66, 242, 136, 260, 184, 158, 229, 94, 237, 160, 169)
	b.shape(lilac, 90, 56, 150, 79, 238, 156, 169, 150)
	b.shape(lilac, 111, 230, 167, 182, 242, 173, 165, 218)
	b.line(80, 48, 240, 154, 3, gold)
	b.line(97, 234, 240, 176, 3, gold)
	b.shape(lilac, 426, 12, 578, 23, 688, 106, 546, 104)
	b.shape(slate, 220, 140, 362, 86, 670, 69, 840, 100, 946, 178, 865, 242, 746, 275, 394, 275, 220, 193)
	b.shape(0x735494, 240, 146, 365, 92, 670, 75, 836, 106, 936, 178, 854, 223, 368, 223)
	b.rect(215, 138, 16, 61, copper)
	b.rect(218, 138, 4, 61, gold)
	for x := 328; x <= 808; x += 48 {
		b.arch(x, 214, 78, 18, 0xa9d2e6)
		b.rect(x-16, 178, 32, 36, 0xeab380)
		b.rect(x-1, 120, 2, 94, copper)
	}
	b.rect(299, 214, 541, 4, gold)
	b.shape(lilac, 257, 190, 466, 223, 405, 250, 323, 236)
	b.line(260, 193, 403, 246, 3, gold)
	b.dot(880, 176, 16, gold)
	b.dot(880, 176, 11, ink)
	b.dot(884, 172, 4, ivory)
	b.arch(576, 288, 131, 52, gold)
	b.arch(576, 288, 131, 44, ivory)
}

func (b blockout) cabin(docked bool) {
	b.rect(0, 0, 640, 66, slate)
	b.rect(0, 65, 640, 5, gold)
	b.rect(0, 240, 640, 32, slate)
	for x := 0; x <= 640; x += 80 {
		b.rect(x-6, 64, 12, 180, copper)
		b.rect(x-2, 64, 3, 180, gold)
		b.dot(x, 76, 23, slate)
		b.dot(x, 99, 6, gold)
	}
	b.rect(0, 235, 640, 5, copper)
	b.rect(100, 50, 94, 5, copper)
	for i := range 3 {
		b.rect(106+i*29, 28, 24, 22, copper)
		b.rect(112+i*29, 28, 3, 22, gold)
	}
	for x := 80; x < 640; x += 400 {
		b.shape(fern, x-21, 68, x+21, 68, x+4, 157, x+19, 209, x-19, 209, x-4, 157)
		b.rect(x-8, 150, 16, 6, gold)
	}
	b.clock(480, 95)
	b.rect(0, 0, 90, 272, slate)
	door := ink
	if docked {
		door = ivory
	}
	b.arch(48, 272, 90, 32, door)
}

func (b blockout) landmark(l expedition.Landmark, vein bool) {
	x, y := l.X, l.Y
	switch l.Name {
	case "Conductor", "Mechanic", "Attendant", "Pier steward":
		b.dot(x, y-38, 8, 0xdeb18d)
		b.rect(x-8, y-30, 16, 30, ink)
		b.rect(x-6, y-28, 12, 21, fern)
		b.rect(x-10, y-44, 20, 4, ink)
		b.rect(x-7, y-47, 14, 3, gold)
	case "Floating trunk":
		b.rect(x-22, y-12, 44, 24, copper)
		b.rect(x-22, y-2, 44, 4, gold)
		b.rect(x-17, y+14, 34, 2, lilac)
	case "Fountain":
		b.rect(x-8, y-61, 16, 61, slate)
		for _, d := range []int{-1, 1} {
			b.line(x, y-58, x+32*d, y-24, 4, mint)
		}
		b.rect(x-45, y-24, 90, 9, mint)
		b.rect(x-48, y-15, 96, 15, slate)
		b.shape(lilac, x, y-111, x+14, y-90, x, y-69, x-14, y-90)
	case "Commission":
		b.rect(x-34, y-79, 68, 79, slate)
		b.rect(x-39, y-79, 78, 6, gold)
		b.dot(x, y-49, 16, copper)
		b.label(x, y-49, 15, ivory, "M")
	case "Lift":
		b.rect(x-21, 0, 5, y, slate)
		b.rect(x+16, 0, 5, y, slate)
		b.rect(x-25, y-61, 50, 59, copper)
	case "Ticket clock":
		b.clock(x, y)
	case "Tea cart":
		b.rect(x-23, y-31, 46, 23, copper)
		b.rect(x-23, y-34, 46, 4, gold)
		b.dot(x+12, y-42, 8, ivory)
		for _, u := range []int{x - 15, x + 15} {
			b.dot(u, y-7, 7, ink)
		}
	case "Koi chime":
		b.rect(x, y-32, 2, 32, gold)
		b.dot(x, y, 11, gold)
		b.shape(gold, x-8, y, x-21, y+9, x-21, y-9)
	case "Bench":
		b.rect(x-37, y-37, 74, 29, copper)
		b.rect(x-40, y-19, 80, 6, gold)
	case "Mana pipe":
		b.rect(x-7, 0, 14, y, copper)
		b.rect(x-4, 0, 8, y, lilac)
	case "Telescope":
		b.line(x, y-53, x-15, y, 4, ink)
		b.line(x, y-53, x+15, y, 4, ink)
		b.line(x-22, y-42, x+27, y-66, 11, copper)
		b.dot(x+27, y-66, 9, gold)
	case "Willow", "Great willow", "Fruit tree":
		b.rect(x-15, 57, 30, max(y, 256)-57, 0x64516b)
		for i := -2; i <= 2; i++ {
			u := x + i*61
			b.line(x, 140, u, 47, 16, 0x64516b)
			b.dot(u, 25, 55, fern)
			if l.Name == "Fruit tree" {
				b.dot(u, 75, 11, gold)
			} else {
				b.rect(u, 48, 10, 53+i*12, fern)
				b.dot(u+4, 103+i*12, 5, lilac)
			}
		}
	case "Picking ladder":
		for i := 0; i <= 7; i++ {
			b.rect(x-13, y-12*i, 26, 3, copper)
		}
		for _, u := range []int{x - 13, x + 10} {
			b.rect(u, y-92, 3, 92, copper)
		}
	case "Grotto":
		b.arch(x, y, 61, 72, slate)
	case "Vein candidate":
		if vein {
			b.dot(x, y-11, 10, lilac)
		}
	case "Footbridge":
		for i := -80; i <= 80; i += 40 {
			b.rect(x+i, y-32, 5, 32, slate)
		}
		b.rect(x-80, y-28, 165, 3, copper)
	case "Root door":
		b.arch(x, y, 26, 16, slate)
	case "Lookout arch":
		b.arch(x, y, 108, 52, 0xffdaac)
	}
}
