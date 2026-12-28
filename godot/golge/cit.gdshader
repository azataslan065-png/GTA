shader_type spatial;
// Örgü tel çit: uzakta titremesin diye saydamlığa döner
render_mode cull_disabled,depth_draw_never,shadows_disabled;
void fragment(){vec2 p=vec2(UV.x*3.02,UV.y*2.1)*14.;vec2 q=vec2(p.x+p.y,p.x-p.y);vec2 f=fwidth(q)+.001;vec2 t=abs(fract(q)-.5);float a=max(1.-smoothstep(.0,.0+f.x+.06,.5-t.x),1.-smoothstep(.0,f.y+.06,.5-t.y));a=mix(a,.16,smoothstep(.25,.8,max(f.x,f.y)));a=max(a,smoothstep(.975,.985,1.-UV.y)+smoothstep(.98,.99,UV.y));ALBEDO=vec3(.42,.44,.45);METALLIC=.3;ROUGHNESS=.6;ALPHA=clamp(a,0.,1.)*.8;}
