// Command macbuild builds the game for macOS from the latest main revision.
//
//	go run ./cmd/macbuild                     # both architectures, origin/main
//	go run ./cmd/macbuild -arch arm64         # Apple silicon only
//
// It fetches origin main, exports that commit outside the checkout,
// cross-compiles ./cmd/game for darwin, checks each binary, and publishes
// <out>/<revision>/ with build.json, then points <out>/latest at it. On success
// it prints the published folder on stdout and exits 0. On failure it prints
// "macbuild: FAILED ..." on stderr, exits 1, and publishes nothing.
// See docs/macos-build.md.
package main

import (
	"context"
	"flag"
	"fmt"
	"os"
	"path/filepath"
	"strings"

	"arcanesteampunk/internal/macbuild"
)

func main() {
	os.Exit(run())
}

func run() int {
	defOut := ""
	if dir, err := os.UserCacheDir(); err == nil {
		defOut = filepath.Join(dir, "arcanesteampunk", "macos")
	}
	out := flag.String("out", defOut, "output folder, outside the checkout")
	arch := flag.String("arch", strings.Join(macbuild.Arches, ","), "comma-separated darwin architectures: arm64, amd64")
	remote := flag.String("remote", "origin", "remote to fetch")
	branch := flag.String("branch", "main", "branch to fetch and build")
	ref := flag.String("ref", "", "revision to build instead of <remote>/<branch>")
	fetch := flag.Bool("fetch", true, "fetch <remote> <branch> before building")
	repo := flag.String("repo", ".", "a path inside the source checkout")
	flag.Parse()

	if *out == "" {
		fmt.Fprintln(os.Stderr, "macbuild: FAILED: no output folder: pass -out")
		return 1
	}
	abs, err := filepath.Abs(*out)
	if err != nil {
		fmt.Fprintf(os.Stderr, "macbuild: FAILED: %v\n", err)
		return 1
	}
	var arches []string
	for _, a := range strings.Split(*arch, ",") {
		if a = strings.TrimSpace(a); a != "" {
			arches = append(arches, a)
		}
	}
	res, err := macbuild.Run(context.Background(), macbuild.Config{
		Repo: *repo, Remote: *remote, Branch: *branch, Fetch: *fetch, Ref: *ref,
		Out: abs, Arches: arches, Log: os.Stderr,
	})
	if err != nil {
		fmt.Fprintf(os.Stderr, "macbuild: FAILED at %v\n", err)
		fmt.Fprintln(os.Stderr, "macbuild: nothing was published; the last good build, if any, and its latest link are unchanged")
		return 1
	}
	for _, b := range res.Info.Binaries {
		fmt.Fprintf(os.Stderr, "macbuild: ok darwin/%s %s sha256 %s\n", b.Arch, b.File, b.SHA256)
	}
	fmt.Println(res.Dir)
	return 0
}
