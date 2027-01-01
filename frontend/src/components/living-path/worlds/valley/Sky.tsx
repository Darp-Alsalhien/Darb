import { useFrame } from "@react-three/fiber";
import { useMemo, useRef } from "react";
import { Color, MeshBasicMaterial, PlaneGeometry, Vector3 } from "three";

import type { WorldProps } from "../../engine/types";
import { NOISE, fullScreenTriangle, poke, useDisposable, useShader } from "../../engine/three/gpu";
import { seeded } from "../../engine/three/path";
import type { ValleyLayout } from "./layout";

const probe = new Vector3();

/** Night to golden dawn: gradient, stars, moon, rising sun and its rays. */
function SkyDome({ layout, uniforms }: WorldProps<ValleyLayout>) {
  const view = useMemo(
    () => ({ uHorizon: { value: 0.75 }, uSunX: { value: 0.7 }, uAspect: { value: 1 } }),
    [],
  );
  const geometry = useDisposable(() => fullScreenTriangle(), []);
  const material = useShader(
    () => ({
      uniforms: { ...view, uTime: uniforms.uTime, uGrowth: uniforms.uGrowth, uMoonX: { value: layout.side > 0 ? 0.15 : 0.85 } },
      vertexShader: /* glsl */ `
        varying vec2 vUv;
        void main() { vUv = position.xy * 0.5 + 0.5; gl_Position = vec4(position.xy, 1.0, 1.0); }
      `,
      fragmentShader: /* glsl */ `
        uniform float uTime, uGrowth, uHorizon, uSunX, uMoonX, uAspect;
        varying vec2 vUv;
        ${NOISE}
        vec3 tri(vec3 night, vec3 violet, vec3 dawn, float g) {
          return g < 0.5 ? mix(night, violet, g * 2.0) : mix(violet, dawn, g * 2.0 - 1.0);
        }
        void main() {
          float g = uGrowth / 6.0;
          float h = clamp((vUv.y - uHorizon) / max(1.0 - uHorizon, 0.05), 0.0, 1.0);
          vec3 low = tri(vec3(0.035, 0.13, 0.22), vec3(0.45, 0.26, 0.42), vec3(1.0, 0.76, 0.36), g);
          vec3 mid = tri(vec3(0.015, 0.055, 0.13), vec3(0.17, 0.17, 0.39), vec3(0.93, 0.52, 0.45), g);
          vec3 top = tri(vec3(0.005, 0.015, 0.05), vec3(0.03, 0.07, 0.2), vec3(0.24, 0.45, 0.68), g);
          vec3 c = h < 0.45 ? mix(low, mid, h / 0.45) : mix(mid, top, (h - 0.45) / 0.55);

          vec2 p = vec2(vUv.x * uAspect, vUv.y);
          // Stars fade as day comes.
          vec2 cell = floor(p * 55.0);
          float seed = hash(cell);
          vec2 at = fract(p * 55.0) - 0.5 - (vec2(hash(cell + 3.1), hash(cell + 7.7)) - 0.5) * 0.6;
          float star = step(0.9, seed) * smoothstep(0.16, 0.0, length(at));
          c += star * (0.55 + 0.45 * sin(uTime * 2.0 + seed * 40.0)) * (1.0 - g * 0.95) * step(uHorizon, vUv.y);

          // Crescent moon.
          vec2 moon = p - vec2(uMoonX * uAspect, uHorizon + (1.0 - uHorizon) * 0.64);
          float disc = smoothstep(0.034, 0.031, length(moon)) * smoothstep(0.028, 0.033, length(moon - vec2(0.016, 0.01)));
          c += (disc * vec3(0.97, 0.95, 0.88) + smoothstep(0.17, 0.0, length(moon)) * vec3(0.12, 0.16, 0.2)) * (1.0 - g * 0.85);

          // Sun behind the mosque, with slow rays.
          vec2 sun = p - vec2(uSunX * uAspect, uHorizon + mix(-0.12, 0.1, g));
          float d = length(sun);
          float a = atan(sun.y, sun.x);
          float rays = pow(0.5 + 0.5 * sin(a * 15.0 + uTime * 0.12), 3.0) + pow(0.5 + 0.5 * sin(a * 9.0 - uTime * 0.08), 4.0);
          float dawn = smoothstep(0.15, 1.0, g);
          c += vec3(1.0, 0.72, 0.35) * dawn * (rays * 0.22 * smoothstep(0.75, 0.0, d) + 0.6 * smoothstep(0.34, 0.0, d));
          c = mix(c, vec3(1.0, 0.95, 0.72), smoothstep(0.075, 0.07, d) * smoothstep(0.45, 0.75, g));

          // Thin clouds catch the dawn.
          float cloud = noise(vec2(p.x * 3.0 + uTime * 0.012, p.y * 16.0)) * noise(vec2(p.x * 7.0 - uTime * 0.02, p.y * 30.0));
          c = mix(c, mix(vec3(0.07, 0.14, 0.24), vec3(1.0, 0.72, 0.62), g), smoothstep(0.3, 0.65, cloud) * 0.55 * step(uHorizon, vUv.y));
          gl_FragColor = vec4(c, 1.0); // authored in sRGB
        }
      `,
      depthWrite: false,
    }),
    [view, uniforms, layout],
  );

  useFrame(({ camera, size }) => {
    probe.set(0, layout.heightAt(layout.zFar) + 0.5, layout.zFar - 5).project(camera);
    poke(view.uHorizon, Math.min(0.9, (probe.y + 1) / 2));
    probe.copy(layout.mosque).project(camera);
    poke(view.uSunX, (probe.x + 1) / 2);
    poke(view.uAspect, size.width / size.height);
  });

  return <mesh geometry={geometry} material={material} renderOrder={-10} frustumCulled={false} />;
}

/** A jagged silhouette of hills standing across the valley. */
function Ridge({ layout, uniforms, z, height, seed, night, dawn }: WorldProps<ValleyLayout> & {
  z: number; height: number; seed: number; night: string; dawn: string;
}) {
  const geometry = useDisposable(() => {
    const random = seeded(seed);
    const plane = new PlaneGeometry(180, 1, 90, 1);
    const position = plane.attributes.position;
    const base = layout.heightAt(layout.zFar);
    const tops: number[] = [];
    for (let i = 0; i <= 90; i++) {
      tops.push(base + height * (0.45 + 0.35 * Math.sin(i * 0.23 + seed) + 0.2 * Math.sin(i * 0.61 + seed * 3) + 0.15 * random()));
    }
    for (let i = 0; i <= 90; i++) {
      position.setY(i, tops[i]);
      position.setY(i + 91, -6);
    }
    return plane;
  }, [layout, height, seed]);
  const material = useDisposable(() => new MeshBasicMaterial({ fog: false }), []);
  const colours = useRef({ night: new Color(night), dawn: new Color(dawn) });
  const ref = useRef<MeshBasicMaterial>(material);
  useFrame(() => {
    ref.current = material;
    ref.current.color.lerpColors(colours.current.night, colours.current.dawn, uniforms.uGrowth.value / 6);
  });
  return <mesh geometry={geometry} material={material} position={[0, 0, z]} />;
}

export function Sky(props: WorldProps<ValleyLayout>) {
  const { zFar } = props.layout;
  return (
    <>
      <SkyDome {...props} />
      <Ridge {...props} z={zFar - 13} height={4.6} seed={5} night="#0d2b40" dawn="#9a6a86" />
      <Ridge {...props} z={zFar - 7} height={2.6} seed={19} night="#0a2533" dawn="#4f4a68" />
    </>
  );
}
