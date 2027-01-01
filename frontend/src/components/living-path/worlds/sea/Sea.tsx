import { useFrame } from "@react-three/fiber";
import { useMemo } from "react";
import { AdditiveBlending, BufferGeometry, Float32BufferAttribute, Matrix4, Vector2, Vector4 } from "three";

import { STATIONS, type WorldProps } from "../../engine/types";
import { fullScreenTriangle, poke, useDisposable, useShader } from "../../engine/three/gpu";
import { seeded } from "../../engine/three/path";
import type { SeaLayout } from "./layout";
import { BEND_FROM, bendOf, SKY, WATER } from "./water";

/** A grid that is fine where the path is and coarse towards the horizon. */
function seaGrid() {
  const nx = 150, nz = 140;
  const position: number[] = [];
  const index: number[] = [];
  for (let j = 0; j <= nz; j++) {
    const v = j / nz;
    for (let i = 0; i <= nx; i++) {
      const u = (i / nx) * 2 - 1;
      position.push(34 * u + 100 * u ** 5, 0, 40 - 66 * v - 90 * v ** 4);
    }
  }
  for (let j = 0; j < nz; j++) {
    for (let i = 0; i < nx; i++) {
      const a = j * (nx + 1) + i, b = a + nx + 1;
      index.push(a, a + 1, b, a + 1, b + 1, b);
    }
  }
  const geometry = new BufferGeometry();
  geometry.setAttribute("position", new Float32BufferAttribute(position, 3));
  geometry.setIndex(index);
  return geometry;
}

/** Coral gardens in the open water between the rows of the path. */
function coral(layout: SeaLayout): Vector4[] {
  const random = seeded(41);
  const found: Vector4[] = [];
  const half = layout.tall ? 9 : 17;
  for (let tries = 0; tries < 600 && found.length < 9; tries++) {
    const x = (random() - 0.5) * 2 * half, z = -12 + random() * 26, r = 1.4 + random() * 1.3;
    if (layout.line.some((p) => Math.hypot(p.x - x, p.z - z) < r * 0.75 + 0.5)) continue;
    if (found.some((c) => Math.hypot(c.x - x, c.y - z) < (c.z + r) * 0.9)) continue;
    found.push(new Vector4(x, z, r, found.length % 3));
  }
  while (found.length < 9) found.push(new Vector4(0, 99, 0.1, 0));
  return found;
}

