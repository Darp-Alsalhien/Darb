import { useLayoutEffect, useRef } from "react";
import { AdditiveBlending, Color, InstancedMesh } from "three";

import { STATIONS, stationState, type SharedUniforms, type WorldProps } from "../../engine/types";
import { GlowMaterial, setInstance, useShader } from "../../engine/three/gpu";
import type { ValleyLayout } from "./layout";

const BODY = { lit: "#ffe08a", next: "#d9b444", dim: "#2f5d68" };
const CAP = { lit: "#c4911f", next: "#fff0b8", dim: "#7fa3ad" };
const HALO = { lit: "#f5ae2e", next: "#ffd978", dim: "#000000" };
const POOL = { lit: "#a06a14", next: "#d0a030", dim: "#000000" };
const colour = new Color();

/** Glow that breathes like a flame; also used flat for the light on the ground. */
function FlickerMaterial({ uniforms, billboard }: { uniforms: SharedUniforms; billboard: boolean }) {
  const material = useShader(
    () => ({
      uniforms: { uTime: uniforms.uTime, billboard: { value: billboard ? 1 : 0 } },
      vertexShader: /* glsl */ `
        uniform float uTime, billboard;
        varying vec2 vUv;
        varying vec3 vColor;
        void main() {
          vUv = uv;
          float phase = instanceMatrix[3].x * 3.1 + instanceMatrix[3].z * 5.7;
          float flicker = 0.9 + 0.07 * sin(uTime * 9.0 + phase) + 0.05 * sin(uTime * 23.0 + phase * 2.0);
          vColor = instanceColor * flicker;
          if (billboard > 0.5) {
            vec4 centre = modelViewMatrix * instanceMatrix * vec4(0.0, 0.0, 0.0, 1.0);
            centre.xy += position.xy * length(instanceMatrix[0].xyz) * flicker;
            gl_Position = projectionMatrix * centre;
          } else {
            gl_Position = projectionMatrix * modelViewMatrix * instanceMatrix * vec4(position * flicker, 1.0);
          }
        }
      `,
      fragmentShader: /* glsl */ `
        varying vec2 vUv;
        varying vec3 vColor;
        void main() {
          float d = length(vUv - 0.5) * 2.0;
          gl_FragColor = vec4(vColor, pow(max(1.0 - d, 0.0), 2.0));
          #include <colorspace_fragment>
        }
      `,
      transparent: true,
      depthWrite: false,
      blending: AdditiveBlending,
    }),
    [uniforms, billboard],
  );
  return <primitive object={material} attach="material" />;
}

/** The flame itself: a dancing teardrop in front of the glass. */
function FlameMaterial({ uniforms }: { uniforms: SharedUniforms }) {
  const material = useShader(
    () => ({
      uniforms: { uTime: uniforms.uTime },
      vertexShader: /* glsl */ `
        varying vec2 vUv;
        varying float vPhase;
        void main() {
          vUv = uv;
          vPhase = instanceMatrix[3].x * 2.3 + instanceMatrix[3].z * 4.1;
          vec4 centre = modelViewMatrix * instanceMatrix * vec4(0.0, 0.0, 0.0, 1.0);
          centre.xy += position.xy * vec2(length(instanceMatrix[0].xyz), length(instanceMatrix[1].xyz));
          centre.z += 0.7;
          gl_Position = projectionMatrix * centre;
        }
      `,
      fragmentShader: /* glsl */ `
        uniform float uTime;
        varying vec2 vUv;
        varying float vPhase;
        void main() {
          vec2 p = vUv - vec2(0.5, 0.32);
          p.x += sin(uTime * 8.0 + vPhase + p.y * 7.0) * 0.09 * max(p.y + 0.15, 0.0);
          p.y *= p.y > 0.0 ? 0.55 + 0.1 * sin(uTime * 13.0 + vPhase) : 1.5;
          float d = length(p * vec2(1.6, 1.0)) * 3.2;
          float body = smoothstep(1.0, 0.25, d);
          vec3 c = mix(vec3(1.0, 0.45, 0.08), vec3(1.0, 0.97, 0.8), smoothstep(0.7, 0.15, d));
          gl_FragColor = vec4(c, body);
          #include <colorspace_fragment>
        }
      `,
      transparent: true,
      depthWrite: false,
    }),
    [uniforms],
  );
  return <primitive object={material} attach="material" />;
}

