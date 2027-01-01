shader_type spatial;
render_mode cull_disabled,depth_prepass_alpha,diffuse_burley;
uniform sampler2D t:source_color,filter_linear_mipmap_anisotropic;
varying vec3 r;
void vertex(){vec3 o=MODEL_MATRIX[3].xyz;float f=fract(sin(dot(o.xz,vec2(12.98,78.2)))*43758.5)*6.;VERTEX.x+=.012*VERTEX.y*VERTEX.y*.12*sin(TIME*1.1+f);VERTEX+=NORMAL*.025*sin(TIME*3.1+VERTEX.x*3.+VERTEX.y*2.3+f);r=INSTANCE_CUSTOM.rgb;NORMAL=normalize(mix(NORMAL,normalize(VERTEX-vec3(0.,4.2,0.)),.75));}
void fragment(){vec4 c=texture(t,UV);ALBEDO=c.rgb*1.3*mix(vec3(1.),r,.8);ALPHA=c.a;ALPHA_SCISSOR_THRESHOLD=.38;{float u=length(VERTEX);float g=fract(52.98*fract(dot(FRAGCOORD.xy,vec2(.0671,.00584))));if(u<2.6&&g>smoothstep(.9,2.6,u))discard;}ROUGHNESS=.75;SPECULAR=.25;BACKLIGHT=c.rgb*vec3(.55,.65,.25);if(!FRONT_FACING)NORMAL=-NORMAL;}
