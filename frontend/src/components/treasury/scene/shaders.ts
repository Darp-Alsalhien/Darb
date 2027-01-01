/** One vertex shader for every surface: it can scatter a mesh into shards and bring them back. */
export const VERTEX = /* glsl */ `
attribute vec3 aCenter;
attribute float aSeed;
uniform float uAssemble;
varying vec3 vWorld;
varying vec3 vNormal;
varying vec3 vLocal;
varying float vShard;

vec3 spin(vec3 v, vec3 k, float a) {
  return v * cos(a) + cross(k, v) * sin(a) + k * dot(k, v) * (1.0 - cos(a));
}

void main() {
  vec3 p = position;
  vec3 n = normal;
  vLocal = position;
  vShard = 0.0;
  if (uAssemble < 1.0) {
    float t = clamp((uAssemble - aSeed * 0.4) / 0.6, 0.0, 1.0);
    float k = pow(1.0 - t, 3.0);
    vec3 h = fract(sin(vec3(aSeed * 91.7, aSeed * 47.3, aSeed * 13.1) * 43.7) * 4375.85) - 0.5;
    vec3 axis = normalize(h + 0.001);
    float angle = k * (4.0 + 5.0 * aSeed);
    p = aCenter + spin(p - aCenter, axis, angle);
    n = spin(n, axis, angle);
    p += normalize(aCenter + h * 1.4 + 0.001) * k * (2.6 + 2.6 * aSeed);
    vShard = k;
  }
  vec4 world = modelMatrix * vec4(p, 1.0);
  vWorld = world.xyz;
  vNormal = normalize(mat3(modelMatrix) * n);
  gl_Position = projectionMatrix * viewMatrix * world;
}
`;

