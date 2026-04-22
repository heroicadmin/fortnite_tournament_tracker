#!/bin/bash
set -euo pipefail

# Only run in remote (Claude Code on the web) environments
if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
  exit 0
fi

PROJECT_DIR="${CLAUDE_PROJECT_DIR:-$(pwd)}"
APP_DIR="$PROJECT_DIR/fortnite-leaderboard"

# Install npm dependencies for the React/Vite app
if [ -f "$APP_DIR/package.json" ]; then
  echo "Installing npm dependencies in fortnite-leaderboard/..."
  cd "$APP_DIR"
  npm install
  echo "npm install complete."
fi
