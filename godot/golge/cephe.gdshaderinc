float hc0(float x,float bw){return floor(x/bw);}
struct Cep{vec3 c;
float r,m,ao;
vec3 n,e;
float cam;
};

Cep cephe(vec2 q,vec2 D,float tip,float to,vec3 renk,vec3 V,vec2 bk,float gece){Cep k;
tip=floor(tip*8.+.5)/8.;
to=floor(to*4096.+.5)/4096.+.00007;
D=floor(D*256.+.5)/256.;
float nb=floor(bk.x+.5),nf=floor(bk.y+.5),bw=D.x/nb,kz=tip>2.5?3.0:3.6,fh=(D.y-kz)/max(nf-1.,1.);
bool dk=q.y<kz;
bool dkv=fract(tip)>.1;bool dv2=dk&&dkv;
tip=floor(tip);
float gr_=tip>.5&&tip<1.5?hc0(q.x,bw):floor(q.x/bw*.5);
float dt=mod(gr_*3.+floor(to*97.),8.);
float fl=dk?0.:1.+floor((q.y-kz)/fh),ky=dk?kz:fh;
vec2 hc=vec2(floor(q.x/bw),fl),p=vec2(q.x-hc.x*bw,dk?q.y:q.y-kz-(fl-1.)*fh);
float fw=max(max(fwidth(q.x),fwidth(q.y)),.002);
vec2 rs=h2(hc+to*17.);

 vec2 a0,a1;
float bol=2.,der=.17;
if(dk){if(dkv){a0=vec2(.18,.35);
a1=vec2(bw-.18,3.0);
bol=floor(bw/1.4+.5);
der=.28;
}else{a0=vec2(bw*.5-.75,.95);
a1=vec2(bw*.5+.75,2.5);
}}else if(tip>.5&&tip<1.5){a0=vec2(0.,1.0);
a1=vec2(bw,fh-.42);
bol=floor(bw/1.3+.5);
der=.10;
}else{float w=mix(1.35,2.05,fract(to*3.7))*min(1.,bw/3.1);
float bk=step(.5,fract(hc.x*.5+floor(to*2.)*.5));
bool kapi=tip<.5&&bk>.25;
a0=vec2(bw*.5-w*.5,kapi?.08:.92);
a1=vec2(bw*.5+w*.5,2.42);
}
 float du=kut(p.x,a0.x,a1.x,fw)*kut(p.y,a0.y,a1.y,fw)*step(q.y,D.y-.35);
float uzk=smoothstep(.35,1.4,fw);
if(q.y>D.y-.35)uzk=0.;

 vec3 dv=renk;
float gz_=fb(q*vec2(.6,.35)+to*31.);
float ak=0.;
if(!dk){ak=vn(vec2(q.x*3.1+to*9.,q.y*.12))*smoothstep(1.2,.0,p.y)*step(a0.x-.15,p.x)*step(p.x,a1.x+.15);
}dv*=mix(.86,1.07,gz_)*(1.-.36*ak);
dv*=1.-.10*smoothstep(.45,.75,vn(vec2(q.x*.9+to*7.,q.y*.10)));
dv*=mix(.70,1.,smoothstep(0.,1.6,q.y+gz_*.6-.2));
dv*=mix(1.,.86,smoothstep(1.6,0.,D.y-q.y)*vn(vec2(q.x*1.7,to*40.)));

 float sl=dk?kut(p.y,kz-.22,kz,fw):kut(p.y,fh-.16,fh,fw)*(tip>.5&&tip<1.5?0.:.8);
dv=mix(dv,renk*1.12,sl*.6);
if(dk)dv=mix(dv,vec3(dot(dv,vec3(.33)))*.72,.55*(1.-sl));

 k.c=dv;
k.r=.88;
k.m=0.;
k.ao=1.;
k.n=vec3(0.,0.,1.);
k.e=vec3(0.);
k.cam=0.;

 float dz=kut(p.x,a0.x-.07,a1.x+.07,fw)*kut(p.y,a0.y-.07,a0.y,fw)*(dk?0.:1.);
k.c=mix(k.c,vec3(.42,.41,.39),dz);

 if(du>.001){vec2 kay=V.xy/max(-V.z,.12)*der;
vec2 g=p+kay;
vec3 cc;
float rr=.06,cm=1.;
vec3 nn=vec3(0.,0.,1.),ee=vec3(0.);
float ao=1.;
bool yan=false;
if(fw<.6&&(g.x<a0.x||g.x>a1.x||g.y<a0.y||g.y>a1.y)){yan=true;
vec2 t0=(mix(a0,a1,step(vec2(0.),V.xy))-p)/kay;
float t=min(t0.x<0.?9.:t0.x,t0.y<0.?9.:t0.y);
bool xs=(t0.x<0.?9.:t0.x)<(t0.y<0.?9.:t0.y);
nn=xs?vec3(-sign(V.x),0.,.15):vec3(0.,-sign(V.y),.15);
cc=renk*(xs?.80:V.y>0.?.55:.9);
ao=mix(1.,.55,clamp(t,0.,1.));
rr=.9;
cm=0.;
}
  else{vec2 w=(a1-a0);
vec2 f=(g-a0);
float cw=w.x/bol,cx=mod(f.x,cw);
float ci=floor(f.x/cw);
float ce=max(1.-kut(cx,.045,cw-.045,fw),1.-kut(f.y,.05,w.y-.05,fw));
if(dk&&w.x>2.)ce=max(ce,kut(f.y,w.y-.62,w.y-.56,fw));
vec3 cr=tip>.5&&tip<1.5?vec3(.05,.055,.06):mix(vec3(.62),vec3(.16,.11,.07),step(.72,fract(to*5.1)));

   vec3 od=vec3(0.);
float ic=.0;
{vec2 oc=vec2(floor(q.x/bw),fl);
vec3 b=vec3(bw,ky,4.2);
vec3 o=vec3(g,0.),d=vec3(V.xy,max(-V.z,.05));
vec3 t3=(step(vec3(0.),d)*b-o)/d;
t3=mix(t3,vec3(9e3),lessThan(abs(d),vec3(1e-4)));
float t=min(t3.x,min(t3.y,t3.z));
vec3 h=o+d*t;
vec3 du_=.30+.42*vec3(h1(oc+to),h1(oc+to+3.),h1(oc+to+5.));
du_=mix(vec3(dot(du_,vec3(.33))),du_,.35);
if(t==t3.y)du_=d.y>0.?vec3(.62):vec3(.22,.15,.10);
if(t==t3.z){du_*=1.-.55*kut(h.x,bw*rs.x*.6+.3,bw*rs.x*.6+1.4,.05)*kut(h.y,.0,1.1+rs.y,.05);
du_=mix(du_,vec3(.5,.42,.3),kut(h.x,bw*.6,bw*.6+.8,.03)*kut(h.y,1.4,2.,.03)*step(.6,rs.y));
}float der_=h.z/4.2;
ic=mix(mix(dv2?.34:.26,dv2?.12:.08,der_),mix(.16,.035,der_),gece); // gündüz iç mekân görünür
od=du_;

    float lamb=step(dv2?.30:mix(.80,.52,gece),dv2?h1(vec2(floor(hc.x*.5),to*31.)):rs.x)*gece;
vec3 lr=mix(vec3(1.,.66,.34),vec3(.92,.92,1.),step(.78,rs.y));
if(dv2){lr=mix(vec3(1.,.83,.62),vec3(.96,.96,1.),step(.62,rs.y));
float a=t==t3.z?h.x:h.z,g1=h1(vec2(gr_,to*13.));
bool arka=t==t3.z;
vec3 dv_;
float dt2=dt;

     
     if(dt2<.5)dv_=vec3(.62,.60,.56);
else if(dt2<1.5)dv_=vec3(.55,.38,.22);
else if(dt2<2.5)dv_=vec3(.74,.77,.76);
else if(dt2<3.5)dv_=vec3(.20,.13,.09);
else if(dt2<4.5)dv_=vec3(.52,.55,.58);
else if(dt2<5.5)dv_=vec3(.60,.57,.50);
else dv_=vec3(.66,.63,.60);

     if(t==t3.y){od=d.y>0.?vec3(.72)*(1.+(dt2>2.5&&dt2<3.5?0.:3.2)*kut(mod(h.x,1.5),.55,.85,.03)*kut(mod(h.z,1.6),.25,1.35,.03)):mix(vec3(.42,.38,.33),dt2>2.5&&dt2<3.5?vec3(.20,.12,.07):vec3(.34,.34,.33),.7);
}
     else{od=dv_*(.88+.12*vn(vec2(a,h.y)*2.3));
float ry=h.y/.40,rf=fract(ry);

      if(dt2<.5){vec2 gc=vec2(floor(a/.11+h1(vec2(floor(ry),to))*3.),floor(ry));
float gr=h1(vec2(floor(a/.8),floor(ry))+to);
vec3 ur=mix(vec3(.50,.42,.30),mix(vec3(.38,.12,.09),vec3(.12,.20,.33),step(.5,gr)),.55)*(.7+.6*h1(gc));
od=mix(vec3(.30,.29,.27),ur,step(rf,.45+.35*h1(gc+3.))*step(h.y,1.95)*step(.06,rf));
if(h.y>1.95)od=dv_;
}
      else if(dt2<1.5){if(arka&&h.y>1.0&&h.y<2.1){float b=vn(vec2(a*7.,floor(ry)*9.));
od=mix(vec3(.20,.12,.06),vec3(.52,.30,.11)*(.6+.7*b),step(rf,.5+.3*b));
}if(h.y<1.0)od=vec3(.30,.18,.09)+.25*kut(h.y,.55,.9,.02);
}
      else if(dt2<2.5){if(h.y>.4&&h.y<2.2){vec2 gc=vec2(floor(a/.09),floor(ry));
od=mix(vec3(.70,.72,.72),mix(vec3(.80),vec3(.35,.50,.58),step(.72,h1(gc))),step(rf,.5));
}if(arka&&max(abs(a-bw*.5),abs(h.y-2.55))<.17&&min(abs(a-bw*.5),abs(h.y-2.55))<.055)od=vec3(.05,.95,.25)*2.;
}
      else if(dt2<3.5){od=mix(od,vec3(.36,.24,.15),step(h.y,1.1)*.8);
if(arka&&h.y>1.4&&h.y<2.2)od=mix(vec3(.13,.09,.06),vec3(.45,.33,.18)*h1(vec2(floor(a/.12),floor(ry))),step(rf,.62));
}
      else if(dt2<4.5){float m=kut(mod(a,1.5),.25,1.25,.02)*kut(h.y,.95,2.1,.02);
od=mix(od,vec3(.35,.42,.48),m);
od=mix(od,vec3(.05),kut(mod(a,1.5),.4,1.1,.03)*kut(h.y,.2,.85,.03));
}
      else if(dt2<5.5){od=mix(od,vec3(.70,.70,.68)*(.75+.25*step(.5,h1(floor(vec2(a,h.y)*vec2(3.2,2.4))))),kut(h.y,1.1,2.2,.02)*step(.25,fract(a*1.6))*step(.2,fract(h.y*2.4)));
od=mix(od,vec3(.26,.17,.10),step(h.y,.78)*kut(a,.6,2.6,.03));
}
      else{float m=kut(h.y,.75,1.75,.04);
vec3 kr=mix(vec3(.12,.12,.15),mix(vec3(.45,.10,.12),vec3(.55,.52,.46),step(.45,h1(vec2(floor(a/.14),1.)))),step(.35,h1(vec2(floor(a/.14),2.))));
od=mix(od,kr*(.7+.3*sin(a*44.)),m*step(.1,fract(a/1.8)));
}}
     lamb*=.65+.7*g1;
}float yay=exp(-length(h-vec3(bw*.5,ky*.9,2.))*.42)*2.2+.25;
ee=od*lr*lamb*yay*(dv2?.62:.85);

    float pr_=rs.y,ps=0.;
vec3 pc=mix(vec3(.72,.69,.62),vec3(.5,.47,.42),h1(oc+to*3.));
if(!dv2){float ac=.12+.5*fract(rs.x*7.);
ps=max(kut(f.x,-1.,w.x*ac*.5,fw),kut(f.x,w.x*(1.-ac*.5),99.,fw))*step(.35,pr_);
if(pr_>.86)ps=1.;
float st=step(.55,fract(rs.y*9.))*step(w.y*(1.-.75*fract(rs.x*13.)),f.y);
if(tip>.5)ps*=.35;
pc*=.82+.18*sin(f.x*46.+sin(f.x*9.)*2.);
ps=max(ps,st);
if(st>.5)pc=vec3(.66,.65,.62)*(.9+.1*step(.5,fract(f.y*16.)));
}
    cc=mix(od*ic,pc*.20,ps);
ee=mix(ee,pc*lr*lamb*.42,ps);
}
   if(dv2&&dt>6.5){float oy=fract(f.y/.09);
cc=vec3(.40,.41,.42)*(.72+.28*smoothstep(0.,.5,oy)*smoothstep(1.,.6,oy))*(.8+.2*vn(f*vec2(1.,6.)+to*9.));
ee=vec3(0.);
ce=1.;
cr=cc;
}else if(!dk&&tip<.5&&fract(rs.x*17.3)<.16){float in_=w.y*(1.-.95*fract(rs.y*5.7));
if(f.y>in_){float oy=fract(f.y/.055);
cc=vec3(.58,.57,.54)*(.75+.25*smoothstep(0.,.6,oy));
ee=vec3(0.);
ce=1.;
cr=cc;
}}float fr=pow(1.-clamp(-V.z,0.,1.),3.)*.55+.10; cc+=mix(vec3(.46,.52,.58),vec3(.30,.31,.30),smoothstep(-.1,.25,-V.y))*fr*(1.-.8*gece); // camda gök yansıması (sahte, düz)
cc=mix(cc,cr,ce);
ee*=1.-ce;
rr=mix(.05,.5,ce);
cm=1.-ce;
vec2 eg=(h2(vec2(ci,fl)+hc*3.+to)-.5)*.022;
nn=normalize(vec3(eg*cm,1.));
ao=smoothstep(-.02,.14,min(min(f.x,w.x-f.x),w.y-f.y))*.35+.65;
}
  k.c=mix(k.c,cc,du);
k.r=mix(k.r,rr,du);
k.ao=mix(1.,ao,du);
k.n=normalize(mix(k.n,nn,step(.5,du)));
k.e=ee*du;
k.cam=cm*du;
}
 float or_=clamp((a1.x-a0.x)*(a1.y-a0.y)/(bw*ky),0.,.9);
k.c=mix(k.c,mix(dv,vec3(.055,.065,.08),or_*.85),uzk);
k.r=mix(k.r,mix(.85,.35,or_),uzk);
k.cam*=1.-uzk;
k.n=normalize(mix(k.n,vec3(0.,0.,1.),uzk));
k.ao=mix(k.ao,.95,uzk);
return k;
}