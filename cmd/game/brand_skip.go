//go:build ebitenginevmguest || js

package main

// Scripted captures start on the first gameplay tick. The offline browser
// shell displays the logo and favicon while the game loads.
func setGameWindow(string) error       { return nil }
func newTitle(string) (*splash, error) { return nil, nil }
