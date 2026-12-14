#!/bin/sh
# The Mac smoke test for arcane_play. Run it on the Mac, after you install
# arcane_play (setup/linux-desktop.md, "Play the latest main on the laptop"):
#
#   sh smoke_test.sh
#
# It uses the real desktop, so it builds the latest main once. It checks that
# arcane_play downloads a native binary, that a second run downloads nothing,
# that a run whose SSH fails starts nothing and keeps the installed copy, and
# that the installed copy starts and stays up. It opens the game's window for a
# few seconds. Set ARCANE_PLAY to the launcher's path if it isn't on the PATH.
set -u

play=${ARCANE_PLAY:-arcane_play}
log=$(mktemp -t arcane_play_smoke) || exit 1
failures=0
pass() { printf 'ok    %s\n' "$*"; }
flunk() {
	printf 'FAIL  %s\n' "$*"
	sed 's/^/      /' "$log"
	failures=$((failures + 1))
}

command -v "$play" >/dev/null 2>&1 || {
	echo "smoke_test: can't find $play; install it, or set ARCANE_PLAY" >&2
	exit 1
}
arch=$("$play" --arch) || exit 1
case $arch in arm64) want=arm64 ;; amd64) want=x86_64 ;; esac

# 1. Build and download.
if bin=$("$play" --fetch-only 2>"$log") && [ -x "$bin" ]; then
	pass "builds and downloads $bin"
else
	flunk "arcane_play --fetch-only"
	exit 1
fi
sum=$(shasum -a 256 "$bin" | cut -d' ' -f1)

# 2. The binary is native to this Mac, and signed on Apple silicon.
# lipo comes with Apple's Command Line Tools; file is part of every macOS.
if command -v lipo >/dev/null 2>&1 && lipo -archs /usr/bin/true >/dev/null 2>&1; then
	archs=$(lipo -archs "$bin" 2>/dev/null)
	lipo -info "$bin" >"$log" 2>&1
else
	file -b "$bin" >"$log" 2>&1
	archs=$(sed -n 's/^Mach-O 64-bit executable \([a-z0-9_]*\)$/\1/p' "$log")
fi
if [ "$archs" = "$want" ]; then
	pass "the binary is $want"
else
	flunk "the binary is not $want"
fi
# Go's linker signs only darwin/arm64 binaries, and only Apple silicon needs a
# signature, so an Intel Mac's binary has none to check.
if [ "$arch" != arm64 ]; then
	pass "no signature to check on an Intel Mac"
elif codesign -v "$bin" >"$log" 2>&1; then
	pass "the binary's signature is valid"
else
	flunk "codesign -v"
fi

# 3. A repeat run of the same revision downloads nothing.
if again=$("$play" --fetch-only 2>"$log") && [ "$again" = "$bin" ] &&
	grep -q 'already installed' "$log"; then
	pass "a repeat run reuses the installed copy"
else
	flunk "a repeat run"
fi

# 4. A failed run starts nothing and keeps the installed copy. A run that
# started the game would still be running when the time is up.
ARCANE_PLAY_HOST=arcane-play-smoke.invalid "$play" >"$log" 2>&1 &
pid=$!
n=0
while kill -0 "$pid" 2>/dev/null && [ $n -lt 60 ]; do
	sleep 1
	n=$((n + 1))
done
if kill -0 "$pid" 2>/dev/null; then
	kill "$pid"
	flunk "a failed run is still running after 60 seconds; it may have started the game"
elif wait "$pid"; then
	flunk "a run with an unreachable desktop exited 0"
elif ! grep -q 'FAILED' "$log" || grep -q 'starting revision' "$log"; then
	flunk "a failed run's messages"
elif [ "$(shasum -a 256 "$bin" | cut -d' ' -f1)" != "$sum" ]; then
	flunk "a failed run changed the installed copy"
else
	pass "a failed run starts nothing and keeps the installed copy"
fi

# 5. The installed copy starts and stays up.
"$play" --last >"$log" 2>&1 &
pid=$!
sleep 5
if kill -0 "$pid" 2>/dev/null && grep -q "starting revision" "$log"; then
	kill "$pid"
	pass "the game starts and runs for 5 seconds"
else
	flunk "the game didn't stay up"
fi

rm -f "$log"
if [ $failures -gt 0 ]; then
	echo "smoke test FAILED: $failures check(s)"
	exit 1
fi
echo "smoke test passed"
echo "Now connect a gamepad, run arcane_play, and check that the left stick moves the player and A jumps."
