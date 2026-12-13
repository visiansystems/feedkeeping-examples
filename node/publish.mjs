// node publish.mjs                     → text post to LinkedIn, X and Threads
// node publish.mjs clip.mp4            → video to TikTok, YouTube and Instagram
import { publish, waitForPost, FeedkeepingError } from "./feedkeeping.mjs";

const file = process.argv[2];

try {
  const post = file
    ? await publish(
        { caption: "Behind the scenes of our new studio", title: "Studio tour", platforms: ["tiktok", "youtube", "instagram"],
          options: { youtube: { privacy_status: "public", tags: ["studio", "behind the scenes"] } } },
        [file],
        { async: true }, // big uploads: return at once, then poll
      ).then((p) => waitForPost(p.id))
    : await publish({ caption: "We just shipped dark mode.", platforms: ["linkedin", "x", "threads"] });

  console.log(`Post ${post.id}: ${post.status}`);
  for (const [network, r] of Object.entries(post.results)) {
    console.log(`  ${network.padEnd(10)} ${r.ok ? "✓" : "✗"} ${r.url ?? r.error ?? r.status}`);
  }
} catch (e) {
  if (e instanceof FeedkeepingError) console.error(`Feedkeeping said no: ${e.message}`);
  else throw e;
  process.exitCode = 1;
}
