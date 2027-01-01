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
  OctahedronGeometry,
  Points,
} from "three";

import { STATIONS, stationState, type WorldProps } from "../../engine/types";
import { IGNITE_AT } from "../../engine/three/Drama";
import { poke, setInstance, useDisposable, useShader } from "../../engine/three/gpu";
import { seeded } from "../../engine/three/path";
import { useFacets } from "./facets";
import { LIFT, type StarsLayout } from "./layout";

type Props = WorldProps<StarsLayout>;

const colour = new Color();
const HALO = { lit: "#ffaa2e", next: "#8fdcff", dim: "#2b5f96" };

/** A faceted eight-pointed star: two shallow pyramids over the same outline. */
function starGeometry() {
  const rim = Array.from({ length: 16 }, (_, i) => {
    const a = (i / 16) * Math.PI * 2 + Math.PI / 2;
    const r = i % 2 ? 0.47 : i % 4 ? 0.82 : 1;
    return [Math.cos(a) * r, Math.sin(a) * r, 0];
  });
  const position: number[] = [];
  rim.forEach((p, i) => {
    const q = rim[(i + 1) % rim.length];
    position.push(0, 0, 0.34, ...p, ...q);
    position.push(0, 0, -0.34, ...q, ...p);
  });
  const geometry = new BufferGeometry();
  geometry.setAttribute("position", new Float32BufferAttribute(position, 3));
  geometry.computeVertexNormals();
  return geometry;
}

/** The constellation lines: gold where walked, a faint dotted trace ahead. */
function Lines({ layout, completed, uniforms, live }: Props) {
  const box = useMemo(() => ({ done: { value: completed }, shoot: { value: 2 }, from: { value: -1 } }), []); // eslint-disable-line react-hooks/exhaustive-deps
  const geometry = useDisposable(() => {
    const position: number[] = [];
    const data: number[] = [];
    const index: number[] = [];
    const width = 0.17 * layout.size;
    for (let i = 0; i < STATIONS - 1; i++) {
      const a = layout.stations[i];
      const b = layout.stations[i + 1];
      const length = Math.hypot(b.x - a.x, b.y - a.y);
      const nx = (-(b.y - a.y) / length) * width;
      const ny = ((b.x - a.x) / length) * width;
      // Stop short of the stars at both ends.
      const gap = Math.min(0.34, (0.72 * layout.size) / length);
      for (const u of [gap, 1 - gap]) {
        for (const across of [-1, 1]) {
          position.push(
            MathUtils.lerp(a.x, b.x, u) + nx * across,
            MathUtils.lerp(a.y, b.y, u) + LIFT + ny * across,
            MathUtils.lerp(a.z, b.z, u) - 0.1,
          );
          data.push(i, u, across);
        }
      }
      const v = i * 4;
      index.push(v, v + 2, v + 1, v + 1, v + 2, v + 3);
    }
    const lines = new BufferGeometry();
    lines.setAttribute("position", new Float32BufferAttribute(position, 3));
    lines.setAttribute("data", new Float32BufferAttribute(data, 3));
    lines.setIndex(index);
    return lines;
  }, [layout]);
  const material = useShader(
    () => ({
      uniforms: { uTime: uniforms.uTime, uGrowth: uniforms.uGrowth, uDone: box.done, uShoot: box.shoot, uFrom: box.from },
      vertexShader: /* glsl */ `
        attribute vec3 data;
        varying vec3 vData;
        void main() { vData = data; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }
      `,
      fragmentShader: /* glsl */ `
        uniform float uTime, uGrowth, uDone, uShoot, uFrom;
        varying vec3 vData;
        void main() {
          float seg = floor(vData.x + 0.5), u = vData.y, x = vData.z;
          float walked = step(seg + 1.5, uDone);
          float leading = step(abs(seg + 1.0 - uDone), 0.5) * step(0.5, uDone);
          float core = exp(-x * x * 22.0);
          float glow = 1.0 - abs(x);
          float flow = pow(0.5 + 0.5 * sin((seg + u) * 5.0 - uTime * 3.0), 6.0);
          vec3 c = vec3(0.55, 0.68, 1.0);
          float a = core * smoothstep(0.55, 0.3, abs(fract(u * 5.0) - 0.5) * 2.0) * 0.8;
          // The step to take next is beckoned along.
          a = mix(a, core * (0.3 + 0.7 * flow) + glow * glow * flow * 0.25, leading);
          c = mix(c, vec3(0.75, 0.93, 1.0), leading);
          a = mix(a, core + glow * glow * (0.34 + 0.2 * flow), walked);
          c = mix(c, mix(vec3(1.0, 0.68, 0.24), vec3(1.0, 0.95, 0.75), core * 0.7 + flow * 0.3), walked);
          float finale = smoothstep(5.5, 6.0, uGrowth) * pow(0.5 + 0.5 * sin((seg + u) * 0.42 - uTime * 2.4), 8.0);
          c = mix(c, vec3(1.0), finale * 0.7);
          a += finale * glow * 0.45;
          // After ignition a line of light shoots back to the previous star.
          if (abs(seg - uFrom) < 0.5 && uShoot < 1.8) {
            float head = 1.0 - uShoot;
            float tail = step(head, u) * (1.0 - smoothstep(0.8, 1.8, uShoot));
            float tip = exp(-pow((u - head) * 6.0, 2.0)) * step(uShoot, 1.0);
            a = max(a, tail * (core + glow * 0.5)) + tip * glow * 1.6;
            c = mix(c, vec3(1.0, 0.98, 0.9), max(tail, tip));
          }
          gl_FragColor = vec4(c, a);
        }
      `,
      transparent: true,
      depthWrite: false,
      blending: AdditiveBlending,
      side: DoubleSide,
    }),
    [uniforms],
  );
  useFrame(() => {
    const age = live.current.ceremony - IGNITE_AT;
    const running = live.current.ceremony >= 0 && age >= 0;
    poke(box.done, completed);
    poke(box.from, completed - 2);
    poke(box.shoot, running ? age / 0.55 : 2);
  });
  return <mesh geometry={geometry} material={material} frustumCulled={false} renderOrder={1} />;
}

