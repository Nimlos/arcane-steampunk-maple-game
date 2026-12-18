// Package settings holds the Settings 01 UI roles and the checks that guard
// internal sheets. It never imports Ebitengine.
//
// The 16 roles are generated from the Settings 01 UI palette B table in
// docs/art/style-guide.md. They are for Settings surfaces, labels, skill
// identifiers and preview warnings only, and stay out of world sprites.
package settings

//go:generate go run ./gen -guide ../../../docs/art/style-guide.md -out roles_gen.go

import "image/color"

// RoleCount is the number of named roles in palette B.
const RoleCount = 16

// Role is one named sRGB solid.
type Role struct {
	Key, Name string
	RGB       [3]uint8
}

// Color returns the role as an opaque colour.
func (r Role) Color() color.NRGBA { return color.NRGBA{r.RGB[0], r.RGB[1], r.RGB[2], 255} }

// Lookup returns the role with key.
func Lookup(key string) (Role, bool) {
	for _, r := range Roles {
		if r.Key == key {
			return r, true
		}
	}
	return Role{}, false
}

// RoleOf returns the role whose solid is rgb.
func RoleOf(rgb [3]uint8) (Role, bool) {
	for _, r := range Roles {
		if r.RGB == rgb {
			return r, true
		}
	}
	return Role{}, false
}
