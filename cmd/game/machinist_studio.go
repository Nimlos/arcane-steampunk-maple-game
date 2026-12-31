//go:build machiniststudio

package main

import "arcanesteampunk/spikes/snap-shut/sounds"

// Opt in only for private offline reviews. Ordinary builds have no
// dependency on the studio recordings, even in a prepared checkout.
func init() { studioMachinist = sounds.Files }
