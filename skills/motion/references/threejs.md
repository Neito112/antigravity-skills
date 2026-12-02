# Three.js — condensed reference (r186)

Target **three.js r186**. R3F 9.8 + drei 10.7 where React is used. Import map: `three` → `three@0.186.0/build/three.module.js`, `three/addons/` → `examples/jsm/`. Never import from `three/examples/jsm/` directly. WebGPU/TSL lives in `webgpu-tsl.md`; mistakes + deprecated APIs in `mistakes.md`.

## Setup & loop

- Quick Start: `WebGLRenderer({antialias: true})` + `Scene` + `PerspectiveCamera(fov, aspect, near, far)` + one light + `renderer.setAnimationLoop(tick)`. Use `setAnimationLoop`, not `requestAnimationFrame`. `Timer` replaces `Clock` (deprecated r183).
- `setPixelRatio(Math.min(devicePixelRatio, 2))`. Tone mapping `ACESFilmic` (default is `NoToneMapping`). `outputColorSpace` is sRGB by default. Shadows `PCFShadowMap` (PCFSoft deprecated r182).
- Camera: after any change to fov/aspect/near/far call `updateProjectionMatrix()`. Orthographic frustum is in world units. `CubeCamera`: hide the reflective mesh, `update()`, show it again.
- Object3D: position / rotation (Euler, radians) / quaternion / scale. `add()` keeps local transform; `attach()` keeps world transform. `layers.enable()` — do not use `set()` (drops layer 0). `traverse()` to walk a subtree. Static objects: `matrixAutoUpdate = false` + `updateMatrix()`.
- Right-handed, +Y up, camera looks down −Z. `Vector3/Matrix4/Quaternion/Euler/Color/MathUtils` (`clamp/lerp/mapLinear/degToRad/smoothstep`). `color.setRGB()` is linear; hex/CSS is sRGB.
- **Disposal (one rule, everywhere):** `mesh.dispose()` frees only that object's renderer state. Dispose geometry, material, and each texture separately (`material.dispose()` does not free textures). Then `renderer.dispose()` / `forceContextLoss()` if tearing down.

## Geometry

- Built-ins: Box, Sphere, Plane, Circle, Cylinder, Cone, Torus, TorusKnot, Ring, Capsule (`height`, not `length` — changed r176), Icosa/Dodeca/Octa/Tetra/Polyhedron, Lathe (profile Vector2 around Y), Extrude (shape + bevel), Tube (sweep along a curve), TextGeometry (font `.typeface.json`, option `depth` not `height` — changed r163; `geometry.center()`).
- `BufferGeometry`: `setAttribute("position"/"normal"/"uv"/"color", BufferAttribute)`. `setIndex` Uint16 max 65534 (65535 is primitive-restart); larger → Uint32. Colour Uint8 needs `normalized=true`. `setDrawRange()` — arrays cannot grow after first render. After edits: `needsUpdate=true`, `computeVertexNormals/BoundingBox/BoundingSphere`.
- `EdgesGeometry` (thresholdAngle, default 15°) vs `WireframeGeometry`. Points: `sizeAttenuation`. Line width is always 1px → use Line2 for thick lines.
- `InstancedMesh`: `setMatrixAt` + `instanceMatrix.needsUpdate=true`; `setColorAt` + `instanceColor.needsUpdate=true`; raycast returns `instanceId`; `computeBoundingSphere()` after moving instances.
- `BatchedMesh`: `addGeometry()` then `addInstance()` (required since r166) before it draws. One multi-draw on WebGL; one draw per instance on WebGPU.
- Utils: `mergeGeometries` (same attribute set, same indexed/non-indexed; `useGroups=true` for material arrays); `mergeVertices`; `computeTangents()` is a geometry method; glTF-standard tangents via `computeMikkTSpaceTangents`. `geometry.center/scale/rotate/translate` mutate — clone first. `mesh.pivot` rotates around a local point.
- Morph: `morphAttributes.position = [BufferAttribute]`; `updateMorphTargets()` after adding; `morphTargetInfluences[i]` 0–1.

## Materials

