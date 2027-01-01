import { BufferGeometry, Color, Float32BufferAttribute, LinearSRGBColorSpace, type Matrix4, type ShaderMaterialParameters } from "three";

import type { SharedUniforms } from "../../engine/types";
import { WATER } from "./water";

/** A colour kept as authored, for shaders that write sRGB directly. */
export const raw = (style: string) => new Color().setStyle(style, LinearSRGBColorSpace);

/** One part of a merged shape. `glow` colours are not shaded by the light. */
export type Part = [geometry: BufferGeometry, colour: string, place?: Matrix4, glow?: boolean];

/** Merge parts into one faceted geometry with vertex colours; frees the parts. */
export function merge(parts: Part[]): BufferGeometry {
  const position: number[] = [];
  const colour: number[] = [];
  for (const [geometry, style, place, glow] of parts) {
    const flat = geometry.index ? geometry.toNonIndexed() : geometry;
    if (place) flat.applyMatrix4(place);
    const c = raw(style).multiplyScalar(glow ? 2 : 1);
    const p = flat.getAttribute("position");
    for (let i = 0; i < p.count; i++) {
      position.push(p.getX(i), p.getY(i), p.getZ(i));
      colour.push(c.r, c.g, c.b);
    }
    flat.dispose();
    geometry.dispose();
  }
  const out = new BufferGeometry();
  out.setAttribute("position", new Float32BufferAttribute(position, 3));
  out.setAttribute("color", new Float32BufferAttribute(colour, 3));
  out.computeVertexNormals();
  return out;
}

/**
 * Moonlit (later sunlit) faceted material for merged shapes, instanced or not.
 * `from` >= 0: the shape grows in between that growth stage and the next.
 */
export function solid(uniforms: SharedUniforms, bend: number, from = -1, fog = 0.55): ShaderMaterialParameters {
  return {
    uniforms: { uTime: uniforms.uTime, uGrowth: uniforms.uGrowth, uBend: { value: bend }, uFrom: { value: from } },
    vertexColors: true,
    vertexShader: /* glsl */ `
      ${WATER}
      uniform float uFrom;
      varying vec3 vColour, vNormal;
      varying float vFar, vUp;
      void main() {
        float grow = uFrom < 0.0 ? 1.0 : smoothstep(uFrom, uFrom + 1.0, uGrowth);
        vec4 p = vec4(position * grow, 1.0);
        vec3 n = normal;
        vColour = color;
        #ifdef USE_INSTANCING
          p = instanceMatrix * p;
          n = mat3(instanceMatrix) * n;
          #ifdef USE_INSTANCING_COLOR
            if (color.r + color.g + color.b < 3.0 && max(color.r, max(color.g, color.b)) <= 1.0) vColour *= instanceColor;
          #endif
        #endif
        p = modelMatrix * p;
        vNormal = normalize(mat3(modelMatrix) * n);
        vUp = p.y;
        p.y -= bend(p.z);
        vFar = clamp((-p.z - 22.0) / 40.0, 0.0, 1.0);
        gl_Position = projectionMatrix * viewMatrix * p;
      }
    `,
    fragmentShader: /* glsl */ `
      uniform float uGrowth;
      varying vec3 vColour, vNormal;
      varying float vFar, vUp;
      void main() {
        float dawn = smoothstep(5.0, 6.0, uGrowth);
        vec3 c = vColour;
        if (max(c.r, max(c.g, c.b)) > 1.0) c *= 0.5;
        else {
          vec3 n = normalize(vNormal);
          float key = max(dot(n, normalize(vec3(-0.45, 0.7, 0.55))), 0.0);
          c *= mix(vec3(0.42, 0.62, 0.68), vec3(0.78, 0.6, 0.62), dawn) + key * mix(vec3(0.6, 0.75, 0.7), vec3(0.75, 0.55, 0.3), dawn);
          c += vec3(0.03, 0.22, 0.2) * smoothstep(0.35, 0.0, vUp) * (1.0 - dawn);
        }
        c = mix(c, mix(vec3(0.12, 0.36, 0.40), vec3(0.93, 0.62, 0.5), dawn), vFar * ${fog.toFixed(2)});
        gl_FragColor = vec4(c, 1.0);
      }
    `,
  };
}
