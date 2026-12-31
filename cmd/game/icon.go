//go:build !darwin || ios

package main

import (
	"bytes"
	"image"
	"image/png"

	"github.com/hajimehoshi/ebiten/v2"
	"golang.org/x/image/draw"
)

func setGameIcon(data []byte) error {
	dial, err := png.Decode(bytes.NewReader(data))
	if err != nil {
		return err
	}
	var icons []image.Image
	for _, size := range []int{16, 32, 48, 64, 128, 256} {
		icon := image.NewRGBA(image.Rect(0, 0, size, size))
		draw.CatmullRom.Scale(icon, icon.Bounds(), dial, dial.Bounds(), draw.Src, nil)
		icons = append(icons, icon)
	}
	ebiten.SetWindowIcon(icons)
	return nil
}
