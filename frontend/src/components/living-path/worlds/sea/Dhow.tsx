import { useFrame } from "@react-three/fiber";
import { useLayoutEffect, useMemo, useRef } from "react";
import { BufferGeometry, CylinderGeometry, DoubleSide, Float32BufferAttribute, Group, InstancedMesh, Matrix4, Vector3 } from "three";

import { STATIONS, type WorldProps } from "../../engine/types";
import { IGNITE_AT } from "../../engine/three/Drama";
import { GlowMaterial, poke, setInstance, useDisposable, useShader } from "../../engine/three/gpu";
import { reflection } from "./glsl";
import type { SeaLayout } from "./layout";
import { merge, raw, solid } from "./solid";
import { bendOf, waveAt } from "./water";

/** A wooden hull along x, bow at +x, with a raised stern. */
function hullShape() {
  const sections = 14;
  const position: number[] = [];
  const at = (i: number) => {
    const x = (i / sections) * 2 - 1;
    const w = 0.42 * Math.max(0, 1 - Math.abs(x) ** 2.2) ** 0.7 + (x < 0 ? 0.1 * -x : 0.01);
    const rim = 0.3 + 0.34 * x ** 4 + (x < 0 ? 0.14 * x * x : 0.05 * x);
    const l = x * 1.35;
    return [
      [l, rim, -w], [l, 0.14, -w * 0.88], [l * 0.9, -0.16, 0], [l, 0.14, w * 0.88], [l, rim, w],
    ];
  };
  const quad = (a: number[], b: number[], c: number[], d: number[]) => position.push(...a, ...b, ...c, ...a, ...c, ...d);
  for (let i = 0; i < sections; i++) {
    const a = at(i), b = at(i + 1);
    for (let k = 0; k < 4; k++) quad(a[k], b[k], b[k + 1], a[k + 1]);
  }
  const stern = at(0);
  quad(stern[0], stern[1], stern[3], stern[4]);
  const wood = new BufferGeometry();
  wood.setAttribute("position", new Float32BufferAttribute(position, 3));

  const trim: number[] = [];
  const deck: number[] = [];
  for (let i = 0; i < sections; i++) {
    const a = at(i), b = at(i + 1);
    for (const k of [0, 4]) {
      const out = k ? 0.015 : -0.015;
      const top = (p: number[], h: number) => [p[0], p[1] + h, p[2] + out];
      trim.push(...top(a[k], -0.07), ...top(b[k], -0.07), ...top(b[k], 0.03), ...top(a[k], -0.07), ...top(b[k], 0.03), ...top(a[k], 0.03));
    }
    deck.push(...a[0], ...b[4], ...b[0], ...a[0], ...a[4], ...b[4]);
  }
  const shape = (p: number[]) => new BufferGeometry().setAttribute("position", new Float32BufferAttribute(p, 3));
  const lean = (x: number, y: number, z: number, angle: number) => new Matrix4().makeRotationZ(angle).setPosition(x, y, z);
  return merge([
    [wood, "#8a4a2c"],
    [shape(deck.map((v, i) => (i % 3 === 1 ? v - 0.08 : v))), "#b9793f"],
    [shape(trim), "#ffcf6b", undefined, true],
    [new CylinderGeometry(0.035, 0.055, 2.3, 6), "#7a4526", lean(0.12, 1.3, 0, -0.06)],
    [new CylinderGeometry(0.022, 0.03, 2.75, 5), "#a9693a", lean(0.14, 1.95, 0.03, -0.9)],
  ]);
}