- Pick by need: Basic (unlit) < Lambert (diffuse) < Phong (cheap specular) < Standard (PBR metal/rough — default) < Physical (+clearcoat/transmission/sheen/iridescence/anisotropy/dispersion). Toon (gradientMap + NearestFilter), Matcap (no lights), ShadowMaterial, Points/Line, Shader/RawShader (WebGL only).
- **Colour space rule:** colour maps (map, emissiveMap, specularMap, sheen/specular colour, LDR matcap) = `SRGBColorSpace`; data maps (normal, bump, displacement, roughness, metalness, ao, alpha) = `NoColorSpace`.
- Standard: roughness/metalness 0–1 multiply their maps; ORM packed map (ao=R, roughness=G, metalness=B); `normalScale` is a Vector2; `aoMap`/`lightMap` read the channel named by `texture.channel` (0=`uv`, 1=`uv1`…).
- Physical: clearcoat, transmission (needs something behind it to refract), thickness, attenuationDistance/Color, ior 1–2.333, sheen, iridescence (thickness in nm), anisotropy, dispersion.
- Common props: transparent/opacity (changing after first render needs `needsUpdate`); alphaTest (stays in the opaque pass → correct order); side; depthTest/Write; blending (Multiply/Subtractive require `premultipliedAlpha=true`); polygonOffset (anti z-fight); toneMapped; dithering; vertexColors; stencil needs renderer `{stencil:true}` + stencilWrite/Func/Ref/Op + renderOrder.
- Multi-material: BoxGeometry has 6 groups (+x,−x,+y,−y,+z,−z); `addGroup/clearGroups`; outside a group is not drawn.
- Env: `HDRLoader` + `EquirectangularReflectionMapping` → `scene.environment` (lights Standard/Physical on both renderers; Lambert/Phong only on WebGL) + `scene.environmentIntensity`; `envMapIntensity` scales only that material's own `envMap`.
- Runtime: changing a uniform needs no recompile; changing the "compiled into shader" group (transparent, side, blending, flatShading, vertexColors, dithering, premultipliedAlpha, alphaHash, adding/removing a map) needs `needsUpdate=true`. `clone()` shares textures. `dispose()` frees only the program, not textures.
- Cost order: share one material → prefer opaque (alphaTest instead of transparent) → cheapest material that looks right.

## Textures

- Load: `TextureLoader.load()` returns at once, image arrives later (async); `loadAsync()` to await; `onProgress` never fires — use LoadingManager.
- Colour space: LDR colour image = SRGB; numeric data = NoColorSpace; HDR env = LinearSRGB (loader sets it); GLTFLoader sets it correctly.
- Transform: `wrapS/wrapT = RepeatWrapping` to tile (default Clamp); repeat/offset/center/rotation; MirroredRepeatWrapping.
- Filter: minFilter `LinearMipmapLinear` (trilinear) default; magFilter Linear; Nearest = pixelated; `generateMipmaps=false` + LinearFilter saves RAM; anisotropy = `getMaxAnisotropy()`.
- Kinds: Texture (image, `needsUpdate` when loaded), DataTexture (default Nearest/flipY false/no mips), CanvasTexture (`needsUpdate` after each redraw), VideoTexture (re-uploads every frame, no mips), VideoFrameTexture (WebCodecs — `close()` old frames), HTMLTexture.
- KTX2: `KTX2Loader`, mandatory `detectSupport(renderer)`, no `setTranscoderPath` needed (from package); colourSpace comes from the file; `flipY=false`, mips must be embedded; falls back to RGBA if the GPU lacks the transcode target.
- Env maps: CubeTextureLoader (px/nx/py/ny/pz/nz, auto sRGB); HDRLoader/EXRLoader/UltraHDRLoader + equirect mapping; `scene.environmentIntensity/Rotation`, `backgroundBlurriness/Intensity/Rotation`.
- Render targets: `WebGLRenderTarget` (+ `depthTexture`, `samples:4` MSAA, `count:2` MRT → `.textures[]`); CubeRenderTarget + CubeCamera (hide → update → show).
- UV channels: `texture.channel` 0=`uv`, 1=`uv1`, 2=`uv2`, 3=`uv3`; aoMap/lightMap read `uv` by default; atlas = clone texture + offset/repeat (clones share one upload).
- Slots: ao=R, roughness=G, metalness=B (ORM); alphaMap reads the green channel; `normalMapType` Tangent/Object; displacement needs a subdivided mesh.
- Disposal: `texture.dispose()` frees only when no other texture shares it; watch `renderer.info.memory.textures` and `capabilities.maxTextureSize`.

