# Common mistakes & deprecated APIs — one table

## Deprecated / renamed (use the new form)

| Old | New | Since |
| --- | --- | --- |
| `Clock` | `Timer` | r183 |
| `PCFSoftShadowMap` | `PCFShadowMap` | r182 |
| `RGBELoader` | `HDRLoader` | r180 |
| `USDZLoader` | `USDLoader` | r179 |
| `TextGeometry` option `height` | `depth` | r163 |
| `CapsuleGeometry` param `length` | `height` | r176 |
| `KTX2Loader.detectSupportAsync` | `detectSupport` | — |
| `three/examples/jsm/` imports | `three/addons/` (import map) | — |
| `requestAnimationFrame` loop | `renderer.setAnimationLoop` | — |
| `layers.set()` (drops layer 0) | `layers.enable()` | — |

## Mistakes that cost the most time

| Mistake | Why it hurts | Fix |
| --- | --- | --- |
| Importing addons from `three/examples/jsm/` | Does not resolve under the import map | Always `three/addons/` |
| Colour map left in `NoColorSpace` (or data map in sRGB) | Washed-out or wrong colours | Colour maps = SRGB; data maps (normal/rough/metal/ao) = NoColorSpace |
| Changing transparent/side/blending at runtime without `needsUpdate` | Material does not recompile; change silently ignored | Set `material.needsUpdate = true` |
| `material.dispose()` and assuming textures are freed | Textures leak; GPU RAM grows | Dispose geometry, material, and each texture separately |
| Editing vertices without `computeBoundingSphere()` | Stale sphere culls the mesh — it vanishes | Recompute, or set `frustumCulled = false` for that mesh |
| Shadow acne / peter-panning | Wrong bias | `normalBias` 0.02, `bias` −0.0001; tighten the shadow camera |
| Forgetting one of the three shadow switches | No shadows at all | `renderer.shadowMap.enabled` + `light.castShadow` + mesh `castShadow/receiveShadow` |
| `repeat: -1` or `Date.now()` in a HyperFrames composition | Non-deterministic render; check fails | Everything visible is a function of timeline time |
| Tweening `display`/`visibility`/`autoAlpha` on a `.clip` | Breaks the paused timeline | Animate a child element |
| CSS `transform` on an element GSAP transforms | Transform fight; jumps | Animate transforms, not `left`/`top`/`width`/`height` |
| Upscaling 1080p to 4K and calling it 4K | Invented pixels, soft image | Render at the target resolution |
| Converting 30 fps to 60 fps and calling it smooth | Duplicated frames, same motion | Render at 60 fps |
| Presenting a video without watching the frames | Defects ship | Snapshot / decode frames first; side-by-side with the reference |
| Re-deriving a fixed attribute from the previous version | The agreed value regresses (e.g. bamboo tubes get thick again) | Carry fixed attributes verbatim; check them in review |
| Compressing geometry before other gltf-transform steps | Later steps decode and write back uncompressed | Compress geometry LAST |
| `InstancedBufferGeometry.copy()` losing `instanceCount` | Instances vanish | Reassign `instanceCount` after copy |
| `BatchedMesh.addGeometry()` without `addInstance()` | Nothing draws | `addInstance()` is required since r166 |
| Using `onBeforeCompile` on WebGPU | Logs + silent fallback to a plain material | Use node materials + TSL |
| `setAnimationLoop` replaced by `requestAnimationFrame` | Frame pacing / XR breaks | Keep `setAnimationLoop` |
