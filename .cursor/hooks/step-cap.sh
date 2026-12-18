#!/usr/bin/env bash
CAP=${STEP_CAP:-15}
in=$(cat); id=$(printf '%s' "$in" | jq -r '.conversation_id // "unknown"' | tr -cd 'A-Za-z0-9_-')
f="/tmp/cursor-stepcap/$id"; mkdir -p /tmp/cursor-stepcap
n=$(( $(cat "$f" 2>/dev/null || echo 0) + 1 )); echo "$n" > "$f"
if [ "$n" -gt "$CAP" ]; then
  echo '{"permission":"deny","agent_message":"Step cap of 15 reached. Write state to the checkpoint file and stop."}'
else echo '{"permission":"allow"}'; fi
