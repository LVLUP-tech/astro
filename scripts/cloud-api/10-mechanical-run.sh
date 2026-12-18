#!/usr/bin/env bash
# Item 10: new agent (fresh context) for the mechanical pass on Composer 2.5 standard. NOT EXECUTED.
# Usage: 10-mechanical-run.sh <spec-file> <checkpoint-path> <repo-url>
set -euo pipefail; source "$(dirname "$0")/common.sh" "$@"
curl -sS -u "$CURSOR_API_KEY:" -H 'Content-Type: application/json' -X POST "$API_BASE/v1/agents" -d @- <<JSON
{ "prompt": { "text": $(jq -rn --argjson s "$SPEC" --arg c "$CKPT" '"Task spec:\n" + $s + "\nCheckpoint file: " + $c + "\nMechanical pass." | @json') },
  "model": { "id": "composer-2.5", "params": [{ "id": "fast", "value": "false" }] },
  "repos": [{ "url": "$REPO" }] }
JSON
