import { useFrame } from "@react-three/fiber";
import { useLayoutEffect, useRef } from "react";
import {
  AdditiveBlending,
  Color,
  ConeGeometry,
  CylinderGeometry,
  DoubleSide,
  IcosahedronGeometry,
  InstancedMesh,
  Matrix4,
  Mesh,
} from "three";

import { stationState, STATIONS, type WorldProps } from "../../engine/types";
import { GlowMaterial, poke, setInstance, useDisposable, useShader } from "../../engine/three/gpu";
import { seeded } from "../../engine/three/path";
import { reflection } from "./glsl";
import type { SeaLayout } from "./layout";
import { merge, raw, solid } from "./solid";
import { bendOf, waveAt, WATER } from "./water";

/** Tower height (and width) for each state: readable without colour. */
const SIZE = { dim: [0.6, 1.5], next: [0.85, 1], lit: [1.4, 1.1] } as const;
const colour = new Color();
const y = (v: number) => new Matrix4().makeTranslation(0, v, 0);

function islet() {
  const random = seeded(5);
  const rock = new IcosahedronGeometry(0.78, 1);
  const p = rock.getAttribute("position");
  const jitter = new Map<string, number>();
  for (let i = 0; i < p.count; i++) {
    const key = `${p.getX(i).toFixed(2)},${p.getY(i).toFixed(2)},${p.getZ(i).toFixed(2)}`;
    const k = jitter.get(key) ?? 0.75 + random() * 0.5;
    jitter.set(key, k);
    p.setXYZ(i, p.getX(i) * k, p.getY(i) * k * 0.42, p.getZ(i) * k);
  }
  return merge([
    [rock, "#35655f"],
    [new CylinderGeometry(0.42, 0.52, 0.16, 8), "#5fae8c", y(0.26)],
    [new IcosahedronGeometry(0.17, 0), "#e8756a", new Matrix4().makeTranslation(0.55, 0.12, 0.3)],
    [new IcosahedronGeometry(0.13, 0), "#d9a45c", new Matrix4().makeTranslation(-0.5, 0.1, 0.42)],
  ]);
}

/** Height 1 from the rock to the gallery. */
const tower = () =>
  merge([
    [new CylinderGeometry(0.19, 0.33, 1, 8), "#fff3dc", y(0.5)],
    [new CylinderGeometry(0.27, 0.285, 0.14, 8), "#ff7f6e", y(0.34)],
    [new CylinderGeometry(0.23, 0.245, 0.12, 8), "#ff7f6e", y(0.69)],
    [new CylinderGeometry(0.29, 0.22, 0.1, 8), "#e9b765", y(1.02)],
  ]);

const roof = () => merge([[new ConeGeometry(0.25, 0.27, 8), "#ff6f61", y(0.14)]]);

