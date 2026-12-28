shader_type spatial;
#include "ortak.gdshaderinc"
// COLOR.r*8: 0 gövde 1 cam 2 far/stop 3 teker ; doku: R parlaklık G boya maskesi B pürüz
uniform sampler2D d:filter_linear_mipmap_anisotropic;
global uniform float gece;
instance uniform vec4 boya:source_color=vec4(.6,.6,.6,0.);// a: donanım 1 polis 2 ambulans 3 taksi (/4)
instance uniform vec2 durum=vec2(0.,1.);// fren, ışık
varying vec3 l;varying flat float parca;
void vertex(){l=VERTEX;parca=floor(COLOR.r*8.+.5);}
void fragment(){
	vec3 t=texture(d,UV).rgb;float on=step(0.,l.z);SPECULAR=.5;
	if(parca<.5){
		float L=pow(t.r,2.2);vec3 b=boya.rgb*L/.832;float dn=floor(boya.a*4.+.5);
		if(dn==1.)b=mix(b,vec3(.01,.04,.26),smoothstep(.565,.575,l.y)*(1.-smoothstep(.785,.795,l.y)));
		else if(dn==2.)b=mix(b,vec3(.62,.025,.015),smoothstep(.70,.71,l.y)*(1.-smoothstep(.93,.94,l.y)));
		else if(dn==3.){vec2 k=floor(vec2(l.z,l.y-.66)/.05);b=mix(b,vec3(.015)+.7*step(.5,mod(k.x+k.y,2.)),step(.66,l.y)*step(l.y,.76)*step(abs(l.z),1.35));}
		ALBEDO=mix(vec3(L*.8+.004),b,t.g);ROUGHNESS=mix(max(t.b,.18),.30,t.g);METALLIC=mix((1.-smoothstep(.1,.2,t.b))*.9,.25,t.g);CLEARCOAT=t.g;CLEARCOAT_ROUGHNESS=.05;
	}else if(parca<1.5){ALBEDO=vec3(.010,.013,.014);ROUGHNESS=.05;SPECULAR=.7;}
	else if(parca<2.5){vec3 c=pow(t,vec3(2.2));ALBEDO=c*.85;ROUGHNESS=.12;float k=smoothstep(.10,.30,c.r)*(1.-smoothstep(.02,.10,c.g)),by=smoothstep(.12,.45,min(c.r,min(c.g,c.b)));EMISSION=vec3(1.,.9,.74)*by*on*8.*gece*durum.y+vec3(1.,.03,.02)*k*(1.-on)*(2.5*gece*durum.y+7.*durum.x);}
	else{ALBEDO=pow(t,vec3(2.2))*1.15+.004;float p=smoothstep(.10,.3,t.r);ROUGHNESS=mix(.88,.34,p);METALLIC=p*.75;}
	float kr=smoothstep(.75,.1,l.y)*.28*fb(l.zy*3.+l.x);if(parca<.5)ALBEDO=mix(ALBEDO,vec3(.14,.125,.10),kr);
}
