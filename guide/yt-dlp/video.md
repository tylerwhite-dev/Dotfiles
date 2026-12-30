Paste URL / path to playlist file at the end of command in quotes

You need ffmpeg in order to convert video formats

Configure resolution by changing `height` parameter: 1080 / 1440 / 2160

## Single video
```bash
yt-dlp -f "bestvideo[height<=1080]+bestaudio" --merge-output-format mp4 -o "%(title)s.%(ext)s" "URL"
```

When the URL points to a video inside a playlist, add `--no-playlist` to download only that video.

## Video or YT playlist
```bash
yt-dlp -f "bestvideo[height<=1080]+bestaudio" --merge-output-format mp4 -o "%(title)s.%(ext)s" "https://youtube.com/playlist?list=PLRSwFqRcpg4E-aWa2AhtsIEiROqxOEBb1&si=9fjG_GkmFjXqc32w"
```

## Additional flags

### Links from file
```bash
-a ""
```

### Single video from playlist
```bash
--no-playlist
```

### Certificates bypass
```
--no-check-certificates
```

### Subs

```bash
--write-auto-subs
```

### Cookies
```bash
--cookies-from-browser chrome
```