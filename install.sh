#!/usr/bin/env bash
# Symlink every skill in ./skills into the agent skills folder.
# Usage: ./install.sh [-n|--dry-run] [target-dir]   (default: ~/.claude/skills)
#   -n, --dry-run   show what would change without touching anything
set -euo pipefail

usage() { sed -n '2,4p' "$0" | sed 's/^# \{0,1\}//'; }

DRY_RUN=0
DEST=""
for arg in "$@"; do
  case "$arg" in
    -n|--dry-run) DRY_RUN=1 ;;
    -h|--help) usage; exit 0 ;;
    -*) echo "unknown option: $arg" >&2; usage >&2; exit 2 ;;
    *)
      if [[ -n "$DEST" ]]; then echo "only one target dir allowed" >&2; exit 2; fi
      DEST="$arg" ;;
  esac
done

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/skills"
DEST="${DEST:-$HOME/.claude/skills}"

# run CMD...: execute, or just describe it in dry-run mode
run() {
  if (( DRY_RUN )); then printf '         would run: %q' "$1"; printf ' %q' "${@:2}"; echo; else "$@"; fi
}

(( DRY_RUN )) && echo "Dry run: nothing will be changed. Target: $DEST"

shopt -s nullglob
changes=0

if [[ ! -d "$DEST" ]]; then
  echo "mkdir  $DEST"
  run mkdir -p "$DEST"
  changes=$((changes + 1))
fi

for skill in "$SRC"/*/; do
  skill="${skill%/}"
  name="$(basename "$skill")"
  target="$DEST/$name"

  if [[ ! -f "$skill/SKILL.md" ]]; then
    echo "skip   $name (no SKILL.md)"
  elif [[ -L "$target" ]]; then
    current="$(readlink "$target")"
    if [[ "$current" == "$skill" ]]; then
      echo "ok     $name (already linked)"
    else
      echo "relink $name ($current -> $skill)"
      run ln -sfn "$skill" "$target"
      changes=$((changes + 1))
    fi
  elif [[ -e "$target" ]]; then
    echo "skip   $name ($target exists and is not a symlink)" >&2
  else
    echo "link   $name -> $skill"
    run ln -s "$skill" "$target"
    changes=$((changes + 1))
  fi
done

if (( DRY_RUN )); then
  echo "Dry run complete: $changes change(s) would be made."
else
  echo "Done: $changes change(s) made."
fi
