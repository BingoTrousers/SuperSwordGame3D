shader_type spatial;
// Special-meter ring under the hero. fill 0..1 sweeps clockwise; flash brightens on graze.
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
uniform float fill = 0.0;
uniform float flash = 0.0;
uniform float ready = 0.0;
uniform vec4 tint : source_color = vec4(0.55, 1.0, 0.95, 1.0);
void fragment() {
	vec2 p = UV - 0.5;
	float r = length(p) * 2.0;
	float band = smoothstep(0.78, 0.82, r) * (1.0 - smoothstep(0.94, 0.98, r));
	float ang = fract(atan(p.x, -p.y) / (2.0 * PI) + 1.0);
	float lit = step(ang, fill);
	float a = band * (0.18 + lit * (0.55 + 0.6 * ready) + flash * 0.9);
	ALBEDO = tint.rgb * a * 1.8;
	ALPHA = clamp(a, 0.0, 1.0);
}
