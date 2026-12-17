package main

import (
	"bytes"
	"sync"

	"arcanesteampunk/internal/uiparts/fonts"

	"github.com/hajimehoshi/ebiten/v2/text/v2"
)

var (
	uiFontOnce sync.Once
	uiFontSrc  *text.GoTextFaceSource
	uiFontErr  error
)

// uiFaceSource parses the embedded Liberation Serif Bold once. It reads no host
// font and has no fallback face.
func uiFaceSource() (*text.GoTextFaceSource, error) {
	uiFontOnce.Do(func() {
		uiFontSrc, uiFontErr = text.NewGoTextFaceSource(bytes.NewReader(fonts.Bold()))
	})
	return uiFontSrc, uiFontErr
}

// uiFace returns the Settings face at size logical pixels.
func uiFace(size float64) (*text.GoTextFace, error) {
	src, err := uiFaceSource()
	if err != nil {
		return nil, err
	}
	return &text.GoTextFace{Source: src, Size: size}, nil
}

// engineMetrics measures with text/v2 and implements fonts.Metrics. A face
// error panics: the embedded font is verified by tests.
type engineMetrics struct{}

var _ fonts.Metrics = engineMetrics{}

func mustFace(size float64) *text.GoTextFace {
	f, err := uiFace(size)
	if err != nil {
		panic(err)
	}
	return f
}

func (engineMetrics) Advance(s string, size float64) float64 { return text.Advance(s, mustFace(size)) }
func (engineMetrics) Ascent(size float64) float64            { return mustFace(size).Metrics().HAscent }
func (engineMetrics) Descent(size float64) float64           { return mustFace(size).Metrics().HDescent }
func (engineMetrics) LineHeight(size float64) float64 {
	m := mustFace(size).Metrics()
	return m.HAscent + m.HDescent + m.HLineGap
}
