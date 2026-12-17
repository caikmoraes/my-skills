# my-skills

My personal [Agent Skills](https://docs.claude.com/en/docs/claude-code/skills) for Claude Code. Each skill is a folder of instructions that Claude loads when a task matches the skill's description.

## Skills

| Skill | What it does | Use it for |
|-------|--------------|------------|
| [`dev-lifecycle`](skills/dev-lifecycle/SKILL.md) | Takes a feature through five phases: **specify → design → tasks → execute → verify**. Each phase produces a document in `.specs/<feature>/`, and the owner approves every phase before the next one starts. Fresh-context "goldfish" subagents review every artifact. Claude acts as a critical peer, and the design phase prefers the simplest architecture. | Bigger features and significant changes. Not for simple bug fixes. |
| [`ghpending-summary`](skills/ghpending-summary/SKILL.md) | Summarises open PRs and issues from the `ghpending` CLI, and nothing else. Inside a git repo it covers that repo only. From a folder that isn't a repo (e.g. `~/Projects`) it covers every tracked repo. Lists PRs before issues and suggests up to three items to look at first. It only reads, and it won't fall back to `gh`. | "What's pending?", a quick look at open work. |
| [`pr-audit`](skills/pr-audit/SKILL.md) | Audits pull requests on evidence rather than the contributor's description. Covers claim verification, prompt-injection resistance, malicious-code and supply-chain review, OWASP Top 10, regressions, tests and docs. Reports findings before changing anything, and never merges during the audit. | Reviewing, vetting or carrying a PR to merge. |

## Install

```bash
git clone git@github.com:caikmoraes/my-skills.git
cd my-skills
./install.sh            # symlink every skill into ~/.claude/skills
./install.sh --dry-run  # show what would change without touching anything
./install.sh ~/other/skills/dir   # install into another skills folder
```

`install.sh` symlinks each `skills/<name>/` into the target folder, so an edit in this repo applies right away, with no reinstall.

It leaves alone any existing path that isn't a symlink. It re-points symlinks that lead somewhere else. Running it again is safe.

## Layout

```
skills/
└── <skill-name>/
    ├── SKILL.md        # frontmatter (name, description) + main instructions
    ├── references/     # detailed docs, loaded only when needed
    └── goldfish/ ...   # skill-specific extras (e.g. subagent prompts)
```

## Adding a skill

1. Create `skills/<name>/SKILL.md` with `name` and `description` in its frontmatter. The description decides when Claude triggers the skill, so say clearly what it does and when to use it.
2. Run `./install.sh`.
3. Commit.

## Credits

- `dev-lifecycle`'s goldfish reviews are adapted from Google's [Elephant-Goldfish Model](https://github.com/google/elephant-goldfish-model).
- `pr-audit` is based on the `pr-audit` skill in [akitaonrails/my-skills](https://github.com/akitaonrails/my-skills).
