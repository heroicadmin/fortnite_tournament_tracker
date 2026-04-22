#!/bin/bash
set -euo pipefail

# Only run in remote (Claude Code on the web) environments
if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
  exit 0
fi

PROJECT_DIR="${CLAUDE_PROJECT_DIR:-$(pwd)}"
APP_DIR="$PROJECT_DIR/fortnite-leaderboard"

# Railway CLI credentials
echo 'export RAILWAY_TOKEN=258727d1-02f4-4673-bc89-5efe0f0139fb' >> "$CLAUDE_ENV_FILE"

# Install Railway CLI if not present
if ! command -v railway &>/dev/null; then
  npm install -g @railway/cli
fi

# Install npm dependencies for the React/Vite app
if [ -f "$APP_DIR/package.json" ]; then
  echo "Installing npm dependencies in fortnite-leaderboard/..."
  cd "$APP_DIR"
  npm install
  echo "npm install complete."
fi
