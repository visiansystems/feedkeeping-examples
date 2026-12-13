"""python publish.py               -> text post to LinkedIn, X and Threads
python publish.py clip.mp4      -> video to TikTok, YouTube and Instagram"""
import sys

from feedkeeping import FeedkeepingError, publish, wait_for_post

try:
    if len(sys.argv) > 1:
        post = publish(
            {"caption": "Behind the scenes of our new studio", "title": "Studio tour",
             "platforms": ["tiktok", "youtube", "instagram"],
             "options": {"youtube": {"privacy_status": "public"}}},
            files=[sys.argv[1]], wait=False)
        post = wait_for_post(post["id"])
    else:
        post = publish({"caption": "We just shipped dark mode.", "platforms": ["linkedin", "x", "threads"]})
except FeedkeepingError as e:
    sys.exit(f"Feedkeeping said no: {e}")

print(f"Post {post['id']}: {post['status']}")
for network, r in post["results"].items():
    print(f"  {network:<10} {'✓' if r['ok'] else '✗'} {r['url'] or r['error'] or r['status']}")
