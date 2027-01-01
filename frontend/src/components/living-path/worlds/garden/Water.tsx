import { useFrame } from "@react-three/fiber";
import { useMemo } from "react";
import { BufferGeometry, Float32BufferAttribute, Vector3 } from "three";

import { STATIONS, type WorldProps } from "../../engine/types";
import { IGNITE_AT } from "../../engine/three/Drama";
import { NOISE, poke, useDisposable, useShader } from "../../engine/three/gpu";
import { seeded } from "../../engine/three/path";
import type { GardenLayout } from "./layout";
import { LIGHT } from "./material";

type Props = WorldProps<GardenLayout>;

/** Cross-section of the channel: offset from the middle and height. */
const SECTION: [number, number][] = [
  [-1, 0.02], [-0.97, 0.24], [-0.68, 0.24], [-0.66, 0.1], [0.66, 0.1], [0.68, 0.24], [0.97, 0.24], [1, 0.02],
];

/** The path: a tiled channel. Water runs as far as the lit stations. */
export function Channel({ layout, completed, uniforms, live }: Props) {
  const geometry = useDisposable(() => {
    const points = [...layout.line, layout.fountain.clone().setZ(layout.fountain.z + 2)];
    const vertices: number[] = [];
    const along: number[] = [];
    const index: number[] = [];
    const n = SECTION.length;
    let travelled = 0;
    points.forEach((point, i) => {
      const a = points[Math.max(0, i - 1)];
      const b = points[Math.min(points.length - 1, i + 1)];
      const length = Math.hypot(b.x - a.x, b.z - a.z) || 1;
      if (i > 0) travelled += point.distanceTo(a);
      // The line has 361 points: station s sits at s / 29.
      const u = i <= 360 ? i / 360 : 1.06;
      for (const [across, y] of SECTION) {
        vertices.push(point.x - ((b.z - a.z) / length) * across, y, point.z + ((b.x - a.x) / length) * across);
        along.push(u, across, travelled);
      }
      if (i > 0) {
        for (let k = 0; k < n - 1; k++) {
          const v = i * n + k;
          index.push(v - n, v - n + 1, v, v - n + 1, v + 1, v);
        }
      }
    });
    const ribbon = new BufferGeometry();
    ribbon.setAttribute("position", new Float32BufferAttribute(vertices, 3));
    ribbon.setAttribute("along", new Float32BufferAttribute(along, 3));
    ribbon.setIndex(index);
    return ribbon;
  }, [layout]);
  const reached = useMemo(() => ({ value: -1 }), []);
  const front = useMemo(() => ({ value: 0 }), []);
  const material = useShader(
    () => ({
      side: 2,
      uniforms: { uTime: uniforms.uTime, uGrowth: uniforms.uGrowth, uReached: reached, uFront: front },
      vertexShader: /* glsl */ `
attribute vec3 along;
varying vec3 vAlong;
void main() { vAlong = along; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }
`,
      fragmentShader: /* glsl */ `
uniform float uTime, uGrowth, uReached, uFront;
varying vec3 vAlong;
${LIGHT}
${NOISE}
vec3 srgb(float r, float g, float b) { return pow(vec3(r, g, b) / 255.0, vec3(2.2)); }
void main() {
float across = abs(vAlong.y);
float s = vAlong.z;
vec3 c;
if (across > 0.665) {
float cell = floor(s * 1.9);
vec2 q = vec2(fract(s * 1.9) - 0.5, (across - 0.825) / 0.3);
vec3 tile = mod(cell, 2.0) < 1.0 ? srgb(20.0, 166.0, 178.0) : srgb(42.0, 92.0, 178.0);
c = mix(srgb(255.0, 240.0, 214.0), tile, step(abs(q.x) + abs(q.y), 0.48));
c *= daylight(vec3(0.0, 1.0, 0.0), uGrowth / 6.0) * 0.92;
} else if (vAlong.x <= uReached) {
float flow = s * 2.4 - uTime * 2.6;
float ripple = noise(vec2(flow, vAlong.y * 3.5)) + 0.6 * noise(vec2(flow * 2.1 - uTime, vAlong.y * 7.0));
c = mix(srgb(0.0, 142.0, 196.0), srgb(62.0, 222.0, 232.0), smoothstep(0.35, 1.2, ripple));
c += smoothstep(1.02, 1.3, ripple) * 0.75;
float glint = pow(noise(vec2(s * 7.0 - uTime * 3.0, vAlong.y * 9.0 + uTime)), 9.0);
c += glint * 3.0;
c += uFront * smoothstep(0.045, 0.0, uReached - vAlong.x) * vec3(1.0, 0.95, 0.85);
} else {
vec2 q = vec2(fract(s * 0.95) - 0.5, vAlong.y * 0.72);
float line = smoothstep(0.07, 0.02, abs(abs(q.x) + abs(q.y) - 0.38));
line = max(line, smoothstep(0.06, 0.02, abs(max(abs(q.x), abs(q.y)) - 0.2)));
c = mix(srgb(226.0, 196.0, 188.0), srgb(186.0, 144.0, 160.0), line * 0.75);
c *= daylight(vec3(0.0, 1.0, 0.0), uGrowth / 6.0) * 0.86;
}
gl_FragColor = vec4(c, 1.0);
#include <colorspace_fragment>
}
`,
    }),
    [uniforms],
  );
  useFrame(() => {
    const at = (station: number) => (station < 0 ? -0.02 : station / (STATIONS - 1) + 0.004);
    const t = live.current.ceremony;
    let value = completed >= STATIONS ? 1.1 : at(completed - 1);
    let head = 0;
    // Before ignition `completed` is one short: the water runs to the new bed.
    if (t >= 0 && t < IGNITE_AT) {
      const run = Math.min(1, t / (IGNITE_AT * 0.95));
      value += (at(completed) - value) * run * run * (3 - 2 * run);
      head = 1;
    }
    poke(reached, value);
    poke(front, head);
  });
  return <mesh geometry={geometry} material={material} />;
}

