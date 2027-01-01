import { useFrame } from "@react-three/fiber";
import { useLayoutEffect, useMemo, useRef } from "react";
import {
  AdditiveBlending,
  BufferGeometry,
  Color,
  DoubleSide,
  Float32BufferAttribute,
  Group,
  InstancedMesh,
  MathUtils,
  Mesh,
} from "three";

import type { WorldProps } from "../../engine/types";
import { fullScreenTriangle, Motes, NOISE, poke, setInstance, useDisposable, useShader } from "../../engine/three/gpu";
import { seeded } from "../../engine/three/path";
import { useFacets } from "./facets";
import type { StarsLayout } from "./layout";

type Props = WorldProps<StarsLayout>;

/** Deep space: plum and indigo dust, a nebula from stage 2, a galaxy band from stage 5. */
function Backdrop({ layout, uniforms }: Props) {
  const geometry = useDisposable(() => fullScreenTriangle(), []);
  const material = useShader(
    () => ({
      uniforms: { uTime: uniforms.uTime, uGrowth: uniforms.uGrowth, uSide: { value: layout.side } },
      vertexShader: /* glsl */ `
        uniform float uSide;
        varying vec2 vP;
        void main() {
          // Screen space in units of half the height, shifted a little as the camera swings.
          float aspect = projectionMatrix[1][1] / projectionMatrix[0][0];
          vP = position.xy * vec2(aspect * uSide, 1.0) + vec2(viewMatrix[0][2] * uSide, viewMatrix[1][2]) * 0.6;
          gl_Position = vec4(position.xy, 1.0, 1.0);
        }
      `,
      fragmentShader: /* glsl */ `
        uniform float uTime, uGrowth;
        varying vec2 vP;
        ${NOISE}
        float fbm(vec2 p) {
          float v = 0.0, a = 0.55;
          for (int i = 0; i < 4; i++) { v += a * noise(p); p = p * 2.07 + 7.3; a *= 0.5; }
          return v;
        }
        void main() {
          vec2 p = vP;
          float edge = smoothstep(0.25, 1.35, length(p * vec2(0.62, 0.95)));
          vec3 c = mix(vec3(0.07, 0.03, 0.13), vec3(0.008, 0.008, 0.03), edge);
          vec2 drift = vec2(uTime * 0.008, uTime * 0.004);
          float a = fbm(p * 1.3 + drift);
          float b = fbm(p * 2.2 - drift * 1.6 + a * 1.7);
          // Faint dust from the start, so an empty sky is never bleak.
          c += mix(vec3(0.2, 0.08, 0.32), vec3(0.04, 0.16, 0.3), smoothstep(-0.8, 0.8, p.x * 0.6 - p.y)) * smoothstep(0.3, 0.88, b) * (0.6 + edge * 0.8);

          float bloom = smoothstep(1.0, 2.0, uGrowth);
          float cloud = smoothstep(0.36, 0.82, b) * (0.22 + edge * 0.78) * bloom;
          vec3 rose = vec3(0.55, 0.11, 0.42);
          vec3 teal = vec3(0.03, 0.34, 0.42);
          vec3 hue = mix(rose, teal, smoothstep(-0.7, 0.7, p.x * 0.55 - p.y * 0.8 + (a - 0.5) * 2.2));
          c += hue * cloud * 0.95 + vec3(0.45, 0.25, 0.4) * pow(cloud, 3.0);

          float sweep = smoothstep(4.0, 5.0, uGrowth);
          if (sweep > 0.001) {
            vec2 r = mat2(0.9, -0.43, 0.43, 0.9) * p;
            float y = r.y - 0.5 + 0.14 * sin(r.x * 1.3);
            float band = exp(-y * y * 26.0) * (1.0 - smoothstep(sweep * 5.0 - 2.6, sweep * 5.0 - 2.0, r.x));
            float grain = fbm(r * vec2(5.0, 11.0) + drift * 3.0);
            float lane = 1.0 - 0.75 * exp(-pow(y + (grain - 0.5) * 0.14, 2.0) * 500.0);
            c += mix(vec3(0.2, 0.22, 0.5), vec3(0.75, 0.56, 0.5), grain) * band * grain * lane * 0.95;
            vec2 cell = floor(r * 90.0);
            float spark = step(0.965, hash(cell)) * smoothstep(0.5, 0.1, length(fract(r * 90.0) - 0.5));
            c += vec3(0.9, 0.9, 1.0) * spark * band * (0.6 + 0.4 * sin(uTime * 2.0 + hash(cell + 3.0) * 30.0));
          }
          c += (hash(gl_FragCoord.xy) - 0.5) / 160.0;
          gl_FragColor = vec4(c, 1.0); // authored in sRGB
        }
      `,
      depthWrite: false,
    }),
    [uniforms, layout],
  );
  return <mesh geometry={geometry} material={material} renderOrder={-10} frustumCulled={false} />;
}

