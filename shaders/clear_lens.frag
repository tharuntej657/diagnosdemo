#version 460 core
#include <flutter/runtime_effect.glsl>

uniform vec2 u_size;
uniform sampler2D u_texture;

out vec4 frag_color;

void main() {
  vec2 uv = FlutterFragCoord().xy / u_size;
#ifdef IMPELLER_TARGET_OPENGLES
  uv.y = 1.0 - uv.y;
#endif

  vec2 centered = uv * 2.0 - 1.0;
  float edge_distance = min(min(uv.x, 1.0 - uv.x), min(uv.y, 1.0 - uv.y));
  float edge = 1.0 - smoothstep(0.025, 0.38, edge_distance);
  vec2 bend = -centered * (0.008 * edge);
  vec2 fringe = centered * (0.0017 * edge);

  vec2 base_uv = clamp(uv + bend, vec2(0.001), vec2(0.999));
  vec2 red_uv = clamp(base_uv + fringe, vec2(0.001), vec2(0.999));
  vec2 blue_uv = clamp(base_uv - fringe, vec2(0.001), vec2(0.999));

  vec4 base = texture(u_texture, base_uv);
  float red = texture(u_texture, red_uv).r;
  float blue = texture(u_texture, blue_uv).b;
  frag_color = vec4(red, base.g, blue, base.a);
}
