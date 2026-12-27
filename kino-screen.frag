#version 300 es
// Kino look as a Hyprland screen shader. No time uniform, so an idle screen stays idle.
precision highp float;
in vec2 v_texcoord;
uniform sampler2D tex;
layout(location = 0) out vec4 fragColor;
const float STRENGTH = 1.0; // replaced by kino-screen

float hash(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) {
  vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f);
  return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
float fbm3(vec2 p) { return (vn(p) * 0.5 + vn(p * 2.03 + 7.1) * 0.28 + vn(p * 4.1 + 3.7) * 0.22); }

vec3 grade(vec3 c) {
  float l = dot(c, vec3(0.2126, 0.7152, 0.0722));
  c = mix(vec3(l), c, 0.55) * mix(vec3(1.10, 1.0, 0.87), vec3(1.03, 1.0, 0.93), l);
  c = clamp(c, 0.0, 1.0);
  return mix(c, c * c * (3.0 - 2.0 * c), 0.45);
}

void main() {
  vec2 uv = v_texcoord, e = min(uv, 1.0 - uv);
  vec3 src = texture(tex, uv).rgb, c = src;
  float T = 1.0;
  if (e.x < 0.30 || e.y < 0.20) { // the clean centre skips all of this
    vec2 P = uv * vec2(16.0, 9.0);
    vec2 w = vec2(fbm3(P * 0.55 + 11.0) - 0.5, vn(P * 0.55 + 23.0) - 0.5) * vec2(0.16, 0.10);
    float blur = 1.0 - smoothstep(0.05, 0.27, min(e.x, e.y * 1.9 + 0.04) + w.x * 0.6);
    if (blur > 0.01) { // zoom smear with visible ghost copies, as in the show
      vec3 s = src;
      for (int k = 1; k < 7; k++) s += texture(tex, 0.5 + (uv - 0.5) / (1.0 + 0.013 * float(k))).rgb;
      c = mix(c, s / 7.0, blur * STRENGTH);
    }
    vec2 d = e + w;
    T = mix(0.13, 1.0, smoothstep(-0.03, 0.21, d.x)) * mix(0.55, 1.0, smoothstep(-0.04, 0.13, d.y));
    T *= mix(0.6, 1.0, smoothstep(0.0, 0.22, length(e * vec2(1.0, 0.8))));
    float edge = 1.0 - smoothstep(0.02, 0.27, min(e.x, e.y * 1.5));
    if (edge > 0.0)
      T *= 1.0 - edge * (0.28 * smoothstep(0.36, 0.80, fbm3(P * vec2(1.3, 1.9) + 41.0)) + 0.20 * smoothstep(0.45, 0.75, fbm3(P * vec2(0.7, 5.0) + 57.0)));
  }
  c = mix(c, grade(c), STRENGTH);
  T = mix(1.0, T, STRENGTH);
  c = mix(vec3(0.035, 0.027, 0.020), c, T) + (hash(gl_FragCoord.xy) - 0.5) / 255.0;
  fragColor = vec4(c, 1.0);
}