/** Stage 4: a ringed planet rises in the lower corner. */
function Planet({ layout, uniforms, tall }: Props) {
  const group = useRef<Group>(null);
  const body = useShader(
    () => ({
      uniforms: { uTime: uniforms.uTime },
      vertexShader: /* glsl */ `
        varying vec3 vN, vO;
        void main() {
          vN = normalize(normalMatrix * normal);
          vO = position;
          gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
        }
      `,
      fragmentShader: /* glsl */ `
        uniform float uTime;
        varying vec3 vN, vO;
        void main() {
          float warp = sin(vO.x * 2.3 + uTime * 0.1) * 0.18 + sin(vO.z * 3.1 - uTime * 0.07) * 0.1;
          float band = 0.5 + 0.5 * sin((vO.y + warp) * 7.0);
          vec3 c = mix(vec3(0.3, 0.16, 0.42), vec3(0.93, 0.6, 0.45), band);
          c = mix(c, vec3(0.98, 0.85, 0.62), smoothstep(0.7, 1.0, sin((vO.y + warp) * 17.0)) * 0.6);
          float light = smoothstep(-0.25, 0.85, dot(vN, normalize(vec3(-0.5, 0.55, 0.65))));
          c *= 0.12 + 0.95 * light;
          c += vec3(0.35, 0.4, 0.95) * pow(1.0 - abs(vN.z), 3.0) * 0.8;
          gl_FragColor = vec4(c, 1.0);
        }
      `,
    }),
    [uniforms],
  );
  const rings = useShader(
    () => ({
      uniforms: {},
      vertexShader: /* glsl */ `
        varying float vR;
        void main() {
          vR = length(position.xy);
          gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
        }
      `,
      fragmentShader: /* glsl */ `
        varying float vR;
        void main() {
          float t = (vR - 1.35) / 0.95;
          float a = (0.55 + 0.45 * sin(t * 34.0)) * smoothstep(0.0, 0.08, t) * smoothstep(1.0, 0.8, t);
          a *= 1.0 - 0.85 * smoothstep(0.05, 0.0, abs(t - 0.62));
          gl_FragColor = vec4(mix(vec3(1.0, 0.82, 0.6), vec3(0.65, 0.6, 1.0), t), a * 0.85);
        }
      `,
      transparent: true,
      depthWrite: false,
      side: DoubleSide,
    }),
    [],
  );
  const radius = tall ? 1.35 : 1.8;
  const x = (tall ? 8.2 : 20.3) * layout.side;
  const y = tall ? -13.6 : -10.4;
  useFrame(() => {
    const g = group.current;
    if (!g) return;
    const rise = MathUtils.smootherstep(uniforms.uGrowth.value, 3, 4);
    g.visible = rise > 0.001;
    g.position.set(x, y - (1 - rise) * 9 + Math.sin(uniforms.uTime.value * 0.25) * 0.15, -7);
    g.children[0].rotation.y = uniforms.uTime.value * 0.05;
  });
  return (
    <group ref={group} scale={radius} rotation-z={0.3 * layout.side}>
      <mesh material={body}>
        <sphereGeometry args={[1, 40, 24]} />
      </mesh>
      <mesh material={rings} rotation-x={-1.28}>
        <ringGeometry args={[1.35, 2.3, 64]} />
      </mesh>
    </group>
  );
}

const METEORS = 7;

