#!/usr/bin/env bash
# Upload one video and publish it to TikTok, YouTube (Shorts) and Instagram (Reels).
# Usage: ./publish-video.sh path/to/clip.mp4 "Caption text"
set -euo pipefail
API="${FEEDKEEPING_API_URL:-https://feedkeeping.com/api}"
FILE="${1:?pass a video file}"
CAPTION="${2:-New episode is live}"

curl -sS -X POST "$API/v1/posts" \
  -H "Authorization: Bearer $FEEDKEEPING_KEY" \
  -F "profile=default" \
  -F "caption=$CAPTION" \
  -F "title=$CAPTION" \
  -F "media[]=@$FILE" \
  -F "platforms[]=tiktok" \
  -F "platforms[]=youtube" \
  -F "platforms[]=instagram"
echo
