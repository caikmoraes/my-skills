---
name: ghpending-summary
description: Summarise open/pending GitHub pull requests and issues using the `ghpending` CLI as the only source — for the current repo when run inside a git repo, or for every tracked repo when run from a non-repo folder such as ~/Projects. Use whenever the user asks what's pending, open or waiting on GitHub, "what PRs/issues are open", "what's left to do here", "anything waiting for review", "ghpending", a digest/overview/status of issues and PRs, or what to pick up next — even if they don't name ghpending.
---

# ghpending summary

Turn `ghpending`'s digest into a short, readable summary of open PRs and issues.
`ghpending` is the single source of truth here: don't call `gh` or the GitHub
API to add or "correct" data, because the point is to see exactly what the
user's own digest tool sees.

## 1. Collect

Run the bundled script from the user's current working directory (it decides
the scope from where it runs, so don't `cd` elsewhere first):

```bash
<skill-dir>/scripts/pending.sh [ghpending options]
```

Pass options through only when the user asks for them:

- "only PRs" / "only issues" → `--only prs` / `--only issues`
- "only what I'm subscribed to" → `--subscribed`
- "stalest first", "by name" → `--sort stale` / `--sort name`
- "top N" → `--limit N` (in all-repos mode only; in repo mode ghpending spreads
  the limit across every tracked repo, so it would hide items unpredictably)

The script strips colour codes and prints a header line first:

| Header | Meaning | What to do |
|---|---|---|
| `MODE=repo REPO=x TRACKED=yes` then a `━━ x` section | Inside a tracked repo | Summarise that one repo |
| `MODE=repo REPO=x TRACKED=yes` then `NO_PENDING` | Tracked, nothing open | Say the repo has no open PRs or issues (mention any filter used) |
| `MODE=repo REPO=x TRACKED=no` | Inside a repo ghpending doesn't watch | See "Untracked repo" below |
| `MODE=all` then the full digest | Not inside a git repo | Summarise every repo listed |
| `ERROR=...` | ghpending missing or failed | Show the error text and stop; don't fall back to another source |

### Untracked repo

Tell the user plainly that `REPO` isn't in ghpending's watch list, so there's
nothing to summarise from it. Offer to add it, and don't run anything that
changes the watch list without a yes: `ghpending add` is interactive (it opens
a picker), so suggest the user run it themselves with `! ghpending add`.
Don't silently switch to the all-repos summary — the user asked about this
repo, and an unrelated list would read like an answer when it isn't one.
If `REPO=unknown`, the repo has no remote; say that it can't be matched to a
GitHub repo.

## 2. Read ghpending's format

```
4 projects checked, 2 with pending tasks

━━ owner/repo
  PR   #12  feat: add thing…
        opened 3d ago by alice · 2 comments
  ISS  #4   bug: crash on start
        opened 2w ago by you · 0 comments
```

- `PR` = pull request, `ISS` = issue. `by you` means the user opened it.
- Titles ending in `…` are truncated by ghpending. Keep them as they are, with
  the `…`, rather than guessing the rest.
- Copy ages, authors and counts exactly. If a detail line carries more than
  this (a label, draft or review state), keep it too.

## 3. Write the summary

Use this shape. Keep it tight: it's a glance, not a report.

```markdown
## Pending — owner/repo            (repo mode)
## Pending across N repos          (all mode; add "· M checked, K clean")

### owner/repo — 1 PR, 2 issues
**Pull requests**
- #12 feat: add thing… — 3d, alice, 2 comments
**Issues**
- #4 bug: crash on start — 2w, you, 0 comments
- #2 ci: run tests on PRs — 1d, you, 0 comments

**Worth a look first**
- …1–3 bullets…
```

- PRs before issues inside each repo: an open PR usually blocks someone and
  goes stale faster than an issue.
- In all mode, keep ghpending's repo order (it reflects the chosen `--sort`)
  and list only repos that have items; give the count of clean ones in the
  heading instead of listing them.
- Omit an empty "Pull requests" or "Issues" heading rather than writing "none".
- **Worth a look first**: 1–3 bullets drawn only from what's in the output —
  PRs by others waiting on the user, the oldest items, items with comments
  (a conversation may be waiting on a reply), drafts that have sat for a
  while. Say why in a few words. Skip the section if there's only one item
  or nothing stands out; don't invent urgency.
- Link items as `owner/repo#N` only if the user asks for links; plain `#N`
  reads better in a terminal.

## Don't

- Don't open, close, comment on or edit any issue or PR. This skill only reads.
- Don't fetch extra data with `gh` to fill gaps; if something's missing, say
  ghpending doesn't show it.
