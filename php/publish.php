<?php
// php publish.php                 -> text post to LinkedIn and X
// php publish.php clip.mp4        -> video to TikTok and YouTube
// Needs PHP 8+ with the curl extension.

$api = getenv('FEEDKEEPING_API_URL') ?: 'https://feedkeeping.com/api';
$key = getenv('FEEDKEEPING_KEY') or exit("Set FEEDKEEPING_KEY\n");
$file = $argv[1] ?? null;

$ch = curl_init("$api/v1/posts");
curl_setopt_array($ch, [CURLOPT_POST => true, CURLOPT_RETURNTRANSFER => true, CURLOPT_TIMEOUT => 600]);

if ($file) {
    // Multipart. PHP's curl can't repeat a field name, so send platforms comma-separated.
    curl_setopt($ch, CURLOPT_HTTPHEADER, ["Authorization: Bearer $key"]);
    curl_setopt($ch, CURLOPT_POSTFIELDS, [
        'caption'   => 'Behind the scenes of our new studio',
        'title'     => 'Studio tour',
        'platforms' => 'tiktok,youtube',
        'media'     => new CURLFile($file),
    ]);
} else {
    curl_setopt($ch, CURLOPT_HTTPHEADER, ["Authorization: Bearer $key", 'Content-Type: application/json']);
    curl_setopt($ch, CURLOPT_POSTFIELDS, json_encode([
        'caption'   => 'We just shipped dark mode.',
        'platforms' => ['linkedin', 'x'],
        'options'   => ['linkedin' => ['first_comment' => 'Changelog: https://example.com/changelog']],
    ]));
}

$body = json_decode(curl_exec($ch), true);
$status = curl_getinfo($ch, CURLINFO_HTTP_CODE);
curl_close($ch);

if ($status >= 400) {
    fwrite(STDERR, "Feedkeeping said no: {$body['error']['code']}: {$body['error']['message']}\n");
    exit(1);
}
echo "Post {$body['id']}: {$body['status']}\n";
foreach ($body['results'] as $network => $r) {
    printf("  %-10s %s %s\n", $network, $r['ok'] ? '✓' : '✗', $r['url'] ?? $r['error'] ?? $r['status']);
}
