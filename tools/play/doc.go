// Package play holds arcane_play, the Mac launcher that builds the latest main
// on the desktop over SSH, downloads the binary for the Mac's architecture, and
// starts it locally. The launcher is the POSIX shell script arcane_play in this
// folder, so the Mac needs no Go. smoke_test.sh is its smoke test on a real Mac.
//
// The Go tests here run the script against a fake desktop: an ssh that runs the
// remote command in a temporary home folder, and a go that stands in for
// cmd/macbuild. See setup/linux-desktop.md, "Play the latest main on the
// laptop".
package play
