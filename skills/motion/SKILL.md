---
name: motion
description: Make any video — 3D scene, HTML motion graphics, or real footage — from request to final encoded file. Read first to judge what a video needs, pick the right tool (Three.js, HyperFrames, FFmpeg), and get the best result for the effort. Covers the decision framework, the render pipeline, and the essentials of each tool.
---

# Motion

One skill for the whole video job: **Three.js** builds the 3D world, **HyperFrames** turns HTML into deterministic video, **FFmpeg** encodes and finishes the file. Read this file first. It tells you which tool does what, and — the part that decides quality — how to judge the request before you build anything.

## 1. Judge the request first

Do not start building until you can answer these six questions. The answers pick the tool, the quality bar, and the work order. Details and examples: `references/decide.md`.

| # | Question | What it decides |
| --- | --- | --- |
| 1 | **What is on screen?** Real footage / 3D scene / flat motion graphics / text & charts / a mix | The renderer: real footage → FFmpeg + HyperFrames overlays; 3D → Three.js; flat graphics & type → HyperFrames; mix → HyperFrames as the frame, Three.js inside it |
| 2 | **Does it move, or does it play?** A still image, a loop, a one-way film, an interactive scene | Still → single render; loop → seamless endpoints; film → timeline; interactive → a live page, not a video file |
| 3 | **How long, and where does it play?** Seconds, aspect, platform (16:9, 9:16, square), fps | Length + aspect + fps set the whole budget. Default: 1920×1080, 30 fps. Final delivery the user cares about: 4K, 60 fps |
| 4 | **What must stay exactly as given?** A logo, a brand colour, a reference image, a camera angle | Anything named as fixed is a constraint, not a suggestion. Carry it verbatim into every version and every angle |
| 5 | **What does "good" look like?** The reference to match, the feeling, the one thing that must read clearly | If there is a reference, the work is a comparison against it, not a free build. If there is none, name the one thing that must read before you start |
| 6 | **How much time and machine?** Draft now or final, local render or cloud, GPU or CPU only | Draft → fast, low resolution, `draft` quality. Final → full quality, verify frames, then render once |

**The rule that saves the most rework:** a fixed attribute from a named version must be carried verbatim into every new angle or variant. Never re-derive it. If a version fixed the bamboo tubes thin and dense, the next camera angle keeps thin and dense bamboo.

**The rule that saves the most arguments:** before presenting any image, frame, or video, place it side by side with the reference at the same viewing size, list each concrete difference (colour, shape, proportion, detail, brightness), and present only when no significant difference remains. If the comparison cannot be done, do not report.

## 2. The pipeline

```
Request → Judge (§1) → Build the scene → Preview → Verify frames → Render → Encode → Deliver
                              │                │           │            │
                          Three.js      HyperFrames   snapshot    FFmpeg
                          (3D world)    (timeline)    (eyes on)   (file)
```

- **Three.js** makes the 3D content: scenes, cameras, materials, lights, animation. It runs in a page; HyperFrames can render that page to video. Essentials: `references/threejs.md`. WebGPU/TSL notes: `references/webgpu-tsl.md`.
- **HyperFrames** makes the video: HTML compositions on a paused timeline, rendered frame by frame so every render is identical. It is the frame that holds everything — 3D, footage, type, captions, music. Essentials: `references/hyperframes.md`.
- **FFmpeg** finishes the file: encode, scale, trim, concatenate, mix audio, normalise loudness, convert formats. Essentials: `references/ffmpeg.md`.
- The end-to-end flow, with commands in order: `references/pipeline.md`.

**Which tool renders what**

| The video is… | Build it with | Render it with |
| --- | --- | --- |
| A 3D scene (product turntable, intro, simulation) | Three.js in a page | HyperFrames (captures the page frame by frame) or a Three.js capture |
| Flat motion graphics, kinetic type, charts, title cards | HyperFrames compositions (HTML + GSAP) | HyperFrames |
| Real footage + overlays / captions / grades | Footage + HyperFrames overlays | HyperFrames, then FFmpeg for the final encode |
| A cut, a re-encode, a format change, audio work | — | FFmpeg alone |
| An interactive scene (orbit, drag, live control) | Three.js / React Three Fiber | No video file — ship the live page |

## 3. Three.js — essentials

Target **three.js r186**. WebGLRenderer by default; WebGPURenderer when the work needs it (`await renderer.init()` first). Import map: `three` → `three@0.186.0/build/three.module.js`, `three/addons/` → `examples/jsm/`. Never import from `three/examples/jsm/` directly.

