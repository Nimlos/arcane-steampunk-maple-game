package main

import "syscall/js"

// The browser help sheet lives outside the canvas. Let it pause the same
// simulation as the menu without taking a full menu navigation step.
func init() {
	doc := js.Global().Get("document")
	if !doc.Truthy() {
		return
	}
	if help := doc.Call("getElementById", "help"); help.Truthy() {
		expeditionHelpOpen = func() bool { return !help.Get("hidden").Bool() }
		if keys := help.Get("sealKeys"); keys.Truthy() {
			browserSealHeld = func() bool { return keys.Get("size").Int() != 0 }
		}
	}
}
