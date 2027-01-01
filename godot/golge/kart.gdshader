shader_type spatial;
render_mode cull_disabled,depth_prepass_alpha;
uniform sampler2D t:source_color,filter_linear_mipmap;uniform float boy=10.;uniform float alt=1.2;varying flat float yon;varying vec3 r;
void vertex(){vec3 o=MODEL_MATRIX[3].xyz;float s=length(MODEL_MATRIX[0].xyz);vec2 d=normalize(CAMERA_POSITION_WORLD.xz-o.xz);vec3 q=vec3(d.y,0.,-d.x);vec3 w=o+q*VERTEX.x*boy*s+vec3(0.,(VERTEX.y+.5)*boy*s-alt*s,0.);POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(w,1.);NORMAL=normalize(vec3(d.x,.45,d.y));yon=floor(fract(o.x*.137+o.z*.071)*4.);r=INSTANCE_CUSTOM.rgb;VERTEX=(inverse(MODEL_MATRIX)*vec4(w,1.)).xyz;}
void fragment(){vec4 c=texture(t,vec2((UV.x+yon)*.25,UV.y*.5));vec3 a=pow(c.rgb,vec3(1.75))*.50*mix(vec3(1.),r,.8);a=mix(vec3(dot(a,vec3(.33))),a,.78);ALBEDO=a*mix(1.12,.42,smoothstep(.15,.85,UV.y));ALPHA=c.a;ALPHA_SCISSOR_THRESHOLD=.45;ROUGHNESS=.9;SPECULAR=.1;BACKLIGHT=a*.3;if(!FRONT_FACING)NORMAL=-NORMAL;}
