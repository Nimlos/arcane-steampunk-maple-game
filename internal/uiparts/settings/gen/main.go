// Command gen regenerates roles_gen.go from docs/art/style-guide.md. Run it
// through go generate in internal/uiparts/settings.
package main

import (
	"flag"
	"fmt"
	"os"

	"arcanesteampunk/internal/uiparts/settings/rolegen"
)

func main() {
	guide := flag.String("guide", "../../../docs/art/style-guide.md", "style guide path")
	out := flag.String("out", "roles_gen.go", "output path")
	flag.Parse()
	md, err := os.ReadFile(*guide)
	if err == nil {
		var roles []rolegen.Role
		if roles, err = rolegen.Parse(md); err == nil {
			var src []byte
			if src, err = rolegen.Render(roles); err == nil {
				err = os.WriteFile(*out, src, 0o644)
			}
		}
	}
	if err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
}