export function Stations({ layout, completed, uniforms }: WorldProps<ValleyLayout>) {
  const posts = useRef<InstancedMesh>(null);
  const bodies = useRef<InstancedMesh>(null);
  const caps = useRef<InstancedMesh>(null);
  const flames = useRef<InstancedMesh>(null);
  const halos = useRef<InstancedMesh>(null);
  const pools = useRef<InstancedMesh>(null);
  const beam = useRef<InstancedMesh>(null);

  useLayoutEffect(() => {
    const all = [posts, bodies, caps, flames, halos, pools].map((ref) => ref.current);
    const [post, body, cap, flame, halo, pool] = all as InstancedMesh[];
    const s = layout.lanternScale;
    layout.stations.forEach((p, i) => {
      const state = stationState(i, completed);
      const size = s * (state === "next" ? 1.3 : 1);
      const middle = p.y + 0.66 * s + 0.42 * size;
      setInstance(post, i, p.x, p.y + 0.35 * s, p.z, s);
      setInstance(body, i, p.x, middle, p.z, size);
      setInstance(cap, i, p.x, p.y + 0.66 * s + 1.01 * size, p.z, size);
      setInstance(flame, i, p.x, middle, p.z, state === "dim" ? 0 : [size * 0.75, size * 1.05, 1]);
      setInstance(halo, i, p.x, middle, p.z, state === "dim" ? 0 : (state === "next" ? 3.6 : 2.5) * size);
      setInstance(pool, i, p.x, p.y + 0.11, p.z, state === "dim" ? 0 : 3.3 * s, [-Math.PI / 2, 0, 0]);
      body.setColorAt(i, colour.set(BODY[state]));
      cap.setColorAt(i, colour.set(CAP[state]));
      halo.setColorAt(i, colour.set(HALO[state]));
      pool.setColorAt(i, colour.set(POOL[state]));
    });
    for (const mesh of all as InstancedMesh[]) {
      mesh.instanceMatrix.needsUpdate = true;
      if (mesh.instanceColor) mesh.instanceColor.needsUpdate = true;
      mesh.computeBoundingSphere();
    }
    // The one strong focal point: a shaft of light over the next lantern.
    const shaft = beam.current as InstancedMesh;
    const next = layout.stations[Math.min(completed, STATIONS - 1)];
    const tall = completed >= STATIONS ? 0 : 1;
    setInstance(shaft, 0, next.x, next.y + 4.2 * s, next.z, [1.5 * s * tall, 11 * s * tall, 1]);
    shaft.setColorAt(0, colour.set("#ffe7a0"));
    shaft.instanceMatrix.needsUpdate = true;
    if (shaft.instanceColor) shaft.instanceColor.needsUpdate = true;
  }, [layout, completed]);

  const s = layout.lanternScale;
  const next = layout.stations[Math.min(completed, STATIONS - 1)];

  return (
    <>
      <instancedMesh ref={posts} args={[undefined, undefined, STATIONS]}>
        <cylinderGeometry args={[0.07, 0.13, 0.7, 6]} />
        <meshLambertMaterial color="#b8952b" />
      </instancedMesh>
      <instancedMesh ref={bodies} args={[undefined, undefined, STATIONS]}>
        <cylinderGeometry args={[0.36, 0.25, 0.84, 6]} />
        <meshBasicMaterial />
      </instancedMesh>
      <instancedMesh ref={caps} args={[undefined, undefined, STATIONS]}>
        <coneGeometry args={[0.42, 0.36, 6]} />
        <meshBasicMaterial />
      </instancedMesh>
      <instancedMesh ref={pools} args={[undefined, undefined, STATIONS]} renderOrder={1} frustumCulled={false}>
        <planeGeometry args={[1, 1]} />
        <FlickerMaterial uniforms={uniforms} billboard={false} />
      </instancedMesh>
      <instancedMesh ref={halos} args={[undefined, undefined, STATIONS]} renderOrder={2} frustumCulled={false}>
        <planeGeometry args={[1, 1]} />
        <FlickerMaterial uniforms={uniforms} billboard />
      </instancedMesh>
      <instancedMesh ref={flames} args={[undefined, undefined, STATIONS]} renderOrder={3} frustumCulled={false}>
        <planeGeometry args={[1, 1]} />
        <FlameMaterial uniforms={uniforms} />
      </instancedMesh>
      <instancedMesh ref={beam} args={[undefined, undefined, 1]} renderOrder={2} frustumCulled={false}>
        <planeGeometry args={[1, 1]} />
        <GlowMaterial />
      </instancedMesh>
      {completed < STATIONS && (
        <mesh position={[next.x, next.y + 0.14, next.z]} rotation-x={-Math.PI / 2}>
          <ringGeometry args={[0.72 * s, 0.9 * s, 32]} />
          <meshBasicMaterial color="#fff0b8" />
        </mesh>
      )}
    </>
  );
}
