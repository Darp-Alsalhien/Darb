import { useFrame } from "@react-three/fiber";
import { useMemo, useRef } from "react";
import { BufferGeometry, Color, Float32BufferAttribute, InstancedBufferAttribute, InstancedMesh, Vector3 } from "three";

import { STATIONS, type SharedUniforms, type WorldProps } from "../../engine/types";
import { IGNITE_AT } from "../../engine/three/Drama";
import { poke, useDisposable, useShader } from "../../engine/three/gpu";
import { seeded } from "../../engine/three/path";
import type { GardenLayout } from "./layout";

/** A pointed petal (or wing pair) as a flat quad with per-instance random numbers. */
function useFlakes(count: number, seed: number, wings = false) {
  return useDisposable(() => {
    // One wing outline (round fore wing, small hind wing), mirrored; or one petal.
    const wing = [[0.1, 0.5], [0.55, 0.95], [1, 0.8], [0.95, 0.3], [0.5, 0], [0.8, -0.35], [0.6, -0.75], [0.2, -0.6]];
    const shape = wings
      ? [-1, 1].flatMap((side) => wing.slice(1).flatMap(([x, z], i) => [0, 0, 0, wing[i][0] * side, 0, wing[i][1], x * side, 0, z]))
      : [0, 0, -1, 0.6, 0, 0, 0, 0, 0.7, 0, 0, -1, 0, 0, 0.7, -0.6, 0, 0];
    const quad = new BufferGeometry();
    quad.setAttribute("position", new Float32BufferAttribute(shape, 3));
    const random = seeded(seed);
    const data = new Float32Array(count * 4);
    for (let i = 0; i < data.length; i++) data[i] = random();
    quad.setAttribute("seed", new InstancedBufferAttribute(data, 4));
    return quad;
  }, [count, seed, wings]);
}

const SPIN = /* glsl */ `
vec3 spin(vec3 p, float a, float b) {
p = vec3(p.x, p.y * cos(a) - p.z * sin(a), p.y * sin(a) + p.z * cos(a));
return vec3(p.x * cos(b) - p.z * sin(b), p.y, p.x * sin(b) + p.z * cos(b));
}
`;

const flakeFragment = /* glsl */ `
varying vec3 vColour;
varying float vAlpha;
void main() {
gl_FragColor = vec4(vColour, vAlpha);
#include <colorspace_fragment>
}
`;

function flakeShader(uniforms: SharedUniforms, halfW: number, depth: number, middle: number, vertexShader: string) {
  return {
    uniforms: {
      uTime: uniforms.uTime,
      uGrowth: uniforms.uGrowth,
      uBox: { value: new Vector3(halfW, depth, middle) },
      uPink: { value: new Color("#ff86b8") },
      uWhite: { value: new Color("#fff4f8") },
      uGold: { value: new Color("#ffc93c") },
    },
    vertexShader: /* glsl */ `
attribute vec4 seed;
uniform float uTime, uGrowth;
uniform vec3 uBox, uPink, uWhite, uGold;
varying vec3 vColour;
varying float vAlpha;
${SPIN}
${vertexShader}
`,
    fragmentShader: flakeFragment,
    transparent: true,
    depthWrite: false,
    side: 2 as const,
  };
}

/** Falling petals from stage 3; at the finale they swirl over the whole garden. */
export function Petals({ layout, stage, uniforms, quality }: WorldProps<GardenLayout>) {
  const count = Math.round((stage < 3 ? 0 : stage < 6 ? 70 + stage * 20 : 800) * quality);
  const geometry = useFlakes(count, 77);
  const { halfW, zFront, zBack } = layout;
  const material = useShader(
    () => flakeShader(uniforms, halfW, zFront - zBack, (zFront + zBack) / 2, /* glsl */ `
void main() {
float fall = fract(seed.y - uTime * (0.035 + seed.w * 0.04));
vec3 drift = vec3((seed.x - 0.5) * uBox.x * 2.0 + sin(uTime * 0.6 + seed.z * 9.0) * 1.6, fall * 7.0 + 0.3, uBox.z + (seed.z - 0.5) * uBox.y);
float a = seed.x * 6.283 + uTime * (0.22 + 0.1 * seed.w);
float r = 0.35 + 0.65 * fract(seed.y * 7.0);
vec3 swirl = vec3(cos(a) * uBox.x * r, 2.2 + 5.0 * r * (0.5 + 0.5 * sin(a * 2.0 + uTime * 0.7 + seed.z)), uBox.z + sin(a) * uBox.y * 0.45 * r);
float great = smoothstep(5.2, 6.0, uGrowth) * step(seed.w, 0.72);
vec3 at = mix(drift, swirl, great);
vec3 p = spin(position * ((0.16 + seed.z * 0.12) * (1.0 + 0.7 * great)), uTime * (1.0 + seed.x * 2.0) + seed.w * 6.0, uTime + seed.y * 6.0);
vColour = seed.z < 0.5 ? uPink : seed.z < 0.85 ? uWhite : uGold;
vAlpha = smoothstep(2.3, 3.0, uGrowth) * (great > 0.5 ? 1.0 : smoothstep(0.0, 0.08, fall) * smoothstep(1.0, 0.9, fall));
gl_Position = projectionMatrix * modelViewMatrix * vec4(at + p, 1.0);
}
`),
    [uniforms, layout],
  );
  return <instancedMesh key={count} args={[geometry, material, count]} frustumCulled={false} renderOrder={5} />;
}

