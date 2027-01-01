import { useFrame } from "@react-three/fiber";
import { useLayoutEffect, useRef } from "react";
import {
  AdditiveBlending,
  BoxGeometry,
  BufferGeometry,
  Color,
  ConeGeometry,
  CylinderGeometry,
  DoubleSide,
  Float32BufferAttribute,
  Group,
  IcosahedronGeometry,
  InstancedMesh,
  SphereGeometry,
  Matrix4,
  Vector3,
} from "three";

import type { WorldProps } from "../../engine/types";
import { GlowMaterial, setInstance, useDisposable, useShader } from "../../engine/three/gpu";
import { seeded } from "../../engine/three/path";
import type { SeaLayout } from "./layout";
import { merge, raw, solid, type Part } from "./solid";
import { bendOf, waveAt } from "./water";

const at = (x: number, y: number, z: number) => new Matrix4().makeTranslation(x, y, z);
const grow = (g: number, from: number) => Math.min(1, Math.max(0, g - from));
const colour = new Color();

/** A sandy islet with two leaning palms. */
function palmIsland() {
  const parts: Part[] = [
    [new IcosahedronGeometry(1.5, 1).scale(1.2, 0.28, 0.9), "#2f7f68"],
    [new CylinderGeometry(1.75, 2, 0.14, 11), "#e7b978", at(0, -0.02, 0)],
  ];
  for (const [x, z, h, lean] of [[-0.5, 0.1, 2.3, 0.24], [0.6, -0.3, 1.7, -0.3]]) {
    const top = new Vector3(x - Math.sin(lean) * h, h, z);
    parts.push([new CylinderGeometry(0.07, 0.13, h, 6), "#a96f46", new Matrix4().makeRotationZ(lean).setPosition((x + top.x) / 2, h / 2, z)]);
    for (let i = 0; i < 7; i++) {
      const frond = new ConeGeometry(0.2, 1.35, 4).scale(1, 1, 0.25).rotateZ(-Math.PI / 2).translate(0.68, 0, 0);
      const turn = new Matrix4().makeRotationY((i / 7) * Math.PI * 2).multiply(new Matrix4().makeRotationZ(-0.28 - (i % 2) * 0.22));
      parts.push([frond.rotateX(Math.PI / 2), i % 2 ? "#3ccf8e" : "#27a878", turn.setPosition(top.x, top.y, top.z)]);
    }
    parts.push([new IcosahedronGeometry(0.14, 0), "#ff8a70", at(top.x, top.y - 0.05, top.z)]);
  }
  return merge(parts);
}

/** A harbour on the horizon: dark houses, domes, two slim towers, warm windows. */
function town() {
  const random = seeded(77);
  const parts: Part[] = [[new BoxGeometry(30, 0.8, 4), "#143d46", at(0, 0.1, 0)]];
  for (let i = 0; i < 24; i++) {
    const x = -13.2 + i * 1.15 + random() * 0.3;
    const middle = 1 - Math.abs(x) / 16;
    const w = 0.9 + random() * 0.5, z = -random() * 1.4;
    const roll = random();
    if (i === 5) {
      // Slim minaret-like towers, taller than the houses.
      const h = 3.6 + random() * 1.2;
      parts.push([new CylinderGeometry(w * 0.22, w * 0.3, h, 6), "#1b4f59", at(x, h / 2 + 0.4, z)]);
      continue;
    }
    if (roll < 0.14) {
      // Domes.
      const r = w * 0.55;
      parts.push([new SphereGeometry(r, 8, 5, 0, 6.3, 0, 1.57), "#2a6e74", at(x, 0.9, z)]);
      continue;
    }
    const h = 0.9 + random() * 1.5 + middle * 1.2;
    parts.push([new BoxGeometry(w, h, 1), roll > 0.6 ? "#1d4a54" : "#245a63", at(x, h / 2 + 0.4, z)]);
    parts.push([new ConeGeometry(w * 0.62, w * 0.5, 4), "#13373f", at(x, h + 0.4 + w * 0.2, z)]);
    for (let k = 0; k < Math.floor(h * 1.6); k++) {
      if (random() > 0.5) continue;
      parts.push([new BoxGeometry(0.22, 0.28, 0.05), "#ffd879", at(x + ((k % 2) - 0.5) * w * 0.45, 0.8 + Math.floor(k / 2) * 0.55, z + 0.52), true]);
    }
  }
  return merge(parts);
}

