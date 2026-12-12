// Command gamelint checks the game's data files and writes one JSON report to
// stdout. It needs no display. Run it from the repository root:
//
//	go run ./cmd/gamelint
//
// It exits 0 when every check passes, 1 when a check fails or is skipped, and
// 2 when its flags are wrong. See README.md next to this file.
package main

import (
	"flag"
	"fmt"
	"io"
	"io/fs"
	"os"

	"arcanesteampunk/internal/gamelint"
)

// The exit statuses.
const (
	exitClean    = 0
	exitProblems = 1
	exitUsage    = 2
)

func main() {
	os.Exit(run(os.Args[1:], os.Stdout, os.Stderr))
}

// run runs gamelint with args and returns its exit status.
func run(args []string, stdout, stderr io.Writer) int {
	flags := flag.NewFlagSet("gamelint", flag.ContinueOnError)
	flags.SetOutput(stderr)
	root := flags.String("root", ".", "the repository root; the file flags are relative to it")
	files := gamelint.DefaultFiles
	flags.StringVar(&files.Tuning, "tuning", files.Tuning, "the tuning file")
	flags.StringVar(&files.Map, "map", files.Map, "the expedition's Tiled map")
	if err := flags.Parse(args); err != nil {
		return exitUsage
	}
	if flags.NArg() > 0 {
		fmt.Fprintf(stderr, "gamelint: unexpected argument %q\n", flags.Arg(0))
		return exitUsage
	}
	for _, f := range []string{files.Tuning, files.Map} {
		if !fs.ValidPath(f) {
			fmt.Fprintf(stderr, "gamelint: %q is not a slash-separated path inside -root, such as data/tuning.json\n", f)
			return exitUsage
		}
	}
	r := gamelint.Run(os.DirFS(*root), files, gamelint.Checks)
	if err := gamelint.Write(stdout, r); err != nil {
		fmt.Fprintf(stderr, "gamelint: %v\n", err)
		return exitProblems
	}
	if !r.OK {
		return exitProblems
	}
	return exitClean
}
