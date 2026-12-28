shader_type spatial;
#include "ortak.gdshaderinc"
uniform sampler2D ar:source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D an:hint_normal,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D ap:filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D br:source_color,filter_linear_mipmap_anisotropic,repeat_enable;
global uniform float islak;
varying vec3 w;
const float C=64.,Y=7.5;
void vertex(){w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
	vec2 P=w.xz;vec2 m=P-floor(P/C+.5)*C;vec2 a=abs(m);
	bool dik=a.x<a.y;float x=dik?m.x:m.y,y=dik?m.y:m.x;vec2 g=fract(P/C);
	bool kav=a.x<Y&&a.y<Y;float ay=abs(y)-Y;
	vec3 r=mix(texture(ar,P/2.3).rgb,texture(ar,mat2(vec2(.8,.6),vec2(-.6,.8))*P/3.1).rgb,smoothstep(.4,.6,fb(P*.17)));
	vec3 r2=texture(br,P/2.7).rgb;float yk=smoothstep(.55,.72,fb(P*.045+9.));
	vec3 c=mix(r,r2,yk*.7);float L=dot(c,vec3(.33));c=mix(vec3(L),c,.45)*mix(.72,1.05,fb(P*.09))*mix(.88,1.08,fb(P*.7+4.))*.62;
	c*=1.-.20*smoothstep(.62,.74,fb(P*.33+31.))*smoothstep(.45,.6,fb(P*1.7+2.));
	float b=0.;float fx=max(fwidth(x),.004),fy=max(fwidth(y),.01);
	if(!kav){
		float kv=smoothstep(4.6,4.9,ay);
		b+=(kut(x,-.17,-.06,fx)+kut(x,.06,.17,fx))*kv;
		b+=kut(abs(x),5.28,5.39,fx)*kut(mod(y,3.),0.,1.8,fy)*kv*.9;
		b+=kut(ay,1.,4.,fy)*kut(mod(x+50.,1.),.0,.5,fx)*step(abs(x),6.9);
		b+=kut(ay,4.9,5.3,fy)*step(abs(x),5.3)*step(0.,x*(dik?-y:y));
		float iz=exp(-pow((abs(abs(x)-2.8)-.76)/.22,2.));c*=1.-.20*iz*fb(vec2(x*2.6,y*.05));
	}
	float as_=smoothstep(.30,.62,fb(P*7.)*.65+fb(P*31.)*.35);b=clamp(b,0.,1.)*mix(as_,1.,.4)*mix(.6,.95,fb(P*.11));
	c=mix(c,vec3(.52,.51,.48),b);c*=mix(.7,1.,smoothstep(7.5,6.9,min(max(a.x,a.y),kav?0.:abs(x))));
	float su=islak*smoothstep(.42,.58,fb(P*.14+3.)+.12*fb(P*1.1));
	ALBEDO=c*mix(1.,.55,islak);NORMAL_MAP=mix(texture(an,P/2.3).rgb,vec3(.5,.5,1.),su);NORMAL_MAP_DEPTH=.9;
	ROUGHNESS=mix(mix(mix(.70,.98,texture(ap,P/2.3).r),.55,b*.6),mix(.34,.04,su),islak);SPECULAR=.45;
}
