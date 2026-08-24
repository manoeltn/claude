# claude

A workspace repository configured for [Claude Code](https://claude.com/claude-code),
including Claude Code on the web.

## What's in here

| Path | Purpose |
| --- | --- |
| `CLAUDE.md` | Project context loaded automatically into every Claude Code session. |
| `.claude/settings.json` | Shared, checked-in Claude Code configuration (hooks, permissions). |
| `.claude/hooks/session-start.sh` | `SessionStart` hook that bootstraps the environment for web sessions. |

## Getting started

Clone the repo and run Claude Code from its root:

```bash
git clone https://github.com/manoeltn/claude.git
cd claude
claude
```

For web sessions, start from [claude.ai/code](https://claude.ai/code) and pick this
repository. The session-start hook runs automatically once it is on the default branch.

## The session-start hook

`.claude/hooks/session-start.sh` runs when a session begins. It only does work in
remote (web) sessions — it exits immediately when `CLAUDE_CODE_REMOTE` is not `true`,
so local sessions start instantly.

The hook is written to be:

- **idempotent** — safe to run any number of times,
- **non-interactive** — it never waits for input,
- **self-detecting** — it installs dependencies for whichever manifest it finds
  (`package.json`, `pyproject.toml`, `requirements.txt`, `go.mod`, `Cargo.toml`) and
  does nothing when none is present.

As this repository grows, extend the `bootstrap` function rather than adding a
separate setup script, so there is a single entry point for environment setup.

Test it the same way a session would:

```bash
CLAUDE_CODE_REMOTE=true ./.claude/hooks/session-start.sh
```

The hook runs **synchronously**: the session waits for it to finish, which guarantees
dependencies exist before Claude runs anything. To trade that guarantee for a faster
start, emit `{"async": true, "asyncTimeout": 300000}` as the script's first line of
output.
