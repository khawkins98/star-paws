shader_type spatial;
render_mode unshaded, cull_back, fog_disabled;

uniform float night = 0.;
uniform bool cutaway = false;
uniform vec3 focus;
varying vec3 shade;
varying vec3 offset;
varying float height;

// A single vertex lighting pass keeps a full village affordable on
// integrated graphics, including hundreds of independently painted bricks.
void vertex() {
	mat3 m = mat3(MODEL_MATRIX);
	vec3 n = normalize(m*(NORMAL/vec3(dot(m[0],m[0]),dot(m[1],m[1]),dot(m[2],m[2]))));
	vec3 p = (MODELVIEW_MATRIX * vec4(VERTEX,1.)).xyz;
	vec3 eye = normalize(INV_VIEW_MATRIX[2].xyz);
	float l = dot(n,vec3(-.452,.758,.467));
	float f = .11 + .63*smoothstep(-.21,.34,l) + .26*max(0.,l);
	vec3 sky = mix(vec3(1.086,1.063,.99),vec3(.69,.78,1.03),night);
	vec3 shade_fill = mix(vec3(.576,.656,.847),vec3(.33,.381,.665),night);
	vec3 tint = INSTANCE_CUSTOM.rgb;
	vec3 lit = mix(shade_fill,sky,f)*tint;
	lit *= mix(.74, 1., smoothstep(-1.,.04,n.y));
	float rim = smoothstep(.49,1.,1.-abs(dot(n,eye)));
	lit += mix(vec3(1.,.913,.72),vec3(.4,.8,1.),night)*(.196+.16*night)*rim*max(.04,n.y+.142);
	float sparkle = smoothstep(.958,1.,dot(n,normalize(vec3(-.452,.758,.467)+eye)));
	lit += .13*sparkle;
	shade = mix(lit,tint,INSTANCE_CUSTOM.a);
	vec3 target = (VIEW_MATRIX*vec4(focus,1.)).xyz;
	offset = p - target;
	height = (MODEL_MATRIX * vec4(VERTEX, 1.)).y - focus.y;
	if(cutaway) {
		float depth = clamp(p.z/min(-.1,target.z),.14,1.);
		offset.xy = (p.xy - target.xy*depth)/depth;
	}
}

void fragment() {
	// Keep the tiles beneath Pip solid. Only cut through higher obstacles.
	if (cutaway && offset.z > .42 && height > -.94) {
		float d = length(offset.xy * vec2(.94,.74));
		float grain = fract(dot(floor(FRAGCOORD.xy*.83),vec2(.751,.316)));
		if (d < 1.18 + .52 * grain) { discard; }
	}
	ALBEDO = shade;
}
