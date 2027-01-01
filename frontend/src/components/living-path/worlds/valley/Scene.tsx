import { useFrame } from "@react-three/fiber";
import { useLayoutEffect, useMemo, useRef } from "react";
import {
  AdditiveBlending,
  BufferGeometry,
  Color,
  DirectionalLight,
  Float32BufferAttribute,
  Fog,
  HemisphereLight,
  InstancedMesh,
  LatheGeometry,
  MathUtils,
  MeshLambertMaterial,
  PlaneGeometry,
  Vector2,
} from "three";

import { STATIONS, type SharedUniforms, type WorldProps } from "../../engine/types";
import { poke, setInstance, useDisposable, useShader } from "../../engine/three/gpu";
import { seeded } from "../../engine/three/path";
import type { ValleyLayout } from "./layout";
import { Life } from "./Life";
import { Sky } from "./Sky";

type Props = WorldProps<ValleyLayout>;

/** Fog, fill light and sun all follow the dawn. */
function Light({ layout, uniforms }: Props) {
  const fog = useRef<Fog>(null);
  const hemisphere = useRef<HemisphereLight>(null);
  const sun = useRef<DirectionalLight>(null);
  const tones = useMemo(
    () => ({
      fog: [new Color("#0b2839"), new Color("#b98a86")],
      sky: [new Color("#8fb8e8"), new Color("#ffe2c0")],
      sun: [new Color("#b9d2ff"), new Color("#ffc46b")],
    }),
    [],
  );
  useFrame(() => {
    const g = uniforms.uGrowth.value / 6;
    fog.current?.color.lerpColors(tones.fog[0], tones.fog[1], g);
    hemisphere.current?.color.lerpColors(tones.sky[0], tones.sky[1], g);
    sun.current?.color.lerpColors(tones.sun[0], tones.sun[1], g);
    if (hemisphere.current) hemisphere.current.intensity = 1.1 + g * 1.2;
    if (sun.current) sun.current.intensity = 0.9 + g * 1.7;
  });
  return (
    <>
      <fog ref={fog} attach="fog" args={["#0b2839", 48, 125]} />
      <hemisphereLight ref={hemisphere} args={["#8fb8e8", "#06202a", 1.1]} />
      <directionalLight ref={sun} position={[14 * layout.side, 10, -6]} intensity={0.9} />
      <directionalLight position={[-8 * layout.side, 12, 14]} intensity={0.5} color="#cfe4ff" />
    </>
  );
}

/** Terrain that rises with the path; its grass warms and greens with the stage. */
function Ground({ layout, uniforms }: Props) {
  const geometry = useDisposable(() => {
    const far = layout.zFar - 5;
    const near = 40;
    const plane = new PlaneGeometry(180, near - far, 90, 60);
    plane.rotateX(-Math.PI / 2);
    plane.translate(0, 0, (near + far) / 2);
    const position = plane.attributes.position;
    const colours: number[] = [];
    const nearColour = new Color("#0a2c33");
    const farColour = new Color("#12454c");
    const mixed = new Color();
    for (let i = 0; i < position.count; i++) {
      const x = position.getX(i);
      const z = position.getZ(i);
      const distant = MathUtils.smoothstep(Math.abs(x), 19, 48);
      const ripple = Math.sin(x * 0.37) * Math.cos(z * 0.29);
      position.setY(i, layout.heightAt(z) + distant * (2.5 + ripple * 2) - 0.02);
      mixed.lerpColors(nearColour, farColour, MathUtils.clamp((10 - z) / 25, 0, 1));
      mixed.multiplyScalar(1 + ripple * 0.22 + Math.sin(x * 1.3 + z * 0.9) * 0.05);
      colours.push(mixed.r, mixed.g, mixed.b);
    }
    plane.setAttribute("color", new Float32BufferAttribute(colours, 3));
    plane.computeVertexNormals();
    return plane;
  }, [layout]);
  const material = useDisposable(() => new MeshLambertMaterial({ vertexColors: true }), []);
  const ref = useRef(material);
  useFrame(() => {
    const g = uniforms.uGrowth.value / 6;
    ref.current = material;
    ref.current.color.setRGB(0.9 + g * 1.0, 0.95 + g * 0.45, 1.05 - g * 0.25);
  });
  return <mesh geometry={geometry} material={material} />;
}

