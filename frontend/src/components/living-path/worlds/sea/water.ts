import { NOISE } from "../../engine/three/gpu";

/** The far sea curves away, which leaves sky above a path that is still seen from high up. */
export const BEND_FROM = 15;
export const bendOf = (tall: boolean) => (tall ? 0.0042 : 0.0026);

const calmOf = (g: number) => 1 - 0.6 * Math.min(1, Math.max(0, g - 5));

/** The same waves as the shaders, for things that float. */
export function waveAt(x: number, z: number, t: number, g: number) {
  const far = Math.min(1, Math.max(0, Math.max(-z - 11, Math.abs(x) - 19, z - 15) / 16));
  return (
    (0.13 + 0.4 * far) * calmOf(g) *
    (0.55 * Math.sin((x * 0.35 + z * 0.93) * 1.05 + t * 1.2) +
      0.3 * Math.sin((x * -0.8 + z * 0.6) * 1.7 + t * 1.6) +
      0.15 * Math.sin((x * 0.95 + z * 0.3) * 2.9 + t * 2.3))
  );
}

/** Needs uniforms uTime, uGrowth, uBend. */
export const WATER = /* glsl */ `
  uniform float uTime, uGrowth, uBend;
  float bend(float z) { float d = max(-z - ${BEND_FROM.toFixed(1)}, 0.0); return uBend * d * d; }
  vec3 wave(vec2 p) {
    float far = clamp(max(max(-p.y - 11.0, abs(p.x) - 19.0), p.y - 15.0) / 16.0, 0.0, 1.0);
    float amp = (0.13 + 0.4 * far) * (1.0 - 0.6 * clamp(uGrowth - 5.0, 0.0, 1.0));
    vec2 a = vec2(0.35, 0.93) * 1.05, b = vec2(-0.8, 0.6) * 1.7, c = vec2(0.95, 0.3) * 2.9;
    float pa = dot(p, a) + uTime * 1.2, pb = dot(p, b) + uTime * 1.6, pc = dot(p, c) + uTime * 2.3;
    return amp * vec3(
      0.55 * sin(pa) + 0.3 * sin(pb) + 0.15 * sin(pc),
      0.55 * a * cos(pa) + 0.3 * b * cos(pb) + 0.15 * c * cos(pc));
  }
`;

/**
 * Sky colour at azimuth and elevation above the sea's horizon (radians).
 * Needs uniforms uGrowth, uTime, uMoon, uSun; includes NOISE.
 */
export const SKY = /* glsl */ `
  uniform vec2 uMoon, uSun;
  ${NOISE}
  vec3 skyColour(vec2 q) {
    float g = uGrowth, e = max(q.y, 0.0);
    float dawn = smoothstep(5.0, 6.0, g);
    float part = smoothstep(4.0, 5.0, g);
    vec3 low = mix(vec3(0.16, 0.5, 0.52), vec3(1.0, 0.86, 0.5), dawn);
    vec3 mid = mix(vec3(0.03, 0.38, 0.40), vec3(0.97, 0.55, 0.46), dawn);
    vec3 top = mix(vec3(0.012, 0.11, 0.19), vec3(0.10, 0.50, 0.58), dawn);
    vec3 c = mix(mid, top, smoothstep(0.04, 0.26, e));
    c = mix(c, low, exp(-e * mix(26.0, 17.0, dawn)) * 0.92);

    float off = (e - 0.085 - q.x * 0.11 * sign(uMoon.x)) / 0.036;
    float band = exp(-off * off) * part * (1.0 - 0.75 * dawn);
    float dust = noise(q * vec2(17.0, 60.0));
    c += band * (vec3(0.34, 0.42, 0.55) * dust + vec3(0.3, 0.12, 0.2) * noise(q * vec2(34.0, 90.0)));
    vec2 cell = q * 210.0;
    float star = step(0.985 - band * 0.09, hash(floor(cell))) * smoothstep(0.42, 0.0, length(fract(cell) - 0.5));
    c += star * (0.55 + 0.45 * sin(uTime * 2.0 + hash(floor(cell) + 3.0) * 6.3)) * (1.0 - 0.8 * dawn) * smoothstep(0.012, 0.05, e);

    vec2 m = q - uMoon;
    float d = length(m);
    float disc = smoothstep(0.024, 0.022, d) * smoothstep(0.019, 0.023, length(m - vec2(0.011 * sign(uMoon.x), 0.006)));
    c += (vec3(0.55, 0.95, 0.85) * exp(-d * 24.0) * 0.45 + vec3(1.0, 0.95, 0.8) * disc) * (1.0 - 0.85 * dawn);

    vec2 s = q - uSun;
    float r = length(s);
    float rays = 0.5 + 0.5 * sin(atan(s.y, s.x) * 14.0 + uTime * 0.25);
    c += dawn * (vec3(1.0, 0.6, 0.2) * (exp(-r * 10.0) * 0.26 + rays * exp(-r * 6.0) * 0.08));
    c = mix(c, vec3(1.0, 0.72, 0.22), dawn * smoothstep(0.05, 0.035, r));

    float n = noise(q * vec2(5.0, 34.0) + vec2(uTime * 0.025, 0.0)) * 0.65 + noise(q * vec2(13.0, 80.0) - vec2(uTime * 0.04, 0.0)) * 0.35;
    float open = part * (1.0 - smoothstep(0.25, 0.75, abs(q.x)) * 0.5);
    float cloud = smoothstep(0.46 + open * 0.3, 0.78 + open * 0.3, n) * smoothstep(0.006, 0.05, e);
    vec3 cloudy = mix(mix(vec3(0.04, 0.19, 0.24), vec3(0.42, 0.78, 0.7), dawn), low, smoothstep(0.62, 0.46, n) * 0.5 + exp(-e * 22.0) * 0.25);
    return min(mix(c, cloudy, cloud * mix(0.85, 0.6, dawn)), vec3(0.94));
  }
`;