- **Scene:** `setAnimationLoop` (not `requestAnimationFrame`); `setPixelRatio(min(devicePixelRatio, 2))`; tone mapping `ACESFilmic`; `outputColorSpace` sRGB by default; shadows `PCFShadowMap` (PCFSoft is deprecated).
- **Geometry:** built-ins (Box, Sphere, Cylinder, Torus, Lathe, Extrude, Tube, Text); `BufferGeometry` with `setAttribute`; `InstancedMesh` / `BatchedMesh` / `mergeGeometries` to cut draw calls.
- **Materials:** default to `MeshStandardMaterial` (PBR). Colour maps = `SRGBColorSpace`; data maps (normal, roughness, metalness, ao) = `NoColorSpace`. `MeshPhysicalMaterial` adds clearcoat, transmission, sheen, iridescence.
- **Textures:** `TextureLoader.loadAsync`; `wrapS/wrapT = RepeatWrapping` to tile; KTX2 for GPU memory (`detectSupport` first); HDRI via `HDRLoader` + `scene.environment`.
- **Lighting:** Directional/Ambient/Hemisphere are plain multipliers; Point/Spot are candela (real values in the hundreds, decay 2); RectAreaLight is nit, Standard/Physical only, no shadows. Shadows need all three: `renderer.shadowMap.enabled` + `light.castShadow` + mesh `castShadow/receiveShadow`. Acne: `normalBias` 0.02, `bias` −0.0001.
- **Animation:** `AnimationClip` → `AnimationMixer` (one per root) → `AnimationAction`; `mixer.update(delta)` every frame. glTF clips via `gltf.animations`; clone skinned models with `SkeletonUtils.clone`.
- **Shaders:** `ShaderMaterial` compiles GLSL ES 3.00; end every fragment with `#include <tonemapping_fragment>` + `#include <colorspace_fragment>`. On WebGPU, use node materials + TSL instead — `ShaderMaterial` does not port.
- **Post-processing:** `EffectComposer`: RenderPass → effects → `OutputPass` last (tone mapping + sRGB once). Bloom, DoF, SSAO, outline live here.
- **Interaction:** `Raycaster.setFromCamera(pointer, camera)`; OrbitControls (damping needs `update()` every frame); TransformControls for gizmos.
- **Performance:** measure `renderer.info.render.calls/triangles` and `memory` after a render; cut draw calls first (merge / instance / batch); cap pixel ratio at 2; prefer opaque over transparent; static shadows → `shadowMap.autoUpdate = false`.
- **Asset pipeline:** `gltf-transform inspect` → `validate` → `optimize` (dedup, weld, prune, then compress geometry LAST — Draco/meshopt/quantize; textures KTX2/WebP).
- **React:** React Three Fiber 9.8 + drei 10.7. `<Canvas>` sets ACES + sRGB by default; `frameloop="demand"` + `invalidate()` for static scenes.
- Full condensed reference: `references/threejs.md`. Common mistakes + deprecated APIs: `references/mistakes.md`.

## 4. HyperFrames — essentials

HyperFrames renders HTML to video by seeking a paused timeline frame by frame. Every render is identical; the person edits the same files in the Studio preview. Run the CLI as `npx hyperframes <command>` (Node 22+, FFmpeg installed).

**The contract (enforced by `npx hyperframes check --json`):**
1. Every timed element: `class="clip"`, `data-start`, `data-duration` (seconds), visible over `[start, start + duration)`.
2. The video length is the root's `data-duration`. Overrun is cut; an early end holds the last frame.
3. Each composition registers one paused timeline: `window.__timelines["<id>"] = tl`.
4. No `Date.now()`, unseeded `Math.random()`, network fetches, timers, or `repeat: -1`. Everything visible is a function of timeline time.
5. Never tween `display`, `visibility`, or `autoAlpha` on a `.clip`; animate a child.
6. No CSS `transform` on an element GSAP transforms; animate transforms, not `left`/`top`/`width`/`height`.
7. Never `play()`, `pause()`, or seek media. `<video>` keeps sound with `data-has-audio="true"`, else `muted`. Music/voice is a separate `<audio>`.
8. Every `<audio>` has an `id`. No `crossorigin` on media. Time the `<video>`, never its wrapper.
9. Only bundled fonts resolve by name; any other family needs `@font-face` to a file in `assets/fonts/`.
10. Asset paths are `assets/...` (no leading `/`).
11. Grades, grain, blur, vignettes on footage go through `npx hyperframes media-treatment`, never CSS filters.
12. A scene file puts styles, markup, scripts inside `<template>` and styles its root as `#root`.