## Lighting

- Units: Directional/Ambient/Hemisphere = plain multipliers; Point/Spot = **candela**, inverse-square falloff (decay 2) — realistic values in the hundreds (80–1000), `power` in lumens; RectAreaLight = **nit**, Standard/Physical only, no shadows, needs `RectAreaLightUniformsLib.init()` (WebGL) / `RectAreaLightTexturesLib` (WebGPU).
- Shadows need three switches: `renderer.shadowMap.enabled` + `light.castShadow` + mesh `castShadow/receiveShadow`. `PCFShadowMap` default; VSM blur (`blurSamples` 8; PointLight does not support VSM; a mesh that receives also casts); `shadow.radius > 1` widens PCF/VSM; `shadow.intensity` 0–1 fades the shadow.
- Directional shadow camera: left/right/top/bottom/near/far + `updateProjectionMatrix()`; `mapSize` a power of two (2048); acne: `normalBias` 0.02, `bias` −0.0001; `CameraHelper` to see the frustum.
- Point/Spot shadow cameras derive per pass: spot fov = 2×angle×focus, far from `light.distance`; a hand-set far only sticks when `distance=0`.
- SunLight (addon): cascaded shadows auto-fit to the camera frustum, no target, mapSize 1024×2 cascades; on WebGPU register `SunLightNode`.
- Fake contact shadow: a radial-gradient plane (cheap, one quad) or a depth render from below + blur.
- IBL: HDRLoader + equirect → `scene.environment`/`background`; `environmentIntensity/Rotation`, `backgroundBlurriness/Intensity/Rotation`. PMREMGenerator is only for environments built from a scene (RoomEnvironment) — never for an equirect file (the renderer prefilters it).
- Probes: `LightProbeGenerator.fromCubeRenderTarget` (async) / `fromCubeTexture`; `LightProbeGridWebGL` / `LightProbeGrid` (baked on a 3D grid).
- Performance: adding/removing a light or toggling `castShadow` recompiles every lit material; WebGPU has `DynamicLighting`/`ClusteredLighting` to avoid it. Static scene: `shadow.autoUpdate=false` + `needsUpdate=true`. Keep the shadow frustum as tight as possible. Lights do not filter per mesh by layer — use `material.lightsNode = lights([...])` (WebGPU).
- Setups: three-point (key/fill/rim); outdoors SunLight + HemisphereLight.

## Loaders

- LoadingManager: onStart/onProgress/onLoad/onError; `abort()` cancels requests from loaders using FileLoader (not TextureLoader); 30 s timeout pattern.
- Texture: `load()` returns at once + fills later; adding a map after first render needs `material.needsUpdate=true`; glTF material textures need `flipY=false`; CubeTextureLoader takes 6 faces.
- HDR: HDRLoader/EXRLoader/UltraHDRLoader → mapping + `scene.environment` (renderer prefilters, no PMREM); PMREM only for scene-built env.
- glTF: `loadAsync` → `{scene, animations, cameras, asset, userData}`; `traverse` to enable cast/receiveShadow; `Box3.setFromObject` to centre + scale to a unit box; animations → mixer.
- Compression wiring: DRACOLoader (KHR_draco_mesh_compression), MeshoptDecoder (EXT_meshopt_compression), KTX2Loader + `detectSupport` (KHR_texture_basisu). Decoder/transcoder come from the three package; only `setDecoderPath/setTranscoderPath` when self-hosting (pin the release). Share one KTX2Loader. Error strings verbatim: "No DRACOLoader instance provided", "setMeshoptDecoder must be called before loading compressed files", "setKTX2Loader must be called before loading KTX2 textures", "Missing initialization with `.detectSupport( renderer )`".
- Other formats: OBJ+MTL (`preload()`), FBX (often cm → scale 0.01), STL, PLY (`double` attributes → Float32; no normals → `computeVertexNormals()`; `vertexColors` only with a color attribute), USD/USDZ (`USDLoader`; USDZLoader deprecated r179).
- Async: `Promise.all` to load in parallel; `parseAsync(buffer)` for data already in hand; Blob/data URLs; `setPath/setResourcePath`; `manager.setURLModifier`; `THREE.Cache.enabled=true`.
- Clone/dispose: skinned models use `SkeletonUtils.clone`; dispose by traversing (geometry/material/texture/`child.dispose()`).
- WebGPU: loaders identical; `detectSupport` + PMREM after `await renderer.init()`; Gaussian splat loader (SPLAT/SPZ/KSPLAT/GaussianSplatPLY) → `GaussianSplat`, WebGPU only.

