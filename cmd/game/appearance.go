package main

import (
	"encoding/json"

	"arcanesteampunk/internal/appearance"
)

// The playtest has a single local traveller. Store only their visual choices,
// independently of quests, progression and either borrowed kit.
func loadAppearance() appearance.Look {
	var look appearance.Look
	// Require an array of numbers. A plain []uint8 also accepts base64
	// strings and silently treats missing values written as null as zero.
	var values []*uint8
	raw := readAppearance()
	if len(raw) > 256 || json.Unmarshal(raw, &values) != nil || len(values) != len(look) {
		return appearance.Look{}
	}
	for i, value := range values {
		if value == nil {
			return appearance.Look{}
		}
		look[i] = *value
	}
	if !look.Valid() {
		return appearance.Look{}
	}
	return look
}

func saveAppearance(look appearance.Look) bool {
	if !look.Valid() {
		return false
	}
	raw, err := json.Marshal(look)
	return err == nil && writeAppearance(raw)
}
