#!/usr/bin/env bash
# Usage: scripts/clean-run.sh <spec-file> [checkpoint-file]
set -euo pipefail
SPEC="$1"; CKPT="${2:-.cursor/checkpoints/$(date +%Y%m%d-%H%M%S).md}"; CAP="${MAX_TURNS:-15}"
mkdir -p "$(dirname "$CKPT")"; touch "$CKPT"
CLI="${CLI:-grok}"   # or cursor-agent if that is what is installed
seed="Task spec:
$(cat "$SPEC")
Checkpoint file: $CKPT"
"$CLI" -p "$seed
Mechanical pass: read files, run tests, scaffold as needed. Append results to the checkpoint. Stop within $CAP turns." \
  -m composer-2.5 --max-turns "$CAP" --no-memory --always-approve --output-format json
"$CLI" -p "$seed
Final verification pass: verify against the spec using the checkpoint. Reply PASS or list required fixes." \
  -m grok-4.7 --effort high --max-turns "$CAP" --no-memory --output-format json
