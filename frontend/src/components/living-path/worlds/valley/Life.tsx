import { useLayoutEffect, useMemo, useRef } from "react";
import {
  AdditiveBlending,
  BufferGeometry,
  Color,
  Float32BufferAttribute,
  InstancedBufferAttribute,
  InstancedMesh,
  PlaneGeometry,
} from "three";

import type { WorldProps } from "../../engine/types";
import { GlowMaterial, Motes, NOISE, setInstance, useDisposable, useShader } from "../../engine/three/gpu";
import { curvePath, seeded } from "../../engine/three/path";
import type { ValleyLayout } from "./layout";

type Props = WorldProps<ValleyLayout>;

/** Low banks of mist drifting over the valley; thinner as day comes. */
function Mist({ layout, uniforms, quality }: Props) {
  const ref = useRef<InstancedMesh>(null);
  const count = quality < 1 ? 4 : 8;
  const geometry = useDisposable(() => new PlaneGeometry(1, 1), []);
  const material = useShader(
    () => ({
      uniforms: { uTime: uniforms.uTime, uGrowth: uniforms.uGrowth },
      vertexShader: /* glsl */ `
        uniform float uTime;
        varying vec2 vUv;
        varying float vSeed;
        void main() {
          vUv = uv;
          vSeed = instanceMatrix[3].z;
          vec4 p = instanceMatrix * vec4(position, 1.0);
          p.x += sin(uTime * 0.09 + vSeed) * 4.0;
          gl_Position = projectionMatrix * modelViewMatrix * p;
        }
      `,
      fragmentShader: /* glsl */ `
        uniform float uTime, uGrowth;
        varying vec2 vUv;
        varying float vSeed;
        ${NOISE}
        void main() {
          float body = smoothstep(1.0, 0.1, length((vUv - 0.5) * 2.0));
          float wisp = noise(vec2(vUv.x * 6.0 + uTime * 0.11 + vSeed, vUv.y * 4.0)) * 0.7 + noise(vec2(vUv.x * 15.0 - uTime * 0.07, vUv.y * 9.0 + vSeed)) * 0.3;
          vec3 c = mix(vec3(0.35, 0.56, 0.68), vec3(1.0, 0.8, 0.68), uGrowth / 6.0);
          gl_FragColor = vec4(c, body * smoothstep(0.3, 0.8, wisp) * mix(0.34, 0.2, uGrowth / 6.0));
          #include <colorspace_fragment>
        }
      `,
      transparent: true,
      depthWrite: false,
    }),
    [uniforms],
  );
  useLayoutEffect(() => {
    const mesh = ref.current;
    if (!mesh) return;
    const random = seeded(3);
    for (let i = 0; i < count; i++) {
      const z = layout.zFar - 2 + (i / count) * (layout.zNear - layout.zFar);
      setInstance(mesh, i, (random() - 0.5) * 30, layout.heightAt(z) + 0.7, z, [24, 6, 1], [-Math.PI / 2.4, 0, 0]);
    }
    mesh.instanceMatrix.needsUpdate = true;
  }, [layout, count]);
  return <instancedMesh key={count} ref={ref} args={[geometry, material, count]} frustumCulled={false} renderOrder={3} />;
}

/** Distant birds: two strokes each, wings beating on the GPU. From stage 2. */
function Birds({ layout, stage, uniforms }: Props) {
  const count = stage < 2 ? 0 : 3 + stage * 2;
  const geometry = useDisposable(() => {
    const wing = new BufferGeometry();
    wing.setAttribute("position", new Float32BufferAttribute(
      [0, 0, 0, -1, 0.35, 0, -0.45, 0.02, 0, 0, 0, 0, 0.45, 0.02, 0, 1, 0.35, 0], 3,
    ));
    const random = seeded(61);
    const offsets = new Float32Array(30 * 3);
    for (let i = 0; i < offsets.length; i++) offsets[i] = random();
    wing.setAttribute("offset", new InstancedBufferAttribute(offsets, 3));
    return wing;
  }, []);
  const material = useShader(
    () => ({
      uniforms: {
        uTime: uniforms.uTime,
        uGrowth: uniforms.uGrowth,
        uBase: { value: layout.heightAt(layout.zFar) },
        uZ: { value: layout.zFar - 4 },
        uSide: { value: layout.side },
      },
      vertexShader: /* glsl */ `
        attribute vec3 offset;
        uniform float uTime, uBase, uZ, uSide;
        void main() {
          vec3 p = position;
          p.y += abs(p.x) * sin(uTime * (5.0 + offset.z * 3.0) + offset.x * 30.0) * 0.55;
          p *= 0.34 + offset.z * 0.2;
          float x = mod(offset.x * 44.0 + uTime * (0.8 + offset.z) , 44.0) - 22.0;
          p += vec3(x * uSide, uBase + 4.0 + offset.y * 5.0 + sin(uTime + offset.x * 9.0) * 0.3, uZ + offset.z * 3.0);
          gl_Position = projectionMatrix * modelViewMatrix * vec4(p, 1.0);
        }
      `,
      fragmentShader: /* glsl */ `
        uniform float uGrowth;
        void main() {
          gl_FragColor = vec4(mix(vec3(0.6, 0.75, 0.85), vec3(0.2, 0.12, 0.2), smoothstep(1.5, 4.0, uGrowth)), 0.95);
          #include <colorspace_fragment>
        }
      `,
      transparent: true,
      side: 2,
    }),
    [uniforms, layout],
  );
  if (!count) return null;
  return <instancedMesh key={count} args={[geometry, material, count]} frustumCulled={false} />;
}

