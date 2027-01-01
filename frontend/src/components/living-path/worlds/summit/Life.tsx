import { useFrame } from "@react-three/fiber";
import { useLayoutEffect, useMemo, useRef } from "react";
import {
  AdditiveBlending,
  BufferGeometry,
  Color,
  ConeGeometry,
  DoubleSide,
  Float32BufferAttribute,
  Group,
  InstancedMesh,
  MathUtils,
  Mesh,
  MeshBasicMaterial,
  QuadraticBezierCurve3,
  TubeGeometry,
  Vector3,
} from "three";

import { STATIONS, type WorldProps } from "../../engine/types";
import { GlowMaterial, Motes, NOISE, setInstance, useDisposable, useShader } from "../../engine/three/gpu";
import { lineAt, seeded } from "../../engine/three/path";
import type { SummitLayout } from "./layout";
import { CLOUDS, PALETTE } from "./shared";

type Props = WorldProps<SummitLayout>;

const colour = new Color();

/** Falls hug the rock and pass behind the ledges; they pour down at stage 2. */
const FALLS = [
  // theta, top below the summit as a share, width
  [-0.62, 0.42, 1.1],
  [0.2, 0.3, 0.8],
  [0.78, 0.5, 1.4],
];

function Waterfalls({ layout, uniforms, stage, quality }: Props) {
  const feet = useMemo(
    () => FALLS.map(([theta]) => layout.surface(theta * layout.side, -1.5, new Vector3())),
    [layout],
  );
  const geometry = useDisposable(() => {
    const vertices: number[] = [];
    const uv: number[] = [];
    const index: number[] = [];
    const point = new Vector3();
    FALLS.forEach(([theta, share, width], f) => {
      const top = layout.summit * (1 - share);
      const bottom = -6;
      const STEPS = 40;
      for (let i = 0; i <= STEPS; i++) {
        const down = i / STEPS;
        layout.surface(theta * layout.side + Math.sin(down * 7 + f) * 0.025, top + (bottom - top) * down, point);
        const spread = width * (0.35 + down * 0.65);
        for (const sign of [-1, 1]) {
          vertices.push(point.x + (sign * spread) / 2, point.y, point.z + 0.45);
          uv.push((sign + 1) / 2, down);
        }
        if (i > 0) {
          const v = vertices.length / 3 - 2;
          index.push(v - 2, v - 1, v, v - 1, v + 1, v);
        }
      }
    });
    const falls = new BufferGeometry();
    falls.setAttribute("position", new Float32BufferAttribute(vertices, 3));
    falls.setAttribute("uv", new Float32BufferAttribute(uv, 2));
    falls.setIndex(index);
    return falls;
  }, [layout]);
  const material = useShader(
    () => ({
      uniforms: { uTime: uniforms.uTime, uGrowth: uniforms.uGrowth },
      vertexShader: /* glsl */ `
        varying vec2 vUv;
        void main() { vUv = uv; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }
      `,
      fragmentShader: /* glsl */ `
        uniform float uTime, uGrowth;
        varying vec2 vUv;
        ${NOISE}
        void main() {
          float poured = smoothstep(1.0, 2.0, uGrowth) * 1.1;
          float strands = noise(vec2(vUv.x * 7.0, vUv.y * 14.0 - uTime * 3.2)) * 0.65 + noise(vec2(vUv.x * 17.0, vUv.y * 40.0 - uTime * 7.0)) * 0.35;
          float edge = smoothstep(0.0, 0.3, vUv.x) * smoothstep(1.0, 0.7, vUv.x);
          float a = edge * (0.4 + strands * 0.75) * smoothstep(0.0, 0.05, poured - vUv.y) * smoothstep(0.0, 0.04, vUv.y);
          gl_FragColor = vec4(mix(vec3(0.5, 0.74, 1.0), vec3(1.0), smoothstep(0.45, 0.75, strands)), a);
        }
      `,
      transparent: true,
      depthWrite: false,
      side: DoubleSide,
    }),
    [uniforms],
  );
  return (
    <>
      <mesh geometry={geometry} material={material} />
      {stage >= 2 &&
        feet.map((foot, i) => (
          <Motes key={i} uniforms={uniforms} seed={31 + i} count={Math.round(24 * quality)} centre={[foot.x, 0, foot.z + 1]} size={[2.6, 2.6, 1]} colour="#e8f2ff" pointSize={9} wander={0.4} rise={1.1} opacity={0.65} />
        ))}
    </>
  );
}

