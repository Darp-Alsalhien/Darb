#version 460 core
#include <flutter/runtime_effect.glsl>

precision mediump float;

uniform vec2 uSize;
uniform float uPhase;   // 0..1, loops seamlessly
uniform float uAmount;  // 0..1, grows with progress
uniform vec3 uColorA;
uniform vec3 uColorB;

out vec4 fragColor;

void main() {
  vec2 p = FlutterFragCoord().xy / uSize;
  float a = uPhase * 6.2831853;
  float x = p.x * 3.2;
  float y = p.y * 3.8;
  float n = sin(x + cos(a)) * sin(y * 0.8 + sin(a))
          + 0.6 * sin((x + y) * 1.7 - a)
          + 0.4 * sin((x * 2.1 - y) * 1.9 + a);
  float band = exp(-pow((p.y - 0.62 + 0.34 * p.x) * 2.6, 2.0));
  float alpha = clamp(band * (0.55 + 0.25 * n), 0.0, 1.0) * uAmount;
  vec3 color = mix(uColorA, uColorB, clamp(p.x + 0.2 * n, 0.0, 1.0));
  fragColor = vec4(color * alpha, alpha);
}
