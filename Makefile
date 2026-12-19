# `make factory up` runs two targets: `factory` does nothing on its own, and
# `up` starts the PM session. `factory` is phony because a folder has that name.
.PHONY: factory up game motion check gamelint macos

factory:
ifeq ($(filter up,$(MAKECMDGOALS)),)
	@echo "usage: make factory up    start the PM session"
	@echo "       make game          start the game"
	@echo "       make motion        compare Traveller movement in room 2"
	@echo "       make check         run the Go tests and gamelint"
	@echo "       make gamelint      run gamelint alone"
	@echo "       make macos         build origin/main for macOS (docs/macos-build.md)"
else
	@:
endif

# The capture step opens a window for the game. On Linux with no display (over SSH),
# the PM starts under an invisible one from xvfb-run.
up:
	@if [ "$$(uname)" = Linux ] && [ -z "$$DISPLAY" ]; then \
		command -v xvfb-run >/dev/null || { echo "make: no display and no xvfb-run: sudo apt install xvfb xauth" >&2; exit 1; }; \
		exec xvfb-run -a factory/bin/pm; \
	else \
		exec factory/bin/pm; \
	fi

game:
	@go run ./cmd/game

motion:
	@ARCANE_MOTION=1 go run ./cmd/game

# Builds the latest origin/main for macOS, arm64 and amd64, outside the checkout.
# Pass flags with `make macos MACBUILD_FLAGS="-arch arm64 -out <dir>"`.
macos:
	@go run ./cmd/macbuild $(MACBUILD_FLAGS)

# `make check` is the full check while coding: every Go test, then gamelint. It
# stops at the first failure and exits non-zero. `make gamelint` is the focused
# check: gamelint alone, which prints its JSON report to stdout. The echoed
# command goes to stderr, so stdout is the report alone. Point it at another copy
# of the data with `make gamelint GAMELINT_ROOT=<dir>`.
GAMELINT_ROOT ?= .
GAMELINT = @echo "go run ./cmd/gamelint -root $(GAMELINT_ROOT)" >&2; \
	go run ./cmd/gamelint -root "$(GAMELINT_ROOT)" || { echo "gamelint: failed; the JSON report above lists each diagnostic" >&2; exit 1; }

check:
	go test ./...
	$(GAMELINT)

gamelint:
	$(GAMELINT)

# A single offline page on stdout for SSH. Worktrees share the checkout's art tools.
.PHONY: gallery
gallery:
	@main="$$(git rev-parse --path-format=absolute --git-common-dir)/.." && \
	PIXELAITE_PX="$$main/tools/pixelaite/px/px.lua" \
	"$$main/.venv/bin/python" tools/art/gallery.py
