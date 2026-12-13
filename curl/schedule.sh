#!/usr/bin/env bash
# Schedule a post for later. scheduled_at is ISO 8601; include the offset or use Z for UTC.
set -euo pipefail
API="${FEEDKEEPING_API_URL:-https://feedkeeping.com/api}"
WHEN="${1:-2030-01-15T09:00:00Z}"

curl -sS -X POST "$API/v1/posts" \
  -H "Authorization: Bearer $FEEDKEEPING_KEY" \
  -H "Content-Type: application/json" \
  -d "{
    \"caption\": \"Webinar starts in one hour. Link in bio.\",
    \"platforms\": [\"linkedin\", \"x\"],
    \"scheduled_at\": \"$WHEN\"
  }"
echo
# The response has "status": "scheduled" and an "id". Cancel it with ./status-and-cancel.sh <id> cancel
