// Command candidate verifies one Mac playtest candidate built by macbuild.
//
//	go run ./cmd/candidate -build <out>/<revision> [-regress] [-report file.md]
//
// It checks the build folder, and with -regress runs the automated groups and
// benchmarks against the same revision, then prints one Markdown report tied to
// the full commit hash. Exit status is 1 when any check fails.
// See docs/production/glasswater/candidate.md.
package main

import (
	"context"
	"flag"
	"fmt"
	"os"
	"path/filepath"

	"arcanesteampunk/internal/candidate"
)

func main() { os.Exit(run()) }

func run() int {
	build := flag.String("build", "", "published build folder, <out>/<revision> (the latest link works)")
	repo := flag.String("repo", ".", "a path inside the source checkout")
	regress := flag.Bool("regress", false, "also run the automated regression groups and benchmarks")
	report := flag.String("report", "", "write the Markdown report here, outside the checkout")
	flag.Parse()
	if *build == "" {
		fmt.Fprintln(os.Stderr, "candidate: pass -build <out>/<revision>")
		return 2
	}
	dir, err := filepath.EvalSymlinks(*build)
	if err != nil {
		fmt.Fprintln(os.Stderr, "candidate:", err)
		return 2
	}
	rep := candidate.Verify(dir, *repo)
	md := rep.Markdown()
	ok := rep.OK()
	if *regress && rep.Revision != "" && ok {
		env, res, err := candidate.Regress(context.Background(), *repo, rep.Revision, os.Stderr)
		if err != nil {
			fmt.Fprintln(os.Stderr, "candidate:", err)
			return 1
		}
		md += "\n" + candidate.Summary(env, res)
		for _, r := range res {
			ok = ok && r.OK
		}
	}
	fmt.Print(md)
	if *report != "" {
		if err := os.WriteFile(*report, []byte(md), 0o644); err != nil {
			fmt.Fprintln(os.Stderr, "candidate:", err)
			return 1
		}
	}
	if !ok {
		return 1
	}
	return 0
}