/** Water arcs: a small jet from stage 2, a dancing ring of jets at the finale. */
export function Fountain({ layout, uniforms, quality }: Props) {
  const count = Math.round(2600 * quality);
  const geometry = useDisposable(() => {
    const random = seeded(41);
    const data: number[] = [];
    for (let i = 0; i < count; i++) {
      const great = i > count * 0.25 ? 1 : 0;
      // Jet 0 is the middle one.
      data.push(great ? Math.floor(random() * 9) : Math.floor(random() * 8), random(), great);
    }
    const points = new BufferGeometry();
    points.setAttribute("position", new Float32BufferAttribute(new Array(count * 3).fill(0), 3));
    points.setAttribute("jet", new Float32BufferAttribute(data, 3));
    return points;
  }, [count]);
  const material = useShader(
    () => ({
      uniforms: {
        uTime: uniforms.uTime,
        uGrowth: uniforms.uGrowth,
        uPixel: uniforms.uPixel,
        uAt: { value: new Vector3().copy(layout.fountain) },
      },
      vertexShader: /* glsl */ `
attribute vec3 jet;
uniform float uTime, uGrowth, uPixel;
uniform vec3 uAt;
varying float vFade;
void main() {
float on = smoothstep(1.4, 1.95, uGrowth);
float great = smoothstep(5.2, 5.95, uGrowth);
float t = fract(uTime * 0.75 + jet.y);
float wobble = fract(jet.y * 37.0) - 0.5;
vec3 p = uAt;
float shown = on;
if (jet.z < 0.5) {
float a = jet.x * 0.785 + uTime * 0.2 + wobble * 0.3;
float r = 0.2 + 2.0 * t;
p += vec3(cos(a) * r, 1.9 + 2.6 * on * 4.0 * t * (1.0 - t) - t * 1.3, sin(a) * r);
} else if (jet.x < 0.5) {
float h = 5.6 + 1.4 * sin(uTime * 1.7);
p += vec3(wobble * t * 1.6, 1.9 + h * 4.0 * t * (1.0 - t), (fract(jet.y * 91.0) - 0.5) * t * 1.6);
shown = great;
} else {
float a = jet.x * 0.785 + uTime * 0.45;
float reach = 2.8 + 1.1 * sin(uTime * 1.3 + jet.x * 1.57);
float h = 3.4 + 1.6 * sin(uTime * 2.1 - jet.x * 0.785);
vec2 from = vec2(cos(a), sin(a)) * 1.9;
vec2 to = vec2(cos(a + 0.9), sin(a + 0.9)) * (1.9 - reach);
p.xz += mix(from, to, t) + wobble * t * 0.25;
p.y += 0.5 + h * 4.0 * t * (1.0 - t);
shown = great;
}
vFade = shown * (1.0 - t * 0.45);
gl_Position = shown > 0.01 ? projectionMatrix * modelViewMatrix * vec4(p, 1.0) : vec4(0.0, 0.0, 2.0, 1.0);
gl_PointSize = (3.5 + 4.5 * fract(jet.y * 13.0) + 2.0 * great) * uPixel;
}
`,
      fragmentShader: /* glsl */ `
varying float vFade;
void main() {
float d = length(gl_PointCoord - 0.5) * 2.0;
gl_FragColor = vec4(mix(vec3(1.0), vec3(0.05, 0.55, 0.86), smoothstep(0.15, 0.85, d)), smoothstep(1.0, 0.6, d) * vFade);
}
`,
      transparent: true,
      depthWrite: false,
    }),
    [uniforms, layout],
  );
  return <points geometry={geometry} material={material} frustumCulled={false} renderOrder={4} />;
}
