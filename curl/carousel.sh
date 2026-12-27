#!/usr/bin/env bash
# Several images in one post: one post with all of them on LinkedIn, X and Bluesky (up to four on X and Bluesky).
# Usage: ./carousel.sh one.jpg two.jpg three.jpg
set -euo pipefail
API="${FEEDKEEPING_API_URL:-https://feedkeeping.com/api}"
[ "$#" -ge 2 ] || { echo "pass at least two images" >&2; exit 1; }

args=()
for f in "$@"; do args+=(-F "media[]=@$f"); done

curl -sS -X POST "$API/v1/posts" \
  -H "Authorization: Bearer $FEEDKEEPING_KEY" \
  -F "caption=Three things we learned shipping v2" \
  -F "platforms[]=linkedin" -F "platforms[]=x" -F "platforms[]=bluesky" \
  "${args[@]}"
echo
