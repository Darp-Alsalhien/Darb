import { AdditiveBlending, type ShaderMaterialParameters } from "three";

import type { SharedUniforms } from "../../engine/types";
import { WATER } from "./water";

/** A warm broken reflection lying on the waves: a 1x1 plane from the light towards the viewer. */
export function reflection(uniforms: SharedUniforms, bend: number): ShaderMaterialParameters {
  return {
    uniforms: { uTime: uniforms.uTime, uGrowth: uniforms.uGrowth, uBend: { value: bend } },
    vertexShader: /* glsl */ `
      ${WATER}
      varying vec2 vUv;
      varying vec3 vColour;
      varying float vSeed;
      void main() {
        vUv = position.xy + 0.5;
        vec4 local = vec4(position.x, 0.0, 0.5 - position.y, 1.0);
        vec4 p = modelMatrix * instanceMatrix * local;
        vSeed = instanceMatrix[3].x;
        vColour = instanceColor;
        p.y = wave(p.xz).x + 0.035;
        gl_Position = projectionMatrix * viewMatrix * p;
      }
    `,
    fragmentShader: /* glsl */ `
      uniform float uTime;
      varying vec2 vUv;
      varying vec3 vColour;
      varying float vSeed;
      void main() {
        float along = 1.0 - vUv.y;
        float sway = sin(along * 23.0 - uTime * 2.4 + vSeed) * 0.13 * (0.3 + along);
        float width = 1.0 - smoothstep(0.08, 0.4, abs(vUv.x - 0.5 + sway));
        float broken = smoothstep(-0.35, 0.8, sin(along * 46.0 - uTime * 3.1 + vSeed * 2.0));
        gl_FragColor = vec4(vColour, width * broken * pow(1.0 - along, 1.3) * smoothstep(0.0, 0.12, along));
      }
    `,
    transparent: true,
    depthWrite: false,
    blending: AdditiveBlending,
  };
}