/** Far ranges surface from the cloud sea at the third milestone. */
function Peaks({ layout, uniforms }: Props) {
  const ref = useRef<InstancedMesh>(null);
  const COUNT = 16;
  useLayoutEffect(() => {
    const mesh = ref.current;
    if (!mesh) return;
    const random = seeded(5);
    for (let i = 0; i < COUNT; i++) {
      const sign = i % 2 ? 1 : -1;
      const z = -70 - random() * 110;
      const x = sign * (16 + random() * 34 + (i >> 1) * 7) * (layout.summit > 22 ? 0.7 : 1);
      const height = 13 + random() * 19;
      setInstance(mesh, i, x, height / 2 - 13, z, [height * (0.9 + random() * 0.6), height, height * 0.5], [0, random() * 3, 0]);
    }
    mesh.instanceMatrix.needsUpdate = true;
  }, [layout]);
  const geometry = useDisposable(() => {
    const cone = new ConeGeometry(0.5, 1, 11, 5).toNonIndexed();
    const position = cone.getAttribute("position");
    for (let i = 0; i < position.count; i++) {
      const y = position.getY(i);
      const angle = Math.atan2(position.getX(i), position.getZ(i));
      const n = 1 + 0.35 * Math.sin(angle * 3 + y * 13) + 0.2 * Math.sin(angle * 7 - y * 29);
      position.setX(i, position.getX(i) * n + Math.sin(y * 9) * (0.5 - y) * 0.09);
      position.setZ(i, position.getZ(i) * n);
    }
    return cone;
  }, []);
  const material = useShader(
    () => ({
      uniforms: { uGrowth: uniforms.uGrowth },
      vertexShader: /* glsl */ `
        uniform float uGrowth;
        varying vec3 vWorld;
        void main() {
          vec4 world = instanceMatrix * vec4(position, 1.0);
          world.y -= (1.0 - smoothstep(2.0, 3.0, uGrowth)) * 40.0;
          vWorld = world.xyz;
          gl_Position = projectionMatrix * viewMatrix * world;
        }
      `,
      fragmentShader: /* glsl */ `
        uniform float uGrowth;
        varying vec3 vWorld;
        ${PALETTE}
        ${CLOUDS}
        void main() {
          vec3 body = mix(middle(uGrowth), zenith(uGrowth), 0.35);
          vec3 c = mix(body, horizon(uGrowth), smoothstep(80.0, 210.0, -vWorld.z) * 0.6);
          c = mix(c, cloudLight(uGrowth), smoothstep(9.0, 16.0, vWorld.y) * 0.7);
          c = mix(horizon(uGrowth), c, smoothstep(cloudLevel(uGrowth), cloudLevel(uGrowth) + 7.0, vWorld.y));
          gl_FragColor = vec4(c, 1.0); // authored in sRGB
        }
      `,
    }),
    [uniforms],
  );
  return (
    <instancedMesh ref={ref} args={[undefined, undefined, COUNT]} geometry={geometry} material={material} frustumCulled={false} />
  );
}

