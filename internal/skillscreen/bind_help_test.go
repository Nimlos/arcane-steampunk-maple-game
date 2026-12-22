package skillscreen

import (
	"strings"
	"testing"

	"arcanesteampunk/internal/skills"
	"arcanesteampunk/internal/uiparts/fonts"
)

func TestBindingHelp(t *testing.T) {
	for _, live := range []bool{false, true} {
		s := skills.Sample(1)
		s.Live = live
		var p painter
		p.bind(View{Skills: s})
		help := p.ops[len(p.ops)-1]
		if !live {
			if help.Text != "B stays on Jump." {
				t.Errorf("study help changed to %q", help.Text)
			}
			continue
		}
		for _, hint := range []string{"Hold ZL, ZR or both, then tap", "X (top)", "Y (left)", "A (right)", "Bottom jumps"} {
			if !strings.Contains(help.Text, hint) {
				t.Errorf("live help %q omits %q", help.Text, hint)
			}
		}
		ink, err := fonts.Ink(help.Text, help.Size)
		if err != nil {
			t.Fatal(err)
		}
		if ink.Dx() > help.At.Dx() {
			t.Errorf("live help needs %d px, has %d", ink.Dx(), help.At.Dx())
		}
	}
}