const DUST = 220;

/** Ceremony: star dust spiralling in to the crystal before it opens. */
function Dust({ layout, completed, uniforms, live }: Props) {
  const ref = useRef<Points>(null);
  const age = useMemo(() => ({ value: 0 }), []);
  const geometry = useDisposable(() => {
    const random = seeded(77);
    const position: number[] = [];
    for (let i = 0; i < DUST; i++) position.push(random() * 6.283, 2 + random() * 4.5, random());
    const points = new BufferGeometry();
    points.setAttribute("position", new Float32BufferAttribute(position, 3));
    return points;
  }, []);
  const material = useShader(
    () => ({
      uniforms: { uAge: age, uPixel: uniforms.uPixel },
      vertexShader: /* glsl */ `
        uniform float uAge, uPixel;
        varying float vLife, vHue;
        void main() {
          float t = clamp((uAge - position.z * 0.45) / (${IGNITE_AT.toFixed(2)} - position.z * 0.45), 0.0, 1.0);
          float r = position.y * pow(1.0 - t, 1.4);
          float a = position.x + t * t * 7.0;
          vec3 p = vec3(cos(a) * r, sin(a) * r, sin(a * 2.0 + position.z * 6.0) * r * 0.25 + 0.5);
          vLife = smoothstep(0.0, 0.15, t) * (1.0 - smoothstep(0.92, 1.0, t));
          vHue = position.z;
          gl_Position = projectionMatrix * modelViewMatrix * vec4(p, 1.0);
          gl_PointSize = (3.0 + 6.0 * position.z) * uPixel;
        }
      `,
      fragmentShader: /* glsl */ `
        varying float vLife, vHue;
        void main() {
          float d = length(gl_PointCoord - 0.5) * 2.0;
          vec3 c = mix(vec3(1.0, 0.82, 0.45), vec3(0.65, 0.88, 1.0), step(0.6, vHue));
          gl_FragColor = vec4(c, smoothstep(1.0, 0.0, d) * vLife);
        }
      `,
      transparent: true,
      depthWrite: false,
      blending: AdditiveBlending,
    }),
    [uniforms],
  );
  useFrame(() => {
    const points = ref.current;
    if (!points) return;
    const t = live.current.ceremony;
    points.visible = t >= 0 && t < IGNITE_AT;
    if (!points.visible) return;
    const at = layout.stations[Math.min(completed, STATIONS - 1)];
    points.position.set(at.x, at.y + LIFT, at.z);
    poke(age, t);
  });
  return <points ref={ref} geometry={geometry} material={material} frustumCulled={false} renderOrder={4} />;
}