## Animation

- System: AnimationClip (data) → AnimationMixer (one mixer per root + all descendants) → AnimationAction (playback control). Runs on CPU, renderer-independent; `mixer.update(delta)` every frame.
- Tracks: Number/Vector/Quaternion (x,y,z,w — not Euler)/Color/Boolean (always discrete); names `nodeName.object.property[index]` (e.g. `.position[y]`, `.morphTargetInfluences[smile]`, `Hips.position`); `values.length = times.length × valueSize`.
- Interpolation: Linear (default), Smooth (cubic), Discrete, Bezier (needs `settings.inTangents/outTangents`).
- Actions: play/reset/stop/halt(0.3s)/time/timeScale (negative = reverse)/paused; `setLoop` Once/Repeat/PingPong + count; `clampWhenFinished`; `crossFadeTo(duration, warp)` or fadeIn/fadeOut; `setEffectiveWeight` to blend; `AnimationUtils.makeClipAdditive` for additive layers.
- glTF: `gltf.animations` + `AnimationClip.findByName`; a second character uses `SkeletonUtils.clone` (plain `.clone()` shares the skeleton); one mixer per copy.
- Skeletal: `skeleton.bones` by name; `SkeletonHelper`; procedural bone overrides MUST run AFTER `mixer.update()`; attach objects to bones by parenting.
- Morph: `morphTargetDictionary` name→index; influence 0–1; add by hand (full-size attribute + `updateMorphTargets()`); drive by code or a Number track (not a String track).
- Utils: `findByName`, `subclip` (by frame/fps), `clone`, `optimize` (drops duplicate keys), `resetDuration`, `validate`.
- Procedural: `MathUtils.damp` for frame-rate-independent easing.
- Performance: share one clip across mixers; only `update()` mixers for visible characters; SkinnedMesh computes its bounding sphere once → after `mixer.update()` call `computeBoundingSphere()` or set `frustumCulled=false`; free with `stopAllAction()` + `uncacheRoot()`.

## Shaders

