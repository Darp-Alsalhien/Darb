import { useShader } from "../../engine/three/gpu";
import type { SharedUniforms } from "../../engine/types";

/**
 * Cut-crystal shading for an instancedMesh with instance colours and flat
 * faces. From stage 6 a pulse of light runs from the first instance to the last.
 */
export function useFacets(uniforms: SharedUniforms, pulse = false) {
  return useShader(
    () => ({
      uniforms: { uTime: uniforms.uTime, uGrowth: uniforms.uGrowth, uPulse: { value: pulse ? 1 : 0 } },
      vertexShader: /* glsl */ `
        uniform float uTime, uGrowth, uPulse;
        varying vec3 vN, vColor;
        varying float vWave, vSeed;
        void main() {
          vN = normalize(mat3(modelViewMatrix) * mat3(instanceMatrix) * normal);
          vColor = instanceColor;
          vSeed = float(gl_InstanceID);
          vWave = uPulse * smoothstep(5.5, 6.0, uGrowth) * pow(0.5 + 0.5 * sin(vSeed * 0.42 - uTime * 2.4), 8.0);
          gl_Position = projectionMatrix * modelViewMatrix * instanceMatrix * vec4(position * (1.0 + vWave * 0.22), 1.0);
        }
      `,
      fragmentShader: /* glsl */ `
        uniform float uTime;
        varying vec3 vN, vColor;
        varying float vWave, vSeed;
        void main() {
          vec3 n = normalize(vN);
          float light = max(dot(n, normalize(vec3(-0.45, 0.6, 0.65))), 0.0);
          float glint = pow(max(dot(n, normalize(vec3(sin(uTime * 0.7 + vSeed) * 0.6, 0.25, 0.8))), 0.0), 24.0);
          vec3 c = vColor * (0.4 + 0.85 * light) + vec3(0.9, 0.95, 1.0) * glint * 0.55;
          c += vec3(1.0, 0.95, 0.8) * vWave * 0.7;
          gl_FragColor = vec4(c, 1.0); // instance colours are used as sRGB
        }
      `,
    }),
    [uniforms, pulse],
  );
}