/** Puffs of cloud ringing the foot of the mountain. */
function Puffs({ layout, uniforms, quality }: Props) {
  const COUNT = 46;
  const material = useShader(
    () => ({
      uniforms: { uTime: uniforms.uTime, uGrowth: uniforms.uGrowth },
      vertexShader: /* glsl */ `
        uniform float uTime, uGrowth;
        varying vec2 vUv;
        varying float vSeed;
        ${CLOUDS}
        void main() {
          vUv = uv;
          vSeed = instanceMatrix[3].x * 0.37 + instanceMatrix[3].z;
          vec4 world = instanceMatrix * vec4(0.0, 0.0, 0.0, 1.0);
          world.x += sin(uTime * 0.12 + vSeed) * 1.6;
          world.y += cloudLevel(uGrowth) + sin(uTime * 0.3 + vSeed) * 0.15;
          vec4 centre = viewMatrix * world;
          centre.xy += position.xy * vec2(length(instanceMatrix[0].xyz), length(instanceMatrix[1].xyz));
          gl_Position = projectionMatrix * centre;
        }
      `,
      fragmentShader: /* glsl */ `
        uniform float uTime, uGrowth;
        varying vec2 vUv;
        varying float vSeed;
        ${NOISE}
        ${CLOUDS}
        void main() {
          vec2 p = (vUv - 0.5) * 2.0;
          float n = noise(vUv * vec2(6.0, 4.0) + vSeed + uTime * 0.06);
          float a = smoothstep(1.0, 0.25, length(p) + (n - 0.5) * 0.7);
          vec3 c = mix(cloudShade(uGrowth), cloudLight(uGrowth), smoothstep(-0.55, 0.6, p.y + (n - 0.5) * 0.8));
          gl_FragColor = vec4(c, a * 0.9);
        }
      `,
      transparent: true,
      depthWrite: false,
    }),
    [uniforms],
  );
  const ref = useRef<InstancedMesh>(null);
  useLayoutEffect(() => {
    const mesh = ref.current;
    if (!mesh) return;
    const random = seeded(17);
    const foot = new Vector3();
    for (let i = 0; i < COUNT; i++) {
      const theta = -1.7 + (3.4 * (i + random() * 0.8)) / COUNT;
      layout.surface(theta, -1.5, foot);
      const size = 4 + random() * 5;
      setInstance(mesh, i, foot.x * 0.94, random() * 1.3 - 0.2, foot.z + random() * 2.5, [size * 1.5, size * 0.66, 1]);
    }
    mesh.instanceMatrix.needsUpdate = true;
  }, [layout]);
  return (
    <instancedMesh key={quality} ref={ref} args={[undefined, undefined, COUNT]} material={material} frustumCulled={false} renderOrder={1}>
      <planeGeometry args={[1, 1]} />
    </instancedMesh>
  );
}

/** Small lamps from the first milestone; cypress groves and flowers from the fourth. */
function Path({ layout, stage }: Props) {
  const lamps = useRef<InstancedMesh>(null);
  const trees = useRef<InstancedMesh>(null);
  const flowers = useRef<InstancedMesh>(null);
  const GAPS = STATIONS - 1;
  const GROVES = 13;
  const TREES = GROVES * 3;
  const FLOWERS = GROVES * 6;
  useLayoutEffect(() => {
    const lamp = lamps.current;
    const tree = trees.current;
    const flower = flowers.current;
    if (!lamp || !tree || !flower) return;
    const point = new Vector3();
    for (let i = 0; i < GAPS; i++) {
      lineAt(layout.line, (i + 0.5) / GAPS, point);
      setInstance(lamp, i, point.x, point.y + 0.45, point.z + 0.65, stage >= 1 ? 1.25 : 0);
      lamp.setColorAt(i, colour.set(i % 3 ? "#ffc76b" : "#ffe9b0"));
    }
    // One grove every other gap or so, behind the path and between two gates.
    const random = seeded(8);
    const foot = new Vector3();
    for (let g = 0; g < GROVES; g++) {
      const gap = Math.floor(((g + random() * 0.6) / GROVES) * (GAPS - 4));
      lineAt(layout.line, (gap + 0.5) / GAPS, point);
      for (let k = 0; k < 3; k++) {
        const size = (k ? 0.65 : 1) + random() * 0.18;
        setInstance(tree, g * 3 + k, point.x + (k - 1) * (k ? 0.44 : 0), point.y + 0.75 * size, point.z - 0.75 - (k ? 0 : 0.2), size);
      }
      for (let k = 0; k < 6; k++) {
        const i = g * 6 + k;
        layout.front(point.x + (random() - 0.5) * 2.4, point.y + 0.25 + random() * random() * 1.1, foot);
        setInstance(flower, i, foot.x, foot.y, foot.z + 0.22, 0.11 + random() * 0.06);
        flower.setColorAt(i, colour.set(["#ffd9e6", "#fff1c9", "#d9c6ff"][(g + (k > 3 ? 1 : 0)) % 3]));
      }
    }
    tree.count = stage >= 4 ? TREES : 0;
    flower.count = stage >= 4 ? FLOWERS : 0;
    for (const mesh of [lamp, tree, flower]) {
      mesh.instanceMatrix.needsUpdate = true;
      if (mesh.instanceColor) mesh.instanceColor.needsUpdate = true;
      mesh.computeBoundingSphere();
    }
  }, [layout, stage, GAPS, TREES, FLOWERS]);
  return (
    <>
      <instancedMesh ref={lamps} args={[undefined, undefined, GAPS]} frustumCulled={false} renderOrder={3}>
        <planeGeometry args={[1, 1]} />
        <GlowMaterial />
      </instancedMesh>
      <instancedMesh ref={trees} args={[undefined, undefined, TREES]}>
        <coneGeometry args={[0.36, 1.6, 6]} />
        <meshLambertMaterial color="#2c7a60" emissive="#0b2f2a" />
      </instancedMesh>
      <instancedMesh ref={flowers} args={[undefined, undefined, FLOWERS]} frustumCulled={false}>
        <octahedronGeometry args={[1]} />
        <meshBasicMaterial />
      </instancedMesh>
    </>
  );
}

