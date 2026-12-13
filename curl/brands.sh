#!/usr/bin/env bash
# List your brands and the accounts connected to each, then create a new brand.
# Each brand has its own slug; pass it as "profile" when you post.
set -euo pipefail
API="${FEEDKEEPING_API_URL:-https://feedkeeping.com/api}"

curl -sS "$API/v1/profiles" -H "Authorization: Bearer $FEEDKEEPING_KEY"
echo

if [ -n "${1:-}" ]; then
  curl -sS -X POST "$API/v1/profiles" \
    -H "Authorization: Bearer $FEEDKEEPING_KEY" \
    -H "Content-Type: application/json" \
    -d "{\"slug\": \"$1\", \"name\": \"${2:-$1}\"}"
  echo
fi