/** The great lighthouse; its lantern sits at height 5. */
function lighthouse() {
  const parts: Part[] = [
    [new IcosahedronGeometry(1.9, 1).scale(1.15, 0.34, 1), "#3a6b66"],
    [new CylinderGeometry(1.15, 1.35, 0.5, 10), "#d9c7a4", at(0, 0.7, 0)],
    [new CylinderGeometry(0.75, 0.8, 0.14, 10), "#e9b765", at(0, 4.55, 0)],
    [new ConeGeometry(0.6, 0.7, 10), "#ff6f61", at(0, 5.75, 0)],
    [new BoxGeometry(0.28, 0.55, 0.1), "#ffd879", at(0, 1.25, 0.93), true],
    [new BoxGeometry(0.2, 0.3, 0.1), "#ffd879", at(0, 2.8, 0.7), true],
  ];
  for (let i = 0; i < 5; i++) {
    const r = (k: number) => 0.92 - k * 0.075;
    parts.push([new CylinderGeometry(r(i + 1), r(i), 0.72, 10), i % 2 ? "#ff7f6e" : "#fff0d6", at(0, 1.3 + i * 0.72, 0)]);
  }
  for (let i = 0; i < 6; i++) {
    const a = (i / 6) * Math.PI * 2;
    parts.push([new CylinderGeometry(0.035, 0.035, 0.8, 4), "#7a5a3a", at(Math.cos(a) * 0.42, 5, Math.sin(a) * 0.42)]);
  }
  return merge(parts);
}

/** A small sailing boat with a lantern. */
function skiff() {
  const sail = (points: number[]) => new BufferGeometry().setAttribute("position", new Float32BufferAttribute(points, 3));
  return merge([
    [new CylinderGeometry(0.55, 0.3, 0.3, 8).scale(1.5, 1, 0.55), "#8a4a2c", at(0, 0.12, 0)],
    [sail([0.55, 1.9, 0, -0.6, 0.4, 0, 0.35, 0.42, 0.12, 0.55, 1.9, 0, 0.35, 0.42, 0.12, -0.6, 0.4, 0]), "#ffd9a0", undefined, true],
    [new CylinderGeometry(0.03, 0.03, 1.5, 4), "#7a4526", at(0.1, 1, 0)],
    [new IcosahedronGeometry(0.11, 0), "#ffcf6b", at(-0.75, 0.45, 0), true],
  ]);
}

