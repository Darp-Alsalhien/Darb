import { DoubleSide } from "three";

import type { SharedUniforms } from "../../engine/types";
import { useShader } from "../../engine/three/gpu";

/** Morning light, shared by every shader of the garden. `g` is the growth, 0-1. */
export const LIGHT = /* glsl */ `
vec3 daylight(vec3 n, float g) {
vec3 sky = mix(vec3(0.66, 0.54, 0.76), vec3(0.62, 0.72, 0.86), g);
vec3 ground = mix(vec3(0.42, 0.26, 0.34), vec3(0.46, 0.4, 0.24), g);
vec3 sun = mix(vec3(0.78, 0.44, 0.34), vec3(0.78, 0.68, 0.45), g);
return mix(ground, sky, n.y * 0.5 + 0.5) + sun * max(dot(n, normalize(vec3(-0.55, 0.62, 0.5))), 0.0);
}
`;

/**
 * Vertex-coloured, sunlit, double-sided. `sway` bends tall parts in the wind.
 * `born` (instance attribute, seconds) makes a plant spring up from the ground.
 * `from` hides the mesh until that growth stage, then raises it.
 */
export function useGardenMaterial(uniforms: SharedUniforms, { sway = 0, grows = false, from = -1 } = {}) {
  return useShader(
    () => ({
      uniforms: {
        uTime: uniforms.uTime,
        uGrowth: uniforms.uGrowth,
        uSway: { value: sway },
        uFrom: { value: from },
      },
      defines: grows ? { GROWS: "" } : {},
      side: DoubleSide,
      vertexShader: /* glsl */ `
attribute vec3 tint;
attribute vec2 fx;
#ifdef GROWS
attribute float born;
#endif
uniform float uTime, uGrowth, uSway, uFrom;
varying vec3 vTint;
varying vec3 vNormal2;
varying float vGlow;
void main() {
vec3 p = position;
if (fx.y > 0.5) p = mix(vec3(0.0, 1.6, 0.0), p, smoothstep(5.1, 5.95, uGrowth));
if (uFrom >= 0.0) p.y *= smoothstep(uFrom - 0.9, uFrom - 0.05, uGrowth);
mat4 model = modelMatrix;
#ifdef USE_INSTANCING
model = modelMatrix * instanceMatrix;
#endif
#ifdef GROWS
float age = max(uTime - born, 0.0);
float spring = 1.0 - exp(-3.2 * age) * cos(9.0 * age);
p.y *= spring;
p.xz *= smoothstep(0.0, 0.9, age) * 0.6 + spring * 0.4;
#endif
vec4 world = model * vec4(p, 1.0);
float wind = sin(uTime * 1.5 + world.x * 0.45 + world.z * 0.6) + 0.4 * sin(uTime * 3.1 + world.x);
world.x += wind * p.y * p.y * uSway;
world.z += wind * p.y * p.y * uSway * 0.4;
vTint = tint;
#ifdef USE_INSTANCING_COLOR
vTint *= instanceColor;
#endif
vGlow = fx.x;
vNormal2 = mat3(model) * normal;
gl_Position = uFrom >= 0.0 && uGrowth < uFrom - 0.9 ? vec4(0.0, 0.0, 2.0, 1.0) : projectionMatrix * viewMatrix * world;
}
`,
      fragmentShader: /* glsl */ `
uniform float uTime, uGrowth;
varying vec3 vTint;
varying vec3 vNormal2;
varying float vGlow;
${LIGHT}
void main() {
vec3 n = normalize(vNormal2) * (gl_FrontFacing ? 1.0 : -1.0);
vec3 c = vTint * daylight(n, uGrowth / 6.0);
c = mix(c, vTint * (1.15 + 0.15 * sin(uTime * 2.0)), vGlow * 0.6);
gl_FragColor = vec4(c, 1.0);
#include <colorspace_fragment>
}
`,
    }),
    [uniforms, sway, grows, from],
  );
}
