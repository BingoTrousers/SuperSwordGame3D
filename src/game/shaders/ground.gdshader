shader_type spatial;
// Flat ground with soft large-scale tone variation. Keeps the playfield calm so bolts pop.
render_mode diffuse_toon, specular_disabled;
uniform vec4 base : source_color = vec4(0.27, 0.36, 0.22, 1.0);
uniform vec4 alt : source_color = vec4(0.31, 0.40, 0.24, 1.0);
uniform float scale = 0.12;
varying vec3 wpos;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float n(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y);
}
void vertex() { wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float v = n(wpos.xz * scale) * 0.7 + n(wpos.xz * scale * 3.7) * 0.3;
	ALBEDO = mix(base.rgb, alt.rgb, smoothstep(0.3, 0.7, v));
	ROUGHNESS = 1.0;
}