export function Scenery({ layout, uniforms, quality, tall }: WorldProps<SeaLayout>) {
  const { side, tower, line } = layout;
  const bend = bendOf(tall);
  const islands = useRef<InstancedMesh>(null);
  const lanterns = useRef<InstancedMesh>(null);
  const lanternGlow = useRef<InstancedMesh>(null);
  const boats = useRef<InstancedMesh>(null);
  const boatGlow = useRef<InstancedMesh>(null);
  const harbour = useRef<Group>(null);
  const reflection = useRef<InstancedMesh>(null);
  const beams = useRef<Group>(null);
  const beacon = useRef<InstancedMesh>(null);

  const island = useDisposable(palmIsland, []);
  const townShape = useDisposable(town, []);
  const house = useDisposable(lighthouse, []);
  const boat = useDisposable(skiff, []);
  const plain = useShader(() => solid(uniforms, bend), [uniforms, bend]);
  const growing = useShader(() => solid(uniforms, bend, 2), [uniforms, bend]);
  const harbourSkin = useShader(() => solid(uniforms, bend, 3, 0.1), [uniforms, bend]);
  const lantern = useShader(() => solid(uniforms, bend, 2), [uniforms, bend]);
  const lanternShape = useDisposable(
    () =>
      merge([
        [new BoxGeometry(0.34, 0.08, 0.34), "#7a4526", at(0, 0.04, 0)],
        [new CylinderGeometry(0.13, 0.1, 0.28, 6), "#ffb45e", at(0, 0.22, 0), true],
        [new ConeGeometry(0.15, 0.1, 6), "#ff6f61", at(0, 0.41, 0)],
      ]),
    [],
  );
  const beamShape = useDisposable(() => new ConeGeometry(1.5, 16, 18, 1, true).rotateZ(Math.PI / 2).translate(8, 0, 0), []);
  const beam = useShader(
    () => ({
      uniforms: { uGrowth: uniforms.uGrowth },
      vertexShader: /* glsl */ `
        varying float vAlong;
        varying vec3 vNormal, vView;
        void main() {
          vAlong = position.x / 16.0;
          vec4 p = modelViewMatrix * vec4(position, 1.0);
          vNormal = normalMatrix * normal;
          vView = -p.xyz;
          gl_Position = projectionMatrix * p;
        }
      `,
      fragmentShader: /* glsl */ `
        uniform float uGrowth;
        varying float vAlong;
        varying vec3 vNormal, vView;
        void main() {
          float soft = pow(abs(dot(normalize(vNormal), normalize(vView))), 1.6);
          gl_FragColor = vec4(1.0, 0.92, 0.66, soft * pow(1.0 - vAlong, 1.3) * 0.55 * smoothstep(5.0, 6.0, uGrowth));
        }
      `,
      transparent: true,
      depthWrite: false,
      side: DoubleSide,
      blending: AdditiveBlending,
    }),
    [uniforms],
  );
  const sparks = useDisposable(() => {
    const random = seeded(19);
    const position: number[] = [];
    const phase: number[] = [];
    for (let i = 0; i < Math.round(110 * quality); i++) {
      const p = line[Math.floor(random() * line.length)];
      position.push(p.x + (random() - 0.5) * 7, 0, p.z + (random() - 0.5) * 7);
      phase.push(random());
    }
    const geometry = new BufferGeometry();
    geometry.setAttribute("position", new Float32BufferAttribute(position, 3));
    geometry.setAttribute("phase", new Float32BufferAttribute(phase, 1));
    return geometry;
  }, [line, quality]);
  const leaping = useShader(
    () => ({
      uniforms: { uTime: uniforms.uTime, uGrowth: uniforms.uGrowth, uPixel: uniforms.uPixel },
      vertexShader: /* glsl */ `
        attribute float phase;
        uniform float uTime, uGrowth, uPixel;
        varying float vLife;
        void main() {
          float t = fract(uTime * (0.22 + phase * 0.2) + phase * 7.0);
          float k = clamp(t * 2.6, 0.0, 1.0);
          vec3 p = position;
          p.x += k * (phase - 0.5) * 1.4;
          p.y = 0.08 + 4.0 * k * (1.0 - k) * (0.5 + phase);
          vLife = step(t * 2.6, 1.0) * smoothstep(0.0, 1.0, uGrowth) * (1.0 - 0.5 * k);
          gl_Position = projectionMatrix * modelViewMatrix * vec4(p, 1.0);
          gl_PointSize = 9.0 * uPixel * step(0.001, vLife);
        }
      `,
      fragmentShader: /* glsl */ `
        varying float vLife;
        void main() {
          float d = length(gl_PointCoord - 0.5) * 2.0;
          gl_FragColor = vec4(0.62, 1.0, 0.9, (smoothstep(1.0, 0.1, d) * 0.6 + smoothstep(0.4, 0.0, d)) * vLife);
        }
      `,
      transparent: true,
      depthWrite: false,
      blending: AdditiveBlending,
    }),
    [uniforms],
  );

  useLayoutEffect(() => {
    // Islands keep to the flanks and the back, clear of the path and the camera's way in.
    const spots = tall
      ? [[-11, 3, 0.9], [11.5, 4, 1], [-10.5, -12, 1.15], [11, -10, 0.9], [-1, -20, 1.2], [12, 14, 0.8]]
      : [[-20, 4, 1.1], [19.5, 1, 1], [-18.5, -9, 1.3], [1.5, -15, 1.1], [-9, -16, 0.9], [22, -12, 1.4]];
    spots.forEach(([x, z, s], i) => {
      if (islands.current) setInstance(islands.current, i, side * x, 0.02, z, s, [0, i * 2.1, 0]);
    });
    if (islands.current) islands.current.instanceMatrix.needsUpdate = true;
    for (let i = 0; i < 7; i++) {
      beacon.current?.setColorAt(i, colour.copy(raw(i ? "#000000" : "#ffdf9a")));
    }
    for (let i = 0; i < 9; i++) boatGlow.current?.setColorAt(i, colour.copy(raw("#ffbe66")));
  }, [side, tall]);

  useFrame(() => {
    const time = uniforms.uTime.value;
    const g = uniforms.uGrowth.value;
    const random = seeded(61);
    const half = tall ? 10 : 18;
    if (lanterns.current && lanternGlow.current) {
      for (let i = 0; i < 34; i++) {
        const x0 = (random() - 0.5) * 2 * half, z0 = -13 + random() * 27;
        const x = x0 + Math.sin(time * 0.12 + i) * 0.7, z = z0 + Math.cos(time * 0.1 + i * 2) * 0.5;
        const clear = line.every((p, k) => k % 6 > 0 || (p.x - x0) ** 2 + (p.z - z0) ** 2 > 3.2);
        const y = waveAt(x, z, time, g);
        const s = clear ? grow(g, 2) : 0;
        setInstance(lanterns.current, i, x, y, z, s ? 1 : 0, [0, i, 0]);
        setInstance(lanternGlow.current, i, x, y + 0.3, z, s * 1.25);
        lanternGlow.current.setColorAt(i, colour.copy(raw(i % 3 ? "#d98a45" : "#e0655c")));
      }
      lanterns.current.instanceMatrix.needsUpdate = true;
      lanternGlow.current.instanceMatrix.needsUpdate = true;
      if (lanternGlow.current.instanceColor) lanternGlow.current.instanceColor.needsUpdate = true;
    }
    if (boats.current && boatGlow.current) {
      const come = grow(g, 5);
      for (let i = 0; i < 9; i++) {
        const lane = (i % 2 ? 1 : -1) * ((tall ? 3 : 8) + (i >> 1) * (tall ? 2.6 : 6.5));
        const travel = (time * 0.012 + i * 0.31) % 1;
        const z = -38 + travel * 17 - (i % 3) * 2;
        const x = lane + Math.sin(time * 0.2 + i) * 0.6;
        const y = waveAt(x, z, time, g);
        const s = come * Math.min(1, travel * 6, (1 - travel) * 6) * (tall ? 1 : 1.2);
        setInstance(boats.current, i, x, y, z, s, [Math.sin(time + i) * 0.05, x > 0 ? Math.PI + 0.5 : -0.5, 0]);
        setInstance(boatGlow.current, i, x, y + 0.7 - bend * Math.max(0, -z - 15) ** 2, z, s * 2);
      }
      boats.current.instanceMatrix.needsUpdate = true;
      boatGlow.current.instanceMatrix.needsUpdate = true;
    }
    if (beams.current) {
      beams.current.rotation.y = time * 0.45;
      beams.current.visible = g > 5.01;
    }
    if (beacon.current) {
      const on = grow(g, 5);
      setInstance(beacon.current, 0, tower.x, 5, tower.z, on * (6.5 + Math.sin(time * 2.2) * 0.5));
      beacon.current.instanceMatrix.needsUpdate = true;
    }
    if (harbour.current) harbour.current.visible = g > 3.01;
    if (reflection.current) {
      // Warm light lying on the water in front of the town.
      const k = tall ? 0.55 : 0.85;
      setInstance(reflection.current, 0, side * (tall ? -4 : -13), 0.05, (tall ? -30 : -31) + 1.8 * k, [30 * k, 3.6 * k, 1], [-Math.PI / 2, 0, 0]);
      reflection.current.instanceMatrix.needsUpdate = true;
      reflection.current.setColorAt(0, colour.set("#ffb36a"));
      if (reflection.current.instanceColor) reflection.current.instanceColor.needsUpdate = true;
      reflection.current.visible = g > 3.01;
    }
  });

  return (
    <>
      <instancedMesh ref={islands} args={[island, growing, 6]} frustumCulled={false} />
      <instancedMesh ref={lanterns} args={[lanternShape, lantern, 34]} frustumCulled={false} />
      <instancedMesh ref={lanternGlow} args={[undefined, undefined, 34]} frustumCulled={false} renderOrder={4}>
        <planeGeometry args={[1, 1]} />
        <GlowMaterial />
      </instancedMesh>
      <instancedMesh ref={reflection} args={[undefined, undefined, 1]} frustumCulled={false} renderOrder={3}>
        <planeGeometry args={[1, 1]} />
        <GlowMaterial billboard={false} />
      </instancedMesh>
      <group ref={harbour} position={[side * (tall ? -4 : -13), 0, tall ? -30 : -31]} scale={tall ? 0.55 : 0.85}>
        <mesh geometry={townShape} material={harbourSkin} frustumCulled={false} />
      </group>
      <mesh geometry={house} material={plain} position={tower} scale={tall ? 0.85 : 1} />
      <group ref={beams} position={[tower.x, tall ? 4.3 : 5, tower.z]}>
        <mesh geometry={beamShape} material={beam} rotation-z={0.04} />
        <mesh geometry={beamShape} material={beam} rotation={[0, Math.PI, 0.04]} />
      </group>
      <instancedMesh ref={beacon} args={[undefined, undefined, 1]} position-y={tall ? -0.7 : 0} frustumCulled={false} renderOrder={4}>
        <planeGeometry args={[1, 1]} />
        <GlowMaterial />
      </instancedMesh>
      <instancedMesh ref={boats} args={[boat, plain, 9]} frustumCulled={false} />
      <instancedMesh ref={boatGlow} args={[undefined, undefined, 9]} frustumCulled={false} renderOrder={4}>
        <planeGeometry args={[1, 1]} />
        <GlowMaterial />
      </instancedMesh>
      <points geometry={sparks} material={leaping} frustumCulled={false} />
    </>
  );
}
