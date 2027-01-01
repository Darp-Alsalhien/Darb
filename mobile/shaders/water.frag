#version 460 core
#include <flutter/runtime_effect.glsl>

precision mediump float;

uniform vec2 uSize;
uniform float uPhase;    // 0..1, loops seamlessly
uniform float uAmount;   // 0..1, strength of the glitter
uniform vec3 uColorA;    // glitter
uniform float uHorizon;  // 0..1 of the height
uniform float uMoonX;    // 0..1 of the width

out vec4 fragColor;

void main() {
  vec2 p = FlutterFragCoord().xy / uSize;
  float depth = (p.y - uHorizon) / (1.0 - uHorizon);
  if (depth <= 0.0) {
    fragColor = vec4(0.0);
    return;
  }
  float a = uPhase * 6.2831853;
  // Thin horizontal ripples, closer together towards the horizon.
  float row = pow(depth, 0.55) * 150.0 - a * 2.0 + sin(p.x * 7.0 + a) * 1.2;
  float line = smoothstep(0.55, 1.0, sin(row));
  float dash = sin(p.x * (95.0 - 50.0 * depth) + sin(floor(row / 6.2831853) * 12.9) * 40.0 + a * 3.0);
  float glint = line * smoothstep(0.35, 1.0, dash);
  float spread = 0.05 + 0.22 * depth;
  float moon = exp(-pow((p.x - uMoonX) / spread, 2.0));
  float alpha = clamp(glint * (0.16 + 0.84 * moon), 0.0, 1.0)
              * uAmount * smoothstep(0.0, 0.08, depth);
  fragColor = vec4(uColorA * alpha, alpha);
}