/** Butterflies of light, from stage 3. */
export function Butterflies({ layout, stage, uniforms, quality }: WorldProps<GardenLayout>) {
  const count = Math.round((stage < 3 ? 0 : (stage - 2) * 8) * quality);
  const geometry = useFlakes(count, 13, true);
  const { halfW, zFront, zBack } = layout;
  const material = useShader(
    () => flakeShader(uniforms, halfW, zFront - zBack, (zFront + zBack) / 2, /* glsl */ `
void main() {
float t = uTime * (0.18 + seed.w * 0.14) + seed.z * 40.0;
vec3 home = vec3((seed.x - 0.5) * uBox.x * 1.7, 2.4 + seed.w * 2.0, uBox.z + (seed.y - 0.5) * uBox.y * 0.85);
vec3 at = home + vec3(sin(t) * 3.0 + sin(t * 2.3), sin(t * 3.1) * 0.7, cos(t * 1.4) * 2.4);
float flap = sin(uTime * 11.0 + seed.z * 30.0) * 1.1;
vec3 p = position;
p.y += abs(p.x) * sin(flap);
p.x *= cos(flap);
p = spin(p * 0.6, 0.5, atan(cos(t * 1.4) * 2.0, cos(t)));
vColour = mix(seed.y < 0.33 ? uGold : seed.y < 0.66 ? uPink : vec3(0.55, 0.3, 1.0), vec3(1.0), 0.8 - 0.8 * min(1.0, length(position.xz) * 1.2));
vAlpha = smoothstep(2.3, 3.0, uGrowth);
gl_Position = projectionMatrix * modelViewMatrix * vec4(at + p, 1.0);
}
`),
    [uniforms, layout],
  );
  return <instancedMesh key={count} args={[geometry, material, count]} frustumCulled={false} renderOrder={5} />;
}

/** Petals bursting out of the bed that has just been lit. */
export function Burst({ layout, completed, uniforms, live }: WorldProps<GardenLayout>) {
  const COUNT = 170;
  const geometry = useFlakes(COUNT, 91);
  const ref = useRef<InstancedMesh>(null);
  const age = useMemo(() => ({ value: 9 }), []);
  const material = useShader(() => {
    const shader = flakeShader(uniforms, 0, 0, 0, /* glsl */ `
uniform float uAge;
void main() {
float a = seed.x * 6.283;
float out_ = (1.0 - exp(-uAge * 2.6)) * (1.4 + seed.y * 3.2);
vec3 at = vec3(cos(a) * out_, 1.8 + (seed.z - 0.25) * out_ * 1.3 - uAge * uAge * 0.42, sin(a) * out_);
vec3 p = spin(position * (0.2 + seed.w * 0.17), uAge * 6.0 * seed.y + seed.z * 6.0, uAge * 4.0 + a);
vColour = seed.w < 0.45 ? uPink : seed.w < 0.75 ? uWhite : uGold;
vAlpha = smoothstep(2.6, 1.6, uAge);
gl_Position = projectionMatrix * modelViewMatrix * vec4(at + p, 1.0);
}
`);
    return { ...shader, uniforms: { ...shader.uniforms, uAge: age } };
  }, [uniforms]);
  const station = layout.stations[Math.min(STATIONS - 1, Math.max(0, completed - 1))];
  useFrame(() => {
    const t = live.current ? live.current.ceremony - IGNITE_AT : -1;
    if (ref.current) ref.current.visible = t >= 0 && t < 2.6;
    poke(age, Math.max(0, t));
  });
  return (
    <instancedMesh ref={ref} args={[geometry, material, COUNT]} position={station} visible={false} frustumCulled={false} renderOrder={6} />
  );
}
