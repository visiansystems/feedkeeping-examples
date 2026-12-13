#!/usr/bin/env bash
# One post, different settings per network. Unknown fields are rejected with 400 bad_options,
# so a typo never gets silently ignored. Every field: https://feedkeeping.com/docs#per-network-fields
set -euo pipefail
API="${FEEDKEEPING_API_URL:-https://feedkeeping.com/api}"

curl -sS -X POST "$API/v1/posts" \
  -H "Authorization: Bearer $FEEDKEEPING_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "profile": "default",
    "caption": "Our launch, in 30 seconds",
    "platforms": ["linkedin", "x", "threads", "facebook"],
    "options": {
      "x":        { "caption": "Launch day. 30 seconds, no fluff.", "reply_settings": "following" },
      "linkedin": { "first_comment": "Full write-up: https://example.com/launch" },
      "facebook": { "facebook_link_url": "https://example.com/launch" }
    }
  }'
echo
