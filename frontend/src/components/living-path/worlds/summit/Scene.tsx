import { useLayoutEffect, useMemo } from "react";
import { BufferGeometry, ConeGeometry, DoubleSide, Float32BufferAttribute, MathUtils, PlaneGeometry, Vector3 } from "three";

import { STATIONS, type WorldProps } from "../../engine/types";
import { fullScreenTriangle, Motes, NOISE, poke, useDisposable, useShader } from "../../engine/three/gpu";
import type { SummitLayout } from "./layout";
import { Life } from "./Life";
import { CLOUD_SEA, CLOUDS, PALETTE } from "./shared";

type Props = WorldProps<SummitLayout>;

/** Sky by direction, so its horizon meets the cloud sea from any camera. */
function Sky({ uniforms }: Props) {
  const geometry = useDisposable(() => fullScreenTriangle(), []);
  const material = useShader(
    () => ({
      uniforms: { uTime: uniforms.uTime, uGrowth: uniforms.uGrowth },
      vertexShader: /* glsl */ `
        varying vec3 vRay;
        void main() {
          vec4 view = inverse(projectionMatrix) * vec4(position.xy, 1.0, 1.0);
          vRay = transpose(mat3(viewMatrix)) * (view.xyz / view.w);
          gl_Position = vec4(position.xy, 1.0, 1.0);
        }
      `,
      fragmentShader: /* glsl */ `
        uniform float uTime, uGrowth;
        varying vec3 vRay;
        ${NOISE}
        ${PALETTE}
        void main() {
          vec3 d = normalize(vRay);
          float up = max(d.y, 0.0);
          float along = atan(d.x, -d.z);
          vec3 c = mix(horizon(uGrowth), middle(uGrowth), smoothstep(0.0, 0.08, up));
          c = mix(c, zenith(uGrowth), smoothstep(0.05, 0.2, up));
          // Thin high clouds catching the light.
          float streak = noise(vec2(along * 5.0 + uTime * 0.012, up * 70.0));
          c += horizon(uGrowth) * smoothstep(0.6, 0.95, streak) * 0.16 * smoothstep(0.01, 0.05, up) * smoothstep(0.2, 0.08, up);
          // Stars fade as the day comes.
          vec2 cell = vec2(along, up) * 110.0;
          float seed = hash(floor(cell));
          float star = step(0.93, seed) * smoothstep(0.24, 0.05, length(fract(cell) - 0.5));
          c += star * (0.55 + 0.45 * sin(uTime * 2.0 + seed * 90.0)) * (1.0 - smoothstep(2.0, 6.0, uGrowth) * 0.85) * smoothstep(0.02, 0.07, up);
          // Aurora from the fifth milestone.
          float aurora = smoothstep(4.0, 5.0, uGrowth);
          if (aurora > 0.0) {
            for (int i = 0; i < 2; i++) {
              float k = float(i);
              float wave = 0.07 + 0.055 * k + 0.025 * sin(along * 6.0 + uTime * 0.25 + k * 2.0) + 0.02 * noise(vec2(along * 9.0 - uTime * 0.1, k));
              float h = up - wave;
              float curtain = smoothstep(-0.008, 0.004, h) * exp(-max(h, 0.0) * 28.0);
              float folds = 0.45 + 0.55 * noise(vec2(along * 38.0 + uTime * 0.35, k * 7.0));
              vec3 tint = mix(vec3(0.2, 1.0, 0.72), vec3(0.62, 0.45, 1.0), clamp(h * 14.0 + k * 0.3, 0.0, 1.0));
              c += tint * curtain * folds * aurora * (0.85 - 0.15 * smoothstep(5.0, 6.0, uGrowth));
            }
          }
          gl_FragColor = vec4(c, 1.0); // authored in sRGB
        }
      `,
      depthWrite: false,
    }),
    [uniforms],
  );
  return <mesh geometry={geometry} material={material} renderOrder={-10} frustumCulled={false} />;
}

