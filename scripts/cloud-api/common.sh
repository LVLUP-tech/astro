#!/usr/bin/env bash
# NOT EXECUTED. Needs CURSOR_API_KEY. Confirm base URL, auth style and model param IDs first:
#   curl -s -u "$CURSOR_API_KEY:" "$API_BASE/v1/models"
# Docs: https://cursor.com/docs/cloud-agent/api/endpoints
API_BASE="${API_BASE:-https://api.cursor.com}"
: "${CURSOR_API_KEY:?set CURSOR_API_KEY}"
SPEC_FILE="${1:?spec file}"; CKPT="${2:?checkpoint path}"; REPO="${3:?repo url}"
SPEC=$(jq -Rs . < "$SPEC_FILE")
