package main

import "syscall/js"

const appearanceKey = "beyond-the-aetherline.appearance.v1"

// Accessing the property itself can throw SecurityError. A JS method call
// lets syscall/js turn the exception into a recoverable Go panic.
func browserStorage() js.Value {
	return js.Global().Get("Reflect").Call("get", js.Global(), "localStorage")
}

// Browsers may deny local storage on an offline file or in private mode.
// Leave the player free to use the editor for this session in either case.
func readAppearance() []byte {
	defer func() { _ = recover() }()
	v := browserStorage().Call("getItem", appearanceKey)
	if v.Type() != js.TypeString {
		return nil
	}
	return []byte(v.String())
}

func writeAppearance(data []byte) bool {
	defer func() { _ = recover() }()
	browserStorage().Call("setItem", appearanceKey, string(data))
	return true
}
