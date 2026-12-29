shader_type canvas_item;
render_mode unshaded;

// A painterly gradient, orbital haze, and two scales of pinprick stars.
uniform vec3 zenith : source_color = vec3(.08,.14,.42);
uniform vec3 horizon : source_color = vec3(.42,.79,.97);
uniform vec3 glow : source_color = vec3(1.,.75,.65);
uniform float clock = 0.0;
uniform float starlight = 0.0;

float stars(vec2 p, float seed) {
	vec2 square = floor(p);
	float id = fract(sin(dot(square,vec2(12.9898,78.233)))*43758.5453);
	vec2 d = fract(p) - vec2(.32+.39*fract(id*4.82),.5+.2*cos(id*6.28));
	float core = (1.-smoothstep(.0,.052,length(d)));
	float arms = (1.-smoothstep(.0,.168,abs(d.x)+abs(d.y))) * (1.-smoothstep(.0,.019,min(abs(d.x),abs(d.y))));
	return step(seed,id) * (.8+.2*sin(clock*1.64 + square.y)) * (core+.65*arms);
}

void fragment() {
	vec2 p = UV;
	float y = p.y;
	float sweep =.36+.28*sin(p.x*3.1+clock*.05);
	vec3 sky=mix(zenith,horizon,smoothstep(.04,.74,p.y));
	float mist=1.-smoothstep(.0,.32,abs(sweep-p.y));
	sky += mist*vec3(.07,.105,.15);
	sky = mix(sky,glow,.42*smoothstep(.47,.725,p.y));
	vec2 point=p*vec2(24.,13.5);
	float spots=stars(point,.59-starlight*.42)+.72*stars(point*1.73+.2,.715-starlight*.45);
	sky += vec3(.84,.92,1.)*spots*(1.-smoothstep(.24,.69,y));
	sky += (1.-smoothstep(.0,.31,abs(y-.26)))*.08*vec3(1.,.54,.28);
	sky *= 1.0-.12*pow(abs(p.x-.5)*2.,2.);
	COLOR = vec4(sky,1.);
}
