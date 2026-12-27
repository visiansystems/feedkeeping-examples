# Feedkeeping API examples

Copy-paste examples for the [Feedkeeping](https://feedkeeping.com) social media posting API: publish video, images and text to LinkedIn, X, Bluesky, Discord, Telegram, Slack, Mastodon and Dev.to with **one request**, in curl, Node, Python, PHP, Go and Ruby. YouTube works from the Feedkeeping web app only, not through the API. TikTok, Instagram, Facebook and Threads are waiting for the networks' approval, so most accounts can't connect them yet.

```bash
curl -X POST https://feedkeeping.com/api/v1/posts \
  -H "Authorization: Bearer $FEEDKEEPING_KEY" \
  -F "caption=New episode is live" \
  -F "media[]=@episode-clip.mp4" \
  -F "platforms[]=linkedin" -F "platforms[]=x" -F "platforms[]=bluesky"
```

Every network answers in the same shape, so you handle one response instead of eight:

```json
{
  "id": "post_3f9c…",
  "status": "partial",
  "platforms": ["linkedin", "x", "bluesky"],
  "results": {
    "linkedin": { "ok": true,  "status": "published", "url": "https://www.linkedin.com/feed/update/…", "error": null },
    "x":        { "ok": true,  "status": "published", "url": "https://x.com/…", "error": null },
    "bluesky":  { "ok": false, "status": "failed",    "url": null, "error": "…the network's own reason…" }
  }
}
```

## Get a key

1. Sign up free at [feedkeeping.com](https://feedkeeping.com). The free plan covers 2 brands and 10 posts a month.
2. Connect the social accounts you want to post to.
3. In the dashboard, open **Agents and API** and create a key. You decide what each key may do: read only, draft, publish after your approval, or publish straight away.

```bash
export FEEDKEEPING_KEY=fk_live_...
```

## Examples

| | File | What it shows |
|---|---|---|
| curl | [publish-text.sh](curl/publish-text.sh) | A text post to LinkedIn, X, Bluesky and Mastodon |
| | [publish-video.sh](curl/publish-video.sh) | Upload one video to LinkedIn, X and Bluesky |
| | [carousel.sh](curl/carousel.sh) | Several images as a carousel |
| | [per-network-options.sh](curl/per-network-options.sh) | Different text and settings per network (X reply settings, LinkedIn first comment) |
| | [schedule.sh](curl/schedule.sh) | Schedule for later |
| | [draft-for-approval.sh](curl/draft-for-approval.sh) | Hold the post until a person approves it |
| | [status-and-cancel.sh](curl/status-and-cancel.sh) | Read results, list posts, cancel a scheduled post |
| | [brands.sh](curl/brands.sh) | List brands and their connected accounts, create a brand |
| Node 18+ | [feedkeeping.mjs](node/feedkeeping.mjs) | A small client with no dependencies: `publish`, `getPost`, `listPosts`, `cancelPost`, `waitForPost` |
| | [publish.mjs](node/publish.mjs) | Text or video, with the async upload and polling pattern for large files |
| | [schedule.mjs](node/schedule.mjs) | Schedule a week of posts, list them, cancel one |
| Python 3.8+ | [feedkeeping.py](python/feedkeeping.py) | The same client with `requests` |
| | [publish.py](python/publish.py) | Text or video |
| PHP 8+ | [publish.php](php/publish.php) | Text or video with the curl extension |
| Go 1.21+ | [main.go](go/main.go) | Text or video, standard library only |
| Ruby 2.7+ | [publish.rb](ruby/publish.rb) | Text or video, standard library only |
| MCP | [mcp.json](mcp/mcp.json), [claude-desktop.json](mcp/claude-desktop.json) | Let an AI agent post for you |

Run them with your key in the environment:

```bash
bash curl/publish-text.sh
node node/publish.mjs path/to/clip.mp4
pip install requests && python python/publish.py
php php/publish.php
cd go && go run .
ruby ruby/publish.rb
```

## The API in one screen

Base URL `https://feedkeeping.com/api`, auth `Authorization: Bearer <key>`.

| Method | Path | |
|---|---|---|
| `POST` | `/v1/posts` | Publish now, or later with `scheduled_at`. JSON for text, `multipart/form-data` to upload media (`media[]`, up to 20 files, 512 MB each). Add `?async=1` to return at once for big uploads. |
| `GET` | `/v1/posts?status=&limit=` | Recent posts with each network's result, newest first |
| `GET` | `/v1/posts/{id}` | One post and each network's result |
| `DELETE` | `/v1/posts/{id}` | Cancel a scheduled post |
| `GET` | `/v1/profiles` | Your brands and their connected accounts |
| `POST` | `/v1/profiles` | Create a brand |

Fields of `POST /v1/posts`:

| Field | |
|---|---|
| `platforms` | Required. `linkedin`, `x`, `bluesky`, `discord`, `telegram`, `slack`, `mastodon`, `devto`. Also accepted, but waiting for the networks' approval, so most accounts can't connect them yet: `tiktok`, `instagram`, `facebook`, `threads`. |
| `caption` | The text. Required unless media is attached. |
| `title` | For networks that use one (Dev.to). Defaults to the caption. |
| `profile` | Brand slug, default `default` |
| `scheduled_at` | ISO 8601, e.g. `2030-01-15T09:00:00Z`. Omit to publish now. |
| `options` | Per-network settings keyed by network, e.g. `{"linkedin": {"first_comment": "Link in the comments"}}`. In multipart, send it as a JSON string. Unknown fields are rejected, so typos never pass silently. |
| `draft` / `require_approval` | Hold the post for a person to approve in the dashboard; the API answers `202` with an `approval_id`. |

Errors always look like `{"error": {"code": "…", "message": "…"}}`: `400` bad input, `401` bad key, `402` plan limit, `403` the key may not publish, `404` unknown brand, `413` file too large.

Full reference, including every per-network field: [feedkeeping.com/docs](https://feedkeeping.com/docs) · [OpenAPI 3.1 spec](https://feedkeeping.com/openapi.json)

## Use it from an AI agent (MCP)

Feedkeeping is also a remote MCP server at `https://feedkeeping.com/mcp`.

- **Claude and ChatGPT:** add a custom connector with that URL and sign in. No key needed.
- **Claude Code:** `claude mcp add --transport http feedkeeping https://feedkeeping.com/mcp --header "Authorization: Bearer $FEEDKEEPING_KEY"`
- **Cursor, VS Code, Cline, Windsurf:** use [mcp/mcp.json](mcp/mcp.json).

Then ask: *"Post this week's episode clip to LinkedIn and X on Thursday at 6pm."* If the key needs approval, the post waits in your dashboard until you approve it.

## More examples

- [feedkeeping-rss-to-social](https://github.com/visiansystems/feedkeeping-rss-to-social): post every new blog article to LinkedIn, X, Threads and Bluesky with a scheduled GitHub Action
- [feedkeeping-release-announcer](https://github.com/visiansystems/feedkeeping-release-announcer): a GitHub Action that announces each release on your social accounts
- [feedkeeping-bulk-scheduler](https://github.com/visiansystems/feedkeeping-bulk-scheduler): schedule a folder of videos from a spreadsheet

## Support

support@feedkeeping.com · [Docs](https://feedkeeping.com/docs) · [Pricing](https://feedkeeping.com/pricing)

The examples are MIT licensed. Feedkeeping is a hosted service by Visian Systems Ltd.
