shader_type spatial;
render_mode unshaded, cull_back, fog_disabled;

uniform vec3 mist;
uniform vec3 bounce;
uniform vec3 sunlight;
uniform float night;
uniform bool vertex_tints = false;
varying vec3 shade;

void vertex() {
    mat3 m = mat3(MODEL_MATRIX);
    vec3 n = normalize(m*(NORMAL/vec3(dot(m[0],m[0]),dot(m[1],m[1]),dot(m[2],m[2]))));
    vec3 pos = (MODELVIEW_MATRIX * vec4(VERTEX, 1.)).xyz;
    vec3 eye = normalize(CAMERA_POSITION_WORLD - (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz);
    float diffuse = dot(n,vec3(-.541,.716,.441));
    float ramp = .17+.53*smoothstep(-.2,.25,diffuse)+.3*max(0.,diffuse);
    vec3 light = mix(bounce,sunlight,ramp)*mix(.74,1.,smoothstep(-1.,.04,n.y));
    vec4 pigment = vertex_tints ? COLOR : INSTANCE_CUSTOM;
    vec3 surface = pigment.rgb*light;
    float rim = max(0.,1. - abs(dot(n,eye)));
    float shine = max(0.,dot(n,normalize(vec3(-.541,.716,.441)+eye)));
    surface+=mix(vec3(.94,.88,.57),vec3(.39,.73,1.),night)*(.2+.06*night)*smoothstep(.48,1.,rim)*max(0.,n.y+.21)*(1.-smoothstep(.84,1.,n.y)*.86);
    surface+=vec3(.07,.06,.05)*smoothstep(.962,.999,shine);
    surface=mix(surface,pigment.rgb,pigment.a);
    float z=-pos.z;
    shade=mix(surface,mist,.14*smoothstep(9.,42.,z)+.84*smoothstep(28.,94.,z));
}

void fragment() {
    ALBEDO=shade;
}
