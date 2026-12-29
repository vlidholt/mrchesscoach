#version 460 core

// Reveals the logo behind two trails of light that run along its outline.
// See lib/widgets/logo_reveal.dart and art/logo/logo_trace.py.

#include <flutter/runtime_effect.glsl>

uniform vec2 size;
// How far the trails have come: 0 at the start, 1 when they meet, and on.
uniform float progress;
uniform float opacity;
// Where a band of light crosses the letters, 0 to 1.
uniform float shine;
// Extra light over everything, for the moment the trails meet.
uniform float flash;
// Where a faint second light is on its way along the outline, in the measure
// of progress; below 0 there is none.
uniform float wander;
// How far a second pair of trails has come that takes the logo away again, in
// the measure of progress; below 0 it stays.
uniform float vanish;

uniform sampler2D logo;
uniform sampler2D trace;

out vec4 fragColor;

const vec3 warm = vec3(1.0, 0.66, 0.24);
const vec3 moon = vec3(0.42, 0.64, 1.0);

float hash(vec2 p) {
  p = fract(p * vec2(123.34, 456.21));
  p += dot(p, p + 45.32);
  return fract(p.x * p.y);
}

float noise(vec2 p) {
  vec2 i = floor(p), f = fract(p);
  f = f * f * (3.0 - 2.0 * f);
  return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x),
             mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}

// Specks that twinkle, one at a random place in each cell of a grid.
float glitter(vec2 p, float time) {
  vec2 cell = floor(p);
  float pick = hash(cell + 7.7);
  vec2 at = vec2(hash(cell), hash(cell + 3.1)) * 0.6 + 0.2;
  float speck = max(0.0, 1.0 - length(fract(p) - at) * (2.6 + 3.0 * pick));
  float blink = 0.5 + 0.5 * sin(pick * 40.0 + time * (14.0 + 18.0 * pick));
  return speck * speck * blink * blink * step(0.35, pick);
}

void main() {
  vec2 uv = FlutterFragCoord().xy / size;
  vec3 map = texture(trace, uv).rgb;
  vec2 p = uv * vec2(1.3, 1.0);

  // Behind the trails that take it away, the picture turns into light and
  // melts from left to right. The front is wide and even: the letters never
  // break into pieces.
  float past = vanish < 0.0 ? -1.0 : vanish - map.r * 1.2;
  float melt = vanish < 0.0
      ? 0.0
      : smoothstep(0.0, 1.0,
                   (vanish - mix(map.r, uv.x, 0.65) * 1.2 + 0.06) / 0.62);
  vec4 art = texture(logo, uv);
  float since = progress - map.r * 1.2;
  vec3 color = mix(warm, moon, smoothstep(0.2, 0.8, map.b));

  // The picture gathers out of drifting dust, so its front has no edge: large
  // swirls bend it, fine grain breaks it up, and it thickens slowly.
  float swirl = noise(p * 5.0 + vec2(progress * 1.5, 0.0)) * 0.65 +
      noise(p * 12.0 - vec2(0.0, progress * 2.0)) * 0.35;
  float grain = noise(p * 70.0) * 0.6 + noise(p * 150.0) * 0.4;
  float front = since - swirl * 0.17;
  float gather = clamp(front / 0.36, 0.0, 1.0);
  float solid = smoothstep(0.0, 1.0, gather * 1.55 - grain * 0.55);
  solid *= solid;

  // Where it gathers, the dust glows and glitters.
  float veil = smoothstep(-0.10, 0.06, front) *
      (1.0 - smoothstep(0.10, 0.52, front));
  float specks = glitter(p * 52.0, progress * 3.0) * 1.1 +
      glitter(p * 31.0 + 9.0, progress * 3.0) * 1.5;
  float inside = smoothstep(0.15, 0.95, art.a);
  vec3 light = color * inside * veil * (0.10 + 0.34 * swirl * grain);
  light += mix(color, vec3(1.0), 0.65) * inside * veil * specks;

  // The outline flares as the trail comes by and cools down slowly.
  float lit = smoothstep(-0.012, 0.012, since);
  float late = max(since, 0.0);
  light += (color * exp(-late * 4.2) * 1.9 + exp(-late * 16.0) * 1.3) *
      map.g * lit;
  // The metal rims of the letters do so too, but out of the dust.
  float low = max(min(min(art.r, art.g), art.b),
                  0.92 * min(art.r, art.g) - 0.35 * art.b);
  float rim = smoothstep(0.60, 0.86, low) * art.a;
  float glimmer = smoothstep(-0.04, 0.24, front - grain * 0.08) *
      exp(-max(front, 0.0) * 4.0);
  light += (color * 1.5 + 0.35) * rim * glimmer * (0.45 + 0.75 * swirl);

  if (vanish >= 0.0) {
    float left = 1.0 - melt;
    float glow = melt * left * 4.0;
    solid *= left * left;
    light *= left;
    light += (color * 0.30 + art.rgb * 0.22) * inside * glow;
    light += mix(color, vec3(1.0), 0.65) * inside * glow * specks * 1.1;
    float tail = max(past, 0.0);
    light += (color * exp(-tail * 6.0) * 1.9 + exp(-tail * 18.0) * 1.3) *
        map.g * smoothstep(-0.012, 0.012, past);
    light += (color * 1.5 + 0.35) * rim * glow * left * 0.7;
  }

  if (wander >= 0.0) {
    float gone = wander - map.r * 1.2;
    float tail = max(gone, 0.0);
    float near = smoothstep(-0.03, 0.01, gone);
    float uneven = 0.65 + 0.7 * noise(p * 9.0 + vec2(0.0, wander * 2.0));
    light += (mix(color, vec3(1.0), 0.25) * exp(-tail * 4.5) * 0.75 * uneven +
        exp(-tail * 20.0) * 0.75) * map.g * near;
    light += (color + 0.45) * rim * exp(-tail * 5.0) * near * 0.45;
  }

  float x = uv.x + (uv.y - 0.5) * 0.25;
  float band = exp(-pow((x - (shine * 1.7 - 0.35)) / 0.055, 2.0));
  float gloss = dot(art.rgb, vec3(0.3, 0.5, 0.2));
  vec3 rgb = art.rgb * solid;
  rgb += art.a * solid * band * (0.18 + gloss * 0.7);
  rgb += art.a * solid * flash * (0.12 + gloss * 0.6);

  fragColor = vec4(rgb + light, art.a * solid) * opacity;
}