/** The faceted peak and two shoulders, shaded per facet. */
function Mountain({ layout, uniforms }: Props) {
  const geometry = useDisposable(() => {
    const AROUND = 72;
    const UP = 34;
    const base = -12;
    const vertices: number[] = [];
    const point = new Vector3();
    const grid: Vector3[][] = [];
    for (let j = 0; j <= UP; j++) {
      const y = base + (layout.summit - base) * (j / UP);
      grid.push(
        Array.from({ length: AROUND }, (_, i) => {
          const stagger = ((j % 2) * 0.5 * Math.PI * 2) / AROUND;
          layout.surface((i / AROUND) * Math.PI * 2 + stagger - Math.PI, y, point);
          return point.clone();
        }),
      );
    }
    for (let j = 0; j < UP; j++) {
      for (let i = 0; i < AROUND; i++) {
        const n = (i + 1) % AROUND;
        for (const p of [grid[j][i], grid[j][n], grid[j + 1][i], grid[j][n], grid[j + 1][n], grid[j + 1][i]]) {
          vertices.push(p.x, p.y, p.z);
        }
      }
    }
    // Two rugged shoulder peaks behind, broken up like the main one.
    const main = vertices.length;
    const tall = layout.summit > 22;
    for (const [x, height, radius, z] of [
      [-0.92, 0.62, 0.44, -6],
      [0.88, 0.5, 0.5, -4],
    ]) {
      const h = layout.summit * height - base;
      const reach = tall ? 11 : 23;
      const cone = new ConeGeometry(radius * reach, h, 11, 9).toNonIndexed();
      const position = cone.getAttribute("position");
      for (let i = 0; i < position.count; i++) {
        point.fromBufferAttribute(position, i);
        const down = 0.5 - point.y / h;
        const angle = Math.atan2(point.x, point.z);
        // Keyed on the direction and height only, so shared corners stay joined.
        const n = 1 + 0.3 * Math.sin(angle * 3 + down * 11 + x * 4) + 0.18 * Math.sin(angle * 7 - down * 23);
        const lean = Math.sin(down * 9 + x) * down * radius * reach * 0.12;
        vertices.push(point.x * n + lean + x * reach * layout.side, point.y + base + h / 2, point.z * n + z);
      }
      cone.dispose();
    }
    const mountain = new BufferGeometry();
    mountain.setAttribute("position", new Float32BufferAttribute(vertices, 3));
    mountain.computeVertexNormals();
    // Moss roots at a ledge and thins out going up; the shoulders get only a trace low down.
    const moss = new Float32Array(vertices.length / 3);
    for (let i = 0; i < moss.length; i++) {
      const [x, y, z] = vertices.slice(i * 3, i * 3 + 3);
      if (i * 3 >= main) {
        moss[i] = 0.25 * (1 - MathUtils.smoothstep(y, 0, layout.summit * 0.4));
        continue;
      }
      if (z < 0) continue;
      let above = Infinity;
      for (const p of layout.line) {
        if (Math.abs(p.x - x) < 1.4 && y - p.y > -0.9) above = Math.min(above, y - p.y);
      }
      moss[i] = 1 - MathUtils.smoothstep(above, 0.5, 2.8);
    }
    mountain.setAttribute("moss", new Float32BufferAttribute(moss, 1));
    return mountain;
  }, [layout]);

  const material = useShader(
    () => ({
      uniforms: {
        uTime: uniforms.uTime,
        uGrowth: uniforms.uGrowth,
        uSummit: { value: layout.summit },
        uSide: { value: layout.side },
      },
      vertexShader: /* glsl */ `
        attribute float moss;
        varying vec3 vWorld, vNormal2;
        varying float vMoss;
        void main() {
          vMoss = moss;
          vWorld = position;
          vNormal2 = normal;
          gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
        }
      `,
      fragmentShader: /* glsl */ `
        uniform float uTime, uGrowth, uSummit, uSide;
        varying vec3 vWorld, vNormal2;
        varying float vMoss;
        ${NOISE}
        ${PALETTE}
        ${CLOUDS}
        ${CLOUD_SEA}
        void main() {
          vec3 n = normalize(vNormal2);
          float dawn = smoothstep(0.0, 6.0, uGrowth);
          vec3 sun = normalize(vec3(-0.75 * uSide, 0.55, 0.45));
          float light = max(dot(n, sun), 0.0);
          float rim = max(dot(n, normalize(vec3(0.85 * uSide, 0.35, -0.2))), 0.0);
          float strata = noise(vec2(vWorld.y * 1.7 + noise(vWorld.xz * 0.35) * 2.0, 3.0));
          vec3 rock = mix(vec3(0.16, 0.14, 0.31), vec3(0.3, 0.19, 0.31), dawn) * (0.82 + strata * 0.36);
          vec3 lit = mix(vec3(0.36, 0.42, 0.72), vec3(1.05, 0.62, 0.48), dawn);
          vec3 c = rock * (0.75 + 0.25 * n.y) + lit * light * 0.34;
          c += mix(vec3(0.3, 0.2, 0.48), vec3(0.95, 0.5, 0.25), dawn) * rim * 0.3;
          // Snow cap with a ragged edge.
          float snowline = uSummit - 4.6 + noise(vWorld.xz * 0.9) * 2.2 - n.y * 1.5;
          vec3 snow = mix(vec3(0.55, 0.6, 0.88), vec3(1.0, 0.84, 0.76), dawn) * (0.68 + light * 0.45);
          c = mix(c, snow, smoothstep(snowline, snowline + 0.35, vWorld.y));
          // Moss creeping up from the ledges from the fourth milestone, as bright as the rock it covers.
          float patches = noise(vWorld.xy * vec2(0.3, 0.55)) * 0.7 + noise(vWorld.xy * 2.3) * 0.3;
          float green = smoothstep(3.0, 4.0, uGrowth) * smoothstep(0.12, 0.75, vMoss * smoothstep(0.3, 0.72, patches) * 1.5);
          green *= 1.0 - smoothstep(uSummit - 8.0, uSummit - 5.0, vWorld.y);
          c = mix(c, vec3(0.68, 1.2, 0.8) * dot(c, vec3(0.3, 0.55, 0.15)), green * 0.85);
          // Lost in mist where it meets the cloud sea.
          float level = cloudLevel(uGrowth);
          float mist = 1.0 - smoothstep(level + 0.2, level + 3.8, vWorld.y + noise(vWorld.xz * 0.45 + uTime * 0.08) * 2.6 - 1.3);
          c = mix(c, cloudColour(cloudNoise(vWorld.xz, uTime), uGrowth), mist);
          gl_FragColor = vec4(c, 1.0); // authored in sRGB
        }
      `,
    }),
    [uniforms, layout],
  );
  return <mesh geometry={geometry} material={material} />;
}

