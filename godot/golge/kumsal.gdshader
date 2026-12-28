shader_type spatial;
#include "ortak.gdshaderinc"
#include "kiyi.gdshaderinc"
uniform sampler2D kr:source_color,filter_linear_mipmap_anisotropic,repeat_enable;uniform sampler2D kn:hint_normal,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D tr:source_color,filter_linear_mipmap_anisotropic,repeat_enable;
varying vec3 w;varying vec3 nn;
void vertex(){w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;nn=NORMAL;}
void fragment(){vec2 P=w.xz;float ky=kum(P.y),yz=step(974.1,P.x)*step(.05,ky),n1=fb(P*.07),n2=fb(P*.6);vec3 c=texture(kr,P/3.1).rgb*mix(.9,1.12,n2);float xs=P.x-kiyix(P.y),f=TIME*.85+sin(P.y*.031)*1.4+sin(P.y*.083)*.5;float su=-1.6-1.6*(.5+.5*sin(f-1.3))+(n2-.5)*2.2,is=smoothstep(-6.5+(n1-.5)*4.,-1.5,xs),ck=smoothstep(su-.6,su+.3,xs);c*=mix(1.,.46,is);
	vec3 k=texture(tr,P/1.9).rgb*mix(.7,1.,n1)*.85;vec3 r=mix(k,c,yz);if(nn.y<.6&&yz<.5)r=vec3(.30,.285,.26)*mix(.35,1.,smoothstep(-1.,-.1,w.y+(n2-.5)*.5));ALBEDO=r;NORMAL_MAP=mix(vec3(.5,.5,1.),texture(kn,P/3.1).rgb,yz);ROUGHNESS=mix(.95,mix(.4,.12,ck),is*yz);SPECULAR=.4;}
