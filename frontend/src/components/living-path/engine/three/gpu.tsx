/* eslint-disable react-refresh/only-export-components -- helper module, not a hot-reload boundary */
import { useEffect, useLayoutEffect, useMemo, useRef } from "react";
import {
  AdditiveBlending,
  BufferGeometry,
  Color,
  Float32BufferAttribute,
  InstancedMesh,
  Object3D,
  ShaderMaterial,
  type ShaderMaterialParameters,
  type Vector3,
} from "three";

import type { SharedUniforms } from "../types";
import { seeded } from "./path";

/** Create a geometry or material, and free it when replaced or unmounted. */
export function useDisposable<T extends { dispose: () => void }>(create: () => T, deps: unknown[]): T {
  // eslint-disable-next-line react-hooks/exhaustive-deps, react-hooks/use-memo
  const value = useMemo(create, deps);
  useEffect(() => () => value.dispose(), [value]);
  return value;
}

/** A ShaderMaterial that keeps the given uniform objects by reference. */
export function useShader(parameters: () => ShaderMaterialParameters, deps: unknown[] = []) {
  return useDisposable(() => new ShaderMaterial(parameters()), deps);
}

/**
 * Per-frame write to a uniform or other mutable box. The React compiler lint
 * rejects direct assignment to values that came from props or hooks.
 */
export function poke<T>(box: { value: T }, value: T) {
  box.value = value;
}

const dummy = new Object3D();

/** Write one instance transform. Set instanceMatrix.needsUpdate afterwards. */
export function setInstance(
  mesh: InstancedMesh,
  index: number,
  x: number,
  y: number,
  z: number,
  scale: number | [number, number, number],
  rotation: [number, number, number] = [0, 0, 0],
) {
  dummy.position.set(x, y, z);
  dummy.rotation.set(...rotation);
  if (typeof scale === "number") dummy.scale.setScalar(scale);
  else dummy.scale.set(...scale);
  dummy.updateMatrix();
  mesh.setMatrixAt(index, dummy.matrix);
}

/** GLSL value noise: `noise(vec2)` returns 0-1. */
export const NOISE = /* glsl */ `
  float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
  float noise(vec2 p) {
    vec2 i = floor(p), f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
  }
`;

const glowVertex = /* glsl */ `
  uniform float billboard;
  varying vec2 vUv;
  varying vec3 vColor;
  void main() {
    vUv = uv;
    vColor = instanceColor;
    if (billboard > 0.5) {
      vec4 centre = modelViewMatrix * instanceMatrix * vec4(0.0, 0.0, 0.0, 1.0);
      centre.xy += position.xy * vec2(length(instanceMatrix[0].xyz), length(instanceMatrix[1].xyz));
      gl_Position = projectionMatrix * centre;
    } else {
      gl_Position = projectionMatrix * modelViewMatrix * instanceMatrix * vec4(position, 1.0);
    }
  }
`;

const glowFragment = /* glsl */ `
  varying vec2 vUv;
  varying vec3 vColor;
  void main() {
    float d = length(vUv - 0.5) * 2.0;
    gl_FragColor = vec4(vColor, pow(max(1.0 - d, 0.0), 2.0));
    #include <colorspace_fragment>
  }
`;

/**
 * Additive soft-glow material for an instancedMesh with a 1x1 plane and
 * instance colours. `billboard` turns each quad to the camera.
 */
export function GlowMaterial({ billboard = true }: { billboard?: boolean }) {
  const material = useShader(
    () => ({
      vertexShader: glowVertex,
      fragmentShader: glowFragment,
      uniforms: { billboard: { value: billboard ? 1 : 0 } },
      transparent: true,
      depthWrite: false,
      blending: AdditiveBlending,
    }),
    [billboard],
  );
  return <primitive object={material} attach="material" />;
}

type MotesProps = {
  uniforms: SharedUniforms;
  count: number;
  /** Centre and full size of the box the motes live in. */
  centre: [number, number, number];
  size: [number, number, number];
  colour: string;
  pointSize?: number;
  /** Wander distance. */
  wander?: number;
  /** Upward drift in units per second; they wrap inside the box. */
  rise?: number;
  seed?: number;
  opacity?: number;
};