/** Stage 3: shooting stars behind the ring. */
function Meteors({ layout, uniforms, tall }: Props) {
  const geometry = useDisposable(() => {
    const random = seeded(91);
    const position: number[] = [];
    const seed: number[] = [];
    const index: number[] = [];
    const rx = tall ? 11 : 22;
    for (let m = 0; m < METEORS; m++) {
      const start = [(random() * 1.8 - 0.7) * rx, (tall ? 6 : 3) + random() * (tall ? 10 : 8)];
      const phase = random();
      const pace = 0.17 + random() * 0.14;
      for (const [along, across] of [[0, -1], [0, 1], [1, -1], [1, 1]]) {
        position.push(start[0], start[1], along);
        seed.push(across, phase, pace);
      }
      const v = m * 4;
      index.push(v, v + 2, v + 1, v + 1, v + 2, v + 3);
    }
    const quads = new BufferGeometry();
    quads.setAttribute("position", new Float32BufferAttribute(position, 3));
    quads.setAttribute("seed", new Float32BufferAttribute(seed, 3));
    quads.setIndex(index);
    return quads;
  }, [tall]);
  const material = useShader(
    () => ({
      uniforms: { uTime: uniforms.uTime, uGrowth: uniforms.uGrowth, uSide: { value: layout.side } },
      vertexShader: /* glsl */ `
        attribute vec3 seed;
        uniform float uTime, uGrowth, uSide;
        varying vec3 vData;
        void main() {
          float t = fract(uTime * seed.z + seed.y);
          float run = t * 2.6;
          vec2 dir = normalize(vec2(-1.0, -0.55));
          vec2 head = position.xy + dir * run * 14.0;
          vec2 p = head - dir * position.z * 6.0 + vec2(-dir.y, dir.x) * seed.x * 0.16 * (1.0 - position.z);
          p.x *= uSide;
          float life = smoothstep(0.0, 0.05, run) * smoothstep(1.0, 0.55, run) * smoothstep(2.0, 3.0, uGrowth);
          vData = vec3(position.z, seed.x, life);
          gl_Position = projectionMatrix * modelViewMatrix * vec4(p, -9.0, 1.0);
        }
      `,
      fragmentShader: /* glsl */ `
        varying vec3 vData;
        void main() {
          float a = pow(1.0 - vData.x, 1.6) * (1.0 - vData.y * vData.y) * vData.z;
          gl_FragColor = vec4(mix(vec3(1.0, 0.97, 0.9), vec3(0.45, 0.7, 1.0), vData.x), a);
        }
      `,
      transparent: true,
      depthWrite: false,
      blending: AdditiveBlending,
      side: DoubleSide,
    }),
    [uniforms, layout],
  );
  return <mesh geometry={geometry} material={material} frustumCulled={false} />;
}

const SHARDS = 34;

/** Crystal shards tumbling in the corners, some nearer than the path and some far behind. */
function Shards({ layout, uniforms }: Props) {
  const ref = useRef<InstancedMesh>(null);
  const facets = useFacets(uniforms);
  const shards = useMemo(() => {
    const random = seeded(57);
    const out: { x: number; y: number; z: number; s: number; spin: number; near: boolean }[] = [];
    for (let i = 0; i < 600 && out.length < SHARDS; i++) {
      const near = out.length < 9;
      const u = (random() * 2 - 1) * 1.35;
      const v = (random() * 2 - 1) * 1.3;
      // Never inside the ring, so nothing sits behind or over a station.
      if (u * u + v * v < 1.8) continue;
      const z = near ? 3 + random() * 4 : -8 - random() * 14;
      const depth = near ? 0.9 : 1 - z / 40;
      out.push({ x: u * layout.rx * depth, y: v * layout.ry * depth, z, s: 0.18 + random() * (near ? 0.3 : 0.55), spin: random() * 6, near });
    }
    return out;
  }, [layout]);
  useLayoutEffect(() => {
    const mesh = ref.current;
    if (!mesh) return;
    const colour = new Color();
    shards.forEach((s, i) => mesh.setColorAt(i, colour.set(s.near ? "#c9a6ff" : i % 3 ? "#7488d8" : "#b473c8").multiplyScalar(s.near ? 1.7 : 1.15)));
    if (mesh.instanceColor) mesh.instanceColor.needsUpdate = true;
  }, [shards]);
  useFrame(() => {
    const mesh = ref.current;
    if (!mesh) return;
    const t = uniforms.uTime.value;
    shards.forEach((s, i) => {
      setInstance(mesh, i, s.x, s.y + Math.sin(t * 0.4 + s.spin) * 0.4, s.z, [s.s * 0.3, s.s * 2, s.s * 0.6], [
        s.spin + t * 0.11,
        t * 0.17,
        s.spin * 2 + Math.sin(t * 0.13 + s.spin) * 0.4,
      ]);
    });
    mesh.instanceMatrix.needsUpdate = true;
  });
  return (
    <instancedMesh ref={ref} args={[undefined, undefined, SHARDS]} material={facets} frustumCulled={false}>
      <tetrahedronGeometry args={[1, 0]} />
    </instancedMesh>
  );
}

