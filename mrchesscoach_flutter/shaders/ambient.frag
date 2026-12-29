#version 460 core

// The room the game is played in: a dark lacquered surface lit by a single
// warm lamp, with a few broad, soft strokes across it and a vignette. Beams
// that burst from a point are only behind the coach.

#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;
uniform float uTime;
// Where the lamp hangs, in 0..1 of the canvas.
uniform vec2 uLight;
// 0..1: how strongly the strokes glow (pulses on big moments).
uniform float uIntensity;
// Tint of the light, e.g. gold, or red after a blunder.
uniform vec3 uTint;

out vec4 fragColor;

float hash(vec2 p) {
  return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float line(float x) {
  float i = floor(x);
  float f = fract(x);
  return mix(hash(vec2(i, 3.0)), hash(vec2(i + 1.0, 3.0)), f * f * (3.0 - 2.0 * f));
}

// Broad strokes side by side: flat inside, with soft edges.
float strokes(float x, float soft) {
  float i = floor(x);
  float f = fract(x);
  float edge = smoothstep(0.0, soft, f);
  return mix(hash(vec2(i, 9.0)), hash(vec2(i + 1.0, 9.0)), edge);
}

void main() {
  vec2 frag = FlutterFragCoord().xy;
  vec2 uv = frag / uSize;
  float aspect = uSize.x / uSize.y;
  vec2 p = vec2(uv.x * aspect, uv.y);
  vec2 l = vec2(uLight.x * aspect, uLight.y);
  float dist = length(p - l);

  // Across the strokes and along them, in heights of the screen.
  vec2 across = vec2(0.857, 0.515);
  float s = dot(p, across);
  float a = dot(p, vec2(-across.y, across.x));
  float wide = strokes(s * 3.1 + uTime * 0.010 + 4.0, 0.45);
  float fine = strokes(s * 8.3 - uTime * 0.016 + 11.0, 0.7);
  // No stroke is as bright from one end to the other.
  float fade = 0.35 + 0.65 * line(a * 1.7 + floor(s * 3.1 + uTime * 0.010) * 5.3 + uTime * 0.02);
  float stroke = (wide * 0.7 + fine * 0.3) * mix(1.0, fade, 0.6);

  float glow = exp(-dist * dist * 2.2);

  vec3 low = vec3(0.112, 0.094, 0.073);
  vec3 high = vec3(0.086, 0.073, 0.056);
  vec3 warm = mix(vec3(0.17, 0.14, 0.10), uTint * 0.22, 0.35);
  // A little lighter at the bottom, so that the buttons stand on it.
  vec3 col = mix(high, low, smoothstep(0.0, 0.95, uv.y));
  col += warm * glow * (0.70 + 0.35 * uIntensity);
  col += uTint * stroke * (0.055 + 0.075 * uIntensity) * (0.45 + 0.55 * glow);

  // Vignette.
  float v = smoothstep(1.2, 0.3, length((uv - 0.5) * vec2(1.15, 1.0)) * 1.35);
  col *= mix(0.72, 1.0, v);

  // Static film grain, which also keeps the gradients from banding.
  col += (hash(floor(frag)) - 0.5) * 0.018;

  fragColor = vec4(col, 1.0);
}
