shader_type spatial;
// İskeletli insan: ten dokusu + boyanan giysi. Renkler örnek değişkeninden gelir
uniform sampler2D yT:source_color,filter_linear_mipmap_anisotropic;
instance uniform vec3 ust=vec3(.03,.04,.06);instance uniform vec3 alt=vec3(.05,.08,.16);instance uniform vec3 ten=vec3(1.);instance uniform vec3 sac=vec3(.02,.014,.01);
varying vec4 cy;varying vec3 yp;
float r2(vec2 p){return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453);}
float gr(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(r2(i),r2(i+vec2(1,0)),f.x),mix(r2(i+vec2(0,1)),r2(i+vec2(1,1)),f.x),f.y);}
void vertex(){cy=vec4(COLOR.rgb,floor(COLOR.a*8.+.5));yp=CUSTOM0.xyz;}
void fragment(){float p=cy.w,L=dot(cy.rgb,vec3(.33));vec3 c;ROUGHNESS=.86;SPECULAR=.35;float uz=smoothstep(9.,3.,-VERTEX.z);
	if(p<.5||p>4.5){vec3 t=texture(yT,UV).rgb;if(p<.5){t=mix(vec3(dot(t,vec3(.33))),t,.86)*ten;t=mix(t,sac*.75,cy.r);ROUGHNESS=.5;SPECULAR=.4;}else ROUGHNESS=.1;c=t;}
	else if(p<1.5){c=ust*(.75+.25*clamp(L/.06,0.,1.));float k=gr(yp.xy*vec2(9.,5.)+yp.z*7.);c*=.86+.28*k;c*=1.-.10*uz*step(.5,fract((yp.x+yp.y)*220.));}
	else if(p<2.5){c=alt*(.55+clamp(L/.10,0.,1.6)*.45);float a=smoothstep(.1,.0,abs(yp.z-.05))*.22*smoothstep(1.,.6,yp.y);c=mix(c,c*1.7+.012,a);c*=1.-.16*uz*step(.5,fract((yp.x*.6+yp.y)*260.));ROUGHNESS=.9;}
	else if(p<3.5){c=vec3(.06)*(.6+L);ROUGHNESS=.55;}else{c=sac*(.7+L*2.)*(.75+.5*gr(vec2(atan(yp.x,yp.z)*38.,yp.y*9.)));ROUGHNESS=.45;SPECULAR=.55;}
	ALBEDO=c;BACKLIGHT=p<.5?vec3(.05,.012,.006):vec3(0.);}
