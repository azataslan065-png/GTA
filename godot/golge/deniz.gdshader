shader_type spatial;
render_mode cull_disabled;
#include "ortak.gdshaderinc"
#include "kiyi.gdshaderinc"
global uniform float zaman;global uniform vec3 ufuk:source_color;uniform sampler2D n1:hint_normal,filter_linear_mipmap_anisotropic,repeat_enable;
varying vec3 w;varying vec3 nd;
void vertex(){vec3 q=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;float d=dip(q.xz),uz=distance(q.xz,CAMERA_POSITION_WORLD.xz);float so=smoothstep(-.3,4.,d)*(1.-smoothstep(180.,520.,uz));float y=0.;vec3 n=vec3(0.,1.,0.);
	vec4 D[4]=vec4[4](vec4(.86,.5,41.,.24),vec4(.98,-.2,27.,.14),vec4(.6,.8,17.,.08),vec4(.93,.36,9.5,.035));
	for(int i=0;i<4;i++){float k=6.2832/D[i].z,f=-dot(q.xz,D[i].xy)*k+zaman*sqrt(9.8*k)*.62;y+=D[i].w*so*sin(f);n.xz+=D[i].xy*k*D[i].w*so*cos(f);}
	float xs=q.x-kiyix(q.z),f=xs*.30+zaman*.85+sin(q.z*.031)*1.4+sin(q.z*.083)*.5,b=kum(q.z)*smoothstep(26.,5.,xs)*smoothstep(-9.,1.,xs),s=.5+.5*sin(f);y+=b*(.34*s*s*s-.06);n.x-=b*.15*s*s*cos(f);
	VERTEX.y+=y;w=q+vec3(0.,y,0.);nd=n;}
void fragment(){vec2 p=w.xz;if(p.x<966.)discard;float uz=distance(CAMERA_POSITION_WORLD,w),t=zaman;vec2 a=texture(n1,p/23.+vec2(-.8,-.45)*t*.02).xy*2.-1.,b=texture(n1,p.yx/9.1+vec2(.5,-.6)*t*.035).xy*2.-1.,c=texture(n1,p/3.3-vec2(-.4,.8)*t*.06).xy*2.-1.,e=texture(n1,p/131.+vec2(-.8,-.4)*t*.006).xy*2.-1.;
	float y1=1.-smoothstep(60.,260.,uz),y2=1.-smoothstep(14.,90.,uz);vec2 s=(a*.5+b*.4*y1+c*.25*y2+e*.5)*.30*mix(.6,1.2,smoothstep(.35,.7,fb(p*.006+t*.004)));vec3 n=normalize(vec3(nd.x-s.x,1.,nd.z-s.y));
	float d=max(dip(p)+(w.y+1.15),0.);vec3 V=normalize(CAMERA_POSITION_WORLD-w);float yol=d*(1.+1./max(V.y,.18))*.75;vec3 em=exp(-vec3(.42,.105,.085)*yol);vec2 kr=p+s*d*2.5;vec3 kr_=vec3(.36,.29,.19)*mix(.75,1.1,fb(kr*.5));float q=texture(n1,kr/7.+t*.012).x+texture(n1,kr.yx/6.1-t*.010).y-1.;kr_*=1.+1.1*pow(1.-min(abs(q)*2.4,1.),4.)*smoothstep(.05,.6,d)*exp(-d*.45);
	vec3 der=mix(vec3(.006,.045,.052),vec3(.004,.022,.036),smoothstep(2.,14.,d))+vec3(0.,.03,.026)*exp(-d*.12);vec3 r=mix(der,kr_,em);
	float ky=kum(p.y),xs=p.x-kiyix(p.y),f=xs*.30+t*.85+sin(p.y*.031)*1.4+sin(p.y*.083)*.5,k1=fb(p*.9+vec2(t*.12,0.)),k2=vn(p*5.+t*.3)*.5+vn(p*11.)*.5;float kn=ky*smoothstep(24.,2.,xs)*smoothstep(.72,.98,.5+.5*sin(f)+.15*(k1-.5)),ar=ky*smoothstep(15.,-1.,xs)*smoothstep(0.,.9,.5+.5*sin(f-1.1))*.62,su=smoothstep(.45,0.,d)*.85;
	float ko=clamp(max(max(kn,ar*smoothstep(.32,.62,k1)),su*smoothstep(.25,.55,k1)),0.,1.);ko*=smoothstep(1.-ko,1.35-ko,k2*.55+k1*.55);
	ALBEDO=mix(r,vec3(.56,.60,.61),ko*.82);ROUGHNESS=mix(mix(.05,.16,smoothstep(20.,420.,uz)),.75,ko);SPECULAR=.38;FOG=vec4(ufuk,smoothstep(700.,5400.,uz)*.94);NORMAL=normalize((VIEW_MATRIX*vec4(mix(n,vec3(0.,1.,0.),ko*.3),0.)).xyz);}
