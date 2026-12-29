shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;
uniform float lens_strength_px : hint_range(0.0, 256.0, 1.0) = 48.0;
uniform float horizon_radius : hint_range(0.01, 0.45, 0.005) = 0.14;
uniform vec4 rim_color : source_color = vec4(1.0, 0.45, 0.12, 0.65);

uniform float disk_tilt : hint_range(0.1, 0.65, 0.01) = 0.28;
uniform float disk_bend : hint_range(0.0, 0.25, 0.005) = 0.16;
uniform float disk_speed : hint_range(-5.0, 5.0, 0.1) = 1.4;
uniform vec4 disk_hot : source_color = vec4(1.0, 0.85, 0.50, 1.0);
uniform vec4 disk_cool : source_color = vec4(0.95, 0.20, 0.03, 1.0);

vec4 disk_arc(float offset, float width, float x, float tips, float aa) {
	float lane = offset / max(width, aa);
	float edge = max(0.25, aa / max(width, aa));
	float envelope = 1.0 - smoothstep(0.35, 1.0 + edge, abs(lane));
	float core = 1.0 - smoothstep(0.0, 0.8 + edge, abs(lane + 0.2));
	float phase = x * 12.0 - TIME * disk_speed;
	float streak = sin(lane * 19.0 + sin(phase) * 1.5) * sin(phase * 1.7 + lane * 5.0);
	float detail = 1.0 - smoothstep(0.15, 0.5, aa / max(width, aa));
	vec4 tint = mix(disk_cool, disk_hot, core);
	return vec4(tint.rgb * (0.91 + 0.09 * streak * detail), tint.a * envelope * tips);
}

void fragment() {
	vec2 inward = vec2(0.5) - UV;
	float radius = length(inward);
	float aa = max(fwidth(radius), 0.0001);
	if (radius >= 0.5) {
		discard;
	}

	float outside_horizon = smoothstep(horizon_radius - aa, horizon_radius + aa, radius);
	float pinch = 1.0 - smoothstep(horizon_radius, 0.5, radius);
	vec2 direction = inward / max(radius, 0.0001);
	vec2 sample_uv = SCREEN_UV + direction * pinch * lens_strength_px / VIEWPORT_SIZE;
	vec3 background = textureLod(screen_texture, sample_uv, 0.0).rgb;
	float rim = outside_horizon * (1.0 - smoothstep(horizon_radius, horizon_radius + max(0.009, aa), radius));

	vec2 p = -inward;
	float x = p.x / 0.46;
	float arch = sqrt(max(0.0, 1.0 - x * x));
	float tips = 1.0 - smoothstep(0.88, 1.0, abs(x));
	float width = mix(0.004, 0.017 + 0.045 * disk_tilt, arch);
	float front_y = 0.23 * disk_tilt * arch;
	float back_y = -(0.23 * disk_tilt + disk_bend) * arch;
	vec4 back = disk_arc(back_y - p.y, width * 0.85, -x, tips, aa);
	vec4 front = disk_arc(p.y - front_y, width, x, tips, aa);

	vec3 color = mix(background * outside_horizon, rim_color.rgb, rim * rim_color.a);
	color = mix(color, back.rgb, back.a * outside_horizon * 0.85);
	ALBEDO = mix(color, front.rgb, front.a);
	ALPHA = 1.0;
}
