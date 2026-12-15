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
export PYTHONDONTWRITEBYTECODE=1

files() {
  git ls-files --cached --others --exclude-standard -- "$@"
}

if [[ "${1:-}" == "--worker" ]]; then
  python3 -I "$(dirname "${BASH_SOURCE[0]}")/lib/factorykit/scenario_check.py"
fi

modules=$(files '*go.mod' | xargs -n1 dirname | sort -u)
if [ -z "$modules" ]; then
  echo "no Go modules found" >&2
  exit 1
fi

# The Go files of the module in $1 that git lists, without those of modules nested
# in it. gofmt never walks a folder, so ignored ones (.worktrees/, factory/jobs/)
# are never read.
go_files() {
  local dir=$1 m
  local spec=("$dir/*.go")
  [ "$dir" = . ] && spec=('*.go')
  for m in $modules; do
    if [ "$m" != "$dir" ] && { [ "$dir" = . ] || [[ "$m" == "$dir"/* ]]; }; then
      spec+=(":(exclude)$m/*")
    fi
  done
  files "${spec[@]}"
}

for dir in $modules; do
  echo "== $dir"
  unformatted=""
  gofiles=$(go_files "$dir")
  if [ -n "$gofiles" ]; then
    unformatted=$(printf '%s\n' "$gofiles" | tr '\n' '\0' | xargs -0 gofmt -l)
  fi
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

if [[ "${1:-}" == "--worker" ]]; then
  # The independent gate always runs art and factory tests that launch browsers and sandboxes.
  echo "worker checks passed"
  exit 0
fi

# The art runner and lint use the main checkout's .venv and pixelaite submodule:
# a factory worktree has neither.
MAIN="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export PIXELAITE_PX="$MAIN/tools/pixelaite/px/px.lua"
ART_PY="$MAIN/.venv/bin/python"
if [ ! -x "$ART_PY" ] || [ ! -f "$PIXELAITE_PX" ]; then
  echo "art: missing $ART_PY or $PIXELAITE_PX. Set up the main checkout as AGENTS.md says." >&2
  exit 1
fi
echo "== art"
"$ART_PY" -m unittest discover -q -s tools/art/tests -t tools/art
# The main checkout's runner lints the worktree, so a branch can't weaken the
# lint it is judged by. The branch's own art tests still run above.
"$ART_PY" "$MAIN/tools/art/art.py" --root "$PWD" lint

echo "== factory"
python3 -m unittest discover -q -s factory/tests

echo "checks passed"
