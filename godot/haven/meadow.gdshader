shader_type spatial;
render_mode unshaded, cull_back, fog_disabled;

uniform float night;
uniform float lining = 1.;
uniform float side;
uniform float elapsed;
varying vec3 local;

float hash(vec2 p) {
	vec3 v = fract(vec3(p.xyx)*vec3(.103,.109,.133));
	v += dot(v,v.yzx + 33.33);
	return fract((v.x+v.z)*v.y);
}
void vertex() {
	local=VERTEX;
}
void fragment() {
	vec2 p = local.xz;
	float distance_out = length(p);
	float ring = max(abs(p.x),abs(p.y));
	float meadow = smoothstep(13.13,13.43,ring);
	vec3 day = mix(vec3(.498,.804,.386),vec3(.361,.756,.52),smoothstep(3.,16.,distance_out));
	vec3 dark = mix(vec3(.21,.455,.54),vec3(.105,.32,.49),smoothstep(1.,16.,distance_out));
	vec3 grass = mix(day,dark,night);
	vec2 uv = p/side+.5;
	vec2 edges = abs(fract(uv)-.5);
	float inner = max(edges.x,edges.y);
	float tile = hash(floor(uv));
	float shading = .96+tile*.075 + .021*sin(local.x*1.58+local.z*.54);
	vec3 field = grass*shading;
	vec3 ink = mix(grass*.73,vec3(.72,.99,1.),night*.63);
	float stroke = smoothstep(.476,.496,inner);
	field = mix(field,ink,lining*stroke);
	field += .057*smoothstep(.441,.479,inner)*(1.-stroke)*lining;
	field += vec3(.16,.19,.12)*lining*(1.-smoothstep(.032,.077,length(.5-edges)));
	vec3 edge = grass * (.91+.057*sin(uv.y*5.86+sin(uv.x*11.)*1.46));
	field = mix(field,edge,meadow);
	float rim = abs(ring-side*5.5);
	field = mix(field,vec3(.937,1.,.72),lining*(1.-smoothstep(.053,.108,rim)));
	float distance_shore = distance_out + .17*sin(atan(p.y,p.x)*41.);
	float light = sin(distance_shore*11.3-elapsed*1.43);
	field = mix(field,mix(vec3(.88,.891,.546),vec3(.461,.638,.67),night),smoothstep(18.64,18.79,distance_shore));
	vec3 sea = mix(vec3(.15,.83,.917),vec3(.08,.458,.678),night);
	sea += .07*light;
	sea = mix(vec3(.801,1.,.966),sea,smoothstep(19.15,19.41,distance_shore));
	field = mix(field,sea,smoothstep(19.,19.08,distance_shore));
	if(local.y<.071)field=sea;
	ALBEDO=field;
}
