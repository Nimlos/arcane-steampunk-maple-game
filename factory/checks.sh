#!/usr/bin/env bash
# The repo's checks. Exit 0 only when the branch is fit to review.
#
# The gate runs this script from the main checkout with the job's worktree as
# the working directory. Keep it fast, deterministic and non-interactive: no
# watch modes, no prompts, nothing that rewrites files.
#
# Checks every Go module in the repo (gofmt, go vet, go build, go test) and
# parses every Python file. Modules are found with git, so a new module is
# checked as soon as it exists, and submodules (tools/pixelaite) and ignored
# paths (.worktrees/) are skipped.
set -euo pipefail

files() {
  git ls-files --cached --others --exclude-standard -- "$@"
}

modules=$(files '*go.mod' | xargs -n1 dirname | sort -u)
if [ -z "$modules" ]; then
  echo "no Go modules found" >&2
  exit 1
fi

for dir in $modules; do
  echo "== $dir"
  unformatted=$(gofmt -l "$dir")
  if [ -n "$unformatted" ]; then
    echo "gofmt: these files need formatting:" >&2
    echo "$unformatted" >&2
    exit 1
  fi
  (cd "$dir" && go vet ./... && go build -o /dev/null ./... && go test ./...)
done

py=$(files '*.py')
if [ -n "$py" ]; then
  echo "== python syntax"
  # ast.parse writes no __pycache__, unlike py_compile.
  echo "$py" | xargs python3 -c 'import ast, sys
for f in sys.argv[1:]:
    ast.parse(open(f).read(), f)'
fi

echo "checks passed"
