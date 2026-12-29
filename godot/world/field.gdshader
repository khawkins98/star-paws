shader_type spatial;
render_mode unshaded, cull_back, fog_disabled;

uniform vec3 turf;
uniform vec3 trim;
uniform vec3 haze;
uniform float night;
uniform bool dock;
uniform bool frost;
varying vec3 local;
varying float distance_z;

// Low contrast patches on the green help judge speed and jump distance.
// Keep the goal trail and interactive items brightest.
float hash(vec2 p) {
	vec3 v = fract(vec3(p.xyx)*vec3(.103,.109,.133));
	v += dot(v,v.yzx + 33.33);
	return fract((v.x+v.z)*v.y);
}

float noise_at(vec2 p) {
	vec2 cell = floor(p);
	vec2 f = fract(p);
	f = f*f*(3.-2.*f);
	return mix(
		mix(hash(cell),hash(cell+vec2(1.,0.)),f.x),
		mix(hash(cell+vec2(0.,1.)),hash(cell+vec2(1.)),f.x),
		f.y);
}

void vertex() {
	local = VERTEX;
	distance_z = -(MODELVIEW_MATRIX*vec4(VERTEX,1.)).z;
}

void fragment() {
	vec2 p = local.xz;
	float radius = length(p);
	float edge = smoothstep(7.,10.29,radius);
	float level = 1.-.171*edge;
	float tone = .0;
	float close = 1.-smoothstep(8.,20.,distance_z);
	if (dock) {
		vec2 uv = p*vec2(.71,1.31);
		uv.x += .5*mod(floor(uv.y),2.);
		float tile = hash(floor(uv));
		level += (tile-.5)*.084;
		vec2 f = abs(fract(uv)-.5);
		float gap = max(f.x,f.y);
		level -= .19*smoothstep(.467,.5,gap)*close;
		level += .104*smoothstep(.435,.46,gap)*(1.-smoothstep(.461,.483,gap))*close;
		float stud = length((f-.399)*vec2(1.62,1.));
		level -= (1.-smoothstep(.015,.032,stud))*.33*close;
	} else {
		float clouds = noise_at(p*.34+1.24);
		float tufts = noise_at(p*vec2(2.07,3.54)+2.35);
		float field = clouds*.84 + tufts*.16;
		level -= .147*(1.-field) + .038*smoothstep(.56,.64,field);
		level += .062*smoothstep(.6,.654,field) + .05*smoothstep(.67,.76,tufts);
		tone = .063*smoothstep(.43,.57,field);
		// Dappled light along the sides gives way to an open central lane.
		// Keep the quieter area under Pip and the interactive trail.
		float fringe = smoothstep(2.8,8.2,abs(p.x));
		float patches = smoothstep(.32,.68,field);
		level -= fringe * (.19-.14*patches);
		level += .056 * smoothstep(.43,.58,tufts) * patches * close;
		tone += .023 * patches * (1.-fringe);
	}
	float bevel = smoothstep(9.78,10.26,radius);
	vec3 paint = mix(turf,trim,edge*.22);
	if (!dock) {
		vec3 shadow = frost ? vec3(.38,.57,.99) : mix(vec3(.033,.55,.44),vec3(.11,.18,.46),night);
		float outer = smoothstep(3.,9.,abs(p.x));
		float wash = .15 * outer + .09 * smoothstep(1.,9.,p.x);
		paint = mix(paint,shadow,wash+.24*night);
	}
	paint *= mix(vec3(1.019,1.,.96),vec3(.903,.96,1.014),night);
	paint = mix(paint,vec3(1.,1.,.91),bevel*.21);
	paint *= level;
	paint += mix(vec3(tone,.53*tone,.17*tone), vec3(.23*tone,.95*tone,tone), night);
	if (local.y < .173) {
		paint = mix(trim,turf,.69+.26*local.y);
	}
	float fog = .14*smoothstep(9.,42.,distance_z) + .84*smoothstep(28.,94.,distance_z);
	ALBEDO = mix(paint,haze,fog);
}
