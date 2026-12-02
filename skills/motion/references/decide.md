# Judge the request — decide before you build

This is the part that decides quality. Most bad video comes from building before judging. Work through the six questions in order. Each one narrows the tool, the effort, and the quality bar. If an answer is missing, ask for that one thing — or name your assumption in the reply and keep going.

## Q1 — What is on screen?

Look at the request and sort every visible element into one of four kinds. A video is usually a mix; the mix decides the frame.

| On screen | It is | Build it with |
| --- | --- | --- |
| Filmed or photographed things (a place, a product, a person) | Real footage / photo | Real files, never redrawn. Grade and cut with FFmpeg / `media-treatment`; overlays in HyperFrames |
| A 3D object, a room, a world, a camera flying through space | 3D scene | Three.js. If it must become a video file, render the page through HyperFrames |
| Flat shapes, kinetic type, charts, diagrams, title cards, UI | Motion graphics | HyperFrames compositions (HTML + GSAP). No 3D engine needed |
| A logo, a brand colour, a typeface, a specific image | Fixed identity | Carry it verbatim. Never redraw a logo, never recolour a brand asset, never restyle a reference image |

**Mixed case (the common one):** a 3D scene inside a film with titles and music. HyperFrames is the frame: the Three.js page is one composition, titles and captions are other compositions, music is a placed `<audio>`. Do not try to do titles inside the 3D engine.

**Red flag:** the request says "make it look like" a reference but gives no reference file. Ask for the file, or name what you are matching against before you build. Guessing the look is the most expensive mistake.

## Q2 — Does it move, or does it play?

| Behaviour | Deliverable | What changes |
| --- | --- | --- |
| One still image | A render / a frame | Single snapshot at the right moment; no timeline |
| A loop (logo sting, background, loading) | A short video that loops cleanly | First and last frame must be identical. End states land just before the end; no fade that cannot loop |
| A one-way film (intro, explainer, promo) | A video file | A timeline with a beginning, middle, end. Length is the root `data-duration` |
| Interactive (orbit, drag, click, live control) | A live page, not a video | Three.js / R3F in the browser. Do not render it to a file — the interaction is the product |

**Trap:** rendering an interactive scene to video and calling it done. The user asked for control, not footage. If they wanted a film, they would have said "video".

## Q3 — How long, and where does it play?

Length, aspect, and fps are a budget. Set them before building; changing them late rebuilds the timeline.

| Decision | Default | When to change it |
| --- | --- | --- |
| Resolution | 1920×1080 | 4K (3840×2160) only for a final the user will project or inspect closely. Never upscale — render at the target size |
| Frame rate | 30 fps | 60 fps for a final that must feel smooth (camera moves, fast motion). True 60 fps must be rendered at 60 fps; converting 30 → 60 does not add smoothness |
| Aspect | 16:9 | 9:16 for vertical/social, 1:1 for square. A new aspect is a new layout, not a crop |
| Length | As the story needs | A film over ~15 s that tells something gets music and sound. Under ~15 s, sound is optional unless asked |

**Cost rule:** doubling fps or going 1080p → 4K roughly quadruples render time and file size. Draft at 1080p/30 fps; render the final at the target spec once, after the preview is approved.

## Q4 — What must stay exactly as given?

Anything the user named as fixed is a constraint. Write it down and check it in every version.

- A **camera angle** from a reference: keep the angle; change only what was asked.
- A **material** from a named version (e.g. "thin dense bamboo, like v22"): carry it verbatim into every new angle. Never re-derive it from the previous version — check the original.
- A **logo / colour / typeface**: use the real asset. Never redraw, recolour, or substitute a look-alike.
- A **dimension / number**: use the number as given. Do not round it into a nicer value.

**The regression pattern to watch for:** version N fixes attribute X. Version N+1 changes the camera and attribute X silently reverts, because the new version was built from N instead of from the fixed reference. Prevent it by naming the fixed attributes in the plan and checking them in the review.

## Q5 — What does "good" look like?

If there is a reference, the job is a comparison. If there is not, name the one thing that must read clearly before you start.

- **With a reference:** side-by-side at the same size, list each concrete difference (colour, shape, proportion, detail, brightness). Present only when no significant difference remains.
- **Without a reference:** state the single clearest success criterion in one sentence ("the brush stroke must read as one continuous ink wave", "the viewer must understand the three steps in 10 seconds"). Judge every decision against that sentence.
- **Feeling words are not a spec.** "Cinematic", "premium", "smooth" must be turned into numbers: which fps, which lens, which light, which duration, which colour. If you cannot turn it into a number, ask.

## Q6 — How much time and machine?

| Situation | Do this |
| --- | --- |
| Draft / exploring | 1080p, 30 fps, `draft` quality, local render. Snapshot and look. Do not render a final yet |
| Final, approved preview | Target spec (often 4K/60 fps), `delivery` quality, verify frames, render once |
| Slow machine / no GPU | Local `draft` first; cloud render (`cloud render`) for the final, or render on the machine that has the GPU |
| Long film (minutes) | Render in the foreground only if it fits the tool timeout; otherwise detach with `HYPERFRAMES_RENDER_DETACHED=1` and wait on the log, never on a process poll |

## The decision tree (short form)

```
What is on screen?
├─ Real footage/photo ──→ FFmpeg (cut/grade/encode) + HyperFrames overlays
├─ 3D scene ───────────→ Three.js → HyperFrames render (or direct capture)
├─ Flat graphics/type ─→ HyperFrames only
└─ Mix ────────────────→ HyperFrames frame; Three.js as one composition inside it

Does it play?
├─ Still ──────────────→ single snapshot
├─ Loop ───────────────→ endpoints must match exactly
├─ Film ───────────────→ timeline, root data-duration = length
└─ Interactive ────────→ live page, no video file

Quality?
├─ Draft ──────────────→ 1080p / 30 fps / draft
└─ Final ──────────────→ target spec (often 4K / 60 fps) / delivery, verify frames first

Fixed attributes?
└─ Carry verbatim into every version and angle. Check them in review.
```

## When to stop and ask

Ask when exactly one of these is missing and guessing it would rebuild the work: the reference file, the aspect/platform, the length, or a fixed attribute's source version. Ask once, with the options. Everything else, decide yourself and name the assumption.