- ShaderMaterial always compiles GLSL ES 3.00 (`#version 300 es` added automatically); `texture()/textureLod/dFdx` work; `texture2D/gl_FragColor` are aliases — leave `glslVersion` empty (setting GLSL3 removes the `gl_FragColor` alias).
- Predeclared: uniforms modelMatrix/modelViewMatrix/projectionMatrix/viewMatrix/normalMatrix/cameraPosition; attributes position/normal/uv (+instanceMatrix, +color with vertexColors). Other attributes (uv1–3, tangent, custom) must be declared with `attribute`.
- RawShaderMaterial: only SHADER_TYPE/SHADER_NAME defines + your own; mandatory `glslVersion: GLSL3` + `precision` + in/out + your own output variable; declare the matrices you use; do not put built-in matrices in `uniforms` (overwritten / replaced with camera values).
- Uniforms: `{value}` each; Color becomes vec3 linear; update `.value` per frame (mutate vectors/colours in place); do not name a uniform position/normal/uv/modelViewMatrix/cameraPosition.
- Output: every fragment must end with `#include <tonemapping_fragment>` + `#include <colorspace_fragment>` (both write `gl_FragColor`, need empty `glslVersion`) — without them mid-tones are darker than built-in materials. VideoTexture must be decoded by hand with `sRGBTransferEOTF`; inside a composer, OutputPass encodes at the end.
- Patterns: vertex displacement (needs a subdivided mesh); Fresnel (keep one space: world uses `mat3(modelMatrix)*normal` + `cameraPosition`, view uses `normalMatrix` + view direction); dissolve (`discard` + `smoothstep` for the edge).
- Instancing: the shader must multiply `instanceMatrix` itself; custom attributes via InstancedBufferAttribute; `frustumCulled=false` when bounds ignore the offset.
- onBeforeCompile: inject at `#include <begin_vertex>` (`transformed`), `<beginnormal_vertex>` (`objectNormal`), `<project_vertex>`; fragment `<color_fragment>` (`diffuseColor`), `<opaque_fragment>`, `<fog_fragment>`; keep the shader ref in `userData`; distinct `customProgramCacheKey()` per variant.
- Chunks: `#include <chunk>` (e.g. `packing` → `perspectiveDepthToViewZ`); list with `Object.keys(THREE.ShaderChunk)`; there is no `output_fragment` chunk (it is `opaque_fragment`).
- Debug: `renderer.debug.checkShaderErrors` (default true) / `onShaderError` (receives the assembled source); debug by writing values to `gl_FragColor`.
- WebGPU/TSL: ShaderMaterial/RawShader/onBeforeCompile are NOT compatible (log + fallback to a plain node material). Use `*NodeMaterial` + TSL: slots `colorNode/opacityNode/emissiveNode/normalNode/positionNode`; `uniform(value)` + auto-updating `time` node; `texture(map, uvNode)`; `.discard()`; `Fn` for reusable logic (compiles to GLSL and WGSL); `varying(node, "name")`; `glslFn/wgslFn` are not portable; compute via `renderer.compute()`; debug with `renderer.debug.getShaderAsync`.

## Post-processing

- WebGL: `EffectComposer` replaces `renderer.render()`. Order: RenderPass → linear effects (bloom/DoF/SSAO/outline…) → SMAAPass → **OutputPass last** (tone mapping + sRGB once) → FXAAPass only after OutputPass (needs sRGB input).
- Setup: composer copies pixel ratio at creation; buffers are NOT multisampled — for MSAA create your own `WebGLRenderTarget({type: HalfFloatType, samples: 4})` + `composer.setSize`; resize: camera + `renderer.setSize` + `composer.setSize` (never resize passes by hand); `pass.enabled=false` to skip; `composer.render()` runs the timer for time-based passes.
- UnrealBloomPass(resolution, strength 1.5, radius 0.4, threshold 0.85). Selective bloom = layer 1 + swap materials to black + 2 composers (bloomComposer `renderToScreen=false`) + ShaderPass to mix; set `scene.background=null` while rendering bloom.
- BokehPass (focus/aperture/maxblur; refocus with `uniforms.focus = camera.position.distanceTo(mesh)`); SSAOPass (kernelRadius/minDistance/maxDistance; modes SSAO/Blur/Depth/Normal; must follow RenderPass); OutlinePass (selectedObjects, edgeStrength, visible/hiddenEdgeColor).
- Others: FilmPass, GlitchPass (`goWild`), HalftonePass (shape 1–5, radius, scatter, greyscale), VignetteShader (offset/darkness), ColorCorrectionShader (powRGB/mulRGB/addRGB — default pow (2,2,2) darkens), RenderPixelatedPass (pixel size, REPLACES RenderPass, normal/depthEdgeStrength).
- Custom: `ShaderPass(shaderObj, "tDiffuse")`; keep before OutputPass when working in linear.
- Built-in: `renderer.setEffects([passes])` needs `outputBufferType: HalfFloatType/FloatType`; do not put OutputPass/FXAAPass in the list; `antialias:true`; FilmPass loses time (NaN) here — time-based passes must go through a composer.
- WebGPU: `RenderPipeline` + `pass(scene, camera)` + `outputNode`; `bloom()` returns only the glow → add it to the scene colour; `dof/film/rgbShift/...` return a complete image (replace outputNode, do not add); `ao()` needs its own 1-sample pre-pass + MRT normalView + `builtinAOContext`; `traa` needs a non-antialiased renderer + velocity MRT; `outline` returns a mask; `ssao` returns a factor in `.r`; selective bloom via MRT attachment `emissive`; FXAA needs `outputColorTransform=false` + `renderOutput()`; after changing outputNode set `needsUpdate=true`.

