// Command game is the fixture for factory/bin/capture's end-to-end test: a white 10x10 square on a
// black 320x180 screen. The square starts at x=10 and moves 2 px per tick while ArrowRight or the
// gamepad's standard LeftRight button is held.
package main

import (
	"image/color"
	"log"

	"github.com/hajimehoshi/ebiten/v2"
)

const (
	screenWidth  = 320
	screenHeight = 180
	squareSize   = 10
	speed        = 2
)

type game struct {
	x      int
	square *ebiten.Image
}

func (g *game) Update() error {
	if ebiten.IsKeyPressed(ebiten.KeyArrowRight) || padRight() {
		g.x += speed
	}
	return nil
}

// padRight reports whether any standard-layout gamepad holds its LeftRight button.
func padRight() bool {
	for _, id := range ebiten.AppendGamepadIDs(nil) {
		if ebiten.IsStandardGamepadButtonPressed(id, ebiten.StandardGamepadButtonLeftRight) {
			return true
		}
	}
	return false
}

func (g *game) Draw(screen *ebiten.Image) {
	screen.Fill(color.Black)
	op := &ebiten.DrawImageOptions{}
	op.GeoM.Translate(float64(g.x), (screenHeight-squareSize)/2)
	screen.DrawImage(g.square, op)
}

func (g *game) Layout(outsideWidth, outsideHeight int) (int, int) {
	return screenWidth, screenHeight
}

func main() {
	square := ebiten.NewImage(squareSize, squareSize)
	square.Fill(color.White)
	ebiten.SetWindowSize(screenWidth*2, screenHeight*2)
	ebiten.SetWindowTitle("capture fixture")
	if err := ebiten.RunGame(&game{x: 10, square: square}); err != nil {
		log.Fatal(err)
	}
}