**Work loop:** `init` → build → `lint` → `check --json` (fix every error) → `snapshot --review` (look at the frames) → `preview` (the person approves) → `render`. A film over ~15 s that tells something gets music and sound on its visible actions unless silence was asked. New video: 1920×1080, 30 fps. Render `draft` while iterating, `delivery` for the final; confirm the file is non-empty and its `ffprobe` duration matches the root `data-duration`, then look at decoded frames.

**Media:** `npx hyperframes media-use resolve --type <type> --intent "<what you need>"`. Music, images, voiceover, cutouts, grades, transcription — free local tools first unless the person asks for a paid route. Never fetch at render time; media lands as a local file in `assets/`.

Full reference: `references/hyperframes.md`. CLI commands by job: `references/hyperframes.md` (§ CLI).

## 5. FFmpeg — essentials

FFmpeg is the last step: it takes rendered frames / video / audio and produces the deliverable file. It is also the tool for anything that is only a conversion, a cut, or a mix — no HyperFrames project needed.

- **Encode (H.264, the safe default):** `ffmpeg -i in.mp4 -c:v libx264 -crf 18 -preset slow -pix_fmt yuv420p -c:a aac -b:a 192k out.mp4`. CRF 18 ≈ visually lossless; 23 is the default; lower = bigger + better. `-preset slow` buys quality for time; `veryslow` only for finals.
- **H.265 / HEVC** for smaller files: `-c:v libx265 -crf 22 -preset medium -tag:v hvc1`. Same visual quality at roughly half the size; slower to encode, less universal to play.
- **Scale / fps:** `-vf scale=3840:2160` (4K), `-vf fps=60` (note: this duplicates/drops frames — true 60 fps must be rendered at 60 fps, not converted). Never upscale a low-res source and call it 4K.
- **Trim / cut (no re-encode):** `ffmpeg -ss 00:00:05 -to 00:00:20 -i in.mp4 -c copy out.mp4`.
- **Concatenate:** same codec → concat demuxer with `-c copy`; different sources → re-encode.
- **Audio:** mix with `amix` / `sidechaincompress` for ducking; normalise loudness to −16 LUFS for web (`loudnorm` or HyperFrames `normalize-audio`).
- **Check a file:** `ffprobe -v error -show_entries format=duration,size -show_entries stream=codec_name,width,height,r_frame_rate -of default=noprint_wrappers=1 out.mp4`. Duration must match the timeline; a 0-byte or short file is a failed render, not a codec choice.
- Full reference: `references/ffmpeg.md`.

## 6. Verify before you report

1. **Snapshot, don't trust the timeline.** `npx hyperframes snapshot` (or decoded frames from the rendered file) is how you see the video. Look at the frames.
2. **Side by side with the reference** (§1). List concrete differences. Fix them; do not present while a significant one remains.
3. **Check the file:** non-empty, `ffprobe` duration matches, plays at the right fps, audio in sync.
4. **60 fps means rendered at 60 fps.** Converting 30 fps footage to 60 fps does not make it smooth.
5. **Fix everything completely first, then report once.** No preview of an unusable intermediate build.

## 7. Where to look

| Need | Read |
| --- | --- |
| Judge a request, pick the tool, set the quality bar | `references/decide.md` |
| End-to-end: request → build → preview → render → encode → deliver | `references/pipeline.md` |
| Three.js condensed (geometry, materials, textures, lighting, loaders, animation, shaders, post, interaction, performance, assets, R3F) | `references/threejs.md` |
| HyperFrames contract, work loop, CLI by job, media | `references/hyperframes.md` |
| FFmpeg encode, scale, cut, concat, audio, probe | `references/ffmpeg.md` |
| WebGPU + TSL (the one merged appendix) | `references/webgpu-tsl.md` |
| Common mistakes + deprecated APIs (one table) | `references/mistakes.md` |

**Sources merged:** 13 Three.js skills (three.js r186, R3F 9.8 + drei 10.7), HyperFrames (`hyperframes`, `hyperframes-cli`, `media-use`), and FFmpeg (HyperFrames engine + standard encoding practice — there was no standalone ffmpeg skill file; the FFmpeg section here is authored from those sources).