## Interaction

- Pointer events (`pointerdown/move/up`) cover mouse/touch/pen; NDC coordinates from the canvas `getBoundingClientRect()`.
- Raycaster: `setFromCamera(pointer, camera)`; `intersectObject(s)` sorted near→far; a hit carries `{distance, point, face{a,b,c,normal,materialIndex}, faceIndex, object, uv, uv1, normal, barycoord, instanceId, batchId, distanceToRay}`; back faces miss (DoubleSide catches both); hidden meshes are still raycast (only layers are tested, not visibility); `near/far`; `params.Points/Line.threshold` (default 1); `raycaster.layers.set(1)` to limit.
- Drag on a plane: `ray.intersectPlane(Plane(normal, constant), target)`.
- Controls (all extend Controls; constructor attaches listeners; `enabled/disconnect/connect/dispose`; `update(delta)` for Orbit/Fly/FirstPerson): OrbitControls (damping needs `update()` every frame, min/maxDistance, polar/azimuth limits, target, zoomToCursor, autoRotate, change/start/end events; MapControls is a map subclass); FlyControls (movementSpeed/rollSpeed/dragToLook); FirstPersonControls (WASD/arrows, R/F up/down, drag to look, missing delta → NaN); PointerLockControls (lock/unlock events, needs a user gesture, moveForward/moveRight, isLocked); TrackballControls (rotate/zoom/panSpeed, staticMoving, handleResize).
- TransformControls: `attach(mesh)`, `setMode` translate/rotate/scale, `setSpace` local/world, snap; must `scene.add(getHelper())` (do not add the controls); `dragging-changed` event → disable OrbitControls while dragging; `objectChange`; Escape = detach.
- DragControls: `([objects], camera, element)`; left/middle pan, right rotate; `transformGroup`; dragstart/drag/dragend events; `raycaster`/`objects` properties.
- Selection: click changes emissive + hover changes cursor; SelectionBox + SelectionHelper (select by bounding-sphere centre inside a screen rectangle; `.instances`/`.batches` for Instanced/BatchedMesh).
- Coordinates: world→screen (`project()` + map NDC→pixels; `ndc.z` outside [−1,1] is outside near–far); screen→world (`unproject()` + follow the ray to the z=0 plane, or Raycaster + `intersectPlane`).
- WebGPU: controls + Raycaster unchanged; raycast tests geometry on CPU → `positionNode` displacement is invisible to it → pick with an undisplaced proxy mesh.

## Performance

