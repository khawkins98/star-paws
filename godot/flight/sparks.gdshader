shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, fog_disabled;

varying flat float kind;
varying flat float taper;

void vertex() {
    kind = INSTANCE_CUSTOM.x;
    taper = INSTANCE_CUSTOM.y;
    if (kind > .5 && kind < .8) {
        VERTEX.x *= mix(taper, 1., UV.y);
    }
}

void fragment() {
    vec2 p = abs(UV * 2. - 1.);
    float opacity;
    if (kind < .15) {
        float s = max(0., 1. - length(p));
        opacity = s*s;
    } else if (kind < .5) {
        opacity = 1. - smoothstep(.62, 1., sqrt(p.x) + sqrt(p.y));
    } else if (kind < .8) {
        opacity = 1. - smoothstep(.26, 1., p.x);
    } else {
        opacity = 1. - smoothstep(.39, 1., length(p));
    }
    ALBEDO = OUTPUT_IS_SRGB ? COLOR.rgb : pow(COLOR.rgb, vec3(2.2));
    ALPHA = COLOR.a * opacity;
}
