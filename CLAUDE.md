# CLAUDE.md

Guidance for Claude Code when working in this repository.

## What this repository is

A Claude Code workspace repository. It currently contains configuration only — no
application code. When code is added, update this file to describe it: the layout,
the commands to build, test, and lint, and any conventions worth knowing.

## Layout

- `.claude/settings.json` — shared Claude Code settings, checked in and applied to
  everyone working in this repo.
- `.claude/hooks/session-start.sh` — bootstraps the environment at session start.
- `.claude/settings.local.json` — personal overrides. Git-ignored; never commit it.

## Commands

There is no build, test, or lint command yet. Add them here as soon as there is
something to run, and teach `.claude/hooks/session-start.sh` to install whatever
those commands need.

```
build:  (not yet defined)
test:   (not yet defined)
lint:   (not yet defined)
```

## Conventions

- Environment setup belongs in `.claude/hooks/session-start.sh`, not in ad-hoc
  scripts. It must stay idempotent and non-interactive.
- Persist environment variables for the session by appending to `$CLAUDE_ENV_FILE`
  from the hook; do not rely on `export` in a subshell.
- Keep secrets out of the repository. `.env` files are git-ignored; commit an
  `.env.example` with placeholder values instead.
- Work on a branch and open a pull request rather than committing to the default
  branch directly.
