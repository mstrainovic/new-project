#!/bin/bash
set -euo pipefail

if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
  exit 0
fi

echo '{"async": true, "asyncTimeout": 300000}'

PLUGIN_ROOT="$HOME/.claude/plugins/superpowers"
CLAUDE_PLUGIN_ROOT="$PLUGIN_ROOT" bash "$PLUGIN_ROOT/hooks/run-hook.cmd" session-start

_R="$HOME/.claude/plugins/marketplaces/thedotmack/plugin"
node "$_R/plugin/scripts/smart-install.js"
node "$_R/plugin/scripts/bun-runner.js" "$_R/plugin/scripts/worker-service.cjs" start
node "$_R/plugin/scripts/bun-runner.js" "$_R/plugin/scripts/worker-service.cjs" hook claude-code context

cd /home/user/new-project && npm install
