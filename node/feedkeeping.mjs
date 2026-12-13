// A tiny Feedkeeping client for Node 18+ (built-in fetch, FormData and Blob; no dependencies).
import { readFile } from "node:fs/promises";
import { basename, extname } from "node:path";

const API = process.env.FEEDKEEPING_API_URL ?? "https://feedkeeping.com/api";

// Send each file's type, so a video is treated as a video.
const TYPES = { ".mp4": "video/mp4", ".mov": "video/quicktime", ".webm": "video/webm", ".jpg": "image/jpeg", ".jpeg": "image/jpeg",
  ".png": "image/png", ".gif": "image/gif", ".webp": "image/webp", ".pdf": "application/pdf" };

export class FeedkeepingError extends Error {
  constructor(status, code, message) {
    super(`${status} ${code}: ${message}`);
    this.status = status;
    this.code = code;
  }
}

async function call(path, init = {}) {
  const key = process.env.FEEDKEEPING_KEY;
  if (!key) throw new Error("Set FEEDKEEPING_KEY (dashboard → Agents and API).");
  const res = await fetch(`${API}${path}`, { ...init, headers: { Authorization: `Bearer ${key}`, ...init.headers } });
  const body = await res.json();
  if (!res.ok) throw new FeedkeepingError(res.status, body.error?.code ?? "error", body.error?.message ?? res.statusText);
  return body;
}

/**
 * Publish (or schedule) a post.
 * @param {object} post  { platforms, caption?, title?, profile?, scheduled_at?, options?, draft?, require_approval? }
 * @param {string[]} files  Local paths to upload (video, images or a PDF). Omit for text posts.
 * @param {{ async?: boolean }} opts  async: return at once and poll getPost() instead of waiting.
 */
export async function publish(post, files = [], { async = false } = {}) {
  const qs = async ? "?async=1" : "";
  if (!files.length) {
    return call(`/v1/posts${qs}`, { method: "POST", headers: { "Content-Type": "application/json" }, body: JSON.stringify(post) });
  }
  const form = new FormData();
  for (const [k, v] of Object.entries(post)) {
    if (v === undefined || v === null) continue;
    if (k === "platforms") v.forEach((p) => form.append("platforms[]", p));
    else if (k === "options") form.set("options", JSON.stringify(v));
    else form.set(k, String(v));
  }
  for (const f of files) form.append("media[]", new Blob([await readFile(f)], { type: TYPES[extname(f).toLowerCase()] ?? "" }), basename(f));
  return call(`/v1/posts${qs}`, { method: "POST", body: form });
}

export const getPost = (id) => call(`/v1/posts/${encodeURIComponent(id)}`);
export const listPosts = ({ status, limit = 50 } = {}) =>
  call(`/v1/posts?${new URLSearchParams({ limit: String(limit), ...(status ? { status } : {}) })}`);
export const cancelPost = (id) => call(`/v1/posts/${encodeURIComponent(id)}`, { method: "DELETE" });
export const listBrands = () => call("/v1/profiles");
export const createBrand = (slug, name) =>
  call("/v1/profiles", { method: "POST", headers: { "Content-Type": "application/json" }, body: JSON.stringify({ slug, name }) });

/** Wait until a post published with { async: true } has finished on every network. */
export async function waitForPost(id, { everyMs = 3000, timeoutMs = 10 * 60_000 } = {}) {
  const end = Date.now() + timeoutMs;
  for (;;) {
    const post = await getPost(id);
    if (!["queued", "publishing"].includes(post.status)) return post;
    if (Date.now() > end) throw new Error(`Post ${id} still ${post.status} after ${timeoutMs / 1000}s`);
    await new Promise((r) => setTimeout(r, everyMs));
  }
}
