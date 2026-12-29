shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;

// A tapered sweep along a cubic. Changing its three control points each frame
// lets the scarf and tail move smoothly with a single mesh apiece.
uniform vec3 first;
uniform vec3 second;
uniform vec3 tip;
uniform float style = 0.0;
varying vec3 shade;
varying float along;

void vertex() {
	float t = clamp(VERTEX.z, 0.0, 1.0);
	float s = 1.0-t;
	vec3 centre = (3.0*first*s*s + 3.0*second*s*t + tip*t*t)*t;
	vec3 heading = normalize(first*s*s + (second-first)*2.0*s*t + (tip-second)*t*t);
	vec3 side = normalize(cross(heading,vec3(0.,1.,0.)));
	vec3 up = cross(side, heading);
	vec3 normal = side * VERTEX.x + up * VERTEX.y;
	vec3 p;
	vec3 color;
	if (style == 0.) {
		float r = .11*s + .232*sin(3.141593*t) * (.66+.57*t);
		float edge = .71 + .053 * cos(37.6991118*UV.x) + .016*sin(81.68*UV.x);
		color = mix(vec3(.77,.18,.027),vec3(1.,.452,.064),smoothstep(.0,.48,t));
		p = centre + normal*r;
		normal = normalize(normal + heading*clamp((t-.53)*1.17,-.22,.71));
		along = t-edge;
	} else {
		// The scarf folds back on itself with a dark red lining and gold hem.
		float bend = style * .56*t - .28;
		vec3 width = side * sin(bend) + up*cos(bend);
		vec3 flat_side = side * cos(bend) - up*sin(bend);
		float edge = abs(VERTEX.y);
		p = centre + width * VERTEX.y * (.085 + .031*t) + flat_side * VERTEX.x*.026;
		normal = normalize(flat_side * VERTEX.x + width * VERTEX.y*.19);
		color = mix(vec3(.67,.009,.17),vec3(1.,.071,.144),.7+.3*VERTEX.y);
		if (t>.89 && t<.974) { color = vec3(1.,.62,.11); }
		if (edge>.904) { color = vec3(.72,.027,.102); }
		along = -1.;
	}
	VERTEX = p;
	vec3 n = normalize(mat3(MODEL_MATRIX)*normal);
	float light = .12+.83*smoothstep(-.39,.8,dot(n,vec3(-.541,.716,.441)));
	vec3 tint = mix(vec3(.67,.59,.79),vec3(1.13,1.08,1.04),light);
	shade = color*tint;
}

void fragment() {
	vec3 lit = shade;
	if (along>=0.) {
		lit = vec3(shade.r,shade.g*1.988,shade.b*11.52);
	}
	ALBEDO = lit;
}
