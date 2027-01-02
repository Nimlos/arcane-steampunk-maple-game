package main

import (
	"image"
	"image/color"
	"log"
	"maps"

	"github.com/hajimehoshi/ebiten/v2"
	"github.com/hajimehoshi/ebiten/v2/colorm"
	"github.com/hajimehoshi/ebiten/v2/inpututil"
	"github.com/hajimehoshi/ebiten/v2/text/v2"

	"arcanesteampunk/internal/charscreen"
	"arcanesteampunk/internal/invscreen"
	"arcanesteampunk/internal/journalscreen"
	"arcanesteampunk/internal/menu"
	"arcanesteampunk/internal/skillscreen"
)

// The Character review fixtures: fail the next commit, pass ten seconds of
// effect time, and show the next sample Effects list.
const (
	failNextKey  = ebiten.KeyF5
	skipTimeKey  = ebiten.KeyF6
	cycleListKey = ebiten.KeyF7
)

// readCharacter adds the pointer and review fixtures for the Character tab.
func readCharacter(b *menu.Buttons) {
	if inpututil.IsMouseButtonJustPressed(ebiten.MouseButtonLeft) {
		b.Click = true
		b.ClickX, b.ClickY = ebiten.CursorPosition()
	}
	b.FailNext = inpututil.IsKeyJustPressed(failNextKey)
	b.SkipTime = inpututil.IsKeyJustPressed(skipTimeKey)
	b.CycleList = inpututil.IsKeyJustPressed(cycleListKey)
}

var characterSheets map[string]*ebiten.Image

func characterSheet(name string) *ebiten.Image {
	if characterSheets == nil {
		all, err := charscreen.Sheets()
		if err != nil {
			log.Fatalf("character art: %v", err)
		}
		more, err := invscreen.Sheets()
		if err != nil {
			log.Fatalf("inventory art: %v", err)
		}
		maps.Copy(all, more)
		skillArt, err := skillscreen.Sheets()
		if err != nil {
			log.Fatalf("skills art: %v", err)
		}
		maps.Copy(all, skillArt)
		journalArt, err := journalscreen.Sheets()
		if err != nil {
			log.Fatalf("journal art: %v", err)
		}
		maps.Copy(all, journalArt)
		characterSheets = map[string]*ebiten.Image{}
		for n, img := range all {
			characterSheets[n] = ebiten.NewImageFromImage(img)
		}
	}
	return characterSheets[name]
}

// whitePixel is stretched and tinted to blend a fill over the picture.
var whitePixel *ebiten.Image

func blendRect(dst *ebiten.Image, op charscreen.Op) {
	if whitePixel == nil {
		// A stretched texel can sample its neighbour at the right or bottom
		// edge on Mac. Keep the surrounding texels white as well.
		tile := ebiten.NewImage(3, 3)
		tile.Fill(color.White)
		whitePixel = tile.SubImage(image.Rect(1, 1, 2, 2)).(*ebiten.Image)
	}
	o := &ebiten.DrawImageOptions{}
	o.GeoM.Scale(float64(op.At.Dx()), float64(op.At.Dy()))
	o.GeoM.Translate(float64(op.At.Min.X), float64(op.At.Min.Y))
	o.ColorScale.ScaleWithColor(op.Color)
	dst.DrawImage(whitePixel, o)
}

// drawOps draws a screen's display list.
func drawOps(dst *ebiten.Image, ops []charscreen.Op) {
	drawPlayerOps(dst, ops, nil)
}

// Keep each player's own art out of the global cache of study sheets.
func drawPlayerOps(dst *ebiten.Image, ops []charscreen.Op, player map[string]*ebiten.Image) {
	for _, op := range ops {
		x, y := float64(op.At.Min.X), float64(op.At.Min.Y)
		switch op.Kind {
		case charscreen.Fill:
			blendRect(dst, op)
		case charscreen.Sprite:
			sheet := player[op.Sheet]
			if sheet == nil {
				sheet = characterSheet(op.Sheet)
			}
			img := sheet.SubImage(op.Src.Add(sheet.Bounds().Min)).(*ebiten.Image)
			if op.Color.A == 0 {
				o := &ebiten.DrawImageOptions{}
				if op.Scale > 1 {
					o.GeoM.Scale(float64(op.Scale), float64(op.Scale))
				}
				o.GeoM.Translate(x, y)
				dst.DrawImage(img, o)
				continue
			}
			var cm colorm.ColorM
			cm.Scale(0, 0, 0, 1)
			cm.Translate(float64(op.Color.R)/255, float64(op.Color.G)/255, float64(op.Color.B)/255, 0)
			o := &colorm.DrawImageOptions{}
			o.GeoM.Translate(x, y)
			colorm.DrawImage(dst, img, cm, o)
		case charscreen.Text:
			face := mustFace(op.Size)
			o := &text.DrawOptions{}
			o.SecondaryAlign = text.AlignCenter
			w, limit := text.Advance(op.Text, face), float64(op.At.Dx())
			squeeze := min(1, limit/max(w, 1))
			o.GeoM.Scale(squeeze, 1)
			switch op.Align {
			case charscreen.Centre:
				x -= w * squeeze / 2
			case charscreen.Right:
				x -= w * squeeze
			}
			o.GeoM.Translate(float64(int(x+.5)), y)
			o.ColorScale.ScaleWithColor(op.Color)
			text.Draw(dst, op.Text, face, o)
		}
	}
}
