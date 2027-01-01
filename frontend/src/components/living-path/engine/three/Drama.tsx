import { useFrame } from "@react-three/fiber";
import { useLayoutEffect, useMemo, useRef, type RefObject } from "react";
import {
  AdditiveBlending,
  BufferGeometry,
  Color,
  DoubleSide,
  Float32BufferAttribute,
  Group,
  InstancedMesh,
  MeshBasicMaterial,
  Vector3,
} from "three";

import { STATIONS, type CeremonyStyle, type Live, type PathLayout, type SharedUniforms } from "../types";
import { GlowMaterial, poke, setInstance, useDisposable, useShader } from "./gpu";
import { lineAt, seeded } from "./path";

/** Ceremony timeline in seconds. */
export const IGNITE_AT = 1.35;
export const CEREMONY_SECONDS = 4;

const point = new Vector3();
const colour = new Color();

type Common = {
  layout: PathLayout;
  uniforms: SharedUniforms;
  live: RefObject<Live>;
  accent: string;
  lift: number;
};

/** A comet of light running from the previous station to the new one. */
function Energy({ layout, live, accent, lift, station, strength }: Common & { station: number; strength: number }) {
  const ref = useRef<InstancedMesh>(null);
  const COUNT = 36;
  useLayoutEffect(() => {
    const mesh = ref.current;
    if (!mesh) return;
    for (let i = 0; i < COUNT; i++) {
      mesh.setColorAt(i, colour.set(i < 3 ? "#fffbe8" : accent).multiplyScalar(strength));
      setInstance(mesh, i, 0, 0, 0, 0);
    }
  }, [accent, strength]);
  useFrame(() => {
    const mesh = ref.current;
    if (!mesh) return;
    const t = live.current.ceremony;
    mesh.visible = t >= 0 && t < IGNITE_AT + 0.4;
    if (!mesh.visible) return;
    const from = Math.max(0, station - 1) / (STATIONS - 1);
    const to = station / (STATIONS - 1);
    const run = Math.min(1, t / IGNITE_AT);
    const head = run * run * (3 - 2 * run);
    const size = lift * 2.6;
    for (let i = 0; i < COUNT; i++) {
      const lag = head - (i / COUNT) * 0.9;
      lineAt(layout.line, from + (to - from) * Math.max(0, lag), point);
      const fade = lag < 0 ? 0 : (1 - i / COUNT) * (1 - Math.max(0, t - IGNITE_AT) / 0.4);
      const wobble = Math.sin(i * 1.7 + t * 14) * 0.12 * (i / COUNT);
      setInstance(mesh, i, point.x + wobble, point.y + lift * 0.7 + wobble, point.z, size * fade);
    }
    mesh.instanceMatrix.needsUpdate = true;
  });
  return (
    <instancedMesh ref={ref} args={[undefined, undefined, COUNT]} frustumCulled={false} renderOrder={5}>
      <planeGeometry args={[1, 1]} />
      <GlowMaterial />
    </instancedMesh>
  );
}