/** GPU-animated glowing particles in one draw call. */
export function Motes({ uniforms, count, centre, size, colour, pointSize = 9, wander = 0.7, rise = 0, seed = 11, opacity = 1 }: MotesProps) {
  const [cx, cy, cz] = centre;
  const [sx, sy, sz] = size;
  const geometry = useDisposable(() => {
    const random = seeded(seed);
    const positions: number[] = [];
    const phases: number[] = [];
    for (let i = 0; i < count; i++) {
      positions.push((random() - 0.5) * sx, (random() - 0.5) * sy, (random() - 0.5) * sz);
      phases.push(random() * 6.283);
    }
    const points = new BufferGeometry();
    points.setAttribute("position", new Float32BufferAttribute(positions, 3));
    points.setAttribute("phase", new Float32BufferAttribute(phases, 1));
    return points;
  }, [count, sx, sy, sz, seed]);

  const material = useShader(
    () => ({
      uniforms: {
        uTime: uniforms.uTime,
        uPixel: uniforms.uPixel,
        uColour: { value: new Color(colour) },
        uSize: { value: pointSize },
        uWander: { value: wander },
        uRise: { value: rise },
        uHeight: { value: sy },
        uOpacity: { value: opacity },
      },
      vertexShader: /* glsl */ `
        attribute float phase;
        uniform float uTime, uPixel, uSize, uWander, uRise, uHeight;
        varying float vPulse;
        void main() {
          vec3 p = position;
          p.x += sin(uTime * 0.5 + phase * 3.0) * uWander;
          p.z += cos(uTime * 0.4 + phase * 2.0) * uWander;
          p.y += sin(uTime * 0.9 + phase) * uWander * 0.4;
          if (uRise != 0.0) p.y = mod(p.y + uTime * uRise + uHeight * 0.5, uHeight) - uHeight * 0.5;
          vPulse = 0.55 + 0.45 * sin(uTime * 2.2 + phase * 5.0);
          gl_Position = projectionMatrix * modelViewMatrix * vec4(p, 1.0);
          gl_PointSize = uSize * uPixel;
        }
      `,
      fragmentShader: /* glsl */ `
        uniform vec3 uColour;
        uniform float uOpacity;
        varying float vPulse;
        void main() {
          float d = length(gl_PointCoord - 0.5) * 2.0;
          float a = smoothstep(1.0, 0.1, d) * 0.55 + smoothstep(0.35, 0.0, d);
          gl_FragColor = vec4(uColour, a * vPulse * uOpacity);
          #include <colorspace_fragment>
        }
      `,
      transparent: true,
      depthWrite: false,
      blending: AdditiveBlending,
    }),
    [uniforms, colour, pointSize, wander, rise, sy, opacity],
  );

  return <points geometry={geometry} material={material} position={[cx, cy, cz]} frustumCulled={false} />;
}

/** Full-screen gradient sky (bottom, middle, top), drawn behind everything. */
export function Backdrop({ colours }: { colours: [string, string, string] }) {
  const [bottom, middle, top] = colours;
  const geometry = useDisposable(() => fullScreenTriangle(), []);
  const material = useShader(
    () => ({
      uniforms: {
        uBottom: { value: new Color(bottom) },
        uMiddle: { value: new Color(middle) },
        uTop: { value: new Color(top) },
      },
      vertexShader: /* glsl */ `
        varying float vY;
        void main() { vY = position.y * 0.5 + 0.5; gl_Position = vec4(position.xy, 1.0, 1.0); }
      `,
      fragmentShader: /* glsl */ `
        uniform vec3 uBottom, uMiddle, uTop;
        varying float vY;
        void main() {
          vec3 c = vY < 0.55 ? mix(uBottom, uMiddle, vY / 0.55) : mix(uMiddle, uTop, (vY - 0.55) / 0.45);
          gl_FragColor = vec4(c, 1.0);
          #include <colorspace_fragment>
        }
      `,
      depthWrite: false,
    }),
    [bottom, middle, top],
  );
  return <mesh geometry={geometry} material={material} renderOrder={-10} frustumCulled={false} />;
}

export function fullScreenTriangle() {
  const triangle = new BufferGeometry();
  triangle.setAttribute("position", new Float32BufferAttribute([-1, -1, 0, 3, -1, 0, -1, 3, 0], 3));
  return triangle;
}

type StationMeshProps = {
  stations: Vector3[];
  completed: number;
  /** Height above the station point. */
  y?: number;
  scale?: number;
  colours: { lit: string; next: string; dim: string };
  /** The geometry and material of one station. */
  children: React.ReactNode;
};

/** One instanced shape per station, coloured by lit / next / dim. */
export function StationMesh({ stations, completed, y = 0, scale = 1, colours, children }: StationMeshProps) {
  const ref = useRef<InstancedMesh>(null);
  const { lit, next, dim } = colours;
  useLayoutEffect(() => {
    const mesh = ref.current;
    if (!mesh) return;
    const colour = new Color();
    stations.forEach((p, i) => {
      setInstance(mesh, i, p.x, p.y + y, p.z, scale * (i === completed ? 1.35 : 1));
      mesh.setColorAt(i, colour.set(i < completed ? lit : i === completed ? next : dim));
    });
    mesh.instanceMatrix.needsUpdate = true;
    if (mesh.instanceColor) mesh.instanceColor.needsUpdate = true;
    mesh.computeBoundingSphere();
  }, [stations, completed, y, scale, lit, next, dim]);
  return (
    <instancedMesh ref={ref} args={[undefined, undefined, stations.length]}>
      {children}
    </instancedMesh>
  );
}