export const FRAGMENT = /* glsl */ `
uniform sampler2D uEnv;
uniform vec3 uColor;
uniform vec3 uColor2;
uniform float uTime;
uniform float uRough;
uniform float uGlow;
uniform float uOpacity;
uniform float uPattern;
uniform float uFreq;
uniform float uFill;
uniform float uMinY;
uniform float uMaxY;
uniform float uWave;
uniform vec3 uOrigin;
varying vec3 vWorld;
varying vec3 vNormal;
varying vec3 vLocal;
varying float vShard;

const float PI = 3.14159265;
const vec3 KEY = vec3(-0.5, 0.68, 0.54);

vec3 env(vec3 d, float rough) {
  vec2 uv = vec2(atan(d.z, d.x) / (2.0 * PI) + 0.5, asin(clamp(d.y, -1.0, 1.0)) / PI + 0.5);
  return textureLod(uEnv, uv, rough * 7.0).rgb * 4.0;
}
float hash(vec3 p) { return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453); }
float noise(vec3 p) {
  vec3 i = floor(p);
  vec3 f = fract(p);
  f = f * f * (3.0 - 2.0 * f);
  return mix(
    mix(mix(hash(i), hash(i + vec3(1, 0, 0)), f.x), mix(hash(i + vec3(0, 1, 0)), hash(i + vec3(1, 1, 0)), f.x), f.y),
    mix(mix(hash(i + vec3(0, 0, 1)), hash(i + vec3(1, 0, 1)), f.x), mix(hash(i + vec3(0, 1, 1)), hash(i + vec3(1, 1, 1)), f.x), f.y),
    f.z);
}
vec3 tone(vec3 c) {
  c = (c * (2.51 * c + 0.03)) / (c * (2.43 * c + 0.59) + 0.14);
  return pow(clamp(c, 0.0, 1.0), vec3(1.0 / 2.2));
}
// Grooves cut into metal: 1 rings, 2 star lattice, 3 flutes.
float engraving(vec3 p) {
  p *= uFreq;
  float line = 0.0;
  if (uPattern < 1.5) {
    line = abs(fract(p.y) - 0.5);
  } else if (uPattern < 2.5) {
    vec2 q = vec2(p.x + p.z * 0.7, p.y + p.z * 0.4);
    vec2 a = fract(q) - 0.5;
    float square = max(abs(a.x), abs(a.y));
    float diamond = (abs(a.x) + abs(a.y)) * 0.7071;
    line = abs(max(square, diamond) - 0.33);
  } else {
    line = abs(fract(atan(p.z, p.x) * 3.0) - 0.5);
  }
  // Grooves finer than a pixel would sparkle, so they fade out instead.
  float blur = length(fwidth(p));
  return mix(smoothstep(0.02, 0.11, line), 1.0, smoothstep(0.1, 0.34, blur));
}

void main() {
  vec3 V = normalize(cameraPosition - vWorld);
  vec3 N = normalize(vNormal);
  if (!gl_FrontFacing) N = -N;
  float groove = 1.0;
  if (uPattern > 0.5) {
    groove = engraving(vLocal);
    vec3 dpx = dFdx(vWorld);
    vec3 dpy = dFdy(vWorld);
    vec3 r1 = cross(dpy, N);
    vec3 r2 = cross(N, dpx);
    float det = dot(dpx, r1);
    vec3 grad = sign(det) * (dFdx(groove) * r1 + dFdy(groove) * r2);
    N = normalize(abs(det) * N - 0.014 * grad);
  }
  float ndv = clamp(dot(N, V), 0.0, 1.0);
  float fres = pow(1.0 - ndv, 3.0);
  vec3 R = reflect(-V, N);
  float key = max(dot(N, KEY), 0.0);
  vec3 col = vec3(0.0);
  float alpha = 1.0;

#if defined(GHOST)
  float h = (vWorld.y - uMinY) / max(uMaxY - uMinY, 0.001);
  float surface = uFill * 1.04 - 0.02
    + 0.022 * sin(vWorld.x * 6.0 + uTime * 1.9) + 0.016 * sin(vWorld.z * 8.0 - uTime * 1.4 + vWorld.x * 3.0);
  float wet = uFill > 0.001 ? smoothstep(0.008, -0.008, h - surface) : 0.0;
  float rim = pow(1.0 - ndv, 1.8);
  vec3 dark = vec3(0.018, 0.058, 0.072) + vec3(0.04, 0.12, 0.14) * key + env(R, 0.25) * 0.07
    + vec3(0.22, 0.62, 0.66) * rim * 0.9;
  float caustic = noise(vWorld * 5.0 + vec3(0.0, -uTime * 0.45, uTime * 0.2));
  vec3 light = mix(vec3(0.62, 0.17, 0.012), vec3(1.0, 0.52, 0.07), clamp(h / max(surface, 0.05), 0.0, 1.0))
    * (0.42 + 0.55 * key + 0.55 * caustic) + rim * vec3(0.9, 0.62, 0.22);
  col = mix(dark, light, wet);
  float edge = uFill > 0.001 && uFill < 0.999 ? exp(-pow((h - surface) * 46.0, 2.0)) : 0.0;
  col += vec3(1.5, 1.2, 0.6) * edge;
  alpha = clamp(mix(0.68 + 0.3 * rim, 0.96, wet) + edge, 0.0, 1.0);
  gl_FragColor = vec4(tone(col) * alpha, alpha);
  return;
#elif defined(METAL)
  vec3 refl = env(R, uRough);
  col = uColor * (refl * 0.95 + 0.1 + 0.3 * key) + mix(uColor, vec3(1.0), 0.6) * fres * refl * 0.55;
  col *= mix(0.4, 1.0, groove);
#elif defined(GLASS)
  vec3 refl = env(R, uRough);
  float thick = 0.3 + 0.7 * pow(1.0 - ndv, 1.5);
  col = uColor * (thick * 0.85 + env(-V, 0.5) * 0.25) + refl * (0.07 + 0.75 * fres) + uColor2 * fres * 0.8;
  col += vec3(1.0) * pow(max(dot(R, KEY), 0.0), 60.0) * 1.4;
  alpha = clamp(uOpacity + fres * 0.6 + pow(max(dot(R, KEY), 0.0), 60.0), 0.0, 1.0);
  // Premultiplied: reflections add light even where the glass is clear.
  gl_FragColor = vec4(tone(col) * clamp(alpha * 1.25, 0.0, 1.0), alpha * (gl_FrontFacing ? 1.0 : 0.6));
  return;
#elif defined(GEM)
  vec3 refracted = vec3(0.0);
  for (int i = 0; i < 3; i++) {
    vec3 r = refract(-V, N, 1.0 / (1.6 + 0.14 * float(i)));
    vec3 inner = normalize(floor(r * 2.6 + vLocal * 3.2) + 0.35);
    vec3 bounce = reflect(r, inner);
    float e = env(bounce, 0.02)[i];
    float facet = hash(floor(bounce * 2.2 + vLocal * 2.0));
    refracted[i] = e * 0.55 + facet * facet * 0.9;
  }
  col = uColor * (0.16 + refracted * 1.25) + refracted * refracted * 0.14 + env(R, 0.0) * (0.1 + 0.8 * fres);
  col += uColor2 * key * 0.35;
  float flash = pow(max(sin(dot(N, vec3(7.1, 3.3, 5.7)) * 2.3 + uTime * 1.7 + dot(V, N) * 9.0), 0.0), 28.0);
  col += vec3(1.3) * flash;
#elif defined(LIGHT)
  float flow = noise(vLocal * uFreq + vec3(0.0, -uTime * 0.9, uTime * 0.3));
  flow = flow * 0.65 + 0.35 * noise(vLocal * uFreq * 2.3 + vec3(uTime * 0.6, -uTime * 1.4, 0.0));
  col = mix(uColor, uColor2, smoothstep(0.28, 0.72, flow)) * uGlow * (0.75 + 0.5 * flow) + uColor2 * fres * 0.8;
#elif defined(PEARL)
  vec3 sheen = 0.5 + 0.5 * cos(2.0 * PI * (ndv * 1.3 + vec3(0.0, 0.33, 0.67)) + vLocal.y * 3.0 + uTime * 0.6);
  col = uColor * (0.2 + 0.4 * key + env(N, 0.7) * 0.3) + sheen * (0.2 + 0.45 * (1.0 - ndv)) + env(R, 0.12) * (0.18 + 0.5 * fres);
#else
  vec3 base = mix(uColor2, uColor, clamp((vWorld.y - uMinY) / max(uMaxY - uMinY, 0.001) * 1.2, 0.0, 1.0));
  col = base * (env(N, 0.85) * 0.55 + 0.85 * key + 0.12) + env(R, 0.35) * (0.05 + 0.3 * fres) + base * uGlow;
  if (uPattern > 0.5) col *= mix(0.6, 1.0, groove);
#endif

  float d = length(vWorld - uOrigin);
  col += vec3(2.2, 1.7, 0.8) * exp(-pow((d - uWave) * 6.0, 2.0)) * step(0.001, uWave);
  col += vec3(1.6, 1.0, 0.35) * vShard * vShard * 0.45;
  gl_FragColor = vec4(tone(col), alpha);
}
`;

