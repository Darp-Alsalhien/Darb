import { useLayoutEffect, useMemo, useRef } from "react";
import { BoxGeometry, BufferGeometry, Color, Float32BufferAttribute, InstancedMesh, PlaneGeometry, SphereGeometry } from "three";

import type { WorldProps } from "../../engine/types";
import { fullScreenTriangle, GlowMaterial, Motes, NOISE, setInstance, useDisposable, useShader } from "../../engine/three/gpu";
import { seeded } from "../../engine/three/path";
import type { GardenLayout } from "./layout";
import { Butterflies, Petals } from "./Life";
import { LIGHT, useGardenMaterial } from "./material";
import { basin, merge, pavilion, pergola, planter, terrace, TREES, walls } from "./shapes";
import { Channel, Fountain } from "./Water";

type Props = WorldProps<GardenLayout>;

/** Dawn sky with a rising sun and soft clouds, lilac at stage 0, clear gold at 30. */
function Sky({ layout, uniforms }: Props) {
  const geometry = useDisposable(() => fullScreenTriangle(), []);
  const material = useShader(
    () => ({
      uniforms: { uTime: uniforms.uTime, uGrowth: uniforms.uGrowth, uSide: { value: layout.side } },
      vertexShader: /* glsl */ `
varying vec2 vUv;
void main() { vUv = position.xy * 0.5 + 0.5; gl_Position = vec4(position.xy, 1.0, 1.0); }
`,
      fragmentShader: /* glsl */ `
uniform float uTime, uGrowth, uSide;
varying vec2 vUv;
${NOISE}
void main() {
float g = uGrowth / 6.0;
vec3 low = mix(vec3(1.0, 0.76, 0.68), vec3(1.0, 0.93, 0.72), g);
vec3 mid = mix(vec3(0.91, 0.68, 0.82), vec3(0.67, 0.88, 0.98), g);
vec3 top = mix(vec3(0.49, 0.55, 0.84), vec3(0.27, 0.62, 0.93), g);
vec3 c = vUv.y < 0.55 ? mix(low, mid, smoothstep(0.0, 0.55, vUv.y)) : mix(mid, top, smoothstep(0.55, 1.0, vUv.y));
vec2 sun = vec2(0.5 - uSide * 0.37, 0.72 + 0.14 * g);
float aspect = dFdy(vUv.y) / dFdx(vUv.x);
float d = length((vUv - sun) * vec2(aspect, 1.0));
c += vec3(1.0, 0.78, 0.45) * (exp(-d * 7.0) * (0.22 + 0.3 * g) + smoothstep(0.056, 0.05, d) * 0.4);
float ray = 0.5 + 0.5 * sin(atan(vUv.y - sun.y, (vUv.x - sun.x) * aspect) * 16.0 + uTime * 0.15);
c += vec3(1.0, 0.9, 0.6) * ray * exp(-d * 2.6) * 0.3 * smoothstep(0.55, 1.0, g);
vec2 q = vec2(vUv.x * 3.2 + uTime * 0.012, vUv.y * 6.0);
float cloud = noise(q) * 0.62 + noise(q * 2.7) * 0.28 + noise(q * 6.1) * 0.1;
c = mix(c, mix(vec3(1.0, 0.87, 0.85), vec3(1.0), g), smoothstep(0.5, 0.85, cloud) * 0.8);
gl_FragColor = vec4(c, 1.0);
}
`,
      depthWrite: false,
    }),
    [uniforms, layout],
  );
  return <mesh geometry={geometry} material={material} renderOrder={-10} frustumCulled={false} />;
}

