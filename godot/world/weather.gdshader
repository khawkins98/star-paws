shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled, shadows_disabled, blend_mix;

uniform int effect = 0;
uniform float time;
uniform bool ink;

const int LEAF = 0;
const int FIREFLY = 1;
const int SNOW = 2;
const int BUBBLE = 3;
const int PAPER = 4;
const int MOTH = 5;

varying vec3 tint;
varying float opacity;

void vertex() {
	vec4 seed = INSTANCE_CUSTOM;
	float phase = seed.y * 6.2831853;
	float clock = time*(.75+seed.z*.65);
	float turn = clock*.82 + phase;
	float age = fract(clock*.095+seed.x);
	float stretch = 1.;
	float drift = sin(phase+.6*clock)+.37*cos(clock*1.35);
	vec3 at = vec3(drift, 9.5*(1.-age), cos(clock*.56+phase));
	tint = vec3(.97,.99,1.);
	float size = .1+.11*seed.w;
	opacity = smoothstep(.0,.08,age)*(1.-smoothstep(.88,1.,age));
	if(effect==LEAF) {
		tint = mix(vec3(.91,.995,.54),vec3(.39,.92,.62),seed.w);
		stretch = sin(phase+2.25*clock)*.75;
		size *= 1.67;
	} else if(effect==FIREFLY) {
		at.y = 1.3+seed.x*3.1+sin(clock*1.62+phase);
		tint = mix(vec3(1.,.75,.28),vec3(.93,1.,.75),seed.w);
		size *= 3.;
		opacity = .49+.46*sin(phase+clock*2.);
	} else if(effect==SNOW) {
		at.x += (age-.5)*5.;
		size *= .73;
	} else if(effect==BUBBLE) {
		at.y = age*8.;
		at.x *= .55;
		turn = 0.;
		opacity *= .76;
		size *= 1.8;
	} else if(effect==PAPER) {
		tint = mix(vec3(1.,.87,.67),ink ? vec3(.65,.58,1.) : vec3(.45,.99,1.), seed.z);
		stretch = sin(phase+clock*2.7)*.78;
		size *= 1.42;
	} else {
		turn = .48*sin(phase+clock*.95);
		at.y = 1.8+seed.x*3.4+.84*sin(phase+clock*1.47);
		at.x = 2.4*sin(clock*.66+phase);
		stretch = .25+.78*abs(sin(clock*6.+phase));
		opacity = .9;
		tint = mix(vec3(.49,.94,1.),vec3(1.,.77,.44),seed.w);
		size *= 2.5;
	}
	vec4 spot = MODELVIEW_MATRIX * vec4(at,1.);
	// Keep the camera and far horizon clear.
	opacity *= smoothstep(3.,7.,-spot.z)*(1.-smoothstep(15.,31.,-spot.z));
	vec2 local = VERTEX.xy * vec2(stretch,1.) * size;
	spot.xy += mat2(vec2(cos(turn),sin(turn)),vec2(-sin(turn),cos(turn))) * local;
	POSITION = PROJECTION_MATRIX*spot;
}

void fragment() {
	vec2 p = (UV-.5)*2.;
	float r = length(p);
	float alpha = 1.-smoothstep(.21,.98,r);
	vec3 colour = tint;
	if(effect==LEAF) {
		alpha=1.-smoothstep(.77,1.,abs(p.x)*1.48+p.y*p.y);
		colour *= p.x<0. ? .76 : 1.;
	} else if(effect==FIREFLY) {
		alpha = .96*(1.-smoothstep(.12,.22,r))+.38*alpha;
	} else if(effect==BUBBLE) {
		colour = mix(vec3(.39,.88,1.),vec3(1.,.91,.96),.5+.5*p.x);
		alpha = .09+.63*smoothstep(.72,.93,r);
		alpha *= 1.-smoothstep(.91,1.,r);
		alpha += .91*(1.-smoothstep(.07,.22,length(p+vec2(.42,.51))));
	} else if(effect==PAPER) {
		colour *= p.y+p.x*.6 < -.78 ? .61 : 1.;
		alpha = 1.-smoothstep(.76,.94,max(abs(p.x),abs(p.y)));
	} else if(effect==MOTH) {
		p.x=abs(p.x);
		float a = length((p-vec2(.48,-.17))*vec2(1.,1.26));
		float b = length(p-vec2(.33,.31));
		alpha = 1.-smoothstep(.37,.5,min(a,b*1.49));
		colour += vec3(.08)*smoothstep(.21,.33,a);
	}
	ALBEDO = colour;
	ALPHA = clamp(alpha,0.,1.) * opacity;
}
