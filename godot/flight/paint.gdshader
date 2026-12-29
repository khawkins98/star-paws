shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;

// All the little parts on a model share one surface. Colour is hand-picked
// in display space, with the alpha channel reserved for luminous enamel.
uniform vec3 horizon = vec3(.6, .75, .99);
uniform float dusk : hint_range(0, 1) = .15;
uniform float fog = 0.;
uniform float gloss = 0.12;
uniform bool polished = false;

varying vec3 enamel;
varying float mist;
varying vec3 eye;
varying vec3 unit_normal;

vec3 clay(vec3 n, vec3 e, vec4 pigment) {
    vec3 key = normalize(vec3(.64, .89, .29));
    vec3 sky = mix(vec3(.33, .29, .55), vec3(.70, .83, 1.07), n.y * .5 + .5);
    vec3 sun = mix(vec3(.99, .84, .57), vec3(.51, .77, 1.), dusk);
    vec3 light = sky + sun * (smoothstep(-.26, .72, dot(n, key)) * .56);
    float edge = 1. - max(0., dot(n, e));
    float specular = pow(max(0., dot(normalize(key + e), n)), 31.);
    vec3 lit = pigment.rgb * light + sun * specular * gloss
             + vec3(.14, .19, .35) * edge * edge;
    return mix(max((lit - .42) * 1.10 + .42, vec3(0.)), pigment.rgb, pigment.a);
}

void vertex() {
    vec3 mv = (MODELVIEW_MATRIX * vec4(VERTEX, 1.)).xyz;
    eye = normalize(-mv);
    unit_normal = normalize(MODELVIEW_NORMAL_MATRIX * NORMAL);
    mist = pow(smoothstep(4., 168., length(mv) * fog), .76);
    if (!polished) {
        enamel = clay(unit_normal, eye, COLOR);
    }
}
void fragment() {
    vec3 c = polished ? clay(normalize(unit_normal), normalize(eye), COLOR) : enamel;
    c = mix(c, horizon, mist);
    ALBEDO = OUTPUT_IS_SRGB ? c : pow(max(c, vec3(0.)), vec3(2.2));
}
