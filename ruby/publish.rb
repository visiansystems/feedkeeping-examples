# ruby publish.rb               -> text post to LinkedIn, X and Threads
# ruby publish.rb clip.mp4      -> video to TikTok and YouTube
# Standard library only (Ruby 2.7+).
require "net/http"
require "json"
require "uri"

API = ENV.fetch("FEEDKEEPING_API_URL", "https://feedkeeping.com/api")
KEY = ENV["FEEDKEEPING_KEY"] or abort("Set FEEDKEEPING_KEY (dashboard → Agents and API).")

uri = URI("#{API}/v1/posts")
req = Net::HTTP::Post.new(uri, "Authorization" => "Bearer #{KEY}")

if (file = ARGV[0])
  req.set_form([
    ["caption", "Behind the scenes of our new studio"],
    ["title", "Studio tour"],
    ["platforms[]", "tiktok"],
    ["platforms[]", "youtube"],
    ["media[]", File.open(file), { filename: File.basename(file), content_type: (File.extname(file).downcase == ".mov" ? "video/quicktime" : "video/mp4") }],
  ], "multipart/form-data")
else
  req["Content-Type"] = "application/json"
  req.body = { caption: "We just shipped dark mode.", platforms: %w[linkedin x threads] }.to_json
end

res = Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == "https", read_timeout: 600) { |h| h.request(req) }
post = JSON.parse(res.body)
abort("Feedkeeping said no: #{post.dig("error", "code")}: #{post.dig("error", "message")}") unless res.is_a?(Net::HTTPSuccess)

puts "Post #{post["id"]}: #{post["status"]}"
post["results"].each do |network, r|
  puts format("  %-10s %s %s", network, r["ok"] ? "✓" : "✗", r["url"] || r["error"] || r["status"])
end
