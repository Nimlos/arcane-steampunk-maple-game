//go:build !js

package main

import (
	"os"
	"path/filepath"
)

func appearancePath() string {
	base, err := os.UserConfigDir()
	if err != nil {
		return ""
	}
	return filepath.Join(base, "beyond-the-aetherline", "appearance-v1.json")
}

func readAppearance() []byte {
	path := appearancePath()
	if path == "" {
		return nil
	}
	data, _ := os.ReadFile(path)
	return data
}

func writeAppearance(data []byte) bool {
	path := appearancePath()
	if path == "" {
		return false
	}
	dir := filepath.Dir(path)
	if os.MkdirAll(dir, 0700) != nil {
		return false
	}
	f, err := os.CreateTemp(dir, ".appearance-*.tmp")
	if err != nil {
		return false
	}
	defer os.Remove(f.Name())
	_, err = f.Write(data)
	if f.Close() != nil || err != nil {
		return false
	}
	return os.Rename(f.Name(), path) == nil
}
