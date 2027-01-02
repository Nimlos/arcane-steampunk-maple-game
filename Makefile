# `make factory up` runs two targets: `factory` does nothing on its own, and
# `up` starts the PM session. `factory` is phony because a folder has that name.
.PHONY: factory up game world caelbridge loop pump ferry landing current ferns hunt reedbank appearance machinist vanguard orchard sluice motion check gamelint macos

factory:
ifeq ($(filter up,$(MAKECMDGOALS)),)
	@echo "usage: make factory up    start the PM session"
	@echo "       make game          start the connected world at Central Station"
	@echo "       make world         start at the city gates (START=town-05 for Thaw pastures)"
	@echo "       make caelbridge    play the eight-map Caelbridge route"
	@echo "       make loop          try the two routes to Bellfruit Orchard"
	@echo "       make pump          open the pumping station playtest and studies"
	@echo "       make ferry         start at the Koi Ferry Terminal"
	@echo "       make landing       start at the pier for Under the Rind"
	@echo "       make current       start at the pier for Against the Flow"
	@echo "       make hunt          practise a hunt (HUNT=old-waterline by default)"
	@echo "       make ferns         play Pools in the ferns with a temporary exit to Glasswater"
	@echo "       make reedbank      start at Reedbank Trail with the initial equipment"
	@echo "       make appearance    customise the traveller and preview both job outfits"
	@echo "       make machinist     try the full Machinist kit on Reedbank Trail"
	@echo "       make vanguard      try the Vanguard guard and counter on Reedbank Trail"
	@echo "       make orchard       start at Bellfruit Orchard with Sweep"
	@echo "       make sluice        start at Hollow Sluice with Heavy Strike"
	@echo "       make motion        compare Traveller movement in room 2"
	@echo "       make combat-study  try three reference attacks in Glasswater"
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

START ?= caelbridge
world:
	@ARCANE_EXPEDITION=world/$(START) go run ./cmd/game

caelbridge:
	@ARCANE_EXPEDITION=caelbridge go run ./cmd/game

# Substitute only the two junctions at build time. The ordinary game
# embeds the reviewed rooms even after running this playtest.
loop:
	@ARCANE_EXPEDITION=caelbridge go run -overlay internal/expedition/testdata/loop/overlay.json ./cmd/game

pump:
	@ARCANE_EXPEDITION=pump go run ./cmd/game

ferry:
	@ARCANE_EXPEDITION=terminal go run ./cmd/game

current:
	@ARCANE_EXPEDITION=current go run ./cmd/game

landing:
	@ARCANE_EXPEDITION=landing go run ./cmd/game

HUNT ?= old-waterline
hunt:
	@ARCANE_EXPEDITION="$(HUNT)" go run ./cmd/game

ferns:
	@ARCANE_EXPEDITION=ferns go run ./cmd/game

reedbank:
	@ARCANE_EXPEDITION=reedbank go run ./cmd/game

sluice:
	@ARCANE_EXPEDITION=sluice go run ./cmd/game

appearance:
	@ARCANE_EXPEDITION=appearance go run ./cmd/game

machinist:
	@ARCANE_EXPEDITION=machinist go run ./cmd/game

vanguard:
	@ARCANE_EXPEDITION=vanguard go run ./cmd/game

orchard:
	@ARCANE_EXPEDITION=orchard go run ./cmd/game

motion:
	@ARCANE_EXPEDITION=pump ARCANE_MOTION=1 go run ./cmd/game

.PHONY: combat-study
combat-study:
	@go run -tags combatstudy ./cmd/game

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