/** Flowers scattered beside the path; a new carpet with every stage. */
function Flowers({ layout, stage, quality }: Props) {
  const ref = useRef<InstancedMesh>(null);
  const count = Math.round(stage * 110 * quality);
  useLayoutEffect(() => {
    const mesh = ref.current;
    if (!mesh) return;
    const random = seeded(97);
    const colour = new Color();
    const tints = ["#ffd9e4", "#fff4c2", "#f29bb2", "#ffc14d", "#bfe8ff"];
    for (let i = 0; i < count; i++) {
      const at = layout.line[Math.floor(random() * layout.line.length)];
      const angle = random() * Math.PI * 2;
      const reach = 1 + random() * 1.9;
      const x = at.x + Math.cos(angle) * reach;
      const z = at.z + Math.sin(angle) * reach;
      setInstance(mesh, i, x, layout.heightAt(z) + 0.12, z, 0.06 + random() * 0.09);
      mesh.setColorAt(i, colour.set(tints[i % tints.length]));
    }
    mesh.instanceMatrix.needsUpdate = true;
    if (mesh.instanceColor) mesh.instanceColor.needsUpdate = true;
    mesh.computeBoundingSphere();
  }, [layout, count]);
  if (!count) return null;
  return (
    <instancedMesh key={count} ref={ref} args={[undefined, undefined, count]}>
      <octahedronGeometry args={[1, 0]} />
      <meshBasicMaterial />
    </instancedMesh>
  );
}

/** A village with lit windows grows from stage 3. */
function Village({ layout, stage }: Props) {
  const walls = useRef<InstancedMesh>(null);
  const roofs = useRef<InstancedMesh>(null);
  const windows = useRef<InstancedMesh>(null);
  const count = stage < 3 ? 0 : (stage - 2) * 3;
  const homes = useMemo(() => {
    const random = seeded(131);
    const out: { x: number; z: number; turn: number }[] = [];
    for (let i = 0; i < 600 && out.length < 12; i++) {
      const x = (random() - 0.5) * 38;
      const z = layout.zFar + random() * (layout.zNear - layout.zFar);
      const crowded =
        layout.line.some((p) => Math.hypot(p.x - x, p.z - z) < 2.6) ||
        out.some((h) => Math.hypot(h.x - x, h.z - z) < 3) ||
        Math.hypot(layout.mosque.x - x, layout.mosque.z - z) < 7;
      if (!crowded) out.push({ x, z, turn: random() - 0.5 });
    }
    return out;
  }, [layout]);
  useLayoutEffect(() => {
    const [wall, roof, pane] = [walls.current, roofs.current, windows.current];
    if (!wall || !roof || !pane) return;
    const amber = new Color("#ffc14d");
    homes.slice(0, count).forEach(({ x, z, turn }, i) => {
      const y = layout.heightAt(z);
      setInstance(wall, i, x, y + 0.45, z, 1, [0, turn, 0]);
      setInstance(roof, i, x, y + 1.25, z, 1, [0, turn + Math.PI / 4, 0]);
      setInstance(pane, i, x, y + 0.5, z + 0.8, 1.5);
      pane.setColorAt(i, amber);
    });
    for (const mesh of [wall, roof, pane]) {
      mesh.instanceMatrix.needsUpdate = true;
      mesh.computeBoundingSphere();
    }
    if (pane.instanceColor) pane.instanceColor.needsUpdate = true;
  }, [homes, count, layout]);
  if (!count) return null;
  const shown = Math.min(count, homes.length);
  return (
    <group key={shown}>
      <instancedMesh ref={walls} args={[undefined, undefined, shown]}>
        <boxGeometry args={[1.3, 0.9, 1]} />
        <meshLambertMaterial color="#7d8f8a" emissive="#1a2a2a" />
      </instancedMesh>
      <instancedMesh ref={roofs} args={[undefined, undefined, shown]}>
        <coneGeometry args={[1.08, 0.7, 4]} />
        <meshLambertMaterial color="#a4503c" emissive="#2a1008" />
      </instancedMesh>
      <instancedMesh ref={windows} args={[undefined, undefined, shown]} renderOrder={2}>
        <planeGeometry args={[1, 1]} />
        <GlowMaterial />
      </instancedMesh>
    </group>
  );
}

