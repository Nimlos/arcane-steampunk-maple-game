//go:build !ios

package main

import (
	"unsafe"

	"github.com/ebitengine/purego/objc"
)

// arcane_play launches a bare executable without an app bundle. AppKit
// owns the Dock icon on macOS, where SetWindowIcon has no effect.
func setGameIcon(png []byte) error {
	app := objc.ID(objc.GetClass("NSApplication")).Send(objc.RegisterName("sharedApplication"))
	alloc := objc.RegisterName("alloc")
	release := objc.RegisterName("release")
	data := objc.ID(objc.GetClass("NSData")).Send(alloc).Send(
		objc.RegisterName("initWithBytes:length:"), unsafe.Pointer(&png[0]), uintptr(len(png)))
	defer data.Send(release)
	icon := objc.ID(objc.GetClass("NSImage")).Send(alloc).Send(objc.RegisterName("initWithData:"), data)
	if icon != 0 {
		app.Send(objc.RegisterName("setApplicationIconImage:"), icon)
		icon.Send(release)
	}
	return nil
}
