shader_type spatial;
render_mode cull_disabled;
// Bez yelken: yüzey yönü ekrandan hesaplanır (modelin arka yüzü gündüz simsiyah kalıyordu), ışık kumaştan geçer
uniform sampler2D t:source_color,filter_linear_mipmap_anisotropic;
void fragment(){vec4 c=texture(t,UV);if(c.a<.5)discard;vec3 n=cross(dFdx(VERTEX),dFdy(VERTEX));n=length(n)>1e-12?normalize(n):vec3(0.,0.,1.);NORMAL=dot(n,VIEW)<0.?-n:n;
	ALBEDO=mix(c.rgb,vec3(.62,.58,.50),.35);BACKLIGHT=vec3(.42,.38,.32);ROUGHNESS=.95;METALLIC=0.;SPECULAR=.15;AO=1.;}