/** Lawn with a border of paving and faint eight-pointed stars. */
function Lawn({ layout, uniforms }: Props) {
  const { halfW, zFront, zBack } = layout;
  const geometry = useDisposable(
    () => new PlaneGeometry(halfW * 2, zFront - zBack).rotateX(-Math.PI / 2).translate(0, 0.005, (zFront + zBack) / 2),
    [layout],
  );
  const material = useShader(
    () => ({
      uniforms: {
        uTime: uniforms.uTime,
        uGrowth: uniforms.uGrowth,
        uHalf: { value: [halfW, (zFront - zBack) / 2, (zFront + zBack) / 2] },
      },
      vertexShader: /* glsl */ `
varying vec2 vAt;
void main() { vAt = position.xz; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }
`,
      fragmentShader: /* glsl */ `
uniform float uTime, uGrowth;
uniform vec3 uHalf;
varying vec2 vAt;
${LIGHT}
${NOISE}
vec3 srgb(float r, float g, float b) { return pow(vec3(r, g, b) / 255.0, vec3(2.2)); }
void main() {
float g = uGrowth / 6.0;
vec3 grass = mix(srgb(112.0, 172.0, 128.0), srgb(98.0, 184.0, 74.0), g);
vec2 q = fract(vAt / 3.6) - 0.5;
float star = min(max(abs(q.x), abs(q.y)), (abs(q.x) + abs(q.y)) * 0.7071);
vec3 c = grass * (1.0 + 0.1 * noise(vAt * 1.7) - 0.06 * step(0.0, q.x * q.y));
c = mix(c, srgb(214.0, 232.0, 172.0), smoothstep(0.022, 0.01, abs(star - 0.34)) * 0.45);
vec2 edge = uHalf.xy - abs(vec2(vAt.x, vAt.y - uHalf.z));
float walk = min(edge.x, edge.y);
vec2 t = fract(vAt * 0.9) - 0.5;
vec3 stone = mix(srgb(252.0, 222.0, 190.0), srgb(233.0, 170.0, 150.0), step(abs(t.x) + abs(t.y), 0.3));
c = mix(stone, c, smoothstep(1.75, 1.82, walk));
c = mix(c, srgb(24.0, 160.0, 170.0), smoothstep(0.09, 0.05, abs(walk - 1.8)));
c *= daylight(vec3(0.0, 1.0, 0.0), g) * (0.9 + 0.1 * smoothstep(0.0, 1.0, walk));
gl_FragColor = vec4(c, 1.0);
#include <colorspace_fragment>
}
`,
    }),
    [uniforms, layout],
  );
  return <mesh geometry={geometry} material={material} />;
}

/** Star-shaped parterres between the arms of the channel. */
function parterres({ line, beds, halfW, fountain, pavilion }: GardenLayout): [number, number][] {
  const out: [number, number][] = [];
  beds.forEach((z, row) => {
    for (let x = (row % 2 ? 1.7 : 0) - 17; x <= 17; x += 3.4) {
      const clear =
        Math.abs(x) < halfW - 2.8 &&
        line.every((p) => (p.x - x) ** 2 + (p.z - z) ** 2 > 4.4) &&
        Math.hypot(x, z - fountain.z) > 3.6 &&
        !(Math.abs(x) < 6.8 && z < pavilion.z + 4);
      if (clear) out.push([x, z]);
    }
  });
  return out;
}

const PETALS = ["#ff6f97", "#fff6f0", "#ffbe52", "#b88cf2", "#ff9cca"];

