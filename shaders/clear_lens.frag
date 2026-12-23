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

  vec2 centered = (uv - 0.5) * 2.0;
  float edge_distance = min(min(uv.x, 1.0 - uv.x), min(uv.y, 1.0 - uv.y));
  float curvature = 1.0 - smoothstep(0.02, 0.38, edge_distance);
  vec2 refracted_uv = uv - centered * (0.008 * curvature);

  frag_color = texture(u_texture, clamp(refracted_uv, vec2(0.001), vec2(0.999)));
}