export const GLOW_VERTEX = /* glsl */ `
uniform float uSize;
uniform float uBehind;
varying vec2 vUv;
void main() {
  vUv = position.xy;
  vec3 centre = modelMatrix[3].xyz;
  // A backlight stays behind its treasure however the treasure is turned.
  if (uBehind < 0.0) centre = vec3(0.0, centre.y, uBehind * length(modelMatrix[0].xyz));
  vec4 mv = viewMatrix * vec4(centre, 1.0);
  mv.xy += position.xy * uSize * length(modelMatrix[0].xyz);
  gl_Position = projectionMatrix * mv;
}
`;

/** Soft halo (uKind 0), expanding ring (1) or turning rays (2). Premultiplied, mostly additive. */
export const GLOW_FRAGMENT = /* glsl */ `
uniform vec3 uColor;
uniform float uIntensity;
uniform float uKind;
uniform float uTime;
varying vec2 vUv;
void main() {
  float r = length(vUv);
  float a;
  if (uKind < 0.5) {
    a = pow(max(1.0 - r, 0.0), 2.2);
  } else if (uKind < 1.5) {
    a = exp(-pow((r - 0.86) * 16.0, 2.0)) + 0.25 * exp(-pow((r - 0.7) * 9.0, 2.0));
  } else {
    float ang = atan(vUv.y, vUv.x);
    float beams = pow(0.5 + 0.5 * sin(ang * 12.0 + uTime * 0.8), 3.0) + 0.6 * pow(0.5 + 0.5 * sin(ang * 7.0 - uTime * 0.5), 5.0);
    a = beams * smoothstep(1.0, 0.15, r) * smoothstep(0.0, 0.2, r);
  }
  a = clamp(a * uIntensity, 0.0, 1.0);
  gl_FragColor = vec4(uColor * a, a * 0.62);
}
`;

export const DUST_VERTEX = /* glsl */ `
attribute vec4 aData;
uniform float uTime;
uniform float uBurst;
uniform float uPixel;
uniform float uSize;
varying float vTwinkle;
void main() {
  vec3 p = position;
  float size = uSize * (0.5 + aData.w);
  if (uBurst >= 0.0) {
    // Gold dust: thrown out from the centre, slowing, then settling.
    float t = uBurst;
    p = aData.xyz * (1.0 - exp(-t * 3.0)) * (1.1 + 1.6 * aData.w);
    p.y -= 0.22 * t * t * (0.4 + aData.w);
    p.x += sin(t * 3.0 + aData.w * 20.0) * 0.05;
    vTwinkle = (0.35 + 0.65 * abs(sin(t * 7.0 + aData.w * 40.0))) * smoothstep(3.0, 1.2, t) * step(0.001, t);
  } else {
    p.y += sin(uTime * 0.7 + aData.w * 30.0) * 0.07;
    vTwinkle = pow(max(sin(uTime * (0.9 + aData.w) + aData.w * 50.0), 0.0), 6.0) * 0.9 + 0.1;
  }
  vec4 mv = modelViewMatrix * vec4(p, 1.0);
  gl_Position = projectionMatrix * mv;
  gl_PointSize = size * uPixel / max(-mv.z, 0.1);
}
`;

export const DUST_FRAGMENT = /* glsl */ `
uniform vec3 uColor;
varying float vTwinkle;
void main() {
  vec2 c = gl_PointCoord * 2.0 - 1.0;
  float star = max(1.0 - length(c), 0.0);
  float cross = max(1.0 - abs(c.x) * 7.0, 0.0) * (1.0 - abs(c.y)) + max(1.0 - abs(c.y) * 7.0, 0.0) * (1.0 - abs(c.x));
  float a = clamp((star * star * 1.3 + cross * 0.7) * vTwinkle, 0.0, 1.0);
  gl_FragColor = vec4(uColor * a, a * 0.7);
}
`;
