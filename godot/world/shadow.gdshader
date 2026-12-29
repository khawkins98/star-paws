shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, fog_disabled;
varying vec4 tint;

void vertex() {
    tint = INSTANCE_CUSTOM;
}

void fragment() {
    float x = length(UV*2.-1.);
    ALBEDO = tint.rgb;
    ALPHA = tint.a * (1.-smoothstep(.14,1.,x));
}
