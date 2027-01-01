import { useFrame } from "@react-three/fiber";
import { useCallback, useLayoutEffect, useRef } from "react";
import {
  AdditiveBlending,
  Color,
  DoubleSide,
  ExtrudeGeometry,
  Float32BufferAttribute,
  InstancedMesh,
  MathUtils,
  Mesh,
  Path,
  Shape,
  ShapeGeometry,
  Vector3,
} from "three";

import { STATIONS, stationState, type WorldProps } from "../../engine/types";
import { GlowMaterial, setInstance, useDisposable, useShader } from "../../engine/three/gpu";
import { lineAt, seeded } from "../../engine/three/path";
import type { SummitLayout } from "./layout";

const STONE = { lit: "#fff0cf", next: "#ffffff", dim: "#9995c4" };
const DOOR = { lit: "#ffd477", next: "#e79a4a", dim: "#171532" };
const BANNER = { lit: "#ffe08a", next: "#fff1c4", dim: "#000000" };
const HALO = { lit: "#8a5a18", next: "#c99a3c", dim: "#000000" };
/** Lit gates stand full size, the next one taller, the unreached ones smaller. */
const SIZE = { lit: 1, next: 1.42, dim: 0.8 };
const STEPS = 3;
const STONES = 17;
const colour = new Color();
const point = new Vector3();

/** A pointed arch: `half` wide, springing at `spring`, apex at `top`. */
function arch<T extends Path>(path: T, half: number, spring: number, top: number): T {
  path.moveTo(-half, 0);
  path.lineTo(-half, spring);
  path.quadraticCurveTo(-half, top - (top - spring) * 0.35, 0, top);
  path.quadraticCurveTo(half, top - (top - spring) * 0.35, half, spring);
  path.lineTo(half, 0);
  path.lineTo(-half, 0);
  return path;
}

/** Where each ceremony stone belongs: up one pillar, over the arch, down the other. */
const VOUSSOIRS = (() => {
  const middle = new Path();
  middle.moveTo(-0.55, 0.12);
  middle.lineTo(-0.55, 0.95);
  middle.quadraticCurveTo(-0.55, 1.38, 0, 1.66);
  middle.quadraticCurveTo(0.55, 1.38, 0.55, 0.95);
  middle.lineTo(0.55, 0.12);
  const random = seeded(61);
  return Array.from({ length: STONES }, (_, i) => {
    const at = middle.getPointAt(i / (STONES - 1));
    const tangent = middle.getTangentAt(i / (STONES - 1));
    const angle = random() * Math.PI * 2;
    const far = 2.5 + random() * 3;
    return {
      x: at.x,
      y: at.y,
      turn: Math.atan2(tangent.y, tangent.x),
      from: [Math.cos(angle) * far, Math.abs(Math.sin(angle)) * far + 0.5, random() * 4],
      spin: (random() - 0.5) * 9,
      delay: Math.abs(i - (STONES - 1) / 2) / STONES,
    };
  });
})();

