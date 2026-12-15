shader_type spatial;
// Readable bolt: hot white core fading to a saturated rim. Unshaded, bright enough to bloom.
render_mode unshaded, cull_back, shadows_disabled;
uniform vec4 tint : source_color = vec4(1.0, 0.4, 0.2, 1.0);
uniform float energy = 2.2;
void fragment() {
	float facing = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float core = smoothstep(0.55, 0.95, facing);
	ALBEDO = mix(tint.rgb * energy, vec3(1.6), core);
}
