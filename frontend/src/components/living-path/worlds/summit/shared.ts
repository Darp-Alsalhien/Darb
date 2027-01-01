/** GLSL shared by sky, rock and cloud. Colours are authored in sRGB; g is the growth 0-6. */
export const PALETTE = /* glsl */ `
  vec3 dayMix(vec3 night, vec3 rose, vec3 gold, float g) {
    return mix(mix(night, rose, smoothstep(0.0, 4.0, g)), gold, smoothstep(5.0, 6.0, g));
  }
  vec3 horizon(float g) { return dayMix(vec3(0.62, 0.46, 0.68), vec3(0.93, 0.6, 0.62), vec3(0.99, 0.72, 0.43), g); }
  vec3 middle(float g) { return dayMix(vec3(0.23, 0.23, 0.49), vec3(0.4, 0.33, 0.62), vec3(0.78, 0.4, 0.55), g); }
  vec3 zenith(float g) { return dayMix(vec3(0.045, 0.06, 0.2), vec3(0.09, 0.13, 0.34), vec3(0.17, 0.24, 0.55), g); }
`;

/** Height of the cloud sea (it sinks at the third milestone) and its two tones. */
export const CLOUDS = /* glsl */ `
  float cloudLevel(float g) { return -1.4 - 0.6 * smoothstep(0.0, 1.0, g) - 2.4 * smoothstep(2.0, 3.0, g); }
  vec3 cloudLight(float g) {
    return mix(mix(vec3(0.64, 0.6, 0.86), vec3(0.96, 0.7, 0.72), smoothstep(0.0, 4.0, g)), vec3(0.98, 0.77, 0.57), smoothstep(5.0, 6.0, g));
  }
  vec3 cloudShade(float g) {
    return mix(mix(vec3(0.24, 0.23, 0.48), vec3(0.45, 0.33, 0.56), smoothstep(0.0, 4.0, g)), vec3(0.6, 0.36, 0.55), smoothstep(5.0, 6.0, g));
  }
`;

/** The cloud sea's colour at a ground point; needs NOISE and CLOUDS before it. */
export const CLOUD_SEA = /* glsl */ `
  float cloudNoise(vec2 xz, float time) {
    vec2 p = xz * vec2(0.085, 0.13) + vec2(time * 0.06, 0.0);
    return noise(p) * 0.55 + noise(p * 2.3 - time * 0.04) * 0.3 + noise(p * 5.1) * 0.15;
  }
  vec3 cloudColour(float n, float g) { return mix(cloudShade(g), cloudLight(g), smoothstep(0.3, 0.72, n)); }
`;
