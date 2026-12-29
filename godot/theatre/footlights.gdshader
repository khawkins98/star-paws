shader_type canvas_item;
render_mode unshaded, blend_add;

// Soft cones from the upper rail, feathered into the backdrop below
// the two performers. All heights are measured in stage coordinates.
uniform vec2 left = vec2(580.0,416.0);
uniform vec2 right = vec2(1020.0,447.0);
uniform vec2 power = vec2(.35);
float spot(vec2 p, vec2 target, float x) {
	float y = clamp((p.y - 20.) / target.y, 0.0, 1.0);
	float centre = mix(x, target.x, y);
	float edge = (p.x - centre) / (20. + y * 178.);
	float light = (1.0 - smoothstep(.18,1.,abs(edge))) *
	    smoothstep(25.,174.,p.y) * (1.-smoothstep(target.y-48.,target.y+125.,p.y));
	vec2 ray = (p-target) / vec2(222.,216.);
	float halo = pow(max(0.,1.0 - dot(ray,ray)),1.6);
	return light*.13+halo*.37;
}
void fragment() {
	vec2 p = UV*vec2(1600.,690.);
	vec3 gold = vec3(1.,.75,.28) * spot(p,left,470.) * power.x;
	vec3 ice = vec3(.34,.81,1.) * spot(p,right,1130.) * power.y;
	COLOR = vec4(gold+ice,1.);
}