/** Water starts to flow across the valley at stage 4. */
function Stream({ layout, stage, uniforms }: Props) {
  const geometry = useDisposable(() => {
    const spread = layout.zNear > 12 ? 0.6 : 1;
    const { line } = curvePath(
      [[-28, 0, 8], [-14, 0, 5.4], [-4, 0, 6.8], [7, 0, 5.2], [17, 0, 6], [28, 0, 3]]
        .map(([x, y, z]) => [x * spread, y, z]),
      layout.side < 0,
    );
    const vertices: number[] = [];
    const along: number[] = [];
    const index: number[] = [];
    line.forEach((p, i) => {
      for (const sign of [1, -1]) {
        const z = p.z + sign * 0.75;
        vertices.push(p.x, layout.heightAt(z) + 0.03, z);
        along.push(i / (line.length - 1), sign);
      }
      if (i > 0) {
        const v = i * 2;
        index.push(v - 2, v - 1, v, v - 1, v + 1, v);
      }
    });
    const ribbon = new BufferGeometry();
    ribbon.setAttribute("position", new Float32BufferAttribute(vertices, 3));
    ribbon.setAttribute("along", new Float32BufferAttribute(along, 2));
    ribbon.setIndex(index);
    return ribbon;
  }, [layout]);
  const material = useShader(
    () => ({
      uniforms: { uTime: uniforms.uTime, uGrowth: uniforms.uGrowth },
      vertexShader: /* glsl */ `
        attribute vec2 along;
        varying vec2 vAlong;
        void main() { vAlong = along; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }
      `,
      fragmentShader: /* glsl */ `
        uniform float uTime, uGrowth;
        varying vec2 vAlong;
        ${NOISE}
        void main() {
          float ripple = noise(vec2(vAlong.x * 130.0 - uTime * 2.2, vAlong.y * 3.0));
          vec3 c = mix(vec3(0.08, 0.35, 0.55), vec3(0.45, 0.62, 0.75), uGrowth / 6.0);
          c += pow(ripple, 4.0) * mix(vec3(0.5, 0.75, 0.9), vec3(1.0, 0.85, 0.5), uGrowth / 6.0);
          float flow = clamp((uGrowth - 3.0), 0.0, 1.0);
          gl_FragColor = vec4(c, smoothstep(1.0, 0.6, abs(vAlong.y)) * 0.85 * step(vAlong.x, flow));
          #include <colorspace_fragment>
        }
      `,
      transparent: true,
      depthWrite: false,
      side: 2,
      blending: AdditiveBlending,
    }),
    [uniforms],
  );
  return stage >= 4 ? <mesh geometry={geometry} material={material} renderOrder={1} /> : null;
}

export function Life(props: Props) {
  const { layout, stage, quality, uniforms } = props;
  const base = layout.heightAt(layout.zFar);
  return (
    <>
      <Stream {...props} />
      <Flowers {...props} />
      <Village {...props} />
      <Birds {...props} />
      <Mist {...props} />
      {/* Fireflies */}
      <Motes uniforms={uniforms} count={Math.round((70 + stage * 30) * quality)} centre={[0, 3.2, 1]} size={[38, 4, 24]} colour="#e8ff9a" pointSize={11} wander={1.2} />
      {/* Sky lanterns drift up from stage 5. */}
      {stage >= 5 && (
        <Motes uniforms={uniforms} count={Math.round((stage - 4) * 26 * quality)} centre={[0, base + 6, layout.zFar - 1]} size={[40, 11, 6]} colour="#ffb14a" pointSize={17} wander={0.5} rise={0.7} seed={5} />
      )}
      {/* The golden dawn of a complete journey. */}
      {stage >= 6 && (
        <Motes uniforms={uniforms} count={Math.round(220 * quality)} centre={[0, 7, 0]} size={[40, 13, 26]} colour="#ffe29a" pointSize={8} wander={1.5} rise={-0.6} seed={29} />
      )}
    </>
  );
}
