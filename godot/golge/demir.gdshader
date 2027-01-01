shader_type spatial;
render_mode alpha_to_coverage;
// Balkon demiri: ince çubuklar MSAA örtüsüyle yumuşar, uzakta seyrek koyu yüzeye döner (esya.gdshader tur 2'den ayrıldı)
#include "ortak.gdshaderinc"
uniform float pur=.7;uniform float met=.1;
varying vec3 l;varying vec3 ln;varying vec3 w;varying flat float olc;
void vertex(){l=VERTEX;ln=NORMAL;w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;olc=length(MODEL_MATRIX[0].xyz);}
void fragment(){ALBEDO=COLOR.rgb*mix(.80,1.05,fb(w.xz*1.3+w.y*1.1));ROUGHNESS=pur;METALLIC=met;SPECULAR=.4;float k=1.;
	if(l.y>.10&&l.y<.98){float x=(abs(ln.x)>.5?l.z:l.x*olc)/.115,fw=fwidth(x);float uz=smoothstep(.45,.9,fw);k=mix(kut(fract(x),.38,.62,max(fw,.02)),1.,uz);ALBEDO=mix(ALBEDO,vec3(.34,.345,.35),uz*.8);}
	ALPHA=k;ALPHA_SCISSOR_THRESHOLD=.2;ALPHA_ANTIALIASING_EDGE=.1;}
