#!/usr/bin/env bash
# Print ghpending's digest as plain text, scoped to the current repo when the
# working directory is inside a git repo, or to every tracked repo otherwise.
#
# Usage: pending.sh [ghpending options, e.g. --only prs | --sort stale]
#
# First output line is a machine-readable header:
#   MODE=repo REPO=owner/name TRACKED=yes|no
#   MODE=all
# followed by ghpending's text with ANSI colour codes removed.
set -euo pipefail

if ! command -v ghpending >/dev/null 2>&1; then
  echo "ERROR=ghpending-not-installed"
  exit 1
fi

strip_ansi() { sed -E 's/\x1B\[[0-9;]*[A-Za-z]//g'; }

# Turn a GitHub remote URL into owner/name (ssh, https, with or without .git).
remote_to_slug() {
  sed -E -e 's#^(git@|ssh://git@|https?://)([^/:]+)[:/]##' -e 's#\.git$##' -e 's#/$##'
}

repo_slug=""
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  url="$(git remote get-url origin 2>/dev/null || git remote get-url "$(git remote | head -n1)" 2>/dev/null || true)"
  if [[ -n "$url" ]]; then
    repo_slug="$(printf '%s\n' "$url" | remote_to_slug)"
  fi
  if [[ -z "$repo_slug" ]]; then
    echo "MODE=repo REPO=unknown TRACKED=no"
    echo "This git repo has no remote, so it can't be matched to a GitHub repo."
    exit 0
  fi
fi

if [[ -z "$repo_slug" ]]; then
  echo "MODE=all"
  ghpending "$@" 2>&1 | strip_ansi
  exit 0
fi

# Case-insensitive match against the watch list (GitHub slugs are case-insensitive).
if ! ghpending list 2>/dev/null | strip_ansi | grep -qixF "$repo_slug"; then
  echo "MODE=repo REPO=$repo_slug TRACKED=no"
  exit 0
fi

echo "MODE=repo REPO=$repo_slug TRACKED=yes"
# Keep only this repo's section: from its "━━ owner/name" line to the next "━━".
status=0
raw="$(ghpending "$@" 2>&1 | strip_ansi)" || status=$?
if [[ $status -ne 0 ]] || ! grep -q 'projects\? checked' <<<"$raw"; then
  # ghpending didn't produce a digest: show what it said instead of hiding it.
  echo "ERROR=ghpending-failed"
  printf '%s\n' "$raw"
  exit 0
fi
section="$(printf '%s\n' "$raw" | awk -v want="$(printf '%s' "$repo_slug" | tr '[:upper:]' '[:lower:]')" '
  /^━━ / { name = tolower($2); keep = (name == want) }
  keep { print }
')"
if [[ -z "$section" ]]; then
  echo "NO_PENDING"
else
  printf '%s\n' "$section"
fi