export function Stations({ layout, completed, uniforms, live }: WorldProps<SeaLayout>) {
  const { stations, tall, pulse } = layout;
  const bend = bendOf(tall);
  const rocks = useRef<InstancedMesh>(null);
  const towers = useRef<InstancedMesh>(null);
  const roofs = useRef<InstancedMesh>(null);
  const lamps = useRef<InstancedMesh>(null);
  const glows = useRef<InstancedMesh>(null);
  const mist = useRef<InstancedMesh>(null);
  const beams = useRef<InstancedMesh>(null);
  const shine = useRef<InstancedMesh>(null);
  const ring = useRef<Mesh>(null);
  /** The beacon lit by the running ceremony, and since when. */
  const born = useRef({ index: -1, at: 0, seen: completed });

  const rockShape = useDisposable(islet, []);
  const towerShape = useDisposable(tower, []);
  const roofShape = useDisposable(roof, []);
  const beamShape = useDisposable(() => new ConeGeometry(0.42, 1, 14, 1, true).rotateZ(Math.PI / 2).translate(0.5, 0, 0), []);
  const stone = useShader(() => solid(uniforms, bend), [uniforms, bend]);
  const shimmer = useShader(() => reflection(uniforms, bend), [uniforms, bend]);
  const beam = useShader(
    () => ({
      vertexShader: /* glsl */ `
        varying float vAlong;
        varying vec3 vColour, vNormal, vView;
        void main() {
          vAlong = position.x;
          vColour = instanceColor;
          vec4 p = modelViewMatrix * instanceMatrix * vec4(position, 1.0);
          vNormal = normalize(mat3(modelViewMatrix * instanceMatrix) * normal);
          vView = -p.xyz;
          gl_Position = projectionMatrix * p;
        }
      `,
      fragmentShader: /* glsl */ `
        varying float vAlong;
        varying vec3 vColour, vNormal, vView;
        void main() {
          float soft = pow(abs(dot(normalize(vNormal), normalize(vView))), 1.5);
          gl_FragColor = vec4(vColour, soft * pow(1.0 - vAlong, 1.4) * 0.5);
        }
      `,
      transparent: true,
      depthWrite: false,
      side: DoubleSide,
      blending: AdditiveBlending,
    }),
    [],
  );
  const fog = useShader(
    () => ({
      uniforms: { uTime: uniforms.uTime, uGrowth: uniforms.uGrowth },
      vertexShader: /* glsl */ `
        uniform float uTime;
        varying vec2 vUv;
        varying float vSeed;
        void main() {
          vUv = uv;
          vSeed = instanceMatrix[3].x + instanceMatrix[3].z;
          vec4 c = modelViewMatrix * instanceMatrix * vec4(0.0, 0.0, 0.0, 1.0);
          c.xy += position.xy * vec2(length(instanceMatrix[0].xyz), length(instanceMatrix[1].xyz));
          c.x += sin(uTime * 0.45 + vSeed) * 0.16;
          c.z += 0.7;
          gl_Position = projectionMatrix * c;
        }
      `,
      fragmentShader: /* glsl */ `
        uniform float uGrowth;
        varying vec2 vUv;
        varying float vSeed;
        void main() {
          float d = length(vUv - 0.5) * 2.0;
          vec3 c = mix(vec3(0.35, 0.68, 0.68), vec3(0.99, 0.8, 0.68), smoothstep(5.0, 6.0, uGrowth));
          gl_FragColor = vec4(c, smoothstep(1.0, 0.1, d) * 0.6);
        }
      `,
      transparent: true,
      depthWrite: false,
    }),
    [uniforms],
  );
  const halo = useShader(
    () => ({
      uniforms: { uTime: uniforms.uTime, uGrowth: uniforms.uGrowth, uBend: { value: bend } },
      vertexShader: /* glsl */ `
        ${WATER}
        varying vec2 vAt;
        void main() {
          vec4 p = modelMatrix * vec4(position.x, 0.0, -position.y, 1.0);
          p.y = wave(p.xz).x + 0.06;
          vAt = position.xy;
          gl_Position = projectionMatrix * viewMatrix * p;
        }
      `,
      fragmentShader: /* glsl */ `
        uniform float uTime;
        varying vec2 vAt;
        void main() {
          float d = length(vAt);
          float a = 0.0;
          for (int i = 0; i < 2; i++) {
            float k = fract(uTime * 0.55 + float(i) * 0.5);
            a += (1.0 - smoothstep(0.0, 0.14, abs(d - 0.8 - k * 1.2))) * (1.0 - k);
          }
          a += (1.0 - smoothstep(0.04, 0.1, abs(d - 0.95))) * 0.9;
          gl_FragColor = vec4(1.0, 0.9, 0.62, min(a, 1.0));
        }
      `,
      transparent: true,
      depthWrite: false,
    }),
    [uniforms, bend],
  );

  useLayoutEffect(() => {
    const turn = seeded(3);
    stations.forEach((p, i) => {
      const state = stationState(i, completed);
      if (rocks.current) {
        setInstance(rocks.current, i, p.x, 0, p.z, 1, [0, turn() * 6.3, 0]);
        rocks.current.setColorAt(i, colour.copy(raw(state === "dim" ? "#8fb4bd" : "#ffffff")));
      }
      towers.current?.setColorAt(i, raw(state === "dim" ? "#2a5b68" : "#ffffff"));
      roofs.current?.setColorAt(i, raw(state === "dim" ? "#3f6a80" : state === "next" ? "#ffd9a0" : "#ffffff"));
      lamps.current?.setColorAt(i, colour.set(state === "lit" ? "#fff2b8" : state === "next" ? "#eafffa" : "#7ff5e6"));
    });
    for (const mesh of [rocks, towers, roofs, lamps]) {
      if (!mesh.current) continue;
      mesh.current.instanceMatrix.needsUpdate = true;
      if (mesh.current.instanceColor) mesh.current.instanceColor.needsUpdate = true;
    }
    const next = stations[completed];
    if (ring.current) {
      ring.current.visible = !!next;
      if (next) ring.current.position.copy(next);
    }
  }, [stations, completed]);

  useFrame(() => {
    const time = uniforms.uTime.value;
    const b = born.current;
    const t = live.current.ceremony;
    if (completed !== b.seen) {
      if (completed === b.seen + 1 && t >= 0) Object.assign(b, { index: completed - 1, at: time });
      b.seen = completed;
    }
    if (t < 0) b.index = -1;
    const age = b.index < 0 ? -1 : time - b.at;
    poke(pulse, b.index < 0 ? pulse.value.set(0, 0, -1, 0) : pulse.value.set(stations[b.index].x, stations[b.index].z, age, 0));

    for (let i = 0; i < STATIONS; i++) {
      const p = stations[i];
      const state = stationState(i, completed);
      const [w, height] = SIZE[state] as readonly [number, number];
      let h = height;
      let base = state === "dim" ? 0.16 : 0.3;
      const fresh = i === b.index;
      if (fresh) {
        // Up out of the water and mist, with a little overshoot.
        const k = Math.min(1, age / 1.1);
        const rise = 1 + 2.2 * (k - 1) ** 3 + 1.2 * (k - 1) ** 2;
        h = 0.4 + (SIZE.lit[0] - 0.4) * rise;
        base = -0.4 + 0.7 * rise;
      }
      const top = base + h;
      if (towers.current) setInstance(towers.current, i, p.x, base, p.z, [w, h, w]);
      if (roofs.current) setInstance(roofs.current, i, p.x, top + 0.3 * w, p.z, state === "dim" ? w * 0.9 : w);
      if (lamps.current) setInstance(lamps.current, i, p.x, top + 0.19 * w, p.z, state === "dim" ? w * 0.6 : w);

      const lit = state === "lit";
      const flare = fresh ? 1 + 1.6 * Math.max(0, 1 - age / 1.4) : 1;
      const beat = state === "next" ? 0.8 + 0.3 * Math.sin(time * 3.4) : 1;
      if (glows.current) {
        setInstance(glows.current, i, p.x, top + 0.2 * w, p.z, state === "dim" ? 0.7 : (lit ? 1.9 : 1.5) * flare * beat);
        glows.current.setColorAt(i, colour.set(lit ? "#ffc968" : state === "dim" ? "#7ff5e6" : "#a8fff0"));
      }
      if (mist.current) {
        const s = state === "dim" ? 0.4 : fresh ? Math.max(0, 1 - age / 1.2) : 0;
        setInstance(mist.current, i, p.x, 0.3, p.z, [2.5 * s, 0.85 * s, 1]);
      }
      if (beams.current) {
        // The new lamp sweeps once right round, then settles to a slow turn.
        const sweep = fresh ? Math.max(0, 1 - Math.abs(age - 1.5) / 1.1) : 0;
        const angle = time * 0.55 + i * 1.7 + (fresh ? Math.PI * 2 * Math.min(1, Math.max(0, (age - 0.5) / 2)) : 0);
        const length = lit ? 2.3 + sweep * 6 : 0;
        setInstance(beams.current, i, p.x, top + 0.19 * w, p.z, [length, lit ? 0.75 + sweep : 0, lit ? 0.75 + sweep : 0], [0, angle, -0.05]);
        beams.current.setColorAt(i, colour.copy(raw("#ffe2a0")));
      }
      if (shine.current) {
        setInstance(shine.current, i, p.x, 0, p.z + 0.55, [lit ? 1.15 : 0.8, 1, state === "dim" ? 0 : lit ? 3.3 * flare : 1.8]);
        shine.current.setColorAt(i, colour.copy(raw(lit ? "#ffbf5e" : "#8fffe6")));
      }
    }
    for (const mesh of [towers, roofs, lamps, glows, mist, beams, shine]) {
      if (!mesh.current) continue;
      mesh.current.instanceMatrix.needsUpdate = true;
      if (mesh.current.instanceColor) mesh.current.instanceColor.needsUpdate = true;
    }
    if (ring.current && completed < STATIONS) ring.current.position.y = waveAt(stations[completed].x, stations[completed].z, time, uniforms.uGrowth.value);
  });

  return (
    <>
      <instancedMesh ref={rocks} args={[rockShape, stone, STATIONS]} frustumCulled={false} />
      <instancedMesh ref={towers} args={[towerShape, stone, STATIONS]} frustumCulled={false} />
      <instancedMesh ref={roofs} args={[roofShape, stone, STATIONS]} frustumCulled={false} />
      <instancedMesh ref={lamps} args={[undefined, undefined, STATIONS]} frustumCulled={false}>
        <cylinderGeometry args={[0.17, 0.17, 0.24, 8]} />
        <meshBasicMaterial />
      </instancedMesh>
      <instancedMesh ref={shine} args={[undefined, shimmer, STATIONS]} frustumCulled={false} renderOrder={1}>
        <planeGeometry args={[1, 1, 1, 14]} />
      </instancedMesh>
      <mesh ref={ring} material={halo} frustumCulled={false} renderOrder={2}>
        <planeGeometry args={[4.4, 4.4, 20, 20]} />
      </mesh>
      <instancedMesh ref={mist} args={[undefined, fog, STATIONS]} frustumCulled={false} renderOrder={2}>
        <planeGeometry args={[1, 1]} />
      </instancedMesh>
      <instancedMesh ref={beams} args={[beamShape, beam, STATIONS]} frustumCulled={false} renderOrder={3} />
      <instancedMesh ref={glows} args={[undefined, undefined, STATIONS]} frustumCulled={false} renderOrder={4}>
        <planeGeometry args={[1, 1]} />
        <GlowMaterial />
      </instancedMesh>
    </>
  );
}