export function Sea({ layout, uniforms }: WorldProps<SeaLayout>) {
  const { tall, side, pulse } = layout;
  const bend = bendOf(tall);
  const view = useMemo(
    () => ({
      uInverse: { value: new Matrix4() },
      /** Slope of the line of sight that just touches the curved sea. */
      uHorizon: { value: -0.2 },
      uMoon: { value: new Vector2(side * (tall ? -0.17 : -0.36), tall ? 0.09 : 0.085) },
      uSun: { value: new Vector2(side * (tall ? 0.07 : 0.17), 0.004) },
      uBend: { value: bend },
    }),
    [side, tall, bend],
  );

  const sky = useDisposable(fullScreenTriangle, []);
  const skyMaterial = useShader(
    () => ({
      uniforms: { ...view, uTime: uniforms.uTime, uGrowth: uniforms.uGrowth },
      vertexShader: /* glsl */ `
        uniform mat4 uInverse;
        varying vec3 vRay;
        void main() {
          vec4 far = uInverse * vec4(position.xy, 1.0, 1.0);
          vRay = far.xyz / far.w - cameraPosition;
          gl_Position = vec4(position.xy, 1.0, 1.0);
        }
      `,
      fragmentShader: /* glsl */ `
        uniform float uTime, uGrowth, uHorizon;
        varying vec3 vRay;
        ${SKY}
        void main() {
          float up = atan(vRay.y, length(vRay.xz)) - atan(uHorizon);
          gl_FragColor = vec4(skyColour(vec2(atan(vRay.x, -vRay.z), up)), 1.0);
        }
      `,
      depthWrite: false,
    }),
    [view, uniforms],
  );

  const grid = useDisposable(seaGrid, []);
  const sea = useShader(
    () => ({
      uniforms: { ...view, uTime: uniforms.uTime, uGrowth: uniforms.uGrowth, uPulse: pulse, uCoral: { value: coral(layout) } },
      vertexShader: /* glsl */ `
        ${WATER}
        uniform vec4 uPulse;
        varying vec3 vWorld, vWave;
        varying float vRing;
        void main() {
          vec3 p = position;
          vWave = wave(p.xz);
          float d = distance(p.xz, uPulse.xy) - uPulse.z * 6.5;
          vRing = uPulse.z < 0.0 ? 0.0 : exp(-d * d * 1.3) * max(0.0, 1.0 - uPulse.z / 2.4);
          p.y = vWave.x + vRing * 0.14 - bend(p.z);
          vWorld = p;
          gl_Position = projectionMatrix * modelViewMatrix * vec4(p, 1.0);
        }
      `,
      fragmentShader: /* glsl */ `
        uniform float uTime, uGrowth, uHorizon;
        uniform vec4 uCoral[9];
        varying vec3 vWorld, vWave;
        varying float vRing;
        ${SKY}
        float ripple(vec2 p) { return noise(p * 1.9 + vec2(uTime * 0.35, uTime * 0.5)) + noise(p * 4.3 - vec2(uTime * 0.6, uTime * 0.2)) * 0.5; }
        void main() {
          float g = uGrowth, dawn = smoothstep(5.0, 6.0, g);
          vec2 p = vWorld.xz;
          vec3 ray = vWorld - cameraPosition;
          float dist = length(ray);
          vec3 v = -ray / dist;
          float near = 1.0 - smoothstep(25.0, 70.0, dist);
          float r0 = ripple(p);
          vec2 slope = vWave.yz + vec2(ripple(p + vec2(0.18, 0.0)) - r0, ripple(p + vec2(0.0, 0.18)) - r0) * 0.55 * near * (1.0 - 0.45 * dawn);
          vec3 n = normalize(vec3(-slope.x, 1.0, -slope.y));

          float lift = clamp(vWave.x * 3.6 + 0.5, 0.0, 1.0);
          float face = clamp(dot(n, normalize(vec3(-0.35, 0.55, 0.75))), 0.0, 1.0);
          vec3 c = mix(vec3(0.004, 0.15, 0.19), vec3(0.0, 0.43, 0.41), face * 0.65 + lift * 0.35);
          c = mix(c, mix(vec3(0.0, 0.34, 0.4), vec3(0.16, 0.82, 0.74), face), dawn * 0.85);

          float az = atan(ray.x, -ray.z);
          float below = atan(uHorizon) - atan(ray.y, length(ray.xz));
          vec2 q = vec2(az + slope.x * 0.09, max(below * 0.42 + slope.y * 0.07, 0.0));
          float fresnel = 0.16 + 0.75 * pow(1.0 - clamp(dot(n, v), 0.0, 1.0), 3.0);
          c = mix(c, skyColour(q), clamp(fresnel * (1.0 - 0.45 * dawn) + smoothstep(4.0, 5.0, g) * 0.05, 0.0, 0.6));

          float crest = smoothstep(0.62, 1.0, lift) * smoothstep(0.55, 1.1, r0);
          c += mix(vec3(0.22, 0.75, 0.66), vec3(1.0, 0.85, 0.55), dawn) * crest * 0.45;
          float streak = smoothstep(0.93, 1.0, noise(p * vec2(1.4, 5.0) + vec2(uTime * 0.6, -uTime * 0.3)));
          c += vec3(0.25, 0.7, 0.65) * streak * 0.22 * near;

          float reef = smoothstep(1.0, 2.0, g);
          if (reef > 0.0) {
            vec2 bent = p + slope * 0.7;
            float branch = 1.0 - abs(noise(bent * 2.6) * 2.0 - 1.0);
            float knot = noise(bent * 6.5 + 7.0);
            for (int i = 0; i < 9; i++) {
              vec4 reefAt = uCoral[i];
              float d = distance(bent, reefAt.xy) / reefAt.z + (noise(bent * 1.3) - 0.5) * 0.7;
              if (d > 1.0) continue;
              vec3 tint = reefAt.w < 0.5 ? vec3(1.0, 0.42, 0.40) : reefAt.w < 1.5 ? vec3(1.0, 0.72, 0.28) : vec3(0.28, 1.0, 0.62);
              float shape = pow(branch, 4.0) + smoothstep(0.66, 0.85, knot);
              c += tint * reef * (1.0 - d) * (0.14 + shape * 0.75) * (0.85 + 0.15 * sin(uTime * 1.3 + reefAt.x));
            }
          }

          float bloom = smoothstep(0.0, 1.0, g) * near;
          vec2 cell = (p + vec2(sin(uTime * 0.3 + p.y), cos(uTime * 0.25 + p.x)) * 0.18) * 2.3;
          float seed = hash(floor(cell));
          float dot_ = smoothstep(0.34, 0.0, length(fract(cell) - 0.5)) * step(0.82, seed) * smoothstep(0.42, 0.68, noise(p * 0.22 + uTime * 0.05));
          c += vec3(0.35, 1.0, 0.85) * dot_ * bloom * (0.6 + 0.4 * sin(uTime * 2.4 + seed * 40.0)) * (1.0 - 0.6 * dawn);

          float spark = smoothstep(0.62, 0.95, noise(p * vec2(2.2, 5.5) + slope * 3.0 + vec2(0.0, uTime * 1.4)));
          float spread = 0.02 + below * 0.14;
          float off = (az - uMoon.x + slope.x * 0.05) / spread;
          c += vec3(0.85, 1.0, 0.9) * exp(-off * off) * (spark * 0.95 + 0.09) * (1.0 - 0.8 * dawn) * (1.0 - smoothstep(0.1, 0.5, below));
          float gold = (az - uSun.x + slope.x * 0.08) / (0.05 + below * 0.45);
          c += vec3(1.0, 0.72, 0.3) * exp(-gold * gold) * (spark * 0.4 + 0.08) * dawn;
          c += vec3(1.0, 0.9, 0.6) * spark * smoothstep(0.55, 0.9, noise(p * 3.1 - uTime * 0.7)) * dawn * 0.2;

          c += vec3(0.6, 1.0, 0.85) * vRing * 0.9;

          float haze = smoothstep(0.075, 0.0, below);
          c = mix(c, skyColour(vec2(az, 0.0)), haze);
          gl_FragColor = vec4(c, 1.0);
        }
      `,
    }),
    [view, uniforms, pulse, layout],
  );

  useFrame(({ camera }) => {
    poke(view.uInverse, view.uInverse.value.multiplyMatrices(camera.matrixWorld, camera.projectionMatrixInverse));
    const behind = BEND_FROM + camera.position.z;
    const height = Math.max(0.5, camera.position.y);
    poke(view.uHorizon, 2 * bend * (behind - Math.sqrt(behind * behind + height / bend)));
  }, -0.5);

  return (
    <>
      <mesh geometry={sky} material={skyMaterial} renderOrder={-10} frustumCulled={false} />
      <mesh geometry={grid} material={sea} frustumCulled={false} />
    </>
  );
}