/** A lateen sail hung from the slanting yard, bellied to one side. */
function sailShape() {
  const n = 10;
  const head = new Vector3(1.2, 2.8, 0), tack = new Vector3(-0.92, 1.1, 0), clew = new Vector3(-0.95, 0.52, 0);
  const position: number[] = [];
  const uv: number[] = [];
  const index: number[] = [];
  const p = new Vector3();
  const low = new Vector3();
  for (let j = 0; j <= n; j++) {
    const v = j / n;
    for (let i = 0; i <= n; i++) {
      const u = i / n;
      p.lerpVectors(tack, head, u);
      // The free edge runs from the clew back up to the head of the yard.
      low.lerpVectors(clew, head, u);
      low.x += Math.sin(u * Math.PI) * 0.42;
      low.y -= Math.sin(u * Math.PI) * 0.12;
      p.lerp(low, v);
      position.push(p.x, p.y, 0.04 + Math.sin(u * Math.PI) * Math.sin(v * Math.PI * 0.75) * 0.42);
      uv.push(u, v);
    }
  }
  for (let j = 0; j < n; j++) {
    for (let i = 0; i < n; i++) {
      const a = j * (n + 1) + i, b = a + n + 1;
      index.push(a, b, a + 1, a + 1, b, b + 1);
    }
  }
  const geometry = new BufferGeometry();
  geometry.setAttribute("position", new Float32BufferAttribute(position, 3));
  geometry.setAttribute("uv", new Float32BufferAttribute(uv, 2));
  geometry.setIndex(index);
  return geometry;
}

const here = new Vector3();
const ahead = new Vector3();

/** Berths tried around the current beacon: x (mirrored in RTL) and z. */
const BERTHS = [[0, -3.2], [1.8, -3], [-1.8, -3], [3.2, -1], [-3.2, -1], [3.4, -3.4], [-3.4, -3.4], [3.8, 0.5], [-3.8, 0.5], [0, -4.6]];

/** For place i on the path (-1 before the first): the berth where hull and sail cover no beacon on screen. */
function berth({ stations, side, tall }: SeaLayout, i: number) {
  const a = stations[Math.max(0, i)], b = stations[Math.min(STATIONS - 1, i + 1)];
  const edge = Math.max(...stations.map((p) => Math.abs(p.x))) + 0.6;
  let best = a, score = -Infinity;
  BERTHS.forEach(([dx, dz], k) => {
    const at = new Vector3((a.x + b.x) / 2 + side * dx, 0, (a.z + b.z) / 2 + dz);
    // Depth shows as height on screen; the phone camera looks down more steeply.
    const clear = Math.min(1, edge - Math.abs(at.x), ...stations.map((p) => {
      const rise = (p.z - at.z) * (tall ? 0.55 : 0.4);
      return Math.max(Math.abs(p.x - at.x) - 2.1, rise - 2.2, -rise - 3.2);
    }));
    if (clear - k * 0.02 > score) [best, score] = [at, clear - k * 0.02];
  });
  return best;
}

