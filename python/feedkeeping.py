"""A tiny Feedkeeping client for Python 3.8+. Needs `requests` (pip install requests)."""
import json
import mimetypes
import os
import time
from pathlib import Path

import requests

API = os.environ.get("FEEDKEEPING_API_URL", "https://feedkeeping.com/api")


class FeedkeepingError(Exception):
    def __init__(self, status, code, message):
        super().__init__(f"{status} {code}: {message}")
        self.status, self.code = status, code


def _call(method, path, **kw):
    key = os.environ.get("FEEDKEEPING_KEY")
    if not key:
        raise RuntimeError("Set FEEDKEEPING_KEY (dashboard → Agents and API).")
    r = requests.request(method, API + path, headers={"Authorization": f"Bearer {key}"}, timeout=600, **kw)
    body = r.json()
    if not r.ok:
        err = body.get("error", {})
        raise FeedkeepingError(r.status_code, err.get("code", "error"), err.get("message", r.reason))
    return body


def publish(post, files=(), wait=True):
    """Publish or schedule a post. `post` keys: platforms, caption, title, profile, scheduled_at,
    options, draft, require_approval. `files`: local paths to upload. wait=False returns at once."""
    path = "/v1/posts" if wait else "/v1/posts?async=1"
    if not files:
        return _call("POST", path, json=post)
    data = []
    for k, v in post.items():
        if v is None:
            continue
        if k == "platforms":
            data += [("platforms[]", p) for p in v]
        elif k == "options":
            data.append(("options", json.dumps(v)))
        else:
            data.append((k, str(v).lower() if isinstance(v, bool) else str(v)))
    handles = [open(f, "rb") for f in files]
    try:
        return _call("POST", path, data=data, files=[("media[]", (Path(f).name, h, mimetypes.guess_type(f)[0] or "application/octet-stream"))
                                                    for f, h in zip(files, handles)])
    finally:
        for h in handles:
            h.close()


def get_post(post_id):
    return _call("GET", f"/v1/posts/{post_id}")


def list_posts(status=None, limit=50):
    return _call("GET", "/v1/posts", params={k: v for k, v in {"status": status, "limit": limit}.items() if v})["data"]


def cancel_post(post_id):
    return _call("DELETE", f"/v1/posts/{post_id}")


def list_brands():
    return _call("GET", "/v1/profiles")["data"]


def wait_for_post(post_id, every=3, timeout=600):
    end = time.time() + timeout
    while True:
        post = get_post(post_id)
        if post["status"] not in ("queued", "publishing"):
            return post
        if time.time() > end:
            raise TimeoutError(f"Post {post_id} still {post['status']}")
        time.sleep(every)
