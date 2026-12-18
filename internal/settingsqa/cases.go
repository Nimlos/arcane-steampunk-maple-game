package settingsqa

import (
	. "arcanesteampunk/internal/menu/settings"
)

const (
	self   = "interface.self"
	party  = "interface.party"
	others = "interface.others"
	flash  = "accessibility.reduce_flashing"
	motion = "accessibility.reduce_motion"
)

// toZero is long enough to hold Left from 100 down to 0 in five-point steps:
// the first step at tick 0, the next at 21, then one every 6.
const toZero = RepeatDelay + 6*20

func vals(a, b, c int) []string {
	return []string{"value:" + self, itoa(a), "value:" + party, itoa(b), "value:" + others, itoa(c)}
}
func applied(a, b, c int) []string {
	return []string{"applied:" + self, itoa(a), "applied:" + party, itoa(b), "applied:" + others, itoa(c)}
}
func w(parts ...[]string) []string {
	var out []string
	for _, p := range parts {
		out = append(out, p...)
	}
	return out
}

// Functional are the portable regression vectors of the implementation handoff
// plus the held-input boundary, each with the expected facts at its marks.
func Functional() []Case {
	return []Case{
		{ID: "undo-restores-applied-90", Set: "functional", Steps: seq(
			Wait(2), Left, Left, Mark("edited-90", w(vals(90, 70, 30), applied(100, 70, 30), []string{"canundo", "true"})...),
			A, Mark("applied-90", w(vals(90, 70, 30), applied(90, 70, 30), []string{"canundo", "false", "focus", self})...),
			Left, Left, Mark("edited-80", w(vals(80, 70, 30), applied(90, 70, 30))...),
			X, Mark("undone-90", w(vals(90, 70, 30), applied(90, 70, 30), []string{"dirty", "false", "canundo", "false", "focus", self})...),
			X, Mark("second-undo-disabled", w(vals(90, 70, 30), []string{"canundo", "false", "focus", self})...),
		)},
		{ID: "five-point-repeat-timing", Set: "functional", Steps: seq(
			Wait(2),
			Hold(Left, 1), At("t0", vals(95, 70, 30)...),
			Hold(Left, RepeatDelay-1), At("t20", vals(95, 70, 30)...),
			Hold(Left, 1), At("t21", vals(90, 70, 30)...),
			Hold(Left, 5), At("t26", vals(90, 70, 30)...),
			Hold(Left, 1), At("t27", vals(85, 70, 30)...),
		)},
		{ID: "hold-to-zero-then-undo", Set: "functional", Steps: seq(
			Wait(2),
			Hold(Left, toZero), Wait(1), Down, Hold(Left, toZero), Wait(1), Down, Hold(Left, toZero), Wait(1),
			Mark("edited-000", w(vals(0, 0, 0), applied(100, 70, 30))...),
			X, Mark("undone-100-70-30", w(vals(100, 70, 30), applied(100, 70, 30), []string{"canundo", "false"})...),
		)},
		{ID: "cross-category-dirty-and-still", Set: "functional", Steps: seq(
			Wait(2), Left, B, Down, A, Down, Right,
			Mark("two-dirty", w(vals(95, 70, 30), []string{"value:" + flash, "1", "dirty:interface", "true", "dirty:accessibility", "true", "still", "true"})...),
			X, B, Mark("undo-cancel", w(vals(95, 70, 30), []string{"value:" + flash, "1", "modal", "0", "focus", flash})...),
			Y, B, Mark("defaults-cancel", w(vals(95, 70, 30), []string{"value:" + flash, "1", "modal", "0", "focus", flash})...),
			Y, Right, A, Mark("defaults-confirmed", w(vals(95, 70, 30), []string{"value:" + flash, "0", "dirty:interface", "true", "dirty:accessibility", "false"})...),
		)},
		{ID: "dialogs-default-to-cancel", Set: "functional", Steps: seq(
			Wait(2), Left, B, Down, A, Down, Right,
			X, Mark("undo-dialog", "modal", itoa(int(ModalUndo)), "modalsel", "0"),
			B, Y, Mark("defaults-dialog", "modal", itoa(int(ModalDefaults)), "modalsel", "0"),
			B, Hold(Close, 1), Wait(1), Mark("leave-dialog", "modal", itoa(int(ModalLeave)), "modalsel", "0", "pending", itoa(int(DestClose))),
			B, Mark("leave-cancelled", w(vals(95, 70, 30), []string{"modal", "0", "focus", flash})...),
		)},
		{ID: "disconnect-releases-held-input", Set: "functional", Steps: seq(
			Wait(2), Hold(Left, 1), Disc(2), Hold(Left, 30), Wait(1),
			Mark("no-leak", w(vals(95, 70, 30), []string{"focus", self})...),
		)},
		{ID: "close-disconnect-reconnect-back", Set: "functional", Steps: seq(
			Wait(2), Left, Hold(Close, 1), Wait(1), Disc(3), Wait(2), B,
			Mark("restored", w(vals(95, 70, 30), []string{"modal", "0", "focus", self, "pending", "0", "dirty", "true"})...),
		)},
	}
}

