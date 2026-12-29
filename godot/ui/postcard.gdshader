shader_type canvas_item;
render_mode unshaded;

uniform vec2 card_size = vec2(430., 260.);
uniform float radius = 26.;
uniform float darken = 0.96;
uniform float edge = 2.5;
uniform float crop_offset = 0.;
uniform vec4 rim : source_color = vec4(.53, .78, 1., 1.);
varying vec2 point;

void vertex() {
	point = VERTEX;
	UV.y += crop_offset;
}

void fragment() {
	vec2 dist = abs(point - card_size * 0.5) - card_size * 0.5 + radius;
	float depth = length(max(dist, 0.)) + min(max(dist.x,dist.y), 0.) - radius;
	float t = smoothstep(0.19, .93, point.y / card_size.y) * darken;
	float shine = 1. - smoothstep(0., .3, point.y / card_size.y);
	vec3 backdrop = vec3(.018,.049,.21) + vec3(.04,.04,.12) * shine;
	vec3 ink = mix(COLOR.rgb, backdrop, t);
	COLOR.rgb = mix(ink, rim.rgb, smoothstep(-edge - .7, -edge + .3, depth));
	COLOR.a *= 1. - smoothstep(-1., .3, depth);
}
