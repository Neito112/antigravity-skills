# WebGPU & TSL — one merged appendix

The WebGPU notes from all 13 Three.js skills, merged into one place. Each section here replaces the "WebGPU and TSL" section of the individual skills. Anything not listed here behaves the same on WebGL and WebGPU.

## Renderer

- `WebGPURenderer` requires `await renderer.init()` before any other use. It falls back to WebGL 2 automatically; force WebGL with `forceWebGL: true`. Check the backend with `renderer.backend.isWebGPUBackend`.
- There is no `renderer.capabilities` on WebGPU. Use `renderer.getMaxAnisotropy()` (WebGL: `capabilities.getMaxAnisotropy()`).
- Built-in materials auto-convert to node materials. `ShaderMaterial`, `RawShaderMaterial`, `DepthMaterial`, `DistanceMaterial`, and `onBeforeCompile` do NOT work — they log and fall back to a plain node material.
- `CubeRenderTarget` replaces `WebGLCubeRenderTarget`.

## TSL (Three Shader Language)

- Import nodes from `three/tsl`. Slots on node materials: `colorNode`, `roughnessNode`, `opacityNode`, `emissiveNode`, `normalNode`, `positionNode` (on `positionLocal`).
- `uniform(value)` creates an animatable uniform; the `time` node updates itself. `texture(map, uvNode)` samples. `.discard()` discards. `Fn` defines reusable logic that compiles to both GLSL and WGSL. `varying(node, "name")` passes values between stages. `glslFn`/`wgslFn` are not portable — avoid them.
- `positionLocal` vs `positionGeometry`: use `positionLocal` for per-vertex displacement that must survive skinning/morph (the displacement node applies on `positionLocal`).
- Oscillator nodes: `oscSine/oscSquare/oscTriangle/oscSawtooth` (1 s period).
- Compute shaders via `renderer.compute()`; storage with `instancedArray` buffers.
- Debug with `renderer.debug.getShaderAsync`.

## Per-topic deltas

| Topic | WebGPU difference |
| --- | --- |
| Points | Render 1px. Use an instanced Sprite + PointsNodeMaterial instead |
| Lines | LineLoop is not supported — repeat the first point and use Line |
| Lights | `DynamicLighting` / `ClusteredLighting` avoid material recompiles when lights change. RectAreaLight needs `RectAreaLightTexturesLib`. SunLight must register `SunLightNode` |
| Shadows | VSM / PCF as on WebGL; `shadow.intensity` works the same |
| Textures | Classic slots (`map`, `normalMap`…) still work on node materials. Sampling in TSL: `texture(map, uvNode)` |
| Loaders | Identical. `KTX2Loader.detectSupport` + PMREM only AFTER `await renderer.init()`. Gaussian splat loader (SPLAT/SPZ/KSPLAT) → `GaussianSplat`, WebGPU only |
| Animation | Mixer unchanged. Node `time`/`deltaTime` auto-update. Displacement via `positionNode` on `positionLocal` (keeps skinning/morph) |
| Post-processing | `RenderPipeline` + `pass(scene, camera)` + `outputNode`. `bloom()` returns only glow → add to scene colour. `dof/film/rgbShift/...` return a complete image (replace outputNode, do not add). `ao()` needs its own 1-sample pre-pass + MRT normalView + `builtinAOContext`. `traa` needs a non-antialiased renderer + velocity MRT. `outline` returns a mask. `ssao` returns a factor in `.r`. Selective bloom via MRT attachment `emissive`. FXAA needs `outputColorTransform=false` + `renderOutput()`. After changing outputNode set `needsUpdate=true` |
| Interaction | Controls + Raycaster unchanged. Raycast tests geometry on CPU → `positionNode` displacement is invisible → pick with an undisplaced proxy mesh |
| Performance | `info.render.drawCalls` (per frame) vs `render.calls` (per pass, cumulative) vs `info.calls`. `memory.total` + `*Size` fields (KTX2 counts as 1 byte — under-reports). Compute via `renderer.compute()` + `instancedArray` + SpriteNodeMaterial (e.g. 100,000 particles, no CPU loop) |
| R3F | `gl={async factory}` (await init, return renderer). `extend(THREE)` registers node materials. Node TSL via props (build once, animate with `uniform()`). Fiber applies ACES + sRGB to factory renderers too. WebGPU-safe: scene graph/hooks/events/useGLTF/useTexture/Preload/Center/Bounds/Instances/Detailed/OrbitControls/CameraControls/Html (no blending)/Environment preset/map/.hdr. NOT safe: Text (one untextured quad), ContactShadows, Html occlude=blending, Environment ground/.jpg/.webp gainmap/children (black reflections on the WebGL 2 fallback) |
| Materials | Built-ins convert automatically. `ShaderMaterial`/`RawShaderMaterial` do not. Node slots listed above. Points 1px → Sprite |
| Geometry | Per-instance data is a node on `positionLocal` (TSL) instead of an `in` GLSL attribute. `InstancedBufferGeometry.copy()` still loses `instanceCount` — reassign it |

## Choosing WebGL vs WebGPU

| Need | Pick |
| --- | --- |
| Broadest compatibility, known behaviour | WebGLRenderer |
| Compute shaders, GPU particles, clustered lighting, TSL nodes | WebGPURenderer |
| Custom GLSL shaders you already wrote | WebGLRenderer (they do not port) |
| Unsure | WebGLRenderer — WebGPURenderer falls back to WebGL 2 anyway, but the fallback hides which path you tested |
