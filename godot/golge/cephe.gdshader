shader_type spatial;
render_mode cull_back;
#include "ortak.gdshaderinc"
#include "cephe.gdshaderinc"
// UV: u,v (metre); UV2: yüz genişliği, yükseklik; COLOR.rgb duvar; CUSTOM0: tip,tohum,bölme,kat
global uniform float gece;
varying flat vec4 ozl;
varying flat vec2 olcu;
varying flat vec3 duvar;
varying vec3 dunya;
varying flat vec3 yuzN;
void vertex(){ozl=CUSTOM0;olcu=UV2;duvar=COLOR.rgb;yuzN=NORMAL;dunya=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
	vec3 T=normalize(cross(vec3(0.,1.,0.),yuzN));
	vec3 V=normalize(dunya-CAMERA_POSITION_WORLD);
	vec3 Vt=vec3(dot(V,T),V.y,-abs(dot(V,yuzN)));
	Cep K=cephe(UV,olcu,ozl.x,ozl.y,duvar,Vt,ozl.zw,gece);
	bool bz=any(isnan(K.c))||any(isnan(K.e))||isnan(K.r)||any(isnan(K.n));if(bz){K.c=duvar;K.e=vec3(0.);K.r=.9;K.n=vec3(0.,0.,1.);K.cam=0.;K.ao=1.;}
	ALBEDO=max(K.c,vec3(0.));ROUGHNESS=clamp(K.r,.04,1.);METALLIC=0.;SPECULAR=mix(.35,.6,K.cam);AO=clamp(K.ao,0.,1.);AO_LIGHT_AFFECT=.4;ALBEDO*=mix(.62,1.,smoothstep(0.,.35,UV.y));EMISSION=clamp(K.e,vec3(0.),vec3(8.))+ALBEDO*vec3(1.,.66,.36)*(gece*.16*exp(-max(UV.y-1.,0.)*.42)*(1.-.6*K.cam));
	vec3 n=normalize(T*K.n.x+vec3(0.,1.,0.)*K.n.y+yuzN*max(K.n.z,.05));NORMAL=normalize((VIEW_MATRIX*vec4(n,0.)).xyz);
}
