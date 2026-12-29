// Copyright 2026 The Ebitengine Authors
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

// Adapted from the headless vmhost driver in .claude/skills/run-ebitengine-app-headless/_driver/main.go.
//
// The capture host replays one scenario against an Ebitengine app run as a vmhost guest, from a hidden
// host window, and saves the scenario's snapshots as PNGs:
//
//	host -scenario <file.json> -out <dir> -sock <path> [-env KEY=VALUE]... -- <guest argv...>
//
// The guest argv runs a binary built with -tags ebitenginevmguest. Its environment is exactly the -env
// variables with any scenario route override plus EBITENGINE_VM_ENDPOINT, never the host's own, so the guest's RunGame connects to this
// host instead of opening a window.
//
// Exit codes: 0 when every snapshot was written as <dir>/<name>.png, with a line "snapshot <name>" on
// stdout for each; 2 when the scenario is invalid, with "scenario: <why>" as the first stderr line and
// no guest started; 1 when the run failed, with the reason on stderr.
package main

import (
	"errors"
	"flag"
	"fmt"
	"image"
	"image/png"
	"io"
	"log/slog"
	"net"
	"os"
	"os/exec"
	"path/filepath"
	"strings"
	"time"

	"github.com/hajimehoshi/ebiten/v2"
	"github.com/hajimehoshi/ebiten/v2/exp/vmhost"
)

// maxScenarioBytes caps how much of a scenario file the host reads.
const maxScenarioBytes = 1 << 20

// scenarioError marks an invalid scenario, which exits with code 2.
type scenarioError struct{ err error }

func (e scenarioError) Error() string { return "scenario: " + e.err.Error() }

// pad is the one standard-layout gamepad the host presents to the guest, with ID 0.
type pad struct {
	buttons map[ebiten.StandardGamepadButton]vmhost.GamepadStandardButtonState
	axes    map[ebiten.StandardGamepadAxis]float64
}

// newPad returns a pad with every button in gamepadButtons present and released, and both sticks at 0.
func newPad() *pad {
	p := &pad{
		buttons: map[ebiten.StandardGamepadButton]vmhost.GamepadStandardButtonState{},
		axes:    map[ebiten.StandardGamepadAxis]float64{},
	}
	for _, b := range gamepadButtons {
		p.buttons[b] = vmhost.GamepadStandardButtonState{}
	}
	for a := ebiten.StandardGamepadAxis(0); a <= ebiten.StandardGamepadAxisMax; a++ {
		p.axes[a] = 0
	}
	return p
}

func (p *pad) setButton(b ebiten.StandardGamepadButton, pressed bool) {
	s := vmhost.GamepadStandardButtonState{Pressed: pressed}
	if pressed {
		s.Value = 1
	}
	p.buttons[b] = s
}

func (p *pad) setStick(s Stick) {
	h, v := ebiten.StandardGamepadAxisLeftStickHorizontal, ebiten.StandardGamepadAxisLeftStickVertical
	if s.Stick == "right" {
		h, v = ebiten.StandardGamepadAxisRightStickHorizontal, ebiten.StandardGamepadAxisRightStickVertical
	}
	p.axes[h] = s.X
	p.axes[v] = s.Y
}

// state returns the complete gamepad set for UpdateGamepads, which copies it before returning.
func (p *pad) state() []vmhost.GamepadState {
	return []vmhost.GamepadState{{
		ID:              0,
		Name:            "capture",
		StandardAxes:    p.axes,
		StandardButtons: p.buttons,
	}}
}

// host is an ebiten.Game that drives one guest through the scenario and composites its frames into its
// own (hidden) screen image. It does all its work in a single Update, then terminates.
type host struct {
	guest              *vmhost.GuestSession
	scenario           Scenario
	outDir             string
	stdout             io.Writer
	screen             *ebiten.Image
	pad                *pad
	stepsErr           error
	guestSessionClosed bool
	closeErr           error
}

func (h *host) Update() error {
	defer func() {
		if err := h.guest.Close(); err != nil {
			h.closeErr = err
		}
		h.guestSessionClosed = true
	}()
	h.stepsErr = h.runSteps()
	return ebiten.Termination
}

// runSteps sizes the guest, presents the gamepad, and runs the scenario's steps in order.
func (h *host) runSteps() error {
	// SetOutsideScreen must precede AdvanceTicks. The guest renders at the host's device scale factor,
	// so the image is sized in physical pixels.
	scale := ebiten.Monitor().DeviceScaleFactor()
	h.screen = ebiten.NewImage(int(float64(h.scenario.Screen[0])*scale), int(float64(h.scenario.Screen[1])*scale))
	if err := h.guest.SetOutsideScreen(h.screen); err != nil {
		return err
	}
	h.pad = newPad()
	h.guest.UpdateGamepads(h.pad.state())

	// Injected input is seen from the next tick on and persists until changed.
	for i, step := range h.scenario.Steps {
		switch {
		case step.Advance > 0:
			h.guest.AdvanceTicks(step.Advance)
		case step.Press != "":
			h.setInput(step.Press, true)
		case step.Release != "":
			h.setInput(step.Release, false)
		case step.Stick != nil:
			h.pad.setStick(*step.Stick)
			h.guest.UpdateGamepads(h.pad.state())
		case step.Snapshot != "":
			if err := h.snapshot(step.Snapshot); err != nil {
				return fmt.Errorf("step %d: %w", i+1, err)
			}
		}
	}
	// Run any ticks queued after the last snapshot, so a guest that crashes in them fails the run.
	if !h.guest.WaitTicks() {
		if err := h.guest.Err(); err != nil && !errors.Is(err, ebiten.Termination) {
			return fmt.Errorf("the guest failed after the last snapshot: %w", err)
		}
	}
	return nil
}

