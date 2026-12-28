shader_type spatial;
render_mode unshaded,blend_add,depth_draw_never,shadows_disabled,cull_disabled,fog_disabled;
uniform int tur=0;global uniform float gece;
void fragment(){vec3 c;if(tur==0){float r=length(UV*2.-1.);float q=r*4.2,k=1./pow(1.+q*q*.55,1.5);c=vec3(1.,.70,.40)*k*pow(1.-smoothstep(.15,1.,r),1.6)*.17;c*=.82+.36*fract(sin(dot(floor(UV*900.),vec2(12.9,78.2)))*43758.5);}else if(tur==1){float y=1.-UV.y,w=mix(.10,.46,pow(y,.7)),a=0.;for(int i=0;i<2;i++){float x=(UV.x-.5-(i==0?-.085:.085))/w;a+=exp(-x*x*3.5);}c=vec3(1.,.88,.68)*a*smoothstep(0.,.10,y)*pow(1.-y,1.6)*.30;}else{c=vec3(1.,.78,.5)*3.;}ALBEDO=c*gece;ALPHA=1.;}
