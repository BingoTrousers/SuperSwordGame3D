shader_type spatial;
// Ground telegraphs on a flat quad (UV 0..1 spans `size` metres, centred on the node).
// mode 0 = fan wedge with ray lines, 1 = ring, 2 = wall strip with an open gap (gap drawn as a lane).
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
uniform int mode = 0;
uniform vec4 tint : source_color = vec4(1.0, 0.5, 0.2, 1.0);
uniform float size = 30.0;
uniform float progress = 0.0;   // 0..1 through the telegraph
uniform float aim = 0.0;        // radians, ground angle (x, z)
uniform float spread = 1.0;     // radians
uniform float rays = 7.0;
uniform float reach = 9.0;
uniform float gap_x = 0.0;      // local x of gap centre
uniform float gap_w = 3.0;
uniform float strip_z = 0.0;    // local z of wall start line
uniform float lane_len = 18.0;
uniform float half_w = 12.0;

void fragment() {
	vec2 p = (UV - 0.5) * size;  // local metres; y is ground z
	float a = 0.0;
	if (mode == 0) {
		float r = length(p);
		float ang = atan(p.y, p.x) - aim;
		ang = mod(ang + PI, 2.0 * PI) - PI;
		float inside = step(abs(ang), spread * 0.5) * step(r, reach) * step(0.8, r);
		float stepa = spread / max(rays - 1.0, 1.0);
		float k = (ang + spread * 0.5) / stepa;
		float line = 1.0 - smoothstep(0.0, 0.08 / max(r * stepa, 0.05) + 0.02, abs(k - round(k)));
		float fill = 0.10 + 0.35 * progress;
		float edge = smoothstep(reach - 0.3, reach, r) * (1.0 - step(reach, r));
		a = inside * (fill * (1.0 - r / reach * 0.6) + line * 0.55 + edge * 0.6);
	} else if (mode == 1) {
		float r = length(p);
		float ring_r = mix(5.0, 1.4, progress);
		float band = 1.0 - smoothstep(0.0, 0.22, abs(r - ring_r));
		float inner = (1.0 - smoothstep(1.2, 1.5, r)) * (0.25 + 0.5 * progress);
		a = band * 0.9 + inner;
	} else {
		float in_gap = step(abs(p.x - gap_x), gap_w * 0.5);
		float strip = step(abs(p.y - strip_z), 0.45);
		float lane = in_gap * step(strip_z, p.y) * step(p.y, strip_z + lane_len);
		float lane_edge = (1.0 - smoothstep(0.0, 0.12, abs(abs(p.x - gap_x) - gap_w * 0.5))) * step(strip_z, p.y) * step(p.y, strip_z + lane_len);
		a = strip * (1.0 - in_gap) * (0.35 + 0.6 * progress) + lane * 0.06 + lane_edge * (0.25 + 0.4 * progress);
		a *= step(abs(p.x), half_w);
	}
	ALBEDO = tint.rgb * a * 1.6;
	ALPHA = clamp(a, 0.0, 1.0);
}