/** Flower beds: tight buds until stage 1, then wide open. */
function Flowers({ layout, uniforms }: Props) {
  const beds = useMemo(() => parterres(layout), [layout]);
  const frames = useRef<InstancedMesh>(null);
  const flowers = useRef<InstancedMesh>(null);
  const PER = 11;
  const frame = useDisposable(planter, []);
  const stone = useGardenMaterial(uniforms);
  const geometry = useDisposable(() => {
    // Eight petals and a heart.
    const vertices: number[] = [];
    for (let i = 0; i < 8; i++) {
      const a = (i / 8) * Math.PI * 2;
      const at = (angle: number, r: number) => [Math.cos(angle) * r, 0, Math.sin(angle) * r];
      vertices.push(0, 0, 0, ...at(a - 0.4, 0.75), ...at(a, 1), 0, 0, 0, ...at(a, 1), ...at(a + 0.4, 0.75));
    }
    const bloom = new BufferGeometry();
    bloom.setAttribute("position", new Float32BufferAttribute(vertices, 3));
    return bloom;
  }, []);
  const material = useShader(
    () => ({
      side: 2,
      uniforms: { uTime: uniforms.uTime, uGrowth: uniforms.uGrowth },
      vertexShader: /* glsl */ `
uniform float uTime, uGrowth;
varying vec3 vColour;
varying float vHeart;
${LIGHT}
void main() {
float delay = fract(instanceMatrix[3].x * 0.37 + instanceMatrix[3].z * 0.61);
float open = smoothstep(0.1 + delay * 0.4, 0.55 + delay * 0.45, uGrowth);
float r = length(position.xz);
vec3 p = position;
p.xz *= mix(0.4, 1.0, open);
p.y = r * mix(1.3, 0.3, open);
vec4 world = instanceMatrix * vec4(p, 1.0);
world.x += sin(uTime * 1.8 + world.z * 2.0 + world.x) * 0.06;
vec3 closed = mix(vec3(0.1, 0.36, 0.13), instanceColor, 0.4);
vColour = mix(closed, instanceColor, open) * daylight(vec3(0.0, 1.0, 0.0), uGrowth / 6.0) * 0.95;
vHeart = (1.0 - step(0.01, r)) * open;
gl_Position = projectionMatrix * modelViewMatrix * world;
}
`,
      fragmentShader: /* glsl */ `
varying vec3 vColour;
varying float vHeart;
void main() {
gl_FragColor = vec4(mix(vColour, vec3(1.0, 0.7, 0.05), smoothstep(0.55, 0.8, vHeart)), 1.0);
#include <colorspace_fragment>
}
`,
    }),
    [uniforms],
  );
  useLayoutEffect(() => {
    const colour = new Color();
    const random = seeded(19);
    beds.forEach(([x, z], bed) => {
      if (frames.current) setInstance(frames.current, bed, x, -0.12, z, [1, 0.55, 1]);
      for (let i = 0; i < PER; i++) {
        const ring = i === 0 ? 0 : i < 4 ? 1 : 2;
        const a = ring === 1 ? (i / 3) * 6.283 : ((i - 4) / 7) * 6.283;
        const r = ring * 0.29;
        flowers.current?.setColorAt(bed * PER + i, colour.set(PETALS[(bed + (ring === 1 ? 1 : 0)) % PETALS.length]));
        if (flowers.current) {
          setInstance(flowers.current, bed * PER + i, x + Math.cos(a) * r, 0.17 + random() * 0.07, z + Math.sin(a) * r, 0.18 + random() * 0.05 + (ring ? 0 : 0.08), [0, random() * 3, 0]);
        }
      }
    });
    for (const mesh of [frames.current, flowers.current]) {
      if (!mesh) continue;
      mesh.instanceMatrix.needsUpdate = true;
      if (mesh.instanceColor) mesh.instanceColor.needsUpdate = true;
      mesh.computeBoundingSphere();
    }
  }, [beds]);
  return (
    <>
      <instancedMesh key={`f${beds.length}`} ref={frames} args={[frame, stone, beds.length]} />
      <instancedMesh key={`p${beds.length}`} ref={flowers} args={[geometry, material, beds.length * PER]} />
    </>
  );
}

/** Climbing roses and hanging lamps on the pergolas, from stage 4. */
function Roses({ layout, uniforms, stage }: Props) {
  const roses = useRef<InstancedMesh>(null);
  const lamps = useRef<InstancedMesh>(null);
  const glows = useRef<InstancedMesh>(null);
  const { halfW, zFront, zBack } = layout;
  const ROSES = 340;
  const span = zFront - 4 - (zBack + 2.5);
  const lampCount = 2 * Math.floor(span / 3);
  const rose = useDisposable(() => merge([[new SphereGeometry(1, 6, 4), "#ffffff", { glow: 0.2 }]]), []);
  const climbing = useGardenMaterial(uniforms, { from: 4 });
  const frame = useDisposable(() => pergola(halfW, zFront, zBack), [layout]);
  const wood = useGardenMaterial(uniforms, { from: 4 });
  const lamp = useDisposable(() => merge([
    [new SphereGeometry(0.2, 8, 6), "#ffd46a", { glow: 1, size: [1, 1.35, 1] }],
    [new BoxGeometry(0.04, 0.5, 0.04), "#7a4a30", { at: [0, 0.46, 0] }],
  ]), []);
  const lit = useGardenMaterial(uniforms);
  useLayoutEffect(() => {
    const random = seeded(37);
    const colour = new Color();
    const tones = ["#ff2f66", "#ff6fa0", "#ffd0de", "#2f9a55", "#3fae5c"];
    const mesh = roses.current;
    if (mesh) {
      for (let i = 0; i < ROSES; i++) {
        const side = i % 2 ? 1 : -1;
        const post = Math.floor(random() * (span / 3 + 1)) * 3 + zBack + 2.5;
        const climbs = i % 3 === 0;
        const x = side * (halfW - 0.75) + (random() - 0.5) * 1.4;
        const z = climbs ? post + (random() - 0.5) * 0.3 : zBack + 2.5 + random() * span;
        const y = climbs ? 0.3 + random() * 2.5 : 2.86 + random() * 0.25;
        const tone = Math.floor(random() * tones.length);
        setInstance(mesh, i, x, y, z, (tone > 2 ? 0.24 : 0.15) * (0.7 + random() * 0.6));
        mesh.setColorAt(i, colour.set(tones[tone]));
      }
      mesh.instanceMatrix.needsUpdate = true;
      if (mesh.instanceColor) mesh.instanceColor.needsUpdate = true;
      mesh.computeBoundingSphere();
    }
    for (let i = 0; i < lampCount; i++) {
      const x = (i % 2 ? 1 : -1) * (halfW - 1.35);
      const z = zBack + 4 + Math.floor(i / 2) * 3;
      if (lamps.current) setInstance(lamps.current, i, x, 2.1, z, 1);
      if (glows.current) {
        setInstance(glows.current, i, x, 2.1, z, 1.9);
        glows.current.setColorAt(i, colour.set("#c98420"));
      }
    }
    for (const m of [lamps.current, glows.current]) {
      if (!m) continue;
      m.instanceMatrix.needsUpdate = true;
      if (m.instanceColor) m.instanceColor.needsUpdate = true;
    }
  }, [layout, halfW, zBack, span, lampCount, stage]);
  return (
    <>
      <mesh geometry={frame} material={wood} />
      {stage >= 4 && (
        <>
          <instancedMesh ref={roses} args={[rose, climbing, ROSES]} />
          <instancedMesh key={`l${lampCount}`} ref={lamps} args={[lamp, lit, lampCount]} frustumCulled={false} />
          <instancedMesh key={`g${lampCount}`} ref={glows} args={[undefined, undefined, lampCount]} frustumCulled={false} renderOrder={3}>
            <planeGeometry args={[1, 1]} />
            <GlowMaterial />
          </instancedMesh>
        </>
      )}
    </>
  );
}

