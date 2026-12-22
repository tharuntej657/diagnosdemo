#version 460 core
#include <flutter/runtime_effect.glsl>

uniform vec2 u_size;
uniform sampler2D u_texture;
uniform vec2 u_touch;
uniform float u_pressure;
uniform float u_time;

out vec4 frag_color;

void main() {
  vec2 uv = FlutterFragCoord().xy / u_size;
#ifdef IMPELLER_TARGET_OPENGLES
  uv.y = 1.0 - uv.y;
#endif

  vec2 p = (uv - 0.5) * 2.0;
  float radius = length(p);
  float depth = sqrt(max(0.0, 1.0 - radius * radius));
  vec2 normal = -p / max(depth, 0.18);
  vec2 sample_uv = uv + normal * (0.075 * depth);

  vec2 touch = u_touch;
#ifdef IMPELLER_TARGET_OPENGLES
  touch.y = 1.0 - touch.y;
#endif
  vec2 from_touch = uv - touch;
  float touch_distance = length(from_touch);
  float contact = exp(-touch_distance * touch_distance * 90.0);
  float wave = sin(touch_distance * 76.0 - u_time * 11.0) *
      exp(-touch_distance * 16.0);
  vec2 touch_direction = from_touch / max(touch_distance, 0.015);
  sample_uv += touch_direction *
      (contact * u_pressure * 0.045 + wave * u_pressure * 0.010);
  sample_uv += normal * (0.004 * u_pressure * contact);

  float edge = smoothstep(0.52, 0.96, radius);
  vec2 fringe = normalize(p + vec2(0.0001)) *
      (0.0015 + edge * 0.0025 + contact * u_pressure * 0.0015);
  vec2 red_uv = clamp(sample_uv + fringe, vec2(0.001), vec2(0.999));
  vec2 green_uv = clamp(sample_uv, vec2(0.001), vec2(0.999));
  vec2 blue_uv = clamp(sample_uv - fringe, vec2(0.001), vec2(0.999));

  vec4 scene = texture(u_texture, green_uv);
  float red = texture(u_texture, red_uv).r;
  float blue = texture(u_texture, blue_uv).b;
  float fresnel = pow(1.0 - depth, 3.0);
  float film = 0.5 + 0.5 * sin(radius * 28.0 + atan(p.y, p.x) * 2.0 +
      u_time * 0.45);
  vec3 spectrum = mix(vec3(0.12, 0.92, 1.0), vec3(0.74, 0.22, 1.0), film);
  spectrum = mix(spectrum, vec3(1.0, 0.50, 0.76), smoothstep(0.58, 0.92, film));
  vec2 light_position = p - vec2(-0.38, -0.62);
  float glint = exp(-dot(light_position, light_position) * 17.0);
  float rim_light = fresnel * (0.14 + 0.22 * film);
  float touch_light = contact * u_pressure * 0.12;

  frag_color = vec4(
      red + spectrum.r * rim_light + glint * 0.18 + touch_light,
      scene.g + spectrum.g * rim_light + glint * 0.18 + touch_light,
      blue + spectrum.b * rim_light + glint * 0.20 + touch_light,
      scene.a);
}
