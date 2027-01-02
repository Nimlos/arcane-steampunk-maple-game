//go:build !js

package main

import (
	"os"
	"testing"

	"arcanesteampunk/internal/appearance"
)

func TestLocalAppearance(t *testing.T) {
	dir := t.TempDir()
	for _, key := range []string{"HOME", "XDG_CONFIG_HOME", "AppData"} {
		t.Setenv(key, dir)
	}
	if got := loadAppearance(); got != (appearance.Look{}) {
		t.Fatal("unexpected look in a fresh profile")
	}
	for _, look := range []appearance.Look{{1, 2, 3, 1, 4, 5}, {0, 1, 2, 0, 3, 1}, {}} {
		if !saveAppearance(look) || loadAppearance() != look {
			t.Fatalf("failed to restore %v", look)
		}
	}
	if saveAppearance(appearance.Look{appearance.Body: 255}) {
		t.Fatal("invalid body saved")
	}
	for _, bad := range []string{
		"[1,2]", "[1,2,3,4,5,6]", "[1,0,0,0,0,0,1]", "[1,33,1,0,0,0]",
		"{-", `"AQAAAAAA"`, "[1,null,0,0,0,0]",
	} {
		if err := os.WriteFile(appearancePath(), []byte(bad), 0600); err != nil {
			t.Fatal(err)
		}
		if got := loadAppearance(); got != (appearance.Look{}) {
			t.Fatalf("accepted invalid profile %q as %v", bad, got)
		}
	}
}