/** Ribbon along the curve; light flows through the part already walked. */
function Road({ layout, completed, uniforms }: Props) {
  const geometry = useDisposable(() => {
    const { line } = layout;
    const vertices: number[] = [];
    const along: number[] = [];
    const index: number[] = [];
    const half = 0.66;
    line.forEach((point, i) => {
      const a = line[Math.max(0, i - 1)];
      const b = line[Math.min(line.length - 1, i + 1)];
      const length = Math.hypot(b.x - a.x, b.z - a.z) || 1;
      const nx = (-(b.z - a.z) / length) * half;
      const nz = ((b.x - a.x) / length) * half;
      for (const sign of [1, -1]) {
        const z = point.z + nz * sign;
        vertices.push(point.x + nx * sign, layout.heightAt(z) + 0.06, z);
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
          float edge = smoothstep(0.55, 1.0, abs(vAlong.y));
          float walked = step(vAlong.x, uReached) * step(0.001, uReached);
          vec3 ahead = mix(vec3(0.1, 0.25, 0.31), vec3(0.42, 0.33, 0.31), uGrowth / 6.0);
          vec3 gold = vec3(0.68, 0.51, 0.2);
          gold += vec3(0.6, 0.45, 0.15) * pow(0.5 + 0.5 * sin(vAlong.x * 180.0 - uTime * 3.0), 8.0) * (1.0 - abs(vAlong.y));
          vec3 c = mix(ahead, gold, walked);
          c += edge * mix(vec3(0.07, 0.11, 0.13), vec3(0.3, 0.22, 0.06), walked);
          gl_FragColor = vec4(c, 1.0); // authored in sRGB
        }
      `,
      side: 2,
    }),
    [uniforms, reached],
  );
  const target = completed <= 0 ? 0 : Math.min(completed, STATIONS - 1) / (STATIONS - 1) + 0.001;
  useLayoutEffect(() => {
    poke(reached, target);
  }, [reached, target]);
  return <mesh geometry={geometry} material={material} />;
}

/** Lambert material whose instances bend in the wind. */
function useSwaying(uniforms: SharedUniforms, color: string) {
  return useDisposable(() => {
    const material = new MeshLambertMaterial({ color });
    material.onBeforeCompile = (shader) => {
      shader.uniforms.uTime = uniforms.uTime;
      shader.vertexShader = `uniform float uTime;\n${shader.vertexShader}`.replace(
        "#include <begin_vertex>",
        `#include <begin_vertex>
        float wind = sin(uTime * 1.3 + instanceMatrix[3].x * 0.4 + instanceMatrix[3].z * 0.3);
        transformed.x += (position.y + 1.0) * (wind * 0.09 + sin(uTime * 3.1 + instanceMatrix[3].x) * 0.025);`,
      );
    };
    return material;
  }, [uniforms, color]);
}

const CYPRESS = 90;
const BROAD = 48;

function spots(layout: ValleyLayout, seed: number, count: number, clear: number) {
  const random = seeded(seed);
  const out: { x: number; y: number; z: number; s: number }[] = [];
  for (let i = 0; i < count * 14 && out.length < count; i++) {
    const x = (random() - 0.5) * 70;
    const z = layout.zFar - 4 + random() * (layout.zNear - layout.zFar + 9);
    const s = 0.55 + random() * 0.8;
    const nearPath = layout.line.some((p) => Math.hypot(p.x - x, p.z - z) < clear);
    const nearMosque = Math.hypot(layout.mosque.x - x, layout.mosque.z - z) < 8;
    const lift = MathUtils.smoothstep(Math.abs(x), 19, 48) * 2.5;
    if (!nearPath && !nearMosque) out.push({ x, y: layout.heightAt(z) + lift, z, s });
  }
  return out;
}

/** Cypresses always; broad and blossoming trees arrive from stage 2. */
function Trees({ layout, stage, uniforms }: Props) {
  const cypress = useRef<InstancedMesh>(null);
  const crowns = useRef<InstancedMesh>(null);
  const green = useSwaying(uniforms, "#12524a");
  const bloom = useSwaying(uniforms, "#ffffff");
  const tall = useMemo(() => spots(layout, 7, CYPRESS, 2.4), [layout]);
  const broad = useMemo(() => spots(layout, 41, BROAD, 2.2), [layout]);

  useLayoutEffect(() => {
    const a = cypress.current;
    const b = crowns.current;
    if (!a || !b) return;
    tall.forEach(({ x, y, z, s }, i) => setInstance(a, i, x, y + s, z, s));
    a.count = tall.length;
    const colour = new Color();
    const tints = ["#2f7d5a", "#d98aa0", "#3f8f66", "#f0b7c4", "#c9a03c"];
    broad.forEach(({ x, y, z, s }, i) => {
      setInstance(b, i, x, y + 0.8 * s, z, s);
      b.setColorAt(i, colour.set(tints[stage >= 4 ? i % tints.length : i % 2 ? 0 : 2]));
    });
    b.count = Math.min(broad.length, Math.max(0, stage - 1) * 10);
    for (const mesh of [a, b]) {
      mesh.instanceMatrix.needsUpdate = true;
      if (mesh.instanceColor) mesh.instanceColor.needsUpdate = true;
      mesh.computeBoundingSphere();
    }
  }, [tall, broad, stage]);

  return (
    <>
      <instancedMesh ref={cypress} args={[undefined, undefined, CYPRESS]} material={green}>
        <coneGeometry args={[0.45, 2.1, 7]} />
      </instancedMesh>
      <instancedMesh ref={crowns} args={[undefined, undefined, BROAD]} material={bloom}>
        <icosahedronGeometry args={[0.75, 0]} />
      </instancedMesh>
    </>
  );
}

const DOME_PROFILE = [
  [2, 0], [2.18, 0.55], [2.12, 1.15], [1.75, 1.75], [1.05, 2.3], [0.4, 2.75], [0, 3.2],
].map(([x, y]) => new Vector2(x, y));

function Mosque({ layout, stage }: Props) {
  const dome = useDisposable(() => new LatheGeometry(DOME_PROFILE, 28), []);
  const stone = <meshLambertMaterial color="#6aa59d" emissive="#123b3d" />;
  const gilt = <meshLambertMaterial color="#dcb23c" emissive="#54400b" />;
  const lamp = <meshBasicMaterial color="#ffd978" />;
  const s = layout.mosqueScale;
  const strength = 0.34 + stage * 0.08;
  const halo = useShader(
    () => ({
      uniforms: { strength: { value: strength } },
      vertexShader: /* glsl */ `
        varying vec2 vUv;
        void main() {
          vUv = uv;
          vec4 centre = modelViewMatrix * vec4(0.0, 0.0, 0.0, 1.0);
          centre.xy += position.xy * abs(length(modelMatrix[1].xyz));
          gl_Position = projectionMatrix * centre;
        }
      `,
      fragmentShader: /* glsl */ `
        uniform float strength;
        varying vec2 vUv;
        void main() {
          float d = length(vUv - 0.5) * 2.0;
          gl_FragColor = vec4(1.0, 0.72, 0.25, pow(max(1.0 - d, 0.0), 2.0) * strength);
          #include <colorspace_fragment>
        }
      `,
      transparent: true,
      depthWrite: false,
      blending: AdditiveBlending,
    }),
    [strength],
  );

  return (
    <group position={layout.mosque} scale={[s * layout.side, s, s]}>
      <mesh position={[0, 1.2, 0]}>
        <boxGeometry args={[6, 2.4, 3.2]} />
        {stone}
      </mesh>
      <mesh position={[0, 2.55, 0]}>
        <cylinderGeometry args={[2.05, 2.25, 0.5, 28]} />
        {gilt}
      </mesh>
      <mesh geometry={dome} position={[0, 2.8, 0]}>
        {gilt}
      </mesh>
      <mesh position={[0, 6.3, 0]}>
        <cylinderGeometry args={[0.05, 0.05, 0.7, 6]} />
        {gilt}
      </mesh>
      <mesh position={[0, 6.85, 0]} rotation-z={0.9}>
        <torusGeometry args={[0.28, 0.07, 6, 20, Math.PI * 1.55]} />
        {lamp}
      </mesh>

      <group position={[4, 0, 0.2]}>
        <mesh position={[0, 3.4, 0]}>
          <cylinderGeometry args={[0.48, 0.62, 6.8, 12]} />
          {stone}
        </mesh>
        <mesh position={[0, 6.2, 0]}>
          <cylinderGeometry args={[0.85, 0.65, 0.35, 12]} />
          {gilt}
        </mesh>
        <mesh position={[0, 7.25, 0]}>
          <cylinderGeometry args={[0.38, 0.38, 0.9, 10]} />
          {lamp}
        </mesh>
        <mesh position={[0, 8.45, 0]}>
          <coneGeometry args={[0.66, 1.6, 12]} />
          {gilt}
        </mesh>
      </group>

      {/* Arched doorway and windows lit from inside. */}
      {[
        [0, 0.6, 0.55],
        [-1.9, 1, 0.3],
        [1.9, 1, 0.3],
      ].map(([x, y, r]) => (
        <group key={x} position={[x, y, 1.62]}>
          <mesh position={[0, -y / 2, 0]}>
            <planeGeometry args={[r * 2, y]} />
            {lamp}
          </mesh>
          <mesh>
            <circleGeometry args={[r, 20, 0, Math.PI]} />
            {lamp}
          </mesh>
        </group>
      ))}

      <mesh material={halo} position={[0.4, 4.6, -2.4]} scale={11 + stage} renderOrder={-1} frustumCulled={false}>
        <planeGeometry args={[1, 1]} />
      </mesh>
    </group>
  );
}

export function Scene(props: Props) {
  return (
    <>
      <Light {...props} />
      <Sky {...props} />
      <Ground {...props} />
      <Road {...props} />
      <Trees {...props} />
      <Mosque {...props} />
      <Life {...props} />
    </>
  );
}