export function Dhow({ layout, completed, uniforms, live, tall }: WorldProps<SeaLayout>) {
  const bend = bendOf(tall);
  const boat = useRef<Group>(null);
  const glow = useRef<InstancedMesh>(null);
  const shine = useRef<InstancedMesh>(null);
  const berths = useMemo(() => Array.from({ length: STATIONS + 1 }, (_, i) => berth(layout, i - 1)), [layout]);
  const voyage = useRef({ to: -1, heading: layout.side > 0 ? 0 : Math.PI });
  const hull = useDisposable(hullShape, []);
  const sail = useDisposable(sailShape, []);
  const wood = useShader(() => solid(uniforms, bend), [uniforms, bend]);
  const shimmer = useShader(() => reflection(uniforms, bend), [uniforms, bend]);
  const cloth = useShader(
    () => ({
      uniforms: { uTime: uniforms.uTime },
      side: DoubleSide,
      vertexShader: /* glsl */ `
        uniform float uTime;
        varying vec2 vUv;
        void main() {
          vUv = uv;
          vec3 p = position;
          p.z += sin(uTime * 2.6 + uv.x * 7.0 - uv.y * 4.0) * 0.05 * sin(uv.x * 3.14159) * sin(uv.y * 3.14159);
          gl_Position = projectionMatrix * modelViewMatrix * vec4(p, 1.0);
        }
      `,
      fragmentShader: /* glsl */ `
        uniform float uTime;
        varying vec2 vUv;
        void main() {
          float heart = 1.0 - length(vUv - vec2(0.45, 0.45)) * 1.3;
          vec3 c = mix(vec3(1.0, 0.56, 0.40), vec3(1.0, 0.92, 0.66), clamp(heart, 0.0, 1.0));
          c *= 0.9 + 0.1 * smoothstep(0.0, 0.1, abs(fract(vUv.x * 6.0) - 0.5));
          gl_FragColor = vec4(c * (0.97 + 0.03 * sin(uTime * 2.0)), 1.0);
        }
      `,
    }),
    [uniforms],
  );

  useLayoutEffect(() => {
    glow.current?.setColorAt(0, raw("#8a4c2c"));
    glow.current?.setColorAt(1, raw("#ffd27a"));
    shine.current?.setColorAt(0, raw("#ff9a62"));
  }, []);

  useFrame((_, delta) => {
    const group = boat.current;
    if (!group || !glow.current || !shine.current) return;
    const time = uniforms.uTime.value;
    const t = live.current.ceremony;
    const v = voyage.current;
    if (t < 0) v.to = -1;
    else if (v.to < 0) v.to = Math.min(completed, STATIONS - 1);
    // In the ceremony it sails from the last lit beacon to the new one.
    const k = Math.min(1, Math.max(0, t / IGNITE_AT));
    const s = v.to >= 0 ? v.to - 1 + k * k * (3 - 2 * k) : completed - 1;
    poke(layout.sail, s);

    const from = Math.min(STATIONS - 1, Math.max(0, Math.floor(s) + 1));
    here.lerpVectors(berths[from], berths[from + 1], s - Math.floor(s));
    const sailing = v.to >= 0 && k < 0.98;
    // At rest it lies broadside, so the sail shows.
    let want = layout.side > 0 ? 0.3 : Math.PI - 0.3;
    if (sailing) {
      ahead.subVectors(berths[from + 1], berths[from]);
      want = Math.atan2(-ahead.z, ahead.x);
    }
    const turn = Math.atan2(Math.sin(want - v.heading), Math.cos(want - v.heading));
    v.heading += turn * Math.min(1, delta * 6);

    const g = uniforms.uGrowth.value;
    const y = waveAt(here.x, here.z, time, g);
    const fore = waveAt(here.x + Math.cos(v.heading), here.z - Math.sin(v.heading), time, g);
    group.position.set(here.x, y + 0.08, here.z);
    group.rotation.set(Math.sin(time * 1.3) * 0.07, v.heading, (fore - y) * 0.7 + Math.sin(time * 1.1) * 0.02, "YXZ");

    setInstance(glow.current, 0, here.x, 1.3, here.z, 4.2);
    setInstance(glow.current, 1, here.x - Math.cos(v.heading) * 1.2, y + 0.85, here.z + Math.sin(v.heading) * 1.2, 0.75 + 0.06 * Math.sin(time * 5));
    setInstance(shine.current, 0, here.x, 0, here.z + 0.35, [2, 1, 3]);
    glow.current.instanceMatrix.needsUpdate = true;
    shine.current.instanceMatrix.needsUpdate = true;
  }, -0.6);

  return (
    <>
      <group ref={boat} scale={1.15}>
        <mesh geometry={hull} material={wood} />
        <mesh geometry={sail} material={cloth} />
      </group>
      <instancedMesh ref={shine} args={[undefined, shimmer, 1]} frustumCulled={false} renderOrder={1}>
        <planeGeometry args={[1, 1, 1, 14]} />
      </instancedMesh>
      <instancedMesh ref={glow} args={[undefined, undefined, 2]} frustumCulled={false} renderOrder={4}>
        <planeGeometry args={[1, 1]} />
        <GlowMaterial />
      </instancedMesh>
    </>
  );
}
