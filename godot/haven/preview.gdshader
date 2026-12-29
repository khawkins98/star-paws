shader_type spatial;
render_mode unshaded, cull_back, fog_disabled, depth_draw_never;

uniform vec3 tint = vec3(.54,.96,1.);
uniform float strength = .39;
varying vec3 hue;

void vertex() {
	hue = INSTANCE_CUSTOM.rgb;
}
void fragment() {
	float rim = 1.-smoothstep(.0,.48,abs(dot(normalize(NORMAL),normalize(VIEW))));
	ALBEDO = mix(hue,tint,.32+rim*.58);
	ALPHA = strength + rim*.18;
}
