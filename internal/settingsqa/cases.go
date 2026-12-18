package settingsqa

import (
	. "arcanesteampunk/internal/menu/settings"
	"arcanesteampunk/internal/uiparts/settings/preview"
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

// stressLabel is the review's long label: it wraps to two lines at 159 px.
const stressLabel = "Other players’ skill effect intensity"

// fixtureWith is the standard fixture after edit has changed each category.
func fixtureWith(edit func(*Category)) []Category {
	cats := Fixture()
	for i := range cats {
		edit(&cats[i])
	}
	return cats
}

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
			Hold(Left, toZero), Wait(1), DangerOnly(Mark("warning-only-zero", vals(0, 0, 0)...)),
			Hold(Right, toZero), Wait(1), Up, Hold(Right, toZero), Wait(1), Up, Hold(Right, toZero), Wait(1),
			DangerOnly(Mark("warning-only-full", vals(100, 100, 100)...)),
		)},
		{ID: "brightest-crossing", Set: "capture", Steps: seq(
			toPhase(preview.BrightestTick, seq(Wait(2), Down, Hold(Right, toZero), Wait(1), Down, Hold(Right, toZero), Wait(1))),
			Mark("all-100-at-crossing", w(vals(100, 100, 100), []string{"phase", itoa(preview.BrightestTick), "still", "false", "paused", "false"})...),
		)},
		{ID: "playback", Set: "capture", Steps: seq(
			toPhase(PreviewHold, nil), Mark("playing-t21", "phase", itoa(PreviewHold), "paused", "false", "still", "false"),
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
			Wait(2), Down, Down, Down, Down, Down, Mark("chat-after-five-downs", "focus", "interface.chat", "offset", "43"),
			B, Mark("category-level", "level", itoa(int(LevelCategory)), "focus", "category:interface"),
			Down, A, Mark("other-category", "focus", "accessibility.colour_cues", "offset", "0"),
			B, Up, A, Mark("remembered-offset", "focus", "interface.chat", "offset", "43"),
			Left, B, Down, Mark("clean-category-edits-elsewhere", "focus", "category:accessibility", "value:interface.chat", "0",
				"dirty", "true", "dirty:interface", "true", "dirty:accessibility", "false"),
		)},
		{ID: "navigation-unavailable", Set: "capture",
			Unavailable: map[string]string{"interface.minimap": "Minimap needs a larger window than this one provides today."},
			Steps: seq(
				Wait(2), Down, Down, Down, Left, Mark("unavailable-focused", "focus", "interface.minimap", "unavailable", "true",
					"adjust", "false", "value:interface.minimap", "1", "dirty", "false"),
			)},
		{ID: "navigation-empty", Set: "capture",
			Categories: fixtureWith(func(c *Category) {
				if c.ID == "accessibility" {
					c.Rows = nil
				}
			}),
			Steps: seq(
				Wait(2), B, Down, A, Right, Mark("empty-keeps-category-focus", "focus", "category:accessibility", "empty", "true", "leaves", "0"),
			)},
		{ID: "navigation-stress-label", Set: "capture",
			Categories: fixtureWith(func(c *Category) {
				for i := range c.Rows {
					if c.Rows[i].ID == others {
						c.Rows[i].Label = stressLabel
					}
				}
			}),
			Steps: seq(
				Wait(2), Down, Down, Mark("wrapped-label", "focus", others, "labellines", "2"),
			)},
		{ID: "alternatives", Set: "capture", Steps: seq(
			Wait(2), Left, B,
			At("original-alongside", "focus", "category:interface", "dirty:interface", "true"),
			At("m1-pairs", "focus", "category:interface"),
			At("greyscale", "focus", "category:interface"),
		)},
		{ID: "recovery", Set: "capture", Steps: seq(
			Wait(2), Left, Left, A, Mark("applied-90", w(vals(90, 70, 30), applied(90, 70, 30))...),
			Left, B, Down, A, Down, Right, Mark("two-dirty", w(vals(85, 70, 30), []string{"value:" + flash, "1"})...),
			X, Mark("undo-dialog", "modal", itoa(int(ModalUndo)), "modalsel", "0"),
			B, Y, Mark("defaults-dialog", "modal", itoa(int(ModalDefaults)), "modalsel", "0"),
			Right, A, Mark("defaults-confirmed", w(vals(85, 70, 30), []string{"modal", "0", "focus", flash, "value:" + flash, "0", "dirty:interface", "true", "dirty:accessibility", "false"})...),
			Right, Y,
			B, Hold(Close, 1), Wait(1), Mark("leave-dialog", "modal", itoa(int(ModalLeave)), "modalsel", "0"),
			B, Mark("leave-cancelled", w(vals(85, 70, 30), []string{"modal", "0", "focus", flash, "dirty", "true"})...),
			X, Right, A, Mark("restored-90", w(vals(90, 70, 30), []string{"modal", "0", "dirty", "false", "value:" + flash, "0"})...),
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
