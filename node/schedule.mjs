// Schedule a week of posts (one a day at 09:00 UTC), list them, and cancel the last one.
import { publish, listPosts, cancelPost } from "./feedkeeping.mjs";

const tips = [
  "Tip 1: write the hook first, the rest second.",
  "Tip 2: one idea per post.",
  "Tip 3: post when your audience is awake, not when you are.",
];

const ids = [];
for (const [i, caption] of tips.entries()) {
  const at = new Date();
  at.setUTCDate(at.getUTCDate() + i + 1);
  at.setUTCHours(9, 0, 0, 0);
  const post = await publish({ caption, platforms: ["linkedin", "x"], scheduled_at: at.toISOString() });
  console.log(`${post.id} scheduled for ${post.scheduled_at}`);
  ids.push(post.id);
}

const { data } = await listPosts({ status: "scheduled", limit: 20 });
console.log(`${data.length} post(s) scheduled in total`);

const cancelled = await cancelPost(ids.at(-1));
console.log(`${cancelled.id} ${cancelled.status}`);
