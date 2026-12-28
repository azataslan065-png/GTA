shader_type spatial;
#include "ortak.gdshaderinc"
varying vec3 w;varying vec3 nn;
void vertex(){w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;nn=NORMAL;}
void fragment(){float a=fb(w.xz*.004),b=fb(w.xz*.021+3.),c=fb(w.xz*.09);vec3 o=mix(vec3(.030,.044,.018),vec3(.062,.078,.030),c),t=mix(vec3(.17,.145,.075),vec3(.115,.115,.05),b);vec3 r=mix(t,o,smoothstep(.38,.56,a*.55+b*.45)*.92);r=mix(r,vec3(.24,.21,.175)*(.7+.6*c),smoothstep(.85,.6,nn.y)*.7);if(w.y<1.5){vec2 q=abs(fract(w.xz/56.)-.5)*56.;float yo=smoothstep(25.,25.6,max(q.x,q.y));r=mix(mix(r,vec3(.20,.19,.175),.55),vec3(.10),yo);}ALBEDO=r;ROUGHNESS=1.;SPECULAR=.1;}
