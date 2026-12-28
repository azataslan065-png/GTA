shader_type spatial;
// Köşe rengi × örnek rengi; hafif kir. tur: 0 düz 1 konteyner 2 demir parmaklık 3 tente/bez 4 tabela 5 ışık 6 cam 7 kurum tabelası 8 dokulu
#include "ortak.gdshaderinc"
uniform int tur=0;uniform sampler2D t:source_color,filter_linear_mipmap_anisotropic;uniform float pur=.8;uniform float met=0.;uniform bool ornek=true;
global uniform float gece;
varying vec3 l;varying vec3 ln;varying vec3 w;varying flat float kd;varying flat vec3 rk;varying flat float olc;
void vertex(){l=VERTEX;ln=NORMAL;w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;kd=INSTANCE_CUSTOM.x;rk=COLOR.rgb;olc=length(MODEL_MATRIX[0].xyz);if(tur==3&&l.y>1.7){vec2 q=l.xz;VERTEX.y+=.03*sin(TIME*2.+w.z)*smoothstep(.5,1.4,length(q));}}
void fragment(){vec3 c=tur==5||tur==6?vec3(1.):COLOR.rgb;ROUGHNESS=pur;METALLIC=met;SPECULAR=.4;
	if(tur==0){c*=mix(.80,1.05,fb(w.xz*1.3+w.y*1.1))*mix(.75,1.,smoothstep(0.,1.1,w.y-.1));}
	else if(tur==1){float u=abs(ln.x)>.5?l.z:l.x,f=fract(u/.28),fw=fwidth(u)/.28;float o=(smoothstep(.15,.30,f)-smoothstep(.65,.80,f))*(1.-smoothstep(.4,.9,fw));c*=mix(.70,1.05,o)*mix(.85,1.1,fb(w.xz*.6+l.y));c=mix(c,vec3(.16,.07,.035),smoothstep(.58,.78,fb(vec2(u*.7,l.y*.5)+w.xz*.13)*.7+fb(vec2(u*6.,l.y*1.1))*.35)*.75);}
	else if(tur==2){float x=(abs(ln.x)>.5?l.z:l.x*olc)/.115;if(l.y>.10&&l.y<.98){float fw=fwidth(x);float k=kut(fract(x),.40,.60,max(fw,.02))*(1.-smoothstep(.45,.8,fw))+.32*smoothstep(.45,.8,fw);if(k<fract(52.98*fract(dot(FRAGCOORD.xy,vec2(.0671,.00584)))))discard;}}
	else if(tur==3){if(l.y>1.7&&COLOR.r>0.)c=min(c,vec3(.8));BACKLIGHT=c*.35;}
	else if(tur==4){vec2 q=ln.z>.5?UV:vec2(.02,.5);q.y=1.-q.y;q=clamp(q,vec2(.01,.03),vec2(.99,.97));float i=floor(kd+.5);c=textureGrad(t,vec2((q.x+mod(i,2.))*.5,(q.y+floor(i*.5))*.125),dFdx(UV)*vec2(.5,.125),dFdy(UV)*vec2(.5,.125)).rgb;EMISSION=c*gece*.8;}
	else if(tur==5){float s=floor((3.72-l.y)/.29+.0);float fz=floor(kd+.5),p=mod(TIME+mod(fz,2.)*13.,26.);if(fz>=2.)p=mod(p+13.,26.);float d=p<10.?2.:p<12.?1.:0.;float a=step(abs(s-d),.5);vec3 r=s<.5?vec3(1.,.04,.02):s<1.5?vec3(1.,.5,.02):vec3(.03,1.,.3);c=r*.04;EMISSION=r*a*mix(4.,1.8,gece);}
	else if(tur==6){c=vec3(.03,.038,.042);ROUGHNESS=.06;SPECULAR=.6;EMISSION=vec3(1.,.74,.42)*gece*.4*(.4+fb(w.xy*1.7+w.z*1.3));}
	else if(tur==7){c=texture(t,UV).rgb;EMISSION=c*gece*.7;ROUGHNESS=.45;}
	else if(tur==8){c=texture(t,UV).rgb;}
	ALBEDO=c;}
