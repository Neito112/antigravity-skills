# Pipeline — request to delivered file

The end-to-end flow. Each step has one exit check; do not move on while the check fails.

## 0. Judge (decide.md)

Answer the six questions. Write the answers down as the plan: what is on screen, does it move or play, length/aspect/fps, fixed attributes, what "good" looks like, time/machine. If a fixed attribute has a source version, name it.

Exit check: you can state the tool for each layer and the one success criterion in one sentence.

## 1. Build the scene

**3D layer (Three.js):** scaffold the page — renderer, scene, camera, lights, the model/scene, the animation. Keep it a plain page first: open it in a browser and look. If it does not look right as a live page, it will not look right as a video.

**Graphics layer (HyperFrames):** `npx hyperframes init <dir> --skip-skills`. Root `index.html` declares variables and mounts one scene per sub-composition from `compositions/`. One scene per file, timed elements written in HTML with stable ids, copy/brand/media as variables. Search the registry (`catalog`, `add`) before hand-building a named effect.

**Footage layer:** resolve media into `assets/` (`media-use resolve`). Never fetch at render time. Grade with `media-treatment`, never CSS filters.

Exit check: the live page / Studio preview shows the right content at the right size.

## 2. Preview

`npx hyperframes lint`, then `npx hyperframes check --json`. Fix every error, weigh every warning. Then `npx hyperframes preview --background`, check the URL answers 200, and give the person the project URL. Wait for approval unless they asked for the file or for no stops.

For a film over ~15 s: write the three storylines in words first, let the person pick, then write SPEC.md (every adjective as a number, defaults banned by name, shots by frame).

Exit check: the person approved the preview, or asked for the file / no stops.

## 3. Verify frames

`npx hyperframes snapshot --review`. Read the PNGs under `.hyperframes/artifacts/snapshots/`. Snapshot a midpoint of every scene. Compare side by side with the reference at the same size; list concrete differences; fix them. For a film, end with `REVIEW.md`.

Exit check: no significant difference from the reference remains; every fixed attribute from Q4 is present.

## 4. Render

```bash
npx hyperframes render --quality looks -o out.mp4   # draft while iterating
npx hyperframes render --quality delivery -o out.mp4 # final
# paid plan, hosted: cloud render --fps <data-fps> --quality high -o out.mp4
```

A 30 s film renders in a minute or two — foreground. Detach only a render longer than the tool timeout (`HYPERFRAMES_RENDER_DETACHED=1`, own group, log file) and wait on `until grep -qE 'Render (complete|failed)' render.log; do sleep 5; done`.

Exit check: file non-empty; `ffprobe` duration matches the root `data-duration`; look at decoded frames.

## 5. Encode / finish (FFmpeg)

Only if the deliverable needs something the render did not produce: a different codec, a scale, a trim, a concatenation, an audio mix, a loudness normalisation. See `ffmpeg.md` for the recipes. Default delivery: H.264, CRF 18, preset slow, yuv420p, AAC 192k.

Exit check: `ffprobe` — duration, width/height, frame rate, audio stream all match the target. Play the first and last seconds.

## 6. Deliver

Hand over the file + one short line: what it is, its spec (resolution, fps, duration, size), and what changed since the last version. If the person asked for a preview link, give the Studio preview, not just the file.

**Never deliver:** a file you have not watched, a render whose duration does not match, an upscale presented as native resolution, or a 30 fps file presented as 60 fps.

## Recovery

| It went wrong at | Do this |
| --- | --- |
| Judge | Stop. Re-answer the six questions; the build was aimed at the wrong target |
| Build | `lint` + `check --json`; read the `Fix:` lines; fix the named element |
| Preview | The preview is the truth. If the preview is wrong, the render will be wrong — fix the preview |
| Frames | Snapshot the exact timestamp that looks wrong; fix that clip, not the whole film |
| Render | Read the failure line; Chrome missing → `browser ensure`; slow on Linux → screenshot + software gpu is the slow path; `capture` failed → retry into a new folder |
| Encode | `ffprobe` the input first. A broken input cannot be fixed by re-encoding |
| After delivery, they say it got worse | `history undo --who <you>` — never hand-edit back |
