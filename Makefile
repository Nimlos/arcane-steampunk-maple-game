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

up:
	@factory/bin/pm

game:
	@go run ./cmd/game