// phaseSteps replays 21 ticks of play so the loop is at the held pose.
func phaseSteps() []Step { return []Step{Wait(21)} }

// Capture are the states of the review-checklist capture matrix. Each Mark is a
// frame the matrix names; the driver emits it at every scale and profile.
func Capture() []Case {
	toAccess := seq(B, Down, A, Down) // reduce_flashing focused
	return []Case{
		{ID: "baseline-and-draft", Set: "capture", Steps: seq(
			Wait(2), Mark("applied-100-70-30", w(vals(100, 70, 30), applied(100, 70, 30), []string{"dirty", "false"})...),
			Left, Left, Mark("edited-90-70-30", w(vals(90, 70, 30), []string{"dirty", "true"})...),
			Hold(Left, toZero), Wait(1), Down, Hold(Left, toZero), Wait(1), Down, Hold(Left, toZero), Wait(1),
			Mark("draft-0-0-0", w(vals(0, 0, 0), applied(100, 70, 30))...),
			A, Mark("applied-0-0-0", w(vals(0, 0, 0), applied(0, 0, 0))...),
			Hold(Right, toZero), Wait(1), Up, Hold(Right, toZero), Wait(1), Up, Hold(Right, toZero), Wait(1),
			Mark("draft-100-100-100", vals(100, 100, 100)...),
		)},
		{ID: "isolation", Set: "capture", Steps: seq(
			Wait(2), Hold(Right, toZero), Wait(1), Down, Hold(Left, toZero), Wait(1), Down, Hold(Left, toZero), Wait(1),
			Mark("only-self", vals(100, 0, 0)...),
			Up, Up, Hold(Left, toZero), Wait(1), Down, Hold(Right, toZero), Wait(1),
			Mark("only-party", vals(0, 100, 0)...),
			Hold(Left, toZero), Wait(1), Down, Hold(Right, toZero), Wait(1),
			Mark("only-others", vals(0, 0, 100)...),
		)},
		{ID: "playback", Set: "capture", Steps: seq(
			phaseSteps(), Mark("playing-t21", "paused", "false", "still", "false"),
			ZR, Mark("manual-pause", "paused", "true", "manual", "true", "still", "false"),
			ZR, Wait(5), Mark("resumed", "paused", "false", "manual", "false"),
			ZR, toAccess, Right, Mark("reduce-flashing-only", "value:"+flash, "1", "value:"+motion, "0", "still", "true", "paused", "true", "manual", "true"),
			ZR, Mark("zr-ignored-under-still", "manual", "true", "still", "true"),
			Left, Mark("manual-preference-restored", "value:"+flash, "0", "still", "false", "paused", "true", "manual", "true"),
			ZR, Down, Down, Down, Right, Mark("reduce-motion-only", "value:"+motion, "1", "value:"+flash, "0", "still", "true", "manual", "false"),
			Up, Up, Up, Right, Mark("both-reductions", "value:"+motion, "1", "value:"+flash, "1", "still", "true"),
			Left, Mark("held-by-motion-alone", "value:"+flash, "0", "value:"+motion, "1", "still", "true"),
		)},
		{ID: "navigation", Set: "capture", Steps: seq(
			Wait(2), Down, Down, Down, Down, Down, Mark("chat-after-five-downs", "focus", "interface.chat"),
			B, Mark("category-level", "level", itoa(int(LevelCategory))),
			Left, Left, A, B, Mark("clean-category-edits-elsewhere", "level", itoa(int(LevelCategory))),
		)},
		{ID: "recovery", Set: "capture", Steps: seq(
			Wait(2), Left, Left, A, Mark("applied-90", w(vals(90, 70, 30), applied(90, 70, 30))...),
			Left, B, Down, A, Down, Right, Mark("two-dirty", w(vals(85, 70, 30), []string{"value:" + flash, "1"})...),
			X, Mark("undo-dialog", "modal", itoa(int(ModalUndo)), "modalsel", "0"),
			B, Y, Mark("defaults-dialog", "modal", itoa(int(ModalDefaults)), "modalsel", "0"),
			B, Hold(Close, 1), Wait(1), Mark("leave-dialog", "modal", itoa(int(ModalLeave)), "modalsel", "0"),
			B, X, Right, A, Mark("restored-90", w(vals(90, 70, 30), []string{"modal", "0", "dirty", "false", "value:" + flash, "0"})...),
		)},
		{ID: "failed-apply-then-retry", Set: "capture", Steps: seq(
			Wait(2), Left, ApplyIs(ApplyFail), R, Mark("leave-dialog", "modal", itoa(int(ModalLeave)), "pending", itoa(int(DestNextTab)), "leaves", "0"),
			Right, A, Mark("failed-apply", w(vals(95, 70, 30), applied(100, 70, 30), []string{"modal", itoa(int(ModalLeave)), "pending", itoa(int(DestNextTab)), "error", "true", "leaves", "0"})...),
			ApplyIs(ApplyOK), A, Mark("retried", w(applied(95, 70, 30), []string{"modal", "0", "error", "false", "leaves", "1"})...),
		)},
	}
}

// All is every case, functional first.
func All() []Case { return append(Functional(), Capture()...) }