- Measure: `renderer.info.render.calls/triangles/lines/points` + `memory.geometries/textures` + `programs.length` (read AFTER `render()`; `autoReset` default true; multiple renders per frame → `autoReset=false` + `reset()` once per frame); a Timer for frame interval (never below one refresh); `performance.now()` around `render()` for CPU; DevTools Performance panel; `stats-gl` package.
- Draw calls: 1 per mesh (or 1 per group with a material array); transparent DoubleSide = ×2; transmission in view = opaque drawn twice. Cut with: `mergeGeometries` (static, shared material — one bounding sphere, so merge by cluster); InstancedMesh (1 call, 1 sphere); BatchedMesh (multi-draw 1 call on WebGL, 1 per instance on WebGPU; culling/sort per instance); LOD (cuts triangles, not calls).
- Culling: by bounding sphere; editing vertices on CPU without `computeBoundingSphere()` → stale sphere makes the mesh vanish; vertices moved in a shader → `frustumCulled=false` for that mesh.
- GPU RAM: RGBA8 = 4 bytes/px ×1.333 mips (2048² ≈ 22 MB); KTX2 stays compressed in VRAM; size textures to their displayed size; dispose properly (geometry/texture/material separately; traverse subtrees).
- Fill rate: cost ∝ (pixelRatio)² → cap `min(dpr, 2)`; draw order opaque → transmissive → transparent (back-to-front); stacked transparents cannot cull each other; prefer opaque, use alphaTest instead of transparent.
- Shadows: each shadow-casting light re-renders casters (PointLight up to 6 faces); mapSize default 512; static scene → `shadowMap.autoUpdate=false` + `needsUpdate=true` (global or per light); tighter shadow frustum = fewer casters.
- CPU: `matrixAutoUpdate=false` + `updateMatrix()` for static objects; narrow raycast input (layers + an explicit pickables list, never `intersectObjects(scene.children, true)`); never allocate in the loop (reuse Vector3/Matrix4 — GC causes spikes).
- Shader stall: `await renderer.compileAsync(scene, camera)` at load (KHR_parallel_shader_compile); avoid runtime changes to settings compiled into the shader (transparent/side/blending/flatShading/vertexColors/dithering/premultipliedAlpha/alphaHash/map slots).
- WebGPU: `info.render.drawCalls` (per frame) vs `render.calls` (per pass, cumulative) vs `info.calls`; `memory.total` + `*Size` fields (KTX2 counts as 1 byte — under-reports); compute via `renderer.compute()` + `instancedArray` storage buffer + SpriteNodeMaterial (e.g. 100,000 particles, no CPU loop).

## Asset pipeline (gltf-transform)

- Flow: `inspect` before/after (table of scenes/meshes/materials/textures/animations; `extensionsRequired` = the runtime contract); `validate` as a CI gate (non-zero exit on error).
- `optimize`: dedup/instance/palette/flatten/join/weld/simplify/resample/prune/sparse + texture compression + geometry compression last; default meshopt + re-compress textures in their original format. Flags: `--compress draco|meshopt|quantize`, `--texture-compress ktx2|webp|avif`, `--texture-size` (default 2048), `--simplify/--simplify-ratio/--simplify-error/--simplify-lock-border`, `--instance/--instance-min`, `--join/--join-meshes/--join-named/--flatten`, `--weld`, `--prune/--resample/--palette/--sparse`, `--meshopt-level`.
- Geometry codecs: Draco (triangle meshes only, edgebreaker, quantize-position 14; runtime DRACOLoader); meshopt (point/line/tri + morph + animation, fast decode, pairs with gzip/brotli; runtime MeshoptDecoder); quantize (int 8/16-bit, KHR_mesh_quantization, no decoder, GLTFLoader reads natively); `gzip` → `.gz` (serve with `Content-Encoding: gzip`).
- **Order rule: compress geometry LAST** — other commands decode Draco/meshopt and write back uncompressed; Draco welds by itself; simplify only welds non-indexed primitives → run `weld` before `simplify`/`meshopt`.
- Textures: KTX2 = saves GPU RAM + fast upload (ETC1S for colour, UASTC for normal; `optimize` splits by slot; needs `ktx` CLI ≥4.4.0; runtime KTX2Loader.detectSupport); WebP/AVIF = only smaller downloads (expand 4–8× in GPU RAM); `resize` caps size (never upscales).
- Scene commands: `weld` (merge identical vertices + index), `simplify` (--ratio kept vertices, --error fraction of extent, --lock-border, lossy), `join` (merge primitives, fewer draw calls — needs flatten; heavily reused meshes bloat vertices → use `instance` instead), `instance` (EXT_mesh_gpu_instancing, --min default 5, skips animated files, shared material; GLTFLoader → InstancedMesh), `dedup`, `prune` (removes anything no Scene references, including animations).
- Loader wiring: one shared KTX2Loader; errors when a codec is missing (see Loaders). WebP/AVIF/quantize/instancing need nothing extra.
- SDK scripts: NodeIO + ALL_EXTENSIONS + registerDependencies (draco3d, MeshoptEncoder); transform chain dedup→weld→prune→draco last; `textureCompress({encoder: sharp, targetFormat})`.
- gltfjsx: `npx gltfjsx model.glb --transform` → `Model.jsx` + `model-transformed.glb` (palette materials, join/weld/prune, Draco, WebP textures capped --resolution 1024; normal maps JPEG capped 2048); `--types` for .tsx; `--simplify --ratio/--error`.

