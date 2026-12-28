shader_type spatial;
// Yüzücü köpüğü: dalgaya oturan halka + arkada iz
render_mode world_vertex_coords,blend_mix,depth_draw_never,shadows_disabled;
global uniform float zaman;uniform float v=0.;varying vec3 w;
float r2(vec2 p){return fract(sin(dot(p,vec2(12.9,78.2)))*43758.5);}
float n(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(r2(i),r2(i+vec2(1,0)),f.x),mix(r2(i+vec2(0,1)),r2(i+vec2(1,1)),f.x),f.y);}
void vertex(){w=VERTEX;vec4 D[4]=vec4[4](vec4(.86,.5,41.,.24),vec4(.98,-.2,27.,.14),vec4(.6,.8,17.,.08),vec4(.93,.36,9.5,.035));float h=0.;for(int i=0;i<4;i++){float k=6.2832/D[i].z;h+=D[i].w*sin(-dot(w.xz,D[i].xy)*k+zaman*sqrt(9.8*k)*.62);}VERTEX.y=-1.10+h;NORMAL=vec3(0.,1.,0.);}
void fragment(){vec2 p=(UV-.5)*3.4;p.y*=-1.;float e=length(p*vec2(1.,mix(1.,.62,v)));float a=n(w.xz*4.+zaman*.5)*.45+n(w.xz*11.-zaman*.8)*.35+n(w.xz*27.)*.2;float ha=pow(.5+.5*sin(e*13.-zaman*3.2+a*3.),4.);
	float g=length(p*vec2(1.25,mix(1.,.62,v)));float ic=smoothstep(.75,.3,g)*mix(.3,1.,v)*smoothstep(.50,.64,a+(.55-g)*.16);float dis=ha*smoothstep(1.5,.5,e)*smoothstep(.35,.6,e)*.10;float iz=v*smoothstep(.42,.05,abs(p.x))*smoothstep(1.65,.4,p.y)*step(0.,p.y)*smoothstep(.52,.66,a)*.6;
	ALBEDO=vec3(.82,.88,.89);ROUGHNESS=.8;ALPHA=clamp(ic*.75+dis+iz,0.,.85)*smoothstep(1.7,1.3,length(p));}
