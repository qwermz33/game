shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform bool ocean;
void fragment(){
	vec2 p=UV*94.0;
	float t=TIME*.75;
	p+=.27*vec2(sin(p.y*2.1+t),cos(p.x*1.8-t));
	float f=sin(p.x*3.1+t)+sin(p.y*3.6-t)+sin((p.x+p.y)*2.8+t);
	float light=pow(clamp(1.0-abs(f)*.59,0.,1.),5.);
	float ripple=sin(p.y*15.+t*4.+sin(p.x*2.+t)*2.);
	ALBEDO=mix(vec3(.015,.33,.46),vec3(.39,.99,.96),.28+.58*light+.11*ripple);
	ALPHA=ocean ? .055+.14*light : .81;
}