/** The ledge that carries the gates; the walked part glows. */
function Ledge({ layout, completed, uniforms }: Props) {
  const geometry = useDisposable(() => {
    const { line } = layout;
    const vertices: number[] = [];
    const along: number[] = [];
    const index: number[] = [];
    line.forEach((p, i) => {
      const a = line[Math.max(0, i - 1)];
      const b = line[Math.min(line.length - 1, i + 1)];
      const length = Math.hypot(b.x - a.x, b.y - a.y) || 1;
      let ux = -(b.y - a.y) / length;
      let uy = (b.x - a.x) / length;
      if (uy < 0) {
        ux = -ux;
        uy = -uy;
      }
      // back edge, front edge, then the rock hanging under the front.
      const section = [
        [ux * 0.3, uy * 0.3, -1.6, 0],
        [-ux * 0.3, -uy * 0.3, 0.75, 1],
        [-ux * 0.3, -uy * 0.3, 0.75, 2],
        [-ux * 0.3, -uy * 0.3 - 0.75, -0.4, 3],
      ];
      for (const [x, y, z, face] of section) {
        vertices.push(p.x + x, p.y + y - 0.05, p.z + z);
        along.push(i / (line.length - 1), face);
      }
      if (i > 0) {
        const v = i * 4;
        for (const k of [0, 2]) index.push(v - 4 + k, v - 3 + k, v + k, v - 3 + k, v + 1 + k, v + k);
      }
    });
    const ribbon = new BufferGeometry();
    ribbon.setAttribute("position", new Float32BufferAttribute(vertices, 3));
    ribbon.setAttribute("along", new Float32BufferAttribute(along, 2));
    ribbon.setIndex(index);
    return ribbon;
  }, [layout]);
  const reached = useMemo(() => ({ value: 0 }), []);
  const material = useShader(
    () => ({
      uniforms: { uTime: uniforms.uTime, uGrowth: uniforms.uGrowth, uReached: reached },
      vertexShader: /* glsl */ `
        attribute vec2 along;
        varying vec2 vAlong;
        void main() { vAlong = along; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }
      `,
      fragmentShader: /* glsl */ `
        uniform float uTime, uGrowth, uReached;
        varying vec2 vAlong;
        void main() {
          float walked = step(vAlong.x, uReached) * step(0.001, uReached);
          float stair = step(0.5, fract(vAlong.x * 150.0));
          vec3 top = mix(vec3(0.43, 0.4, 0.62), vec3(0.62, 0.48, 0.52), uGrowth / 6.0) * (0.88 + stair * 0.16);
          top = mix(top, vec3(0.93, 0.7, 0.36) + stair * 0.1 + 0.22 * pow(0.5 + 0.5 * sin(vAlong.x * 90.0 - uTime * 3.0), 10.0), walked);
          vec3 c = vAlong.y < 1.5 ? top : mix(vec3(0.24, 0.19, 0.37), vec3(0.11, 0.09, 0.22), vAlong.y - 2.0);
          if (vAlong.y > 0.9 && vAlong.y < 2.1) c = mix(vec3(0.7, 0.68, 0.9), vec3(1.0, 0.9, 0.6), walked);
          gl_FragColor = vec4(c, 1.0); // authored in sRGB
        }
      `,
      side: DoubleSide,
    }),
    [uniforms, reached],
  );
  const target = completed <= 0 ? 0 : Math.min(completed, STATIONS - 1) / (STATIONS - 1) + 0.001;
  useLayoutEffect(() => {
    poke(reached, target);
  }, [reached, target]);
  return <mesh geometry={geometry} material={material} />;
}

