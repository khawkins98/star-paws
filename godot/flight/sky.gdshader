shader_type canvas_item;
render_mode unshaded;

uniform vec3 zenith;
uniform vec3 sky;
uniform vec3 horizon;
uniform vec3 cloud;
uniform vec3 planet;
uniform vec3 bands;
uniform vec3 aurora;
uniform vec3 gas_giant;
uniform float tilt;
uniform float dusk;
uniform float clock;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
varying vec2 view;

void vertex() {
    // Bake once to a wider sky plate than the visible field of view.
    view = vec2(UV.x * 2. - 1., 1. - UV.y * 2.) * vec2(1.46, .8) - vec2(0., .08);
}

float noise_at(vec2 p) {
    return texture(grain, p).r;
}

float starfield(vec2 p, float scale) {
    vec2 cell = floor(p * scale);
    vec3 h = fract(vec3(cell.xyx) * vec3(.1031, .11369, .13787));
    h += dot(h, h.yxz + 19.19);
    vec3 key = fract((h.xxy + h.yxx) * h.zyx);
    vec2 offset = abs(fract(p * scale) - key.xy * .70 - .15);
    float bright = key.z * key.z;
    float size = bright * .035 + .015;
    float point = 1. - smoothstep(.0, size, length(offset));
    float glow = max(0., .18 - length(offset));
    float diffraction = max(0., 1. - min(offset.x,offset.y) * 55.);
    return (point + glow * glow * 5. + 24. * glow * diffraction * step(.9, bright))
            * bright * (.82 + .18 * sin(clock * 2. + cell.x));
}

vec3 moon(vec3 bg, vec2 p) {
    float r = length(p);
    vec3 eye = vec3(p, sqrt(max(0., 1. - r*r)));
    float light = clamp(dot(eye, vec3(.55, .50, .53)) + .29, .04, 1.);
    vec3 c = mix(zenith*.5+bands*.32, vec3(1.,.98,.86), light) + pow(min(1.,r),6.) * .25;
    return mix(c, bg, smoothstep(.97,1.,r)) + max(0.,1.4-r)*.078;
}

float belt(float r, float d, float half_width) {
    return 1. - smoothstep(half_width,half_width+.021,abs(r-d));
}

vec3 giant(vec3 bg, vec2 p) {
    float r = length(p);
    if (r > 2.08) { return bg; }
    vec2 q = mat2(vec2(cos(tilt),sin(tilt)),vec2(-sin(tilt),cos(tilt))) * p;
    float radius = length(vec2(q.x,q.y * 5.1));
    float ring = belt(radius,1.90,.012)*.59 + belt(radius,1.73,.091)*.86
            + belt(radius,1.56,.028)*.60 + belt(radius,1.45,.017)*.52
            + belt(radius,1.33,.038)*.29;
    bg += mix(planet, vec3(1.),.3) * .34 * pow(max(0.,1.77-r), 2.);
    vec3 face = bg;
    if (r < 1.) {
        float z = sqrt(max(0., 1.-r*r));
        float y = q.y + z*.21;
        vec2 latitude = vec2(q.x + clock*.012,y);
        float jet = noise_at(latitude * vec2(.1,.3));
        float clouds = noise_at(latitude * vec2(.028,1.1) + jet*.043);
        float wind = .44 + .34 * sin(y * 10.1 + jet * 1.1) + .25 * sin(y*23.);
        vec3 pigment = mix(planet, bands, wind*.45 + .22);
        pigment += (clouds-.5)*.24 + (jet-.5)*.11;
        vec3 normal = vec3(p,z);
        float phase = clamp(dot(normal,vec3(.44,.67,.59))*.73+.33,0.,1.);
        face = mix(bands*.43 + zenith*.44, pigment, phase);
        face += vec3(1.,.86,.71) * phase * phase * .21;
        face += vec3(.36,.43,.55) * pow(r,7.) + vec3(.55) * pow(r,47.);
        face *= 1. - .18 * belt(length(vec2(q.x,(q.y-.08)*5.1)),1.71,.075) * step(q.y,0.);
        face = mix(face, bg, smoothstep(.985,1.,r));
    }
    vec3 ring_color = mix(planet,vec3(1.,1.,.94),.81);
    return mix(face,ring_color,ring * max(step(1.,r),step(q.y,0.)));
}

vec3 curtain(vec2 p, vec3 color, float a) {
    float x = p.x + a;
    float y = p.y - (.19+.10*sin(x*5.+clock*.24)+.053*sin(x*11.-clock*.17));
    float haze = smoothstep(-.075,.008,y) * (1.-smoothstep(.0,.32,y));
    float stripe = noise_at(vec2(x*.83 + p.y*.18,clock*.015));
    return color * haze * (.08 + stripe*stripe*.46);
}

void fragment() {
    vec2 p = view;
    vec3 c = mix(horizon,sky,smoothstep(-.03,.22,p.y));
    c = mix(c,zenith,smoothstep(.04,.51,p.y));
    float n = noise_at(p*.29+clock*.00077);
    float f = noise_at(p*.72+vec2(.3,clock*.0014));
    float texture_light = (n*.7+f*.3-.5);
    c += texture_light * .14;
    if (p.y > -.14) {
        if (dusk > .48) {
            c += curtain(p, aurora, 0.) * dusk * smoothstep(.0,.11,p.y);
            c += curtain(p + vec2(0.,-.13), bands, .4) * dusk * .82;
        }
        c += vec3(.94,.97,1.) * (starfield(p,14.) + starfield(p,31.)*.82)
            * smoothstep(.016,.23,p.y) * (.53+dusk*.59);
        c = moon(c, (p - vec2(-gas_giant.x*1.21,.224))/.061);
        c = moon(c, (p - vec2(-gas_giant.x*1.5,.327))/.022);
    }
    c = giant(c,(p-gas_giant.xy)/gas_giant.z);
    // A gradual bank of atmosphere beneath the islands.
    float valley = p.y + texture_light * .14 - .034*abs(p.x);
    c = mix(c,cloud,1.-smoothstep(-.33,.012,valley));
    c += vec3(1.,.95,.89) * max(0., .25-length(p-vec2(.14,.07)));
    COLOR = vec4(c, 1.);
}