/** Ignition: rings on the ground, a flash, a pillar of light and sparks. */
function Shockwave({
  layout, uniforms, live, accent, lift, station, strength, withRings,
}: Common & { station: number; strength: number; withRings: boolean }) {
  const group = useRef<Group>(null);
  const rings = useRef<InstancedMesh>(null);
  const flash = useRef<InstancedMesh>(null);
  const at = layout.stations[station];
  const age = useMemo(() => ({ value: 0 }), []);

  const sparks = useDisposable(() => {
    const random = seeded(23);
    const positions: number[] = [];
    const velocity: number[] = [];
    for (let i = 0; i < 220; i++) {
      const angle = random() * Math.PI * 2;
      const out = 0.25 + random() * 0.9;
      positions.push(0, 0, 0);
      velocity.push(Math.cos(angle) * out, 0.3 + random() * 1.5, Math.sin(angle) * out);
    }
    const geometry = new BufferGeometry();
    geometry.setAttribute("position", new Float32BufferAttribute(positions, 3));
    geometry.setAttribute("velocity", new Float32BufferAttribute(velocity, 3));
    return geometry;
  }, []);

  const material = useShader(
    () => ({
      uniforms: { uAge: age, uPixel: uniforms.uPixel, uReach: { value: lift * 4 }, uColour: { value: new Color(accent) }, uStrength: { value: strength } },
      vertexShader: /* glsl */ `
        attribute vec3 velocity;
        uniform float uAge, uPixel, uReach;
        varying float vLife;
        void main() {
          float t = uAge;
          float travel = (1.0 - exp(-t * 2.2));
          vec3 p = velocity * travel * uReach;
          p.y -= t * t * uReach * 0.18;
          vLife = clamp(1.0 - t / 2.3, 0.0, 1.0);
          gl_Position = projectionMatrix * modelViewMatrix * vec4(p, 1.0);
          gl_PointSize = (4.0 + 9.0 * vLife) * uPixel;
        }
      `,
      fragmentShader: /* glsl */ `
        uniform vec3 uColour;
        uniform float uStrength;
        varying float vLife;
        void main() {
          float d = length(gl_PointCoord - 0.5) * 2.0;
          gl_FragColor = vec4(mix(uColour, vec3(1.0), 0.35), smoothstep(1.0, 0.0, d) * vLife * uStrength);
          #include <colorspace_fragment>
        }
      `,
      transparent: true,
      depthWrite: false,
      blending: AdditiveBlending,
    }),
    [accent, lift, strength],
  );

  const ringMaterial = useDisposable(
    () => new MeshBasicMaterial({ transparent: true, blending: AdditiveBlending, depthWrite: false, side: DoubleSide }),
    [],
  );

  useLayoutEffect(() => {
    flash.current?.setColorAt(0, colour.set("#fff3c4").multiplyScalar(strength));
    flash.current?.setColorAt(1, colour.set(accent).multiplyScalar(strength));
    for (let i = 0; i < 3; i++) rings.current?.setColorAt(i, colour.set(accent));
  }, [accent, strength]);

  useFrame(() => {
    const t = live.current.ceremony - IGNITE_AT;
    if (!group.current || !flash.current) return;
    group.current.visible = t >= 0;
    if (t < 0) return;
    poke(age, t);
    for (let i = 0; rings.current && i < 3; i++) {
      const local = Math.max(0, t - i * 0.22) / 1.4;
      const radius = local >= 1 ? 0 : lift * (0.5 + 7 * (1 - (1 - local) ** 3));
      setInstance(rings.current, i, 0, 0.15, 0, radius, [-Math.PI / 2, 0, 0]);
      rings.current.setColorAt(i, colour.set(accent).multiplyScalar(Math.max(0, 1 - local) * strength));
    }
    if (rings.current) {
      rings.current.instanceMatrix.needsUpdate = true;
      if (rings.current.instanceColor) rings.current.instanceColor.needsUpdate = true;
    }
    const burst = Math.max(0, 1 - t / 1.1);
    setInstance(flash.current, 0, 0, lift, 0, lift * 9 * burst);
    const pillar = Math.max(0, Math.min(1, t * 5) - Math.max(0, t - 1.4) / 1.2);
    setInstance(flash.current, 1, 0, lift * 4.5, 0, [lift * 1.9 * pillar, lift * 13, 1]);
    flash.current.instanceMatrix.needsUpdate = true;
  });

  return (
    <group ref={group} position={at}>
      {withRings && (
        <instancedMesh ref={rings} args={[undefined, undefined, 3]} material={ringMaterial} frustumCulled={false}>
          <ringGeometry args={[0.93, 1, 48]} />
        </instancedMesh>
      )}
      <instancedMesh ref={flash} args={[undefined, undefined, 2]} frustumCulled={false} renderOrder={6}>
        <planeGeometry args={[1, 1]} />
        <GlowMaterial />
      </instancedMesh>
      <points geometry={sparks} material={material} position-y={lift} frustumCulled={false} />
    </group>
  );
}

const TRAIL = [0, 8, 14, 22, 32, 44];

/** Streak spirit: an orb of light with a trail circling the current station. */
function Spirit({ layout, uniforms, accent, lift, station, tier }: Common & { station: number; tier: number }) {
  const ref = useRef<InstancedMesh>(null);
  const count = TRAIL[tier] + 1;
  useLayoutEffect(() => {
    const mesh = ref.current;
    if (!mesh) return;
    const tint = new Color(accent).lerp(new Color("#9ff0e0"), 0.45);
    const strength = 0.45 + tier * 0.11;
    mesh.setColorAt(0, colour.set("#ffffff").multiplyScalar(strength));
    for (let i = 1; i < count; i++) {
      mesh.setColorAt(i, colour.copy(tint).multiplyScalar(strength * (1 - (i / count) * 0.7)));
    }
    if (mesh.instanceColor) mesh.instanceColor.needsUpdate = true;
  }, [accent, tier, count]);
  useFrame(() => {
    const mesh = ref.current;
    if (!mesh) return;
    const at = layout.stations[station];
    const radius = lift * 1.25;
    for (let i = 0; i < count; i++) {
      const t = uniforms.uTime.value * 1.7 - i * 0.075;
      const size = i === 0 ? lift * (0.9 + tier * 0.12) : lift * (0.55 + tier * 0.05) * (1 - i / count);
      setInstance(
        mesh,
        i,
        at.x + Math.cos(t) * radius,
        at.y + lift * (1.3 + 0.55 * Math.sin(t * 1.9)),
        at.z + Math.sin(t) * radius * 0.8,
        size,
      );
    }
    mesh.instanceMatrix.needsUpdate = true;
  });
  return (
    <instancedMesh key={count} ref={ref} args={[undefined, undefined, count]} frustumCulled={false} renderOrder={4}>
      <planeGeometry args={[1, 1]} />
      <GlowMaterial />
    </instancedMesh>
  );
}

type DramaProps = Common & { completed: number; target: number; tier: number; ceremony?: CeremonyStyle };

export function Drama({ completed, target, tier, ceremony, ...common }: DramaProps) {
  const strength = ceremony?.strength ?? 1;
  return (
    <>
      {tier > 0 && <Spirit {...common} station={Math.min(completed, STATIONS - 1)} tier={tier} />}
      {target >= 0 && (
        <>
          <Energy {...common} station={target} strength={strength} />
          <Shockwave {...common} station={target} strength={strength} withRings={ceremony?.rings ?? true} />
        </>
      )}
    </>
  );
}
