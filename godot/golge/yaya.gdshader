shader_type spatial;
// Pişmiş yürüyüş + duruş/oturuş/düşme. MultiMesh: CUSTOM veri = kare, duruş, poz, boy ; renkler ikinci dokudan (örnek satırı)
#include "ortak.gdshaderinc"
uniform sampler2D tP:filter_nearest;uniform sampler2D tN:filter_nearest;uniform sampler2D yT:source_color,filter_linear_mipmap_anisotropic;uniform sampler2D rT:filter_nearest;
uniform int W=1024;uniform int sa=12;uniform int K=16;uniform float ym=1.8;
varying flat vec3 ust;varying flat vec3 alt;varying flat vec3 ten;varying flat vec3 sac;varying vec4 cy;varying float h;
vec3 yo(sampler2D t,int f,int i){return texelFetch(t,ivec2(i%W,i/W+f*sa),0).xyz;}
void don(inout vec2 p,vec2 m,float a){float c=cos(a),s=sin(a);p-=m;p=vec2(c*p.x-s*p.y,s*p.x+c*p.y)+m;}
void vertex(){int i=VERTEX_ID;float kr=mod(INSTANCE_CUSTOM.x,float(K));int a=int(kr),b=(a+1)%K;float t=fract(kr);
	vec3 P=mix(mix(yo(tP,a,i),yo(tP,b,i),t),yo(tP,K,i),INSTANCE_CUSTOM.y),N=mix(mix(yo(tN,a,i),yo(tN,b,i),t),yo(tN,K,i),INSTANCE_CUSTOM.y);float pz=INSTANCE_CUSTOM.z,kal=ym*.515,diz=ym*.285;
	if(pz>.5&&pz<2.5){float k=smoothstep(kal+.07,kal-.07,P.y)*step(abs(P.x),.26),d2=smoothstep(diz+.05,diz-.05,P.y),ba=pz<1.5?1.42:1.15,bd=pz<1.5?1.35:1.55;vec2 q=P.zy,n=N.zy;don(q,vec2(0.,diz),-bd*d2);don(n,vec2(0.),-bd*d2);don(q,vec2(0.,kal),ba*k);don(n,vec2(0.),ba*k);if(pz>1.5)P.x+=sign(P.x)*.10*k;P.zy=q;N.zy=n;float kol=smoothstep(.17,.235,abs(P.x))*step(ym*.42,P.y)*smoothstep(ym*.84,ym*.78,P.y)*(1.-k);vec2 w=P.zy,m=N.zy;don(w,vec2(0.,ym*.8),kol);don(m,vec2(0.),kol);P.zy=w;N.zy=m;}
	else if(pz>2.5){float g=pz>3.5?-1.35:1.5;vec2 q=P.zy,n=N.zy;don(q,vec2(0.,pz>3.5?ym*.62:.12),g);don(n,vec2(0.),g);P.zy=q;N.zy=n;if(pz<3.5)P.y=max(P.y,.02);}
	VERTEX=P*INSTANCE_CUSTOM.w;NORMAL=normalize(N+1e-5);cy=vec4(COLOR.rgb,floor(COLOR.a*8.+.5));h=P.y;
	int r=INSTANCE_ID;ust=texelFetch(rT,ivec2(0,r),0).rgb;alt=texelFetch(rT,ivec2(1,r),0).rgb;ten=texelFetch(rT,ivec2(2,r),0).rgb;sac=texelFetch(rT,ivec2(3,r),0).rgb;}
void fragment(){float p=cy.w,L=dot(cy.rgb,vec3(.33));vec3 c;ROUGHNESS=.86;
	if(p<.5||p>4.5){vec3 t=texture(yT,UV).rgb;if(p<.5){t=mix(vec3(dot(t,vec3(.33))),t,.86)*ten;t=mix(t,sac*.75,cy.r);ROUGHNESS=.52;}else ROUGHNESS=.12;c=t;}
	else if(p<1.5)c=ust*(.75+.25*clamp(L/.06,0.,1.));else if(p<2.5)c=alt*(.55+clamp(L/.10,0.,1.6)*.45);else if(p<3.5)c=vec3(.06)*(.6+L);else c=sac*(.7+L*2.);
	ALBEDO=c;SPECULAR=.35;}
