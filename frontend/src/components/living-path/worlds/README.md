# Living Path worlds

A world lives in `worlds/<name>/`. Edit only your folder. Keep these two entry points:

- `<name>.ts`: default export `defineWorld<YourLayout>({...})`, its own lazy chunk (three.js side).
- `fallback.ts`: `export const flat: FlatWorld` (SVG side, in the app bundle: keep it small, no three imports).

## Contract (`engine/types.ts`)

```ts
defineWorld<L extends PathLayout>({
  build({ tall, rtl }): L,   // stations (30), line (dense, station 0 to 29), bounds (points to frame)
  camera: { fov, pitch(tall), lean?, headroom?, overview?, follow?, closeUp? },
  lift(tall),                // height above a station for its button, spirit and ceremony
  accent: "#rrggbb",         // ceremony and spirit colour
  Scene, Stations,           // R3F components receiving WorldProps<L>
  ceremony?: { rings?, strength? },  // engine ceremony effects; default { rings: true, strength: 1 }
})
```

`WorldProps`: `layout, completed, stage (0-6), tall, rtl, quality (1 or 0.5), uniforms, live`.

- Station states: `stationState(i, completed)` gives `lit | next | dim`. `completed` can be 30 (no `next`).
- Milestones: `stage` steps at 5, 10, 15, 20, 25, 30. `uniforms.uGrowth` (0-6) and `uniforms.uProgress`
  (0-1) glide between values; put these objects straight into shader uniforms.
- Ceremony: `completed` stays one short until ignition, then rises by one. React to that change.
  `live.current.ceremony` (seconds, or -1) and `live.current.arrival` (0-1) are for `useFrame`.
- Camera: default overview frames `bounds`. `overview(layout, currentPosition, aspect)` replaces it,
  `follow(layout, u, overview)` the arrival flight, `closeUp(layout, station, u, overview)` the ceremony
  orbit. All return `{ position, target }`. Override `closeUp` and `follow` if scenery could block
  a camera coming from +z. Near/far are 0.5 and 600.
- Ceremony effects: `rings: false` if the camera sees the ground edge-on; `strength` (0-1) if the
  flash and rings wash out a bright scene.
- Loading colour: the container behind the canvas comes from `BACKGROUNDS` in `engine/worlds.ts`
  (engine-owned, no three.js). Match it to your sky.
- RTL: mirror x in `build` (`curvePath` does) and mirror any asymmetric scenery.

The engine already does: canvas, pausing, context loss, pixel ratio, parallax, station buttons,
arrival, ceremony effects, streak spirit, portal, first frame, geometry and material disposal.
Do not add a canvas, event listeners, post-processing, packages, models, textures or sounds.
Dispose textures and render targets yourself.

## Helpers (`engine/three/`)

- `path.ts`: `curvePath(controls, rtl, place?)`, `lineAt(line, u, out)`, `seeded(seed)`.
- `gpu.tsx`: `useDisposable(create, deps)`, `useShader(params, deps)`, `setInstance(...)`, `poke(uniform, value)`,
  `<GlowMaterial billboard>` (additive, per-instance colour), `<Motes>` (GPU particles, 1 draw call),
  `<Backdrop colours>`, `<StationMesh>`, `NOISE` (GLSL), `fullScreenTriangle()`.
- `engine/flat.ts`: `flatPath(spec, kind, rtl)`, `DEFAULT_FLAT`. `engine/BasicFallback.tsx`: placeholder art.
- Preview animations (CSS classes): `lp-twinkle`, `lp-float`, `lp-sway`, `lp-drift`.

## Gotchas

- Lint forbids assigning to props or hook values inside `useFrame`: use `poke` for uniforms.
- A `vec3` colour typed into GLSL is already sRGB: do not add `colorspace_fragment`.
  A `THREE.Color` uniform is linear: add it.
- `instancedMesh` count is fixed at creation: give it `key={count}`. Moving instances need `frustumCulled={false}`.
- Use `seeded()`, never `Math.random()`, so every visit looks the same.
- Multiply particle counts by `quality`.
- `Fallback.Art` is a static `<svg>` filling its parent, mirrored in RTL, one element per station with
  `data-state`. `Fallback.Preview` is SVG + CSS only, 5:3.

## Budgets

At most 90 draw calls, 150,000 triangles, DPR 1.75 (engine). Keep the chunk near VALLEY's 26 kB raw.
No people, animals with faces, Quran text or hadith. No words: all text comes through props.

## Testing one world

Make a page in your own `mktemp -d` that renders
`<LivingPath world="STARS" completed={12} streak={7} label="x" celebrate={flag} onStationSelect={() => {}} />`,
build it with a Vite config rooted there (alias `@` to `src`, Tailwind `@source` this folder), preview it
on your own port and screenshot with Playwright (`--use-angle=swiftshader --enable-unsafe-swiftshader`).
Check completed 0, 7, 12, 22, 30, at 390px and 1440px, LTR and RTL, and with reduced motion.
Draw calls: `_roots.get(canvas).store.getState().gl.info.render` (`_roots` from `@react-three/fiber`).
The full arrival plays once per session: clear `sessionStorage["darb-living-path-arrived"]` to see it again.
Then `npm run lint` and `npm run build` in `frontend/`.
