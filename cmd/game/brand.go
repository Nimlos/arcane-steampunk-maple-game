//go:build !ebitenginevmguest && !js

package main

import (
	"bytes"
	_ "embed"
	"image"
	"image/png"

	"github.com/hajimehoshi/ebiten/v2"
	"golang.org/x/image/draw"

	"arcanesteampunk/internal/view"
)

const gameTitle = "Beyond the Aetherline"

//go:embed brand/compass.png
var compassPNG []byte

//go:embed brand/bridge.png
var bridgePNG []byte

//go:embed brand/leap.png
var logoPNG []byte

func setGameWindow(suffix string) error {
	ebiten.SetWindowTitle(gameTitle + suffix)
	return setGameIcon(compassPNG)
}

// Compose the Grand Aetherbridge still once at the game's native resolution.
func titleFrame() (*image.RGBA, error) {
	bridge, err := png.Decode(bytes.NewReader(bridgePNG))
	if err != nil {
		return nil, err
	}
	logo, err := png.Decode(bytes.NewReader(logoPNG))
	if err != nil {
		return nil, err
	}
	frame := image.NewRGBA(image.Rect(0, 0, view.Width, view.Height))
	draw.Draw(frame, frame.Bounds(), bridge, image.Point{}, draw.Src)
	size := logo.Bounds().Size().Div(2)
	at := image.Pt((view.Width-size.X)/2, 18)
	draw.CatmullRom.Scale(frame, image.Rectangle{Min: at, Max: at.Add(size)}, logo, logo.Bounds(), draw.Over, nil)
	return frame, nil
}

// Direct playtest routes begin on gameplay tick one.
func newTitle(route string) (*splash, error) {
	if route != "" {
		return nil, nil
	}
	frame, err := titleFrame()
	if err != nil {
		return nil, err
	}
	return &splash{frame: ebiten.NewImageFromImage(frame)}, nil
}
