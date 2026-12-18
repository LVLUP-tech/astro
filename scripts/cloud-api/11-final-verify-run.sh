#!/usr/bin/env bash
# Item 11: separate new agent for the final verification pass on grok-4.7 high. NOT EXECUTED.
# Usage: 11-final-verify-run.sh <spec-file> <checkpoint-path> <repo-url>
set -euo pipefail; source "$(dirname "$0")/common.sh" "$@"
curl -sS -u "$CURSOR_API_KEY:" -H 'Content-Type: application/json' -X POST "$API_BASE/v1/agents" -d @- <<JSON
{ "prompt": { "text": $(jq -rn --argjson s "$SPEC" --arg c "$CKPT" '"Task spec:\n" + $s + "\nCheckpoint file: " + $c + "\nFinal verification. Reply PASS or list fixes." | @json') },
  "model": { "id": "grok-4.7", "params": [{ "id": "effort", "value": "high" }, { "id": "fast", "value": "true" }] },
  "repos": [{ "url": "$REPO" }] }
JSON
