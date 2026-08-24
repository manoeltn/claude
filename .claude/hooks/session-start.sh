#!/bin/bash
# SessionStart hook: prepare the environment so tests and linters are runnable.
#
# Runs synchronously — the session waits for it. Keep it idempotent, non-interactive,
# and quick. To make it asynchronous instead, make
#   echo '{"async": true, "asyncTimeout": 300000}'
# the first thing this script prints.
set -euo pipefail

# Only bootstrap remote (web) sessions; local sessions use the developer's own setup.
if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
  exit 0
fi

cd "${CLAUDE_PROJECT_DIR:-$(dirname "$0")/../..}"

log() { echo "[session-start] $*"; }

# Persist an environment variable for the rest of the session.
persist_env() {
  if [ -n "${CLAUDE_ENV_FILE:-}" ]; then
    echo "export $1=\"$2\"" >> "$CLAUDE_ENV_FILE"
  fi
}

# Install dependencies for whichever manifest this repository has. Each block is
# guarded so the hook stays correct as the repo grows — and silent when it is empty.
bootstrap() {
  local did_work=0

  if [ -f package.json ]; then
    did_work=1
    # install, not ci: the container image is cached after this hook succeeds.
    if command -v npm >/dev/null 2>&1; then
      log "installing npm dependencies"
      npm install --no-audit --no-fund
    else
      log "package.json found but npm is unavailable; skipping"
    fi
  fi

  if [ -f pyproject.toml ] || [ -f requirements.txt ]; then
    did_work=1
    if command -v uv >/dev/null 2>&1; then
      log "installing Python dependencies with uv"
      uv sync
    elif command -v pip >/dev/null 2>&1; then
      log "installing Python dependencies with pip"
      if [ -f requirements.txt ]; then
        pip install --quiet -r requirements.txt
      else
        pip install --quiet -e .
      fi
    else
      log "Python manifest found but neither uv nor pip is available; skipping"
    fi
    persist_env PYTHONPATH "."
  fi

  if [ -f go.mod ] && command -v go >/dev/null 2>&1; then
    did_work=1
    log "downloading Go modules"
    go mod download
  fi

  if [ -f Cargo.toml ] && command -v cargo >/dev/null 2>&1; then
    did_work=1
    log "fetching Cargo dependencies"
    cargo fetch
  fi

  if [ "$did_work" -eq 0 ]; then
    log "no dependency manifest found; nothing to install"
  fi
}

bootstrap
log "environment ready"
