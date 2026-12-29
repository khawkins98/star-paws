shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;

uniform vec3 mist;
uniform vec3 bounce;
uniform vec3 sunlight;
uniform float night;
uniform bool vertex_tints = false;
varying vec3 tint;
varying float emission;
varying vec3 normal_world;
varying vec3 light;
varying float fog;
varying vec3 look;

void vertex() {
    vec4 pigment = vertex_tints ? COLOR : INSTANCE_CUSTOM;
    tint = pigment.rgb;
    emission = pigment.a;
    vec3 n = normalize(transpose(inverse(mat3(MODEL_MATRIX))) * NORMAL);
    vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz;
    normal_world = n;
    look = normalize(CAMERA_POSITION_WORLD - wp);
    float diffuse = dot(n, vec3(-.541,.716,.441));
    float value = .17 + .53 * smoothstep(-.2,.25, diffuse) + .3 * max(0., diffuse);
    light = mix(bounce, sunlight, value);
    light *= mix(.74, 1., smoothstep(-1.,.04,n.y));
    float z = -(VIEW_MATRIX * vec4(wp,1.)).z;
    fog = .14*smoothstep(9.,42.,z) + .84*smoothstep(28.,94.,z);
}

void fragment() {
    vec3 n = normalize(normal_world);
    vec3 eye = normalize(look);
    float rim = max(0.,1. - abs(dot(n,eye)));
    float shine = max(0.,dot(n,normalize(vec3(-.541,.716,.441)+eye)));
    vec3 lit = tint*light;
    float edge = smoothstep(.47,1.,rim);
    lit += mix(vec3(1.,.88,.59),vec3(.39,.73,1.),night)*(.22+.07*night)*edge*max(0.,n.y+.21)*(1.-smoothstep(.84,1.,n.y)*.86);
    lit += vec3(.24,.22,.21)*smoothstep(.962,.999,shine)*(.28 + .72*max(0.,emission));
    lit = mix(lit, tint, clamp(emission,0.,1.));
    ALBEDO = mix(lit,mist,fog);
}