// setInput presses or releases a key or gamepad button. ParseScenario already checked the name.
func (h *host) setInput(name string, pressed bool) {
	in, err := parseInput(name)
	if err != nil {
		panic(err)
	}
	if in.isPad {
		h.pad.setButton(in.button, pressed)
		h.guest.UpdateGamepads(h.pad.state())
		return
	}
	if pressed {
		h.guest.PressKey(in.key)
	} else {
		h.guest.ReleaseKey(in.key)
	}
}

// snapshot renders the guest's current state, writes it to <out>/<name>.png, and reports it on stdout.
func (h *host) snapshot(name string) error {
	h.guest.AdvanceFrame()
	if !h.guest.WaitFrame() {
		return fmt.Errorf("rendering snapshot %q failed: %w", name, h.guest.Err())
	}
	if !h.guest.CompositeFrame() {
		return fmt.Errorf("compositing snapshot %q failed", name)
	}
	if err := h.dump(filepath.Join(h.outDir, name+".png")); err != nil {
		return fmt.Errorf("writing snapshot %q failed: %w", name, err)
	}
	_, err := fmt.Fprintf(h.stdout, "snapshot %s\n", name)
	return err
}

// dump writes the current screen to a PNG at path. ReadPixels returns premultiplied-alpha RGBA, which is
// identical to non-premultiplied bytes for an opaque screen (the common case).
func (h *host) dump(path string) (err error) {
	b := h.screen.Bounds()
	img := image.NewRGBA(b)
	h.screen.ReadPixels(img.Pix)
	f, err := os.Create(path)
	if err != nil {
		return err
	}
	defer func() {
		if cerr := f.Close(); err == nil {
			err = cerr
		}
	}()
	return png.Encode(f, img)
}

func (h *host) Draw(screen *ebiten.Image) {
	// Nothing to present: the host window is hidden, and the guest's frames are composited into
	// h.screen in Update.
}

func (h *host) Layout(outsideWidth, outsideHeight int) (int, int) {
	return outsideWidth, outsideHeight
}

// envList collects repeated -env KEY=VALUE flags: the guest's whole environment.
type envList []string

func (e *envList) String() string { return strings.Join(*e, " ") }

func (e *envList) Set(v string) error {
	if k, _, ok := strings.Cut(v, "="); !ok || k == "" {
		return fmt.Errorf("want KEY=VALUE, got %q", v)
	}
	*e = append(*e, v)
	return nil
}

// Keep direct host callers' -env choices unless the scenario selects a route.
// A validated override replaces only ARCANE_EXPEDITION for this guest.
func guestEnv(env []string, endpoint, route string) []string {
	out := make([]string, 0, len(env)+2)
	for _, item := range env {
		if route == "" || !strings.HasPrefix(item, "ARCANE_EXPEDITION=") {
			out = append(out, item)
		}
	}
	if route != "" {
		out = append(out, "ARCANE_EXPEDITION="+route)
	}
	return append(out, "EBITENGINE_VM_ENDPOINT="+endpoint)
}

const usage = "usage: host -scenario <file.json> -out <dir> -sock <path> [-env KEY=VALUE]... -- <guest argv...>"

func main() {
	if err := xmain(os.Args[1:]); err != nil {
		fmt.Fprintln(os.Stderr, err)
		if errors.As(err, new(scenarioError)) {
			os.Exit(2)
		}
		os.Exit(1)
	}
}

