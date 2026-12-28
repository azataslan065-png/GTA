float kum(float z){return smoothstep(-50.,70.,z)*(1.-smoothstep(536.,554.,z));}
float kiyix(float z){return 976.5+kum(z)*(44.+7.*sin(z*.013+1.)+4.*sin(z*.041));}
float dip(vec2 p){float k=kum(p.y),d=p.x-kiyix(p.y);return mix(5.5+max(0.,d)*.04,d*.085+max(0.,d-20.)*.08,k);}
