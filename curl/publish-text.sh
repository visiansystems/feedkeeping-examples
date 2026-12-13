#!/usr/bin/env bash
# Publish a text post to LinkedIn, X, Threads and Bluesky in one request.
# Needs: FEEDKEEPING_KEY (create one under Agents and API in the dashboard).
set -euo pipefail
API="${FEEDKEEPING_API_URL:-https://feedkeeping.com/api}"

curl -sS -X POST "$API/v1/posts" \
  -H "Authorization: Bearer $FEEDKEEPING_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "profile": "default",
    "caption": "We just shipped dark mode. Your eyes can thank us later.",
    "platforms": ["linkedin", "x", "threads", "bluesky"]
  }'
echo