## React Three Fiber (9.8 + drei 10.7)

- Canvas creates its own WebGLRenderer/scene/camera; fills its parent (parent needs a height); default camera fov 75, near 0.1, far 1000, z=5; **tone mapping ACESFilmic ON by default** (`flat` → NoToneMapping); output sRGB (`linear` → LinearSRGB); `legacy` turns off ColorManagement.
- Canvas props: `camera`, `dpr` [min,max], `shadows` (true/'basic'/'percentage'/'variance' — true/'soft' warns PCFSoft deprecated; 'percentage' does not warn), `flat`, `linear`, `legacy`, `gl` (props/instance/factory), `frameloop` always/demand/never (+ `advance(timestamp)` in seconds), `events/eventSource/eventPrefix`, `onCreated`, `onPointerMissed`.
- JSX: every three export is a lowercase element; `args` = constructor parameter list (changing it rebuilds); dash props drill down (`rotation-x`, `material-color`); `attach="material-0"`; `<primitive object>` (one object, fiber does not dispose it); `extend()` registers addon classes; TypeScript: `threeLine/threeAudio/threeSource/threePath`.
- Hooks: `useFrame((state, delta), renderPriority?)` — positive priority stops Canvas rendering, you call `gl.render` yourself; `useThree(selector)` (gl/camera/scene/raycaster/pointer/size/viewport/invalidate/setDpr/setFrameloop/controls/performance); `state.clock` is a THREE.Clock (deprecation warning comes from fiber); `useLoader` (suspense + cache by class+URL, needs Suspense; extension callbacks apply to the shared loader); `useGraph` (nodes/materials/meshes); `useLoader.preload/clear`.
- Events: onClick/onDoubleClick/onContextMenu/onWheel/onPointer* (raycast near→far, bubbles to parents); `event.stopPropagation()`; event carries object/eventObject/point/distance/face/instanceId/intersections/ray/camera/unprojectedPoint/delta; `setPointerCapture`.
- Loading: Suspense + `useGLTF` (Draco+meshopt by default, gstatic decoders; maps nodes/materials/meshes; clone skinned with `SkeletonUtils.clone` in `useMemo`); `useTexture` (auto sRGB for LDR colour maps via props); `<Preload all/>` (compiles materials + uploads textures once); `useProgress`.
- drei (verified subset only): OrbitControls (`makeDefault`, damping on by default, `regress`, auto `invalidate()`), CameraControls (`fitToBox`); Environment (preset/map/.hdr; Lightformer); ContactShadows (`frames={1}` to bake); Text (troika SDF, suspends for the font); Html (needs a `portal` ref — mount bug in 9.8/10.7/React 19.2; `occlude` raycast/blending); Center (measures vertices, so it misplaces Text — use anchorX/Y); Bounds (fit/clip/observe/margin + `useBounds()`).
- Performance: `frameloop="demand"` + `invalidate()` after imperative changes; never `setState` inside `useFrame` (mutate via ref); drei `Instances` (declarative InstancedMesh); `Detailed` (LOD + `hysteresis`); AdaptiveDpr + OrbitControls `regress` (drops performance.current to 0.5 while dragging); PerformanceMonitor (callback → change `dpr` via React state, not `setDpr`).
- Disposal: fiber disposes JSX-created objects on unmount (scheduled at idle); objects passed via props/primitive are not disposed; `dispose={null}` exempts; useLoader cache survives remount; `dispose(object)` does not walk children.
- WebGPU: `gl={async factory}` (await init, return renderer); `extend(THREE)` to register node materials; node TSL via props (build once, animate with `uniform()`); fiber applies ACES + sRGB to factory renderers too. WebGPU-safe: scene graph/hooks/events/useGLTF/useTexture/Preload/Center/Bounds/Instances/Detailed/OrbitControls/CameraControls/Html (no blending)/Environment preset/map/.hdr. NOT safe: Text (one untextured quad), ContactShadows, Html occlude=blending, Environment ground/.jpg/.webp gainmap/children (black reflections on the WebGL 2 fallback).
