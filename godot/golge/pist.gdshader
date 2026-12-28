shader_type spatial;
#include "ortak.gdshaderinc"
uniform sampler2D ar:source_color,filter_linear_mipmap_anisotropic,repeat_enable;uniform sampler2D cr:source_color,filter_linear_mipmap_anisotropic,repeat_enable;uniform sampler2D sr:source_color,filter_linear_mipmap_anisotropic,repeat_enable;uniform sampler2D cn:hint_normal,filter_linear_mipmap_anisotropic,repeat_enable;uniform sampler2D an:hint_normal,filter_linear_mipmap_anisotropic,repeat_enable;
varying vec3 w;void vertex(){w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
float ku(float a,float m,float g,float f){return 1.-smoothstep(g-f,g+f,abs(a-m));}
void fragment(){vec2 P=w.xz;float f=max(fwidth(P.x),fwidth(P.y))+.01;vec2 R=mat2(vec2(.8,.6),vec2(-.6,.8))*P;float yak=1.-smoothstep(.02,.11,f);
	vec3 g=mix(texture(cr,P/2.1).rgb,texture(cr,R/3.7).rgb,.5);g=mix(g,mix(g,texture(cr,R/.6).rgb*1.15,.6),yak); // yakında ince çim ayrıntısı
	g=mix(g,texture(sr,P/2.9).rgb*1.1,smoothstep(.42,.72,fb(P*.035+5.))*.55); // seyrek çim lekeleri
	float bl=vn(P*vec2(46.,9.))*.5+vn(R*vec2(11.,58.))*.5;g*=mix(1.,mix(.62,1.3,bl)*mix(.85,1.12,h1(floor(P*28.))),yak); // yakında tek tek çim teli
	vec3 c=g*mix(vec3(.34,.50,.26),vec3(.46,.50,.30),smoothstep(.3,.8,fb(P*.018+9.)))*mix(.6,1.08,fb(P*.05));c=mix(c,vec3(.23,.19,.12)*mix(.7,1.2,fb(P*1.7)),smoothstep(.56,.74,fb(P*.11+20.))*.75);c*=mix(.7,1.15,vn(P*6.));
	float pi=ku(P.y,-118.,14.,f)*ku(P.x,505.,415.,f),ta=max(ku(P.y,-74.,7.,f)*ku(P.x,505.,400.,f),max(ku(P.x,160.,7.,f),ku(P.x,850.,7.,f))*ku(P.y,-92.,26.,f)),ap=ku(P.y,-44.,28.,f)*ku(P.x,440.,190.,f),yo=ku(P.x,448.,7.5,f)*step(-20.,P.y);
	float as_=max(max(pi,ta),max(ap,yo));vec3 a=texture(ar,P/2.4).rgb;a=mix(vec3(dot(a,vec3(.33))),a,.4)*mix(.5,.72,fb(P*.09));a=mix(a,a*1.5,ap*(1.-pi));a*=1.-.35*pi*exp(-pow((P.y+118.)/4.,2.))*fb(vec2(P.x*.05,P.y));
	float b=0.;b+=pi*ku(P.y,-118.,.45,f)*step(fract(P.x/40.),.55);b+=pi*(ku(P.y,-105.2,.45,f)+ku(P.y,-130.8,.45,f));float u=min(abs(P.x-90.),abs(P.x-920.));b+=pi*step(8.,u)*step(u,32.)*step(.45,fract((P.y+118.)/3.4))*step(1.5,abs(P.y+118.));b=min(b,1.);for(int i=0;i<8;i++){float X=300.+float(i)*40.;b+=ap*(1.-pi)*(ku(P.x,X,.11,f)*ku(P.y,-46.,13.,f)+ku(P.y,-33.,.11,f)*ku(P.x,X,5.,f)*step(abs(P.x-470.),900.))*.8;}b=min(b,1.);float s=max(ku(P.y,-74.,.12,f)*ku(P.x,505.,400.,f),max(ku(P.x,160.,.12,f),ku(P.x,850.,.12,f))*ku(P.y,-92.,20.,f));
	c=mix(c,a,as_);c=mix(c,vec3(.72),b*.85);c=mix(c,vec3(.75,.52,.05),s*.8*(1.-pi));ALBEDO=c;NORMAL_MAP=mix(mix(texture(cn,P/2.1).xyz,texture(cn,R/.6).xyz,yak*.5),texture(an,P/2.4).xyz,as_);NORMAL_MAP_DEPTH=mix(1.4,.8,as_);ROUGHNESS=mix(1.,.85,as_);SPECULAR=.3;}