export function Stations(props: Props) {
  const { layout, completed, uniforms, live } = props;
  const stars = useRef<InstancedMesh>(null);
  const crystals = useRef<InstancedMesh>(null);
  const halos = useRef<InstancedMesh>(null);
  const marker = useRef<Group>(null);
  const star = useDisposable(starGeometry, []);
  const crystal = useDisposable(() => new OctahedronGeometry(1, 0), []);
  const facets = useFacets(uniforms, true);
  const halo = useShader(
    () => ({
      uniforms: { uTime: uniforms.uTime },
      vertexShader: /* glsl */ `
        uniform float uTime;
        varying vec2 vP;
        varying vec3 vColor;
        void main() {
          vP = position.xy * 2.0;
          vColor = instanceColor * (0.9 + 0.1 * sin(uTime * 2.0 + float(gl_InstanceID) * 1.7));
          vec4 centre = modelViewMatrix * instanceMatrix * vec4(0.0, 0.0, 0.0, 1.0);
          centre.xy += position.xy * length(instanceMatrix[0].xyz);
          centre.z -= 0.5;
          gl_Position = projectionMatrix * centre;
        }
      `,
      fragmentShader: /* glsl */ `
        varying vec2 vP;
        varying vec3 vColor;
        void main() {
          float fade = max(1.0 - length(vP), 0.0);
          float ray = exp(-abs(vP.x * vP.y) * 90.0) * fade;
          gl_FragColor = vec4(vColor, pow(fade, 1.9) * 0.9 + ray * 0.7);
        }
      `,
      transparent: true,
      depthWrite: false,
      blending: AdditiveBlending,
    }),
    [uniforms],
  );
  // The station the running ceremony has just opened.
  const opened = useRef({ last: completed, index: -1 });

  useLayoutEffect(() => {
    const o = opened.current;
    if (completed === o.last + 1 && live.current.ceremony >= 0) o.index = completed - 1;
    o.last = completed;
    layout.stations.forEach((_, i) => {
      const state = stationState(i, completed);
      stars.current?.setColorAt(i, colour.set("#ffc650"));
      crystals.current?.setColorAt(i, colour.set(state === "next" ? "#d2f3ff" : "#74b6e8"));
      halos.current?.setColorAt(i, colour.set(HALO[state]));
    });
    for (const mesh of [stars.current, crystals.current, halos.current]) {
      if (mesh?.instanceColor) mesh.instanceColor.needsUpdate = true;
    }
  }, [layout, completed, live]);

  useFrame(() => {
    const a = stars.current;
    const b = crystals.current;
    const c = halos.current;
    if (!a || !b || !c) return;
    const t = uniforms.uTime.value;
    const age = live.current.ceremony < 0 ? -1 : live.current.ceremony - IGNITE_AT;
    const s = layout.size;
    layout.stations.forEach((p, i) => {
      const state = stationState(i, completed);
      const x = p.x;
      const y = p.y + LIFT + Math.sin(t * 0.8 + i * 0.9) * 0.06;
      let open = state === "lit" ? 1 : 0;
      let turn = 0;
      let flare = 1;
      if (i === opened.current.index && age >= 0) {
        // Unfold: spin up from nothing and overshoot a little.
        const k = Math.min(1, age / 0.9);
        open = 1 + 2.4 * (k - 1) ** 3 + 1.4 * (k - 1) ** 2;
        turn = (1 - k) ** 2 * 4;
        flare = 1 + Math.max(0, 1 - age / 1.6) * 1.2;
      }
      const spin = Math.sin(t * 0.5 + i * 1.3);
      setInstance(a, i, x, y, p.z, 0.88 * s * open * flare ** 0.4, [spin * 0.22, Math.cos(t * 0.6 + i) * 0.4 + turn, turn * 0.6 + spin * 0.06]);
      // Unlit: a small shard. Next: a taller one that stirs before it opens.
      const shard = state === "lit" ? 0 : state === "next" ? 1.35 * (1 + 0.07 * Math.sin(t * 3)) : 1;
      setInstance(b, i, x, y, p.z, [0.45 * s * shard, 0.76 * s * shard, 0.45 * s * shard], [
        0.25,
        t * (state === "next" ? 1.1 : 0.35) + i,
        state === "next" ? 0 : Math.sin(i * 2.7) * 0.5,
      ]);
      setInstance(c, i, x, y, p.z, s * flare * (state === "lit" ? 3.7 : state === "next" ? 4.6 + 0.35 * Math.sin(t * 3) : 2.1));
    });
    a.instanceMatrix.needsUpdate = true;
    b.instanceMatrix.needsUpdate = true;
    c.instanceMatrix.needsUpdate = true;

    const m = marker.current;
    if (m) {
      const at = layout.stations[Math.min(completed, STATIONS - 1)];
      m.visible = completed < STATIONS && (live.current.ceremony < 0 || age < 0);
      m.position.set(at.x, at.y + LIFT, at.z);
      m.scale.setScalar(s * (1 + 0.05 * Math.sin(t * 3)));
      m.children[0].rotation.z = t * 0.35;
      m.children[1].rotation.z = t * 0.35 + Math.PI / 4;
    }
  });

  return (
    <>
      <Lines {...props} />
      <instancedMesh ref={halos} args={[undefined, undefined, STATIONS]} material={halo} frustumCulled={false} renderOrder={2}>
        <planeGeometry args={[1, 1]} />
      </instancedMesh>
      <instancedMesh ref={stars} args={[star, facets, STATIONS]} frustumCulled={false} />
      <instancedMesh ref={crystals} args={[crystal, facets, STATIONS]} frustumCulled={false} />
      {/* Two turning squares, an eight-pointed frame around the next station. */}
      <group ref={marker}>
        {[0, 1].map((i) => (
          <mesh key={i} renderOrder={3}>
            <ringGeometry args={[1.12, 1.22, 4]} />
            <meshBasicMaterial color="#e8fbff" side={DoubleSide} />
          </mesh>
        ))}
      </group>
      <Dust {...props} />
    </>
  );
}
