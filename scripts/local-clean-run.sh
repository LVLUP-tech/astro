#!/usr/bin/env bash
# Usage: scripts/local-clean-run.sh <spec-file> [checkpoint-file]
set -euo pipefail
SPEC="$1"; CKPT="${2:-.cursor/checkpoints/$(date +%Y%m%d-%H%M%S).md}"; CAP="${MAX_TURNS:-15}"
MECH_MODEL="${MECH_MODEL:-local-mech}"; FINAL_MODEL="${FINAL_MODEL:-grok-4.7}"
mkdir -p "$(dirname "$CKPT")"; touch "$CKPT"
seed="Task spec:
$(cat "$SPEC")
Checkpoint file: $CKPT"
grok -p "$seed
Mechanical pass: read files, run tests, scaffold as needed. Append results to the checkpoint. Stop within $CAP turns." \
  -m "$MECH_MODEL" --max-turns "$CAP" --no-memory --always-approve --no-auto-update --output-format json
grok -p "$seed
Final verification pass: verify against the spec using the checkpoint. Reply PASS or list required fixes." \
  -m "$FINAL_MODEL" --effort high --max-turns "$CAP" --no-memory --no-auto-update --output-format json
