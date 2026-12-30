// Package data holds the game's data files, built into the binary.
package data

import "embed"

// TuningFile is the name of the box playtest's tuning file in FS.
const TuningFile = "tuning.json"

// ExpeditionFile is the name of the box expedition's Tiled map in FS.
const ExpeditionFile = "maps/box-expedition.tmj"

// FS holds the data files.
//
//go:embed tuning.json maps/box-expedition.tmj routes/caelbridge/*.json routes/fern-pools.json routes/hunts/*.json world/*.json
var FS embed.FS
