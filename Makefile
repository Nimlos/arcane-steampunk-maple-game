# `make factory up` runs two targets: `factory` does nothing on its own, and
# `up` starts the PM session. `factory` is phony because a folder has that name.
.PHONY: factory up game

factory:
ifeq ($(filter up,$(MAKECMDGOALS)),)
	@echo "usage: make factory up    start the PM session"
	@echo "       make game          start the game"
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
