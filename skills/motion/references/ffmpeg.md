# FFmpeg — condensed reference

FFmpeg is the last step: it takes rendered frames, video, and audio and produces the deliverable file. It is also the tool for anything that is only a conversion, a cut, or a mix — no HyperFrames project needed.

## Check the tools

```bash
ffmpeg -version     # must print a version; if missing, install it (apt/brew/winget)
ffprobe -version
```

HyperFrames needs FFmpeg for local renders. If a render fails with a missing-FFmpeg error, install it before retrying — do not switch to a cloud render just to dodge the install unless the person asks.

## Encode — the recipes

**H.264 (the safe default — plays everywhere):**
```bash
ffmpeg -i in.mp4 -c:v libx264 -crf 18 -preset slow -pix_fmt yuv420p -c:a aac -b:a 192k out.mp4
```
- CRF 18 ≈ visually lossless; 23 is the default; lower = bigger + better. For a final, 16–18. For a draft, 23–28.
- `-preset slow` buys quality for time. `medium` is the default; `veryslow` only for finals you will keep.
- `-pix_fmt yuv420p` is required for broad player compatibility (especially QuickTime / browsers).

**H.265 / HEVC (smaller files, same quality):**
```bash
ffmpeg -i in.mp4 -c:v libx265 -crf 22 -preset medium -tag:v hvc1 -pix_fmt yuv420p -c:a aac -b:a 192k out.mp4
```
- Same visual quality at roughly half the size of H.264. Slower to encode, less universal to play. Use when file size matters and the player supports it.

**Lossless intermediate (for editing, not delivery):**
```bash
ffmpeg -i in.mp4 -c:v libx264 -crf 0 -preset medium out-lossless.mp4
```

**Frames → video (image sequence from a 3D / HyperFrames capture):**
```bash
ffmpeg -framerate 30 -i frame_%04d.png -c:v libx264 -crf 18 -preset slow -pix_fmt yuv420p out.mp4
ffmpeg -framerate 60 -i frame_%04d.png -c:v libx264 -crf 18 -preset slow -pix_fmt yuv420p out60.mp4
```
- The input framerate must match the render framerate. A 30 fps sequence encoded at 60 fps plays at half speed; a 60 fps sequence at 30 fps plays double speed.

## Scale, fps, aspect

```bash
ffmpeg -i in.mp4 -vf scale=3840:2160 -c:v libx264 -crf 18 -preset slow out-4k.mp4
ffmpeg -i in.mp4 -vf scale=1080:1920 -c:v libx264 -crf 18 -preset slow out-vertical.mp4
```
- **Never upscale a low-res source and call it 4K.** Upscaling invents pixels; it does not add detail. True 4K must be rendered at 4K.
- `-vf fps=60` duplicates/drops frames to hit 60 fps. It does NOT make motion smoother — true 60 fps must be rendered at 60 fps.
- Keep aspect with `scale=1920:-2` (height auto, even number for yuv420p).
- Letterbox/pillarbox deliberately with `pad` if the aspect must stay and the source differs; do not stretch.

## Trim, cut, concatenate

**Trim without re-encoding (fast, exact enough for cuts):**
```bash
ffmpeg -ss 00:00:05 -to 00:00:20 -i in.mp4 -c copy out.mp4
```
- `-ss` before `-i` seeks fast (keyframe-accurate); after `-i` it is frame-accurate but slower. For an exact cut, put `-ss` after `-i` and re-encode.

**Concatenate — same codec, no re-encode:**
```bash
printf "file 'a.mp4'\nfile 'b.mp4'\n" > list.txt
ffmpeg -f concat -safe 0 -i list.txt -c copy out.mp4
```

**Concatenate — different sources, re-encode:**
```bash
ffmpeg -i a.mp4 -i b.mp4 -filter_complex "[0:v][0:a][1:v][1:a]concat=n=2:v=1:a=1[outv][outa]" -map "[outv]" -map "[outa]" -c:v libx264 -crf 18 -c:a aac out.mp4
```

## Audio

**Mix music under voice (ducking):**
```bash
ffmpeg -i voice.wav -i music.wav -filter_complex "[1:a]volume=0.25[bg];[0:a][bg]amix=inputs=2:duration=first[a]" -map 0:v -map "[a]" -c:v copy -c:a aac out.mp4
```
- Or use `sidechaincompress` for true ducking (music drops when voice speaks).

**Normalise loudness (web delivery: −16 LUFS):**
```bash
ffmpeg -i in.mp4 -af loudnorm=I=-16:TP=-1.5:LRA=11 -c:v copy -c:a aac out.mp4
```
- HyperFrames `normalize-audio --lufs=-16` does the same by editing the volume in the HTML — prefer it when the audio is placed in a HyperFrames project.

**Replace / add an audio track:**
```bash
ffmpeg -i video.mp4 -i audio.wav -c:v copy -c:a aac -shortest out.mp4
```

**Extract audio:**
```bash
ffmpeg -i in.mp4 -vn -c:a libmp3lame -q:a 2 out.mp3
```

## Overlays and text (quick jobs only)

For a watermark, a burned-in caption, or a simple overlay, FFmpeg filters are fine. For anything timed, styled, or animated, do it in HyperFrames instead — FFmpeg `drawtext` is painful to style and cannot be previewed in the Studio.

```bash
ffmpeg -i in.mp4 -i logo.png -filter_complex "[0:v][1:v]overlay=W-w-20:20" -c:a copy out.mp4
```

## Verify the file

```bash
ffprobe -v error -show_entries format=duration,size -show_entries stream=codec_name,width,height,r_frame_rate -of default=noprint_wrappers=1 out.mp4
```

Check before delivering:
- File is non-empty.
- `duration` matches the timeline / expected length.
- `width`/`height` match the target (1920×1080, 3840×2160, 1080×1920…).
- `r_frame_rate` is 30/1 or 60/1 as intended.
- Audio stream exists if the video should have sound; `codec_name` aac for delivery.
- Play the first and last seconds: a file that probes fine can still have a corrupt tail.

**A 0-byte or short file is a failed render, not a codec choice.** Re-render; do not re-encode the broken file.

## Common failures

| Symptom | Cause / fix |
| --- | --- |
| `Unknown encoder 'libx264'` | FFmpeg built without libx264. Install a full build (e.g. gyan.dev on Windows, `brew install ffmpeg` on Mac) |
| Output plays too fast / too slow | Input framerate flag (`-framerate`) does not match the source sequence |
| `height not divisible by 2` | yuv420p needs even dimensions. Use `scale=1920:-2` |
| Audio drifts out of sync | Variable-frame-rate source. Re-encode with `-vsync cfr` or set a constant `-r` |
| File huge | CRF too low or preset too slow for the content. CRF 18–23, preset medium/slow is the normal range |
| Colours look washed out vs the preview | Colour space / range mismatch. Keep `yuv420p` + default range; if the source is full-range, add `-vf scale=in_range=pc:out_range=tv` deliberately, not by accident |