/** The ribbon of turquoise light: the walked path, with faint marks where it goes on. */
export function Wake({ layout, uniforms }: WorldProps<SeaLayout>) {
  const { line, sail, tall } = layout;
  const walked = useMemo(() => ({ value: 0 }), []);
  const ribbon = useDisposable(() => {
    const position: number[] = [];
    const data: number[] = [];
    const index: number[] = [];
    line.forEach((p, i) => {
      const a = line[Math.max(0, i - 1)], b = line[Math.min(line.length - 1, i + 1)];
      const length = Math.hypot(b.x - a.x, b.z - a.z) || 1;
      const nx = -(b.z - a.z) / length, nz = (b.x - a.x) / length;
      for (const s of [-1, 1]) {
        position.push(p.x + nx * s * 0.6, 0, p.z + nz * s * 0.6);
        data.push(i / (line.length - 1), s);
      }
      if (i) index.push(i * 2 - 2, i * 2 - 1, i * 2, i * 2 - 1, i * 2 + 1, i * 2);
    });
    const geometry = new BufferGeometry();
    geometry.setAttribute("position", new Float32BufferAttribute(position, 3));
    geometry.setAttribute("data", new Float32BufferAttribute(data, 2));
    geometry.setIndex(index);
    return geometry;
  }, [line]);
  const material = useShader(
    () => ({
      uniforms: { uTime: uniforms.uTime, uGrowth: uniforms.uGrowth, uBend: { value: bendOf(tall) }, uWalked: walked },
      vertexShader: /* glsl */ `
        attribute vec2 data;
        ${WATER}
        varying vec2 vData;
        void main() {
          vData = data;
          vec3 p = position;
          p.y = wave(p.xz).x + 0.045;
          gl_Position = projectionMatrix * modelViewMatrix * vec4(p, 1.0);
        }
      `,
      fragmentShader: /* glsl */ `
        uniform float uTime, uGrowth, uWalked;
        varying vec2 vData;
        void main() {
          float u = vData.x, s = abs(vData.y);
          float on = 1.0 - smoothstep(uWalked - 0.006, uWalked + 0.006, u);
          float flow = 0.75 + 0.25 * sin(u * 420.0 - uTime * 4.0 + sin(vData.y * 4.0 + u * 90.0) * 1.5);
          float body = (1.0 - smoothstep(0.25, 1.0, s)) * flow;
          float core = 1.0 - smoothstep(0.0, 0.3, abs(s - 0.02 - 0.1 * sin(u * 160.0 + uTime * 2.0)));
          vec3 lit = mix(mix(vec3(0.1, 0.92, 0.82), vec3(0.85, 1.0, 0.95), core), vec3(1.0, 0.9, 0.6), smoothstep(5.0, 6.0, uGrowth) * 0.55);
          float dash = (1.0 - smoothstep(0.14, 0.24, s)) * step(0.45, fract(u * 170.0 - uTime * 0.4));
          vec3 c = mix(vec3(0.5, 1.0, 0.92), lit, on);
          float a = mix(dash * 0.9, max(body * 0.9, core * 1.1), on) * (1.0 + smoothstep(5.0, 6.0, uGrowth));
          gl_FragColor = vec4(c, a);
        }
      `,
      transparent: true,
      depthWrite: false,
      blending: AdditiveBlending,
    }),
    [uniforms, tall, walked],
  );
  useFrame(() => poke(walked, sail.value / (STATIONS - 1)), -0.4);
  return <mesh geometry={ribbon} material={material} frustumCulled={false} />;
}
