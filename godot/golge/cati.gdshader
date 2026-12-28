shader_type spatial;
#include "ortak.gdshaderinc"
varying vec3 w;varying float tip;varying vec3 rk;varying vec3 nn;
void vertex(){w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;tip=UV2.x;rk=COLOR.rgb;nn=NORMAL;}
void fragment(){
	vec3 c=rk*mix(.72,1.12,fb(w.xz*.6))*mix(.88,1.08,fb(w.xz*3.7+w.y));
	if(tip>.5){vec2 e=normalize(nn.xz+1e-5);float s=dot(w.xz,e)*1.12,l=dot(w.xz,vec2(-e.y,e.x));float fw=max(fwidth(s),fwidth(l));vec2 h=vec2(l/.24,s/.34),q=floor(h),f=fract(h);float ka=exp(-fw*7.);c*=mix(1.,mix(.72,1.18,h1(q))*(1.-.45*(1.-smoothstep(0.,.16,1.-f.y)))*(.75+.25*sin(f.x*6.283)),ka);vec3 n=normalize(nn+vec3(-e.y,0.,e.x)*cos(f.x*6.283)*.45*ka);NORMAL=normalize((VIEW_MATRIX*vec4(n,0.)).xyz);}
	ALBEDO=c;ROUGHNESS=.92;SPECULAR=.3;
}
