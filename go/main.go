// go run .                -> text post to LinkedIn, X and Threads
// go run . clip.mp4       -> video to TikTok, YouTube and Instagram
// Standard library only.
package main

import (
	"bytes"
	"encoding/json"
	"fmt"
	"io"
	"mime"
	"mime/multipart"
	"net/textproto"
	"net/http"
	"os"
	"path/filepath"
	"time"
)

type Result struct {
	OK     bool    `json:"ok"`
	Status string  `json:"status"`
	URL    *string `json:"url"`
	Error  *string `json:"error"`
}

type Post struct {
	ID      string            `json:"id"`
	Status  string            `json:"status"`
	Results map[string]Result `json:"results"`
	Error   *struct {
		Code    string `json:"code"`
		Message string `json:"message"`
	} `json:"error"`
}

func api() string {
	if u := os.Getenv("FEEDKEEPING_API_URL"); u != "" {
		return u
	}
	return "https://feedkeeping.com/api"
}

func send(body io.Reader, contentType string) (*Post, error) {
	req, err := http.NewRequest("POST", api()+"/v1/posts", body)
	if err != nil {
		return nil, err
	}
	req.Header.Set("Authorization", "Bearer "+os.Getenv("FEEDKEEPING_KEY"))
	req.Header.Set("Content-Type", contentType)
	res, err := (&http.Client{Timeout: 10 * time.Minute}).Do(req)
	if err != nil {
		return nil, err
	}
	defer res.Body.Close()
	var p Post
	if err := json.NewDecoder(res.Body).Decode(&p); err != nil {
		return nil, err
	}
	if p.Error != nil {
		return nil, fmt.Errorf("%d %s: %s", res.StatusCode, p.Error.Code, p.Error.Message)
	}
	return &p, nil
}

func publishText() (*Post, error) {
	b, _ := json.Marshal(map[string]any{
		"caption":   "We just shipped dark mode.",
		"platforms": []string{"linkedin", "x", "threads"},
	})
	return send(bytes.NewReader(b), "application/json")
}

func publishVideo(path string) (*Post, error) {
	var buf bytes.Buffer
	w := multipart.NewWriter(&buf)
	w.WriteField("caption", "Behind the scenes of our new studio")
	w.WriteField("title", "Studio tour")
	for _, p := range []string{"tiktok", "youtube", "instagram"} {
		w.WriteField("platforms[]", p)
	}
	f, err := os.Open(path)
	if err != nil {
		return nil, err
	}
	defer f.Close()
	// Set the file's type, so a video is treated as a video.
	h := textproto.MIMEHeader{}
	h.Set("Content-Disposition", fmt.Sprintf(`form-data; name="media[]"; filename="%s"`, filepath.Base(path)))
	ctype := mime.TypeByExtension(filepath.Ext(path))
	if ctype == "" {
		ctype = "video/mp4" // Go's built-in table has no video types
	}
	h.Set("Content-Type", ctype)
	part, _ := w.CreatePart(h)
	if _, err := io.Copy(part, f); err != nil {
		return nil, err
	}
	w.Close()
	return send(&buf, w.FormDataContentType())
}

func main() {
	if os.Getenv("FEEDKEEPING_KEY") == "" {
		fmt.Fprintln(os.Stderr, "Set FEEDKEEPING_KEY (dashboard → Agents and API).")
		os.Exit(1)
	}
	var p *Post
	var err error
	if len(os.Args) > 1 {
		p, err = publishVideo(os.Args[1])
	} else {
		p, err = publishText()
	}
	if err != nil {
		fmt.Fprintln(os.Stderr, "Feedkeeping said no:", err)
		os.Exit(1)
	}
	fmt.Printf("Post %s: %s\n", p.ID, p.Status)
	for network, r := range p.Results {
		mark, detail := "✗", r.Status
		if r.OK {
			mark = "✓"
		}
		if r.URL != nil {
			detail = *r.URL
		} else if r.Error != nil {
			detail = *r.Error
		}
		fmt.Printf("  %-10s %s %s\n", network, mark, detail)
	}
}