func xmain(args []string) error {
	fs := flag.NewFlagSet("host", flag.ContinueOnError)
	scenarioPath := fs.String("scenario", "", "the scenario JSON file to replay")
	outDir := fs.String("out", "", "the folder to write <snapshot>.png files into")
	sockPath := fs.String("sock", "", "the Unix socket path to listen on; its folder must exist")
	var env envList
	fs.Var(&env, "env", "a KEY=VALUE for the guest's environment; repeat it for each variable")
	if err := fs.Parse(args); err != nil {
		return fmt.Errorf("%s: %w", usage, err)
	}
	guestArgv := fs.Args()
	if *scenarioPath == "" || *outDir == "" || *sockPath == "" || len(guestArgv) == 0 {
		return errors.New(usage)
	}

	// Check the scenario before anything else, so an invalid one starts no guest.
	sc, err := readScenario(*scenarioPath)
	if err != nil {
		return scenarioError{err}
	}
	if err := os.MkdirAll(*outDir, 0o755); err != nil {
		return err
	}

	// A socket left by an earlier, killed host would make Listen fail. Remove only a socket.
	if fi, err := os.Lstat(*sockPath); err == nil && fi.Mode()&os.ModeSocket != 0 {
		_ = os.Remove(*sockPath)
	}
	ln, err := net.Listen("unix", *sockPath)
	if err != nil {
		return err
	}
	defer func() {
		_ = ln.Close()
	}()

	endpoint, err := vmhost.EndpointURLFromAddr(ln.Addr())
	if err != nil {
		return err
	}

	cmd := exec.Command(guestArgv[0], guestArgv[1:]...)
	cmd.Env = guestEnv(env, endpoint, sc.Route)
	// Stdout carries the host's "snapshot <name>" lines, so the guest's output goes to stderr.
	cmd.Stdout = os.Stderr
	cmd.Stderr = os.Stderr
	if err := cmd.Start(); err != nil {
		return fmt.Errorf("starting the guest failed: %w", err)
	}
	var processDone bool
	defer func() {
		if processDone {
			return
		}
		_ = cmd.Process.Kill()
		_ = cmd.Wait()
	}()

	if dl, ok := ln.(interface{ SetDeadline(time.Time) error }); ok {
		if err := dl.SetDeadline(time.Now().Add(10 * time.Second)); err != nil {
			return err
		}
	}
	conn, err := ln.Accept()
	if err != nil {
		return fmt.Errorf("accepting the guest failed: %w", err)
	}
	// The listener served this one guest: retire the endpoint now that the guest has connected, so that
	// a process the guest starts cannot reach this host through it. Closing a Unix listener removes its
	// socket file. The deferred Close above covers the paths that return before this point.
	if err := ln.Close(); err != nil {
		_ = conn.Close()
		return fmt.Errorf("closing the guest listener failed: %w", err)
	}

	// NewGuestSession performs the protocol handshake over the connection; it needs no graphics context,
	// so it can run before RunGame. IdleTimeout fails fast if the guest wedges.
	guest, err := vmhost.NewGuestSession(conn, &vmhost.NewGuestSessionOptions{
		IdleTimeout: 10 * time.Second,
	})
	if err != nil {
		_ = conn.Close()
		return err
	}
	h := &host{
		guest:    guest,
		scenario: sc,
		outDir:   *outDir,
		stdout:   os.Stdout,
	}

	// Drive the guest from a hidden host window.
	ebiten.SetWindowVisible(false)
	runErr := ebiten.RunGame(h)

	// Close is called from Update, which is inside the host's frame.
	if h.closeErr != nil {
		slog.Warn("closing the guest session failed", "err", h.closeErr)
	}
	var waitErr error
	if h.guestSessionClosed {
		waitErr = waitForGuestExit(cmd)
	} else {
		// Update never ran (the host run ended before it), so the session was never closed and the guest is
		// still attached to this host. Kill and reap it; its exit status is expected and discarded.
		_ = cmd.Process.Kill()
		_ = cmd.Wait()
	}
	processDone = true

	if runErr != nil {
		return fmt.Errorf("host run failed: %w", runErr)
	}
	if h.stepsErr != nil {
		return h.stepsErr
	}
	if waitErr != nil {
		return waitErr
	}
	if err := guest.Err(); err != nil && !errors.Is(err, ebiten.Termination) {
		return fmt.Errorf("guest session failed: %w", err)
	}
	if !h.guestSessionClosed {
		return errors.New("the host run ended before the scenario ran")
	}
	return nil
}

// readScenario reads and parses the scenario file, reading at most maxScenarioBytes.
func readScenario(path string) (Scenario, error) {
	f, err := os.Open(path)
	if err != nil {
		return Scenario{}, err
	}
	defer func() {
		_ = f.Close()
	}()
	data, err := io.ReadAll(io.LimitReader(f, maxScenarioBytes+1))
	if err != nil {
		return Scenario{}, err
	}
	if len(data) > maxScenarioBytes {
		return Scenario{}, fmt.Errorf("the file is larger than %d bytes", maxScenarioBytes)
	}
	return ParseScenario(data)
}

// waitForGuestExit reaps the guest after its session was closed. The closed session left the guest
// without a host, which ends its RunGame without an error, so it exits with code 0 on its own; a non-zero
// exit is therefore a genuine guest failure (a crash), not teardown noise. The guest only notices the
// closed session when it next touches the connection, so one wedged in its own Update would never exit:
// the wait is bounded, and a guest that overruns it is killed and reported rather than hanging the run.
func waitForGuestExit(cmd *exec.Cmd) error {
	const guestExitTimeout = 30 * time.Second

	done := make(chan error, 1)
	go func() {
		done <- cmd.Wait()
	}()
	select {
	case err := <-done:
		if err != nil {
			return fmt.Errorf("the guest process exited with an error: %w", err)
		}
		return nil
	case <-time.After(guestExitTimeout):
		_ = cmd.Process.Kill()
		err := <-done
		return fmt.Errorf("the guest did not exit within %v of its session being closed (is its Update wedged?): %v", guestExitTimeout, err)
	}
}