export function Stations({ layout, completed, uniforms, live }: WorldProps<SummitLayout>) {
  const arches = useRef<InstancedMesh>(null);
  const plinths = useRef<InstancedMesh>(null);
  const doors = useRef<InstancedMesh>(null);
  const banners = useRef<InstancedMesh>(null);
  const halos = useRef<InstancedMesh>(null);
  const steps = useRef<InstancedMesh>(null);
  const stones = useRef<InstancedMesh>(null);
  const ring = useRef<Mesh>(null);
  const ceremony = useRef({ station: -1 });
  const size = layout.gate;

  const frame = useDisposable(() => {
    const shape = arch(new Shape(), 0.68, 0.95, 1.86);
    shape.holes.push(arch(new Path(), 0.4, 0.9, 1.45));
    return new ExtrudeGeometry(shape, { depth: 0.36, bevelEnabled: true, bevelSize: 0.04, bevelThickness: 0.05, bevelSegments: 1, curveSegments: 6 }).translate(0, 0, -0.18);
  }, []);
  const doorway = useDisposable(() => {
    const opening = new ShapeGeometry(arch(new Shape(), 0.42, 0.9, 1.47), 8);
    // Brighter at the threshold, so a lit doorway reads as light within.
    const position = opening.getAttribute("position");
    const shades = Array.from({ length: position.count }, (_, i) => {
      const k = 1.15 - position.getY(i) * 0.3;
      return [k, k, k];
    }).flat();
    opening.setAttribute("color", new Float32BufferAttribute(shades, 3));
    return opening;
  }, []);
  const banner = useShader(
    () => ({
      uniforms: { uTime: uniforms.uTime },
      vertexShader: /* glsl */ `
        uniform float uTime;
        varying vec2 vUv;
        varying vec3 vColor;
        void main() {
          vUv = uv;
          vColor = instanceColor;
          vec3 p = position;
          p.x += sin(uTime * 1.6 + uv.y * 4.0 + instanceMatrix[3].x) * 0.16 * uv.y;
          gl_Position = projectionMatrix * modelViewMatrix * instanceMatrix * vec4(p, 1.0);
        }
      `,
      fragmentShader: /* glsl */ `
        uniform float uTime;
        varying vec2 vUv;
        varying vec3 vColor;
        void main() {
          float across = smoothstep(0.5, 0.0, abs(vUv.x - 0.5));
          float flow = 0.8 + 0.2 * sin(vUv.y * 16.0 - uTime * 3.0);
          gl_FragColor = vec4(vColor, across * pow(1.0 - vUv.y, 0.8) * flow);
        }
      `,
      transparent: true,
      depthWrite: false,
      blending: AdditiveBlending,
      side: DoubleSide,
    }),
    [uniforms],
  );

  /** `t` is the ceremony clock, or -1; `station` the gate being raised. */
  const apply = useCallback(
    (t: number, station: number) => {
      const all = [arches, plinths, doors, banners, halos, steps, stones].map((ref) => ref.current);
      if (all.some((mesh) => !mesh)) return;
      const [frames, plinth, door, flag, halo, step, stone] = all as InstancedMesh[];
      const running = t >= 0;
      layout.stations.forEach((p, i) => {
        const state = stationState(i, completed);
        const mine = running && i === station;
        const s = size * (mine ? 1.42 : SIZE[state]);
        const building = mine && t < 1.3;
        const fill = mine ? MathUtils.smoothstep(t, 1.35, 2.3) : 1;
        setInstance(frames, i, p.x, p.y, p.z, building ? 0 : s);
        setInstance(plinth, i, p.x, p.y - 0.06, p.z, s);
        setInstance(door, i, p.x, p.y, p.z, building ? 0 : [s, s * Math.max(0.01, fill), s]);
        const high = state === "next" && !mine ? 6.5 : 2.3 * fill;
        setInstance(flag, i, p.x, p.y + 1.7 * s + (high * s) / 2, p.z - 0.1, state === "dim" || building ? 0 : [s * 1.05, high * s, 1]);
        setInstance(halo, i, p.x, p.y + 0.8 * s, p.z - 0.4, state === "dim" || building ? 0 : s * (state === "next" ? 4.6 : 3.2) * fill);
        frames.setColorAt(i, colour.set(STONE[state]));
        plinth.setColorAt(i, colour.set(STONE[state]));
        door.setColorAt(i, colour.set(mine && t >= 1.35 ? DOOR.lit : DOOR[state]));
        flag.setColorAt(i, colour.set(BANNER[state]));
        halo.setColorAt(i, colour.set(HALO[state]));

        // Steps climbing from the gate before.
        for (let k = 0; k < STEPS; k++) {
          const f = (k + 1) / (STEPS + 1);
          const index = i * STEPS + k;
          lineAt(layout.line, i === 0 ? 0 : (i - 1 + f) / (STATIONS - 1), point);
          if (i === 0) point.x -= layout.side * (STEPS - k) * 0.75;
          // After ignition the light runs down, from the new gate to the last.
          const reached = running && i === station ? t > 2 + (1 - f) * 1.1 : i < completed;
          setInstance(step, index, point.x, point.y + (reached ? 0.14 : 0.04), point.z + 0.25, reached ? (running && i === station ? [1.6, 3, 1.6] : [1.15, 1.6, 1.15]) : 0.75);
          step.setColorAt(index, colour.set(reached ? (running && i === station ? "#ffffff" : "#ffdf8c") : "#6d699c"));
        }
      });

      // The last halo instance is the light that runs down those steps.
      const down = MathUtils.clamp((t - 2) / 1.1, 0, 1);
      lineAt(layout.line, Math.max(0, station - down) / (STATIONS - 1), point);
      if (station === 0) point.x -= layout.side * down * 2.4;
      setInstance(halo, STATIONS, point.x, point.y + 0.5, point.z + 0.5, running && down > 0 && down < 1 ? 3 * size : 0);
      halo.setColorAt(STATIONS, colour.set("#fff2c2"));

      const at = layout.stations[Math.max(0, station)];
      VOUSSOIRS.forEach((v, i) => {
        const k = MathUtils.clamp((t - v.delay * 0.55) / 0.75, 0, 1);
        const away = (1 - k) ** 3;
        const s = size * 1.42;
        setInstance(
          stone,
          i,
          at.x + (v.x + v.from[0] * away) * s,
          at.y + (v.y + v.from[1] * away) * s,
          at.z + v.from[2] * away,
          running && t < 1.3 ? s : 0,
          [away * v.spin, away * v.spin * 0.6, v.turn + away * v.spin],
        );
      });

      for (const mesh of all as InstancedMesh[]) {
        mesh.instanceMatrix.needsUpdate = true;
        if (mesh.instanceColor) mesh.instanceColor.needsUpdate = true;
      }
    },
    [layout, completed, size],
  );

  useLayoutEffect(() => {
    apply(live.current.ceremony, ceremony.current.station);
  }, [apply, live]);

  useFrame(() => {
    const t = live.current.ceremony;
    const state = ceremony.current;
    if (t >= 0) {
      // The first ceremony frame still has the count from before.
      if (state.station < 0) state.station = Math.min(completed, STATIONS - 1);
      apply(t, state.station);
    } else if (state.station >= 0) {
      state.station = -1;
      apply(-1, -1);
    }
    ring.current?.scale.setScalar(1 + 0.12 * Math.sin(uniforms.uTime.value * 3));
  });

  const next = layout.stations[Math.min(completed, STATIONS - 1)];

  return (
    <>
      <instancedMesh ref={arches} args={[undefined, undefined, STATIONS]} geometry={frame} frustumCulled={false}>
        <meshLambertMaterial emissive="#1d1834" />
      </instancedMesh>
      <instancedMesh ref={plinths} args={[undefined, undefined, STATIONS]} frustumCulled={false}>
        <boxGeometry args={[1.66, 0.22, 0.9]} />
        <meshLambertMaterial />
      </instancedMesh>
      <instancedMesh ref={doors} args={[undefined, undefined, STATIONS]} geometry={doorway} frustumCulled={false}>
        <meshBasicMaterial vertexColors />
      </instancedMesh>
      <instancedMesh ref={steps} args={[undefined, undefined, STATIONS * STEPS]} frustumCulled={false}>
        <boxGeometry args={[0.55, 0.1, 0.55]} />
        <meshBasicMaterial />
      </instancedMesh>
      <instancedMesh ref={halos} args={[undefined, undefined, STATIONS + 1]} frustumCulled={false} renderOrder={2}>
        <planeGeometry args={[1, 1]} />
        <GlowMaterial />
      </instancedMesh>
      <instancedMesh ref={banners} args={[undefined, undefined, STATIONS]} material={banner} frustumCulled={false} renderOrder={3}>
        <planeGeometry args={[1, 1, 1, 8]} />
      </instancedMesh>
      <instancedMesh ref={stones} args={[undefined, undefined, STONES]} frustumCulled={false}>
        <boxGeometry args={[0.3, 0.27, 0.4]} />
        <meshLambertMaterial color="#fff0cf" emissive="#7a5320" />
      </instancedMesh>
      {completed < STATIONS && (
        <group position={[next.x, next.y + 0.12, next.z]}>
          <mesh ref={ring} rotation-x={-Math.PI / 2 + 0.25}>
            <ringGeometry args={[1.35 * size, 1.56 * size, 40]} />
            <meshBasicMaterial color="#fff2bf" side={DoubleSide} />
          </mesh>
        </group>
      )}
    </>
  );
}
