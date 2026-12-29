shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled;

uniform sampler2D map : source_color, filter_linear, repeat_disable;
varying vec2 view;

void vertex() {
    vec2 plane = VERTEX.xy / vec2(PROJECTION_MATRIX[0][0], PROJECTION_MATRIX[1][1]);
    vec3 forward = -INV_VIEW_MATRIX[2].xyz;
    vec2 sky = plane + vec2(.46, .71) * forward.xy;
    view = vec2(.5) + (sky + vec2(0., .08)) / vec2(2.92,-1.6);
    POSITION = vec4(VERTEX.xy, CLIP_SPACE_FAR, 1.);
}

void fragment() {
    vec3 c = texture(map,view).rgb;
    ALBEDO = c;
}
