#!/usr/bin/env bash
# Read a post's per-network results, list recent posts, or cancel a scheduled post.
# Usage: ./status-and-cancel.sh                 # last 10 posts
#        ./status-and-cancel.sh <post_id>       # one post
#        ./status-and-cancel.sh <post_id> cancel
set -euo pipefail
API="${FEEDKEEPING_API_URL:-https://feedkeeping.com/api}"
AUTH=(-H "Authorization: Bearer $FEEDKEEPING_KEY")

if [ -z "${1:-}" ]; then
  curl -sS "$API/v1/posts?limit=10" "${AUTH[@]}"
elif [ "${2:-}" = "cancel" ]; then
  curl -sS -X DELETE "$API/v1/posts/$1" "${AUTH[@]}"
else
  curl -sS "$API/v1/posts/$1" "${AUTH[@]}"
fi
echo