/** Arcs of light leaping between ledges at the fifth milestone. */
function Bridges({ layout, uniforms }: Props) {
  const geometry = useDisposable(() => {
    const vertices: number[] = [];
    const uv: number[] = [];
    const index: number[] = [];
    // From a gate to the one nearest above it.
    for (const from of [2, 9, 13, 19]) {
      const a = layout.stations[from];
      const above = layout.stations
        .filter((p) => p.y - a.y > 3)
        .sort((p, q) => Math.hypot(p.x - a.x, (p.y - a.y - 4) * 2) - Math.hypot(q.x - a.x, (q.y - a.y - 4) * 2))[0];
      if (!above) continue;
      const start = a.clone().add(new Vector3(0.9, 1.2, 0.2));
      const end = above.clone().add(new Vector3(0.9, 0.3, 0.2));
      const control = start.clone().lerp(end, 0.5).add(new Vector3(2.8 * layout.side, 1.2, 3));
      const tube = new TubeGeometry(new QuadraticBezierCurve3(start, control, end), 32, 0.18, 5);
      const offset = vertices.length / 3;
      vertices.push(...(tube.getAttribute("position").array as Float32Array));
      uv.push(...(tube.getAttribute("uv").array as Float32Array));
      index.push(...Array.from(tube.index!.array, (v) => v + offset));
      tube.dispose();
    }
    const arcs = new BufferGeometry();
    arcs.setAttribute("position", new Float32BufferAttribute(vertices, 3));
    arcs.setAttribute("uv", new Float32BufferAttribute(uv, 2));
    arcs.setIndex(index);
    return arcs;
  }, [layout]);
  const material = useShader(
    () => ({
      uniforms: { uTime: uniforms.uTime, uGrowth: uniforms.uGrowth },
      vertexShader: /* glsl */ `
        varying vec2 vUv;
        void main() { vUv = uv; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }
      `,
      fragmentShader: /* glsl */ `
        uniform float uTime, uGrowth;
        varying vec2 vUv;
        void main() {
          float built = smoothstep(4.0, 5.0, uGrowth);
          float pulse = pow(0.5 + 0.5 * sin(vUv.x * 30.0 - uTime * 4.0), 6.0);
          vec3 tint = mix(vec3(0.45, 0.95, 0.9), vec3(1.0, 0.82, 0.5), vUv.x);
          gl_FragColor = vec4(tint, (0.34 + pulse * 0.55) * step(vUv.x, built) * step(0.001, built));
        }
      `,
      transparent: true,
      depthWrite: false,
      blending: AdditiveBlending,
    }),
    [uniforms],
  );
  return <mesh geometry={geometry} material={material} frustumCulled={false} />;
}

/** Radius, spin and depth of the nested eight-pointed stars. */
const RINGS = [
  [4.2, 0.07, 0],
  [3, -0.11, 0.5],
  [1.9, 0.16, 1],
];

/** A thin band of gold light along the outline of an eight-pointed star (two squares). */
function starBand(radius: number): BufferGeometry {
  // Offsets across the band and their colour: a soft halo, amber edges, a pale core.
  const across: [number, string, number][] = [
    [-0.34, "#ffb52e", 0], [-0.09, "#f09a0c", 0.85], [0, "#fff6cf", 1], [0.09, "#f09a0c", 0.85], [0.34, "#ffb52e", 0],
  ];
  const vertices: number[] = [];
  const colours: number[] = [];
  const index: number[] = [];
  const SIDES = 16;
  for (let i = 0; i <= SIDES; i++) {
    const angle = (i / SIDES) * Math.PI * 2;
    // The inner corners of two crossed squares sit at 0.765 of the tips.
    const reach = radius * (i % 2 ? 0.765 : 1);
    for (const [offset, hex, alpha] of across) {
      vertices.push(Math.cos(angle) * (reach + offset), Math.sin(angle) * (reach + offset), 0);
      const tone = new Color(hex);
      colours.push(tone.r, tone.g, tone.b, alpha);
    }
    if (i === 0) continue;
    for (let k = 0; k < across.length - 1; k++) {
      const v = i * across.length + k;
      index.push(v - across.length, v, v - across.length + 1, v, v + 1, v - across.length + 1);
    }
  }
  const band = new BufferGeometry();
  band.setAttribute("position", new Float32BufferAttribute(vertices, 3));
  band.setAttribute("color", new Float32BufferAttribute(colours, 4));
  band.setIndex(index);
  return band;
}

