shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled, shadows_disabled;
uniform vec3 zenith;
uniform vec3 day;
uniform vec3 mist;
uniform vec3 sea;
uniform vec3 planet;
uniform vec3 band;
uniform vec2 drift;
uniform float time;
uniform float sign_x;
uniform float night;

void vertex() {
    POSITION = vec4(VERTEX.xy, -1., 1.);
}

float random01(vec2 v) {
    vec3 n=fract(v.xyx*vec3(.1031,.103,.0973));
    n+=dot(n,n.yzx+33.33);
    return fract((n.x+n.y)*n.z);
}

vec3 moon(vec2 p, vec3 base, vec3 color, vec3 accent, bool rings) {
    vec2 g = mat2(vec2(.954,.3),vec2(-.3,.954))*p;
    float d = dot(g,g);
    vec3 halo=.38*color+.32*vec3(.9,.95,1.);
    vec3 rgb=base+halo*.31*(1.-smoothstep(1.05,2.2,sqrt(d)));
    if (d<1.) {
        vec3 n = vec3(g,sqrt(1.-d));
        float light = clamp(.5+.5*dot(n,vec3(-.69,-.61,.388)),0.,1.);
        float stripe = n.y+.19*n.z+.04*n.x;
        float storm = .065*sin(35.*stripe)+.04*sin(83.*stripe)+.02*sin(152.*stripe+.45);
        rgb = mix(color,accent,clamp(.19+.55*stripe+storm,0.,1.));
        rgb=mix(zenith,rgb,.22+.78*light);
        rgb+=.2*light*light*light;
        rgb=mix(rgb,mist,.13+.38*smoothstep(.71,1.,d));
        rgb+=smoothstep(.936,1.,d) * .32;
    }
    if (rings&&(g.y>0.||d>=1.)) {
        float a=length(g*vec2(1.,5.8));
        float edge=(1.-smoothstep(.103,.111,abs(a-1.6)))*.74;
        edge+=.69*(1.-smoothstep(.02,.031,abs(a-1.78)));
        edge+=.53*(1.-smoothstep(.034,.04,abs(a-1.39)));
        rgb=mix(rgb,vec3(1.,.945,.84),edge);
    }
    return rgb;
}
void fragment() {
    vec2 q=SCREEN_UV+drift;
    vec3 base=mix(zenith,day,smoothstep(-.095,.24,q.y));
    base=mix(base,mist,smoothstep(.16,.42,q.y));
    base=mix(base,sea,smoothstep(.42,.91,q.y));
    vec2 p=vec2(1.7778*(q.x-.5)*sign_x,q.y);
    float h = sin(p.x*6.+sin(p.x*2.+time*.17)*1.8+time*.33);
    float glow= .0022 / (.005+pow(abs(p.y-.127-.033*h),2.));
    float ray=.56+.2*cos(p.x*103.+time*.66)+.24*sin(p.x*23.+time*.74);
    base+=night*vec3(.07,.79,.53)*glow*ray;
    // Starlight with a cross-shaped glint.
    if(q.y<.34) {
        vec2 pos=p*32.;
        vec2 cell=floor(pos);
        float seed=random01(cell);
        vec2 local=abs(fract(pos)-(.31+.38*vec2(fract(seed*174.),fract(seed*29.))));
        float twinkle=.74+.25*sin(seed*176.+time*1.72);
        float star=.86*(1.-smoothstep(0.,.062,length(local)));
        star+=.47*(1.-smoothstep(.006,.021,min(local.x,local.y)))*(1.-smoothstep(.04,.21,length(local)));
        base+=star*twinkle*(.58+night)*smoothstep(.48,.97,seed)*(1.-smoothstep(.17,.33,q.y));
    }
    vec2 sun=p-vec2(-.39,.264);
    base+=.015*vec3(1.,.72,.44)/(.027+dot(sun,sun));
    base=moon((p-vec2(.495,.138))/.137,base,planet,band,true);
    base=moon((p-vec2(-.594,.149))/.053,base,mist,day,false);
    ALBEDO=base;
}