/** An opaque sea of cloud to the horizon, with a drifting veil above it. */
function CloudSea({ uniforms, veil }: Props & { veil: boolean }) {
  const geometry = useDisposable(() => {
    const plane = veil ? new PlaneGeometry(110, 60) : new PlaneGeometry(900, 700);
    plane.rotateX(-Math.PI / 2);
    plane.translate(0, 0, veil ? 6 : -250);
    return plane;
  }, [veil]);
  const material = useShader(
    () => ({
      uniforms: {
        uTime: uniforms.uTime,
        uGrowth: uniforms.uGrowth,
        uRaise: { value: veil ? 0.9 : 0 },
        uVeil: { value: veil ? 1 : 0 },
      },
      vertexShader: /* glsl */ `
        uniform float uGrowth, uRaise;
        varying vec3 vWorld;
        ${CLOUDS}
        void main() {
          vWorld = position + vec3(0.0, cloudLevel(uGrowth) + uRaise, 0.0);
          gl_Position = projectionMatrix * viewMatrix * vec4(vWorld, 1.0);
        }
      `,
      fragmentShader: /* glsl */ `
        uniform float uTime, uGrowth, uVeil;
        varying vec3 vWorld;
        ${NOISE}
        ${PALETTE}
        ${CLOUDS}
        ${CLOUD_SEA}
        void main() {
          float n = cloudNoise(vWorld.xz + vec2(0.0, uVeil * 54.0), uTime);
          vec3 c = cloudColour(n, uGrowth);
          float far = smoothstep(40.0, 330.0, length(vWorld.xz));
          c = mix(c, horizon(uGrowth), far);
          // At the finale rays sweep the sea from under the summit.
          float finale = smoothstep(5.0, 6.0, uGrowth);
          float angle = atan(vWorld.x, vWorld.z + 25.0);
          float ray = pow(0.5 + 0.5 * sin(angle * 17.0 + uTime * 0.5), 5.0) * (0.6 + 0.4 * sin(angle * 7.0 - uTime * 0.3));
          c += vec3(0.34, 0.24, 0.1) * ray * finale * (1.0 - far);
          float alpha = uVeil > 0.5 ? smoothstep(0.48, 0.85, n) * 0.62 * smoothstep(55.0, 25.0, abs(vWorld.x)) * smoothstep(36.0, 20.0, vWorld.z) : 1.0;
          gl_FragColor = vec4(c, alpha); // authored in sRGB
        }
      `,
      transparent: veil,
      depthWrite: !veil,
    }),
    [uniforms, veil],
  );
  return <mesh geometry={geometry} material={material} frustumCulled={false} />;
}

export function Scene(props: Props) {
  const { layout, stage, quality, uniforms } = props;
  return (
    <>
      <Sky {...props} />
      <hemisphereLight args={["#e6e2ff", "#4a3a66", 1.9]} />
      <directionalLight position={[-12 * layout.side, 14, 16]} intensity={1.3} color="#ffe2bd" />
      <Mountain {...props} />
      <Ledge {...props} />
      <CloudSea {...props} veil={false} />
      <CloudSea {...props} veil />
      <Life {...props} />
      <Motes uniforms={uniforms} count={Math.round((50 + stage * 14) * quality)} centre={[0, layout.summit * 0.55, 9]} size={[44, layout.summit, 10]} colour={stage >= 6 ? "#ffe3a0" : "#dfe4ff"} pointSize={7} wander={1.1} rise={stage >= 6 ? 0.8 : -0.25} opacity={0.75} />
    </>
  );
}
