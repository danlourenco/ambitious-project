[← Back to Ambitious Project](../README.md#how-this-skill-came-to-be)

# The original WebGPU proposal

*December 16, 2026 · Codex*

This is the proposal that started the project. It records the ambitions, technical options and performance targets we discussed before building the prototype. The [README](../README.md#and-so-we-did) shows what we built so far. Local paths, repository names and a private file listing have been removed or generalized.

---

I think we can build something genuinely exceptional here. And after looking through your existing Unity project and reading the [Afterlight article](https://developers.openai.com/blog/building-afterlight-with-astra), I think you have an enormous head start.

**My recommendation is to build a bespoke, WebGPU-native rendering engine specifically designed for photorealistic architectural exploration.** We can reuse the substantial measurement, geometry, and reconstruction work you've already done in Unity, while developing an entirely new rendering pipeline for the browser.

I'd approach this with the ambition of building a browser-based UE5-quality architectural experience.

# 1. The vision

Imagine opening a URL and finding yourself standing outside the house on a snowy December evening.

- Thousands of individually illuminated Christmas lights.
- Warm tungsten light spilling through translucent curtains onto the snow.
- Reflections of neighboring houses in the windows.
- Snow accumulating along rooflines, hedges, and window ledges.
- Visible breath in the cold.
- Soft shadows shifting as branches move in the wind.
- The sound of distant traffic muffled by snowfall.

You walk through the front door. Your eyes gradually adjust to the interior. The polished hardwood reflects the Christmas tree. Red wallpaper subtly colors the light bouncing onto the ceiling. The carpet absorbs your footsteps. You can explore every room, climb the stairs, enter the basement, and walk around the neighborhood.

Everything rendered in real time. No installation.

The target should be **cinematic photorealism at interactive frame rates**, with a particular emphasis on the atmosphere of Christmas in 1990.

# 2. What Afterlight accomplished

Afterlight is impressive, especially considering its relatively conventional rendering foundation.

The [article's technical breakdown](https://developers.openai.com/blog/building-afterlight-with-astra) describes a custom lighting system built around Three.js and WebGL 2, with an offline C++ path tracer, baked global illumination, light probes, and specialized runtime shaders.

We can take that philosophy considerably further.

| Technology | Afterlight | Our proposed engine |
|---|---|---|
| Graphics API | WebGL 2 | WebGPU |
| Shaders | GLSL | WGSL |
| Global illumination | Baked path tracing | Hybrid baked and dynamic GI |
| Reflections | Specialized reflection passes | Hierarchical SSR, probes and software ray tracing |
| Lighting | Predominantly static | Clustered dynamic lighting |
| Shadows | Shadow maps | Cached, filtered virtual shadow maps |
| Geometry | Conventional meshes | GPU-driven meshlet rendering |
| Antialiasing | Conventional rendering pipeline | Temporal reconstruction |
| Materials | Custom shaders | Layered, physically based materials |
| Environment | Architectural scene | Continuous interior, exterior and neighborhood |
| Asset delivery | Downloaded scene | Predictive spatial streaming |

Afterlight demonstrates the value of engineering a renderer around a particular environment. Our advantage is that we know almost everything about our environment ahead of time.

We know where every room is. Where the doors are. Which walls separate rooms. Where the windows are. Where the lights belong.

That knowledge is incredibly valuable for rendering optimization.

# 3. The technology stack

I'd build the engine using the following stack.

| Layer | Technology |
|---|---|
| Application | TypeScript |
| Build system | Vite |
| Graphics | Native WebGPU |
| Shading | WGSL |
| Engine performance modules | Rust + WebAssembly |
| Offline rendering | Rust or C++ with Embree |
| Physics | Rapier WASM |
| Audio | Web Audio API |
| Geometry interchange | glTF / GLB |
| Geometry compression | meshoptimizer |
| Texture compression | KTX2 / Basis Universal |
| Asset preparation | Blender + Python |
| Automated visual testing | Playwright |
| Debugging | Custom renderer inspection tools |

I'd favor direct WebGPU access over making Three.js or Babylon.js the foundation of the renderer. We can still use their loaders, utilities, and other ecosystem components where useful.

Direct control gives us the freedom to implement specialized compute passes, memory management, visibility systems, and temporal rendering algorithms using the [WebGPU specification](https://www.w3.org/TR/webgpu/).

The tradeoff is substantially more engineering work. For this particular project, I think it's justified.

# 4. The rendering engine

This is where I'd concentrate most of our ambition.

## 4.1. Hybrid global illumination

**Lighting will be the single most important determinant of visual quality.**

I'd develop three complementary lighting systems.

### A. Offline path-traced lighting

Build an offline path tracer that understands our house geometry and materials.

Generate:

- High-resolution directional lightmaps.
- Multibounce indirect illumination.
- Irradiance probes for movable objects.
- Precomputed reflection data.
- Ambient visibility and bent normals.
- Separate lighting contributions for different light groups.

Afterlight used 768 samples per lightmap pixel and up to five bounces in its original pool environment. We could experiment with higher sample counts, adaptive sampling, denoising, and additional bounces where interiors benefit.

Our computational budget for offline rendering can be enormous compared with our 16-millisecond runtime budget.

We should exploit that.

### B. Dynamic diffuse global illumination

Implement a WebGPU compute-based system inspired by [Dynamic Diffuse Global Illumination](https://jcgt.org/published/0008/02/01/).

A three-dimensional grid of probes receives incremental lighting updates.

This would allow:

- Opening a door to change the illumination in an adjacent room.
- Switching on a lamp to introduce warm bounced light.
- Christmas lights to subtly illuminate nearby objects.
- A flashlight to illuminate surfaces indirectly.
- Moving objects to respond naturally to their surroundings.

We'd use our own acceleration structures for software ray queries where needed. Native hardware ray tracing should not be a dependency of our baseline WebGPU implementation.

### C. Precomputed lighting scenarios

This is particularly interesting for our house.

Imagine baking independent contributions for:

- Winter daylight.
- Overcast skylight.
- Moonlight.
- Interior ceiling lights.
- Table lamps.
- Christmas decorations.
- Exterior street lighting.

Because light transport is approximately linear for a fixed scene with fixed material properties, we can combine these contributions dynamically.

Conceptually:

```wgsl
let indirectLight =
    daylightGI * daylightIntensity +
    moonlightGI * moonlightIntensity +
    interiorGI * interiorIntensity +
    christmasGI * christmasIntensity;
```

With appropriate compression and streaming, this could give us extraordinarily realistic lighting transitions at a fraction of the cost of continuously path tracing the entire house.

We would need additional solutions for moving geometry and changing sun directions.

## 4.2. A Lumen-inspired reflection system

Reflections are one of the first things that make an environment feel expensive.

Think about how many reflective surfaces exist in this house:

- Polished hardwood floors.
- Brass doorknobs.
- Framed photographs.
- Christmas ornaments.
- Lacquered furniture.
- Kitchen countertops.
- Bathroom tiles.
- Windows.
- Televisions.

I'd implement a hierarchical reflection system.

| Priority | Technique | Purpose |
|---|---|---|
| 1 | Screen-space reflections | Detailed visible geometry |
| 2 | Software ray tracing | Selected off-screen geometry |
| 3 | Local reflection probes | Room-scale reflections |
| 4 | Planar reflections | Mirrors and important flat surfaces |
| 5 | Environment maps | Distant surroundings |

A temporal denoiser would accumulate reflection samples across frames.

The goal is to retain believable reflections when the camera moves, especially when a reflected object leaves the visible screen.

## 4.3. GPU-driven geometry

I'd investigate a rendering architecture inspired by Nanite, adapted to our constrained architectural environment.

The implementation would include:

- Meshlets.
- Hierarchical bounding volumes.
- GPU frustum culling.
- Occlusion culling using hierarchical depth.
- Compute-based visibility determination.
- Indirect draw calls.
- Continuous or hierarchical levels of detail.

This would allow us to model architectural details that would otherwise be tempting to fake with textures.

Actual geometry for:

- Crown molding.
- Window muntins.
- Stair balusters.
- Baseboards.
- Door hinges.
- Cabinet profiles.
- Brickwork.
- Decorative ornaments.

I'd introduce this incrementally. A complete virtualized geometry implementation is a significant research project, and we should first establish whether conventional GPU-driven rendering satisfies our performance requirements.

## 4.4. Thousands of Christmas lights

This deserves its own rendering system.

Conventional game lighting often makes Christmas decorations look like glowing dots floating in space.

We want each bulb to feel like a physical light source.

I'd combine:

- Emissive bulb geometry.
- Clustered lighting.
- Precomputed indirect illumination.
- Importance-selected dynamic lights.
- Physically plausible attenuation.
- Lens bloom and glare.
- Reflections in nearby materials.
- Subtle color and brightness variation.

Thousands of bulbs could be visible while a smaller, carefully selected subset contributes fully dynamic illumination.

Imagine walking up to the tree and seeing individual colored lights reflected in a glass ornament, alongside the surrounding room.

That's the level of detail I'd aim for.

## 4.5. Cinematic materials

A standard metallic-roughness material system is a good starting point. We can go significantly further.

| Material | Rendering techniques |
|---|---|
| Hardwood | Clearcoat, anisotropy, grain-dependent roughness |
| Wallpaper | Micro-normal detail, subtle sheen, seams |
| Carpet | Fiber scattering, directional sheen, detail geometry |
| Curtains | Thin-surface transmission, backlighting |
| Brass | Conductor shading, oxidation, micro-scratches |
| Painted trim | Layered paint, edge highlights, subtle imperfections |
| Glass | Fresnel reflection, transmission, thickness |
| Snow | Subsurface approximation, sparkle, displacement |
| Christmas ornaments | Layered metallic reflection and clearcoat |
| Upholstery | Fabric sheen, weave detail, compression |

An important principle here is that **clean does not mean mathematically perfect**.

The house should feel expensive, well maintained, occupied, and lived in. Small imperfections in surface roughness, geometry, and material response will contribute enormously to that impression.

# 5. Cinematic image formation

I'd build a dedicated photographic pipeline.

- HDR rendering.
- Physically meaningful light units.
- Automatic exposure with eye adaptation.
- AgX or ACES-inspired tone mapping.
- Temporal antialiasing.
- Temporal upscaling.
- Physically motivated bloom.
- Volumetric lighting.
- Optional depth of field.
- Subtle film grain.
- Optional cinematic motion blur.

We should also develop our own color grading profiles based on the visual character of the supplied project references.

I would offer two viewing modes.

| Mode | Experience |
|---|---|
| **Natural** | Neutral, physically plausible lighting and exposure |
| **Cinematic** | Warmer highlights, richer reds and greens, photographic contrast, subtle grain |

The environment should remain convincing with all cinematic effects disabled. Post-processing should enhance an already excellent image.

# 6. We already have an extraordinary asset pipeline

This is the most encouraging thing I discovered while inspecting your Unity repository.

Your current project is already substantially more sophisticated than a typical Unity scene.

*[Private Unity repository file listing omitted.]*

You even have an existing Three.js-based viewer, solved cameras, measured geometry, generated models, and an established visual verification process.

**We should preserve that investment.**

I would establish a shared house specification feeding two independent rendering targets.

```text
                Existing measurements
                         │
             Canonical house specification
                         │
              Geometry generation tools
                         │
             ┌───────────┴───────────┐
             │                       │
        Unity HDRP             Web asset compiler
             │                       │
       Desktop build          Optimized geometry
                              Compressed textures
                              Lighting data
                              Collision meshes
                              Visibility data
                                     │
                               WebGPU engine
                                     │
                                  Browser
```

The existing Unity repository would remain the authoritative source for the house's measured geometry, at least initially.

Our new repository would own the browser renderer, web-specific asset processing, lighting pipeline, and runtime experience.

We should audit the existing assets and their provenance before distributing any of them publicly.

# 7. A house-specific optimization strategy

This is an area where we could potentially outperform a general-purpose engine.

We know the architectural topology of the entire environment.

We can automatically derive a **room-and-portal visibility graph** from your existing walls and openings.

For example:

```text
                  Upstairs
                     │
Living Room ────── Foyer ────── Dining Room
     │               │               │
     └────────── Hallway ──────── Kitchen
                     │               │
                  Basement       Backyard
```

*Illustrative topology.*

When standing in the foyer, the engine can determine which rooms are potentially visible through doors and windows.

We can use this information to prioritize:

- Geometry rendering.
- Texture residency.
- Reflection updates.
- Dynamic lighting.
- Shadow rendering.
- Audio propagation.
- Asset downloads.
- Global illumination updates.

The engine could begin loading the highest-resolution assets for the upstairs bedrooms as you approach the staircase.

The result should be a seamless experience without explicit loading screens between rooms.

# 8. The importance of sound

For this experience, I would treat audio as a core rendering system.

The house needs to sound different depending on where you're standing.

I'd implement:

- Spatialized audio.
- Room-specific convolution reverberation.
- Doorway-based sound propagation.
- Wall occlusion.
- Material-dependent footsteps.
- Exterior wind attenuation.
- Heating system ambience.
- Floorboard creaks.
- Refrigerator hum.
- Distant neighborhood sounds.
- Subtle Christmas tree electrical and ornament sounds.

The basement should sound fundamentally different from the foyer. Closing a door should change what you hear.

This is relatively inexpensive compared with advanced graphics and dramatically increases presence.

# 9. Performance targets

These would be engineering targets, subject to actual benchmarks.

| | Performance | High | Ultra |
|---|---:|---:|---:|
| Output resolution | 1080p | 1440p | 4K |
| Target frame rate | 60 FPS | 60 FPS | 30–60 FPS |
| Global illumination | Baked | Hybrid | Hybrid + extended ray queries |
| Reflections | Probes | SSR + probes | SSR + software rays |
| Volumetrics | Low resolution | High | Cinematic |
| Geometry detail | Medium | High | Maximum |
| Textures | Up to 2K | Up to 4K | Selective 8K |
| Temporal reconstruction | Yes | Yes | Yes |

I'd target desktop browsers and Apple Silicon first, alongside modern discrete PC GPUs. Mobile could follow once the architecture is proven.

I'd also like to establish some ambitious delivery targets:

- First interactive experience within five seconds on a fast connection.
- Initial compressed payload below 30 MB.
- Progressive high-resolution asset streaming.
- No perceptible loading between adjacent rooms.
- Stable frame pacing.
- Automatic quality selection based on measured GPU performance.

The highest-quality assets could easily run into gigabytes in aggregate. The browser should download only what the current experience requires.

# 10. How I would organize this repository

```text
browser-project/
├── AGENTS.md
├── README.md
├── package.json
├── src/
│   ├── engine/
│   │   ├── gpu/
│   │   ├── renderer/
│   │   ├── lighting/
│   │   ├── geometry/
│   │   ├── materials/
│   │   ├── streaming/
│   │   ├── physics/
│   │   ├── audio/
│   │   └── diagnostics/
│   ├── shaders/
│   │   ├── common/
│   │   ├── lighting/
│   │   ├── reflections/
│   │   ├── shadows/
│   │   └── post/
│   ├── house/
│   ├── experience/
│   └── ui/
├── tools/
│   ├── importer/
│   ├── baker/
│   ├── compiler/
│   └── validation/
├── assets/
├── public/
├── tests/
└── docs/
```

I would keep the runtime engine separate from the house-specific code. That makes it easier to experiment with rendering techniques without disrupting the reconstruction.

# 11. Development roadmap

I would resist the temptation to immediately import the entire house and implement every advanced rendering technique simultaneously.

Instead, we'd establish a demanding visual benchmark.

## Phase 0 — Technical foundation

- Audit the existing Unity geometry and asset-generation tools.
- Establish coordinate system and material conventions.
- Create a WebGPU capability inspector.
- Build the rendering framework.
- Establish automated screenshot and GPU performance testing.
- Implement an offline reference rendering workflow.

## Phase 1 — The foyer

**The foyer should be our equivalent of Afterlight's swimming pool.**

It's arguably the ideal benchmark environment.

It contains:

- The staircase.
- Hardwood floors.
- Wallpaper.
- Decorative trim.
- Multiple adjoining rooms.
- Complex architectural geometry.
- Exterior daylight.
- Artificial lighting.
- Highly recognizable sightlines.

We build one extraordinarily convincing space.

The first milestone is being able to open the browser, stand in the foyer, and walk around at the correct scale with excellent lighting, materials, shadows, and reflections.

## Phase 2 — The lighting breakthrough

- Offline path-traced global illumination.
- Directional lightmaps.
- Dynamic light probes.
- Clustered lighting.
- Advanced reflections.
- Temporal reconstruction.
- Cinematic exposure.
- Reference image comparisons.

## Phase 3 — The ground floor

- Living room.
- Dining room.
- Kitchen.
- Hallways.
- Adjoining spaces.
- Room visibility and streaming.
- Spatial audio.

## Phase 4 — Complete free roam

- Upstairs.
- Attic.
- Basement.
- Garage.
- Exterior.
- Yard.
- Street and neighboring properties.

## Phase 5 — Christmas

- Decorations.
- Christmas tree rendering.
- Snow.
- Atmospheric effects.
- Exterior illumination.
- Multiple lighting scenarios.
- Environmental soundscapes.

## Phase 6 — Experimental rendering

This is where we could push beyond conventional browser graphics.

- Real-time software path tracing experiments.
- Reservoir-based light sampling inspired by ReSTIR.
- Radiance caching.
- Neural texture compression.
- Learned denoising.
- Gaussian splatting for selected distant scenery.
- Virtualized geometry.
- Progressive path-traced photography mode.

Some of these will prove worthwhile. Others may be too expensive. We should evaluate them visually and quantitatively.

# 12. A feature I would absolutely build — Photography Mode

Because this is an architectural free-roam experience, we have a particularly interesting opportunity.

We can implement two different renderers that share the same scene and material data.

### Interactive renderer

- 60 FPS target.
- Hybrid lighting.
- Temporal reconstruction.
- Dynamic reflections.
- Responsive movement.

### Progressive path tracer

When the user enters photography mode and stops moving, WebGPU compute shaders progressively accumulate additional light transport samples.

Over several seconds, the image converges toward a higher-quality result.

This could produce:

- More accurate reflections.
- Multibounce illumination.
- Physically based depth of field.
- Soft area-light shadows.
- More realistic glass.
- High-resolution downloadable photographs.

It would also give us a ground-truth reference renderer against which to evaluate our real-time approximations.

That is a particularly compelling technical advantage for this project.

# 13. How we'll know we're succeeding

Your existing project already has something that most graphics projects lack — a significant collection of measured camera positions and visual references.

We should use those to build an automated visual validation system.

For every important camera position, we can capture:

| Reference | Purpose |
|---|---|
| Existing source reference | Architectural and artistic fidelity |
| Unity HDRP render | Current implementation baseline |
| Offline path-traced render | Lighting reference |
| WebGPU real-time render | Production result |
| Difference visualization | Identify discrepancies |

We should also have developer visualization modes for:

- Direct illumination.
- Indirect illumination.
- Albedo.
- Roughness.
- Surface normals.
- Reflection contributions.
- Shadow maps.
- Light probe placement.
- Overdraw.
- GPU timings.
- Texture residency.
- Visibility culling.

This will let us diagnose why an image looks wrong instead of endlessly adjusting arbitrary shader parameters.

---

# My recommendation

I would pursue this as a serious graphics engineering project.

The three most important decisions are:

1. **Keep the existing house specification as our architectural foundation.**
2. **Build a custom WebGPU renderer with offline path tracing and hybrid real-time lighting.**
3. **Perfect the foyer before scaling to the entire property.**

The biggest mistake would be measuring success by how quickly we can get the entire house running in a browser. We already have a browser viewer in the other repository.

Our benchmark should be how close we can get a single interactive frame to a professionally produced architectural visualization.

Then we make it run at 60 FPS.

Then we make it work throughout the entire house.

**That's the project I'd build.**
