shader_type spatial;
#include "ortak.gdshaderinc"
uniform sampler2D kr:source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D kn:hint_normal,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D br:source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D cr:source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D cn:hint_normal,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D sinif:filter_linear;
varying vec3 w;varying vec3 nn;
void vertex(){w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;nn=NORMAL;}
void fragment(){
	vec2 P=w.xz;vec2 q=abs(fract(P/64.)-.5)*64.;float d=24.5-max(q.x,q.y);
	float ye=texture(sinif,(P+28.)/1024.).r;ye=smoothstep(.35,.6,ye+(fb(P*1.9)-.5)*.35);
	float kal=1.-smoothstep(3.0,3.06,d);
	vec3 k=texture(kr,P/1.9).rgb*mix(.72,1.02,fb(P*.35))*.85;vec3 b=texture(br,P/2.6).rgb*mix(.62,.95,fb(P*.22))*.8;
	vec3 c=mix(texture(cr,P/2.1).rgb,texture(cr,mat2(vec2(.8,.6),vec2(-.6,.8))*P/3.7).rgb,.5)*vec3(.42,.66,.34)*mix(.6,1.1,fb(P*.4));
	vec2 dz=abs(fract(P/vec2(4.,4.))-.5)*4.;float de=1.-smoothstep(.0,.03,2.-max(dz.x,dz.y));b*=1.-.35*de;
	k=mix(vec3(dot(k,vec3(.33))),k,.42)*vec3(1.12,1.10,1.05);b=mix(vec3(dot(b,vec3(.33))),b,.35)*vec3(1.05,1.04,1.);vec3 r=mix(b,k,kal);r=mix(r,c,ye*(1.-kal));
	float ke=smoothstep(.20,.17,d);r=mix(r,vec3(.42,.41,.385)*mix(.75,1.05,fb(P*3.)),ke);
	if(nn.y<.5)r=vec3(.36,.35,.33)*mix(.55,1.,smoothstep(0.,.13,w.y));
	ALBEDO=r;NORMAL_MAP=mix(texture(kn,P/1.9).rgb,texture(cn,P/2.1).rgb,ye*(1.-kal));NORMAL_MAP_DEPTH=nn.y<.5?0.:1.;ROUGHNESS=.9;SPECULAR=.35;
}