/** The soft light and fine rays behind the finished rosette. */
function Crown({ layout, uniforms }: Props) {
  const ref = useRef<Mesh>(null);
  const strength = useMemo(() => ({ value: 0 }), []);
  const material = useShader(
    () => ({
      uniforms: { uTime: uniforms.uTime, uStrength: strength },
      vertexShader: /* glsl */ `
        varying vec2 vP;
        void main() { vP = uv * 2.0 - 1.0; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }
      `,
      fragmentShader: /* glsl */ `
        uniform float uTime, uStrength;
        varying vec2 vP;
        void main() {
          float d = length(vP);
          float a = atan(vP.y, vP.x);
          float rays = pow(0.5 + 0.5 * cos(a * 16.0 + uTime * 0.12), 6.0) * 0.5 + pow(0.5 + 0.5 * cos(a * 8.0 - uTime * 0.2), 14.0);
          float wave = exp(-pow(d - fract(uTime * 0.16), 2.0) * 90.0);
          float fade = max(1.0 - d, 0.0);
          vec3 c = mix(vec3(1.0, 0.72, 0.35), vec3(0.65, 0.35, 0.95), smoothstep(0.1, 0.8, d));
          float alpha = (pow(fade, 2.2) * 0.65 + rays * fade * 0.6 + wave * fade * 0.4) * uStrength;
          gl_FragColor = vec4(c, alpha);
        }
      `,
      transparent: true,
      depthWrite: false,
      blending: AdditiveBlending,
    }),
    [uniforms, strength],
  );
  useFrame((_, delta) => {
    const target = MathUtils.smoothstep(uniforms.uGrowth.value, 5.2, 6);
    poke(strength, MathUtils.damp(strength.value, target, 1.5, Math.min(delta, 0.25)));
    if (ref.current) ref.current.visible = strength.value > 0.005;
  });
  return (
    <mesh ref={ref} material={material} position-z={-7} scale={layout.rosette * 3.4}>
      <planeGeometry args={[1, 1]} />
    </mesh>
  );
}

export function Sky(props: Props) {
  const { stage, quality, uniforms, tall } = props;
  const wide = tall ? 0.7 : 1;
  const motes = (n: number) => Math.round(n * quality);
  return (
    <>
      <Backdrop {...props} />
      <Motes uniforms={uniforms} count={motes(800)} centre={[0, 0, -40]} size={[150, 100, 24]} colour="#c9c4ff" pointSize={3} wander={0.15} opacity={0.85} seed={5} />
      <Motes uniforms={uniforms} count={motes(220)} centre={[0, 0, -13]} size={[60 * wide, 40, 8]} colour="#fff1d8" pointSize={4.5} wander={0.3} seed={17} opacity={0.8} />
      {/* More stars for every milestone from the first. */}
      {stage >= 1 && (
        <Motes uniforms={uniforms} count={motes(110 * stage)} centre={[0, 0, -28]} size={[100 * wide, 66, 16]} colour={stage >= 3 ? "#ffd6f0" : "#bfe6ff"} pointSize={4} wander={0.2} seed={29} />
      )}
      <Motes uniforms={uniforms} count={motes(26)} centre={[0, 0, 7]} size={[44 * wide, 28, 6]} colour="#b79cff" pointSize={13} wander={1.2} seed={43} opacity={0.22} />
      {/* A handful of bright ones, there from the very first visit. */}
      <Motes uniforms={uniforms} count={motes(45)} centre={[0, 0, -20]} size={[70 * wide, 46, 6]} colour="#ffffff" pointSize={9} wander={0.15} seed={63} opacity={0.75} />
      <Crown {...props} />
      <Meteors {...props} />
      <Planet {...props} />
      <Shards {...props} />
    </>
  );
}
