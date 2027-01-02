package main

import (
	"fmt"
	"io"
	"log"
	"os"
	"path/filepath"
	"runtime"
	"runtime/debug"
	"time"

	"github.com/hajimehoshi/ebiten/v2"

	"arcanesteampunk/internal/playtest"
)

// The desktop packager builds from a Git archive with VCS stamping disabled.
var playtestBuild string

func buildLabel() string {
	if playtestBuild != "" {
		return playtestBuild
	}
	if info, ok := debug.ReadBuildInfo(); ok {
		for _, setting := range info.Settings {
			if setting.Key == "vcs.revision" {
				return setting.Value
			}
		}
	}
	return "development"
}

type crashLog struct {
	file     *os.File
	previous io.Writer
	events   *log.Logger
	area     string
}

func desktopCrashLog() *crashLog {
	switch runtime.GOOS {
	case "windows", "darwin", "linux":
		cache, _ := os.UserCacheDir()
		return startCrashLog(cache, os.TempDir())
	}
	return nil
}

// Write directly to a unique file from launch. Even if the OS terminates the
// process without a Go traceback, the last completed writes can still help.
func startCrashLog(roots ...string) *crashLog {
	now := time.Now()
	for _, root := range roots {
		if root == "" {
			continue
		}
		dir := filepath.Join(root, "beyond-the-aetherline", "crashes")
		if err := os.MkdirAll(dir, 0700); err != nil {
			continue
		}
		f, err := os.CreateTemp(dir, now.Format("crash-20060102-150405-")+"*.txt")
		if err != nil {
			continue
		}
		_, err = fmt.Fprintf(f, "Beyond the Aetherline  %s\nStarted %s  %s/%s  %s\n",
			buildLabel(), now.Format(time.RFC3339), runtime.GOOS, runtime.GOARCH, runtime.Version())
		if err != nil || f.Sync() != nil {
			f.Close()
			os.Remove(f.Name())
			continue
		}
		c := &crashLog{file: f, previous: log.Writer(), events: log.New(f, "", log.LstdFlags)}
		// In a Windows GUI build stderr may be unavailable. Write the file
		// first so log.Fatal reaches it before exiting the process.
		log.SetOutput(io.MultiWriter(f, c.previous))
		if err := debug.SetCrashOutput(f, debug.CrashOptions{}); err != nil {
			log.Printf("Could not enable Go crash traces: %v", err)
		}
		return c
	}
	return nil
}

// Keep progress details in the report without adding noise to the console.
func (c *crashLog) note(format string, args ...any) {
	if c != nil {
		c.events.Printf(format, args...)
	}
}

// Call only after a normal return. A defer would remove the report while
// unwinding a panic, before the runtime writes its stack trace.
func (c *crashLog) cleanExit() {
	if c == nil {
		return
	}
	log.SetOutput(c.previous)
	debug.SetCrashOutput(nil, debug.CrashOptions{})
	c.file.Close()
	os.Remove(c.file.Name())
}

func (g *game) recordArea() {
	c := g.crash
	if c == nil {
		return
	}
	var area string
	switch {
	case g.machinist.Active():
		area = "machinist"
	case g.vanguard.Active():
		area = "vanguard"
	case g.route != nil:
		area = g.route.Map.ID
	default:
		area = [...]string{
			playtest.Expedition: "pump",
			playtest.Platform:   "platform",
			playtest.Arena:      "arena",
		}[g.session.Current]
	}
	if c.area == "" {
		var info ebiten.DebugInfo
		ebiten.ReadDebugInfo(&info)
		c.note("Graphics %s, audio enabled %t", info.GraphicsLibrary, g.sound != nil)
	}
	if c.area != area {
		c.note("Area %s", area)
		c.area = area
	}
}
