#!/usr/bin/env bash
# Hold a post for a human to approve in the dashboard instead of publishing it.
# Answers 202 with an approval_id. Keys can also be set to always need approval.
set -euo pipefail
API="${FEEDKEEPING_API_URL:-https://feedkeeping.com/api}"

curl -sS -X POST "$API/v1/posts" \
  -H "Authorization: Bearer $FEEDKEEPING_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "caption": "Draft written by our release bot. Check before it goes out.",
    "platforms": ["linkedin"],
    "require_approval": true
  }'
echo