/** Sunrise behind the peak and the star of light it pours from: the finale. */
function Finale({ layout, uniforms }: Props) {
  const star = useRef<Group>(null);
  const dawn = useRef<Mesh>(null);
  const bands = useDisposable(() => {
    const geometries = RINGS.map(([radius]) => starBand(radius));
    return Object.assign(geometries, { dispose: () => geometries.forEach((g) => g.dispose()) });
  }, []);
  const gold = useDisposable(
    () => new MeshBasicMaterial({ vertexColors: true, transparent: true, depthWrite: false, side: DoubleSide }),
    [],
  );
  const { summit } = layout;
  const heart = summit + 0.2;
  useFrame(() => {
    const group = star.current;
    const sky = dawn.current;
    if (!group || !sky) return;
    const open = MathUtils.clamp(uniforms.uGrowth.value - 5, 0, 1);
    const time = uniforms.uTime.value;
    // The glow rises from low behind the range into the middle of the star.
    sky.position.set(0, MathUtils.lerp(summit - 0.6, heart, open), MathUtils.lerp(-18, -3.2, open));
    sky.scale.setScalar(1 - 0.2 * open);
    group.visible = open > 0.01;
    group.scale.setScalar((0.4 + 0.6 * open) * (1 + 0.015 * Math.sin(time * 1.4)));
    group.position.y = heart - (1 - open) * 3;
    group.children.forEach((ring, i) => {
      ring.rotation.set(Math.sin(time * 0.31 + i * 2) * 0.12, Math.sin(time * 0.23 + i) * 0.14, time * RINGS[i][1]);
    });
  });
  const sun = useShader(
    () => ({
      uniforms: { uTime: uniforms.uTime, uGrowth: uniforms.uGrowth },
      vertexShader: /* glsl */ `
        varying vec2 vUv;
        void main() { vUv = uv; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }
      `,
      fragmentShader: /* glsl */ `
        uniform float uTime, uGrowth;
        varying vec2 vUv;
        void main() {
          vec2 p = (vUv - 0.5) * 2.0;
          float d = length(p);
          float a = atan(p.y, p.x);
          float rise = smoothstep(5.0, 6.0, uGrowth);
          float fade = max(1.0 - d, 0.0);
          // Before sunrise only a faint promise of light behind the summit.
          float glow = pow(fade, 3.0) * (0.22 + uGrowth * 0.035 + rise * 0.2);
          float rays = pow(0.5 + 0.5 * sin(a * 18.0 + uTime * 0.25), 4.0) * 0.6 + pow(0.5 + 0.5 * sin(a * 11.0 - uTime * 0.4), 6.0) * 0.5;
          float light = glow + rays * fade * rise * 0.55 + smoothstep(0.055, 0.01, d) * rise * 0.55;
          vec3 c = mix(vec3(0.75, 0.62, 1.0), vec3(1.0, 0.66, 0.22), rise);
          c = mix(c, vec3(1.0, 0.97, 0.86), smoothstep(0.13, 0.02, d) * rise);
          gl_FragColor = vec4(c, min(light, 1.0));
        }
      `,
      transparent: true,
      depthWrite: false,
      blending: AdditiveBlending,
    }),
    [uniforms],
  );
  return (
    <>
      <mesh ref={dawn} material={sun} position={[0, summit - 0.6, -18]}>
        <planeGeometry args={[46, 46]} />
      </mesh>
      <group ref={star} position={[0, heart, -3]} visible={false}>
        {bands.map((band, i) => (
          <mesh key={i} geometry={band} material={gold} position-z={RINGS[i][2]} renderOrder={1} />
        ))}
      </group>
    </>
  );
}

export function Life(props: Props) {
  return (
    <>
      <Finale {...props} />
      <Peaks {...props} />
      <Waterfalls {...props} />
      <Path {...props} />
      <Bridges {...props} />
      <Puffs {...props} />
    </>
  );
}