/** Tall cypresses and palms outside the back wall. */
function Grove({ layout, uniforms }: Props) {
  const cypresses = useRef<InstancedMesh>(null);
  const palms = useRef<InstancedMesh>(null);
  const cypress = useDisposable(TREES[0], []);
  const palm = useDisposable(TREES[2], []);
  const material = useGardenMaterial(uniforms, { sway: 0.006 });
  useLayoutEffect(() => {
    const { halfW, zBack } = layout;
    const random = seeded(53);
    const n = 6;
    for (let i = 0; i < n * 2; i++) {
      const side = i < n ? -1 : 1;
      const k = i % n;
      const x = side * (6.5 + (k / (n - 1)) * (halfW - 8));
      const mesh = k % 3 === 1 ? palms.current : cypresses.current;
      const index = k % 3 === 1 ? (side < 0 ? 0 : 2) + (k > 2 ? 1 : 0) : (side < 0 ? 0 : 4) + [0, 0, 1, 2, 3, 3][k];
      if (mesh) setInstance(mesh, index, x, -0.2, zBack - 1.3 - random(), 1.3 + random() * 0.5, [0, random() * 6, 0]);
    }
    for (const m of [cypresses.current, palms.current]) {
      if (!m) continue;
      m.instanceMatrix.needsUpdate = true;
      m.computeBoundingSphere();
    }
  }, [layout]);
  return (
    <>
      <instancedMesh ref={cypresses} args={[cypress, material, 8]} />
      <instancedMesh ref={palms} args={[palm, material, 4]} />
    </>
  );
}

/** Things built of stone: wall, terrace, pavilion, fountain basin. */
function Architecture({ layout, uniforms }: Props) {
  const wall = useDisposable(() => walls(layout.halfW, layout.zFront, layout.zBack), [layout]);
  const base = useDisposable(terrace, []);
  const kiosk = useDisposable(pavilion, []);
  const bowl = useDisposable(basin, []);
  const stone = useGardenMaterial(uniforms);
  const rising = useGardenMaterial(uniforms, { from: 5 });
  return (
    <>
      <mesh geometry={wall} material={stone} />
      <group position={layout.pavilion} scale={layout.scale}>
        <mesh geometry={base} material={stone} />
        <mesh geometry={kiosk} material={rising} />
      </group>
      <mesh geometry={bowl} material={stone} position={layout.fountain} />
    </>
  );
}

export function Scene(props: Props) {
  return (
    <>
      <Sky {...props} />
      <Architecture {...props} />
      <Lawn {...props} />
      <Channel {...props} />
      <Flowers {...props} />
      <Grove {...props} />
      <Roses {...props} />
      <Fountain {...props} />
      <Butterflies {...props} />
      <Petals {...props} />
      <Motes
        uniforms={props.uniforms}
        count={Math.round(90 * props.quality)}
        centre={[0, 2.5, (props.layout.zFront + props.layout.zBack) / 2]}
        size={[props.layout.halfW * 2, 4, props.layout.zFront - props.layout.zBack]}
        colour="#fff2b8"
        pointSize={7}
        rise={0.2}
      />
    </>
  );
}
