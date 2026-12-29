shader_type sky;
uniform float day=1.0;
uniform float angle=0.0;
void sky(){
	vec3 d=EYEDIR;
	float h=max(0.,d.y);
	vec3 dusk=mix(vec3(.115,.055,.23),vec3(.009,.009,.05),sqrt(h));
	vec3 noon=mix(vec3(.8,.92,1.),vec3(.06,.32,.78),sqrt(h));
	vec3 col=mix(dusk,noon,day);
	vec3 p=d*205.;
	float spark=fract(sin(dot(floor(p),vec3(31.3,17.4,71.8)))*43758.);
	col+=(1.-day)*step(.981,spark)*(1.-smoothstep(.04,.22,length(fract(p)-.5)));
	vec3 sun=normalize(vec3(.52,sin(angle),-cos(angle)));
	float glow=max(0.,dot(sun,d));
	col+=vec3(1.,.51,.18)*(pow(glow,20.)*.45+smoothstep(.997,.998,glow));
	vec3 moon=normalize(vec3(.26,.145,-1.));
	float dist=distance(moon,d);
	vec3 disc=mix(vec3(.13,.065,.29),vec3(.96,.52,.7),smoothstep(.0,.24,d.x-moon.x+.14));
	disc+=.07*sin(133.*d.y+29.*d.x+sin(49.*d.y));
	col=mix(col,disc,1.-smoothstep(.091,.094,dist));
	float ring=length(vec2(d.x-moon.x,(d.y-moon.y-.21*(d.x-moon.x))*5.));
	if(d.y<moon.y+.21*(d.x-moon.x)||dist>.093){col+=vec3(.72,.53,.26)*smoothstep(.106,.117,ring)*(1.-smoothstep(.151,.156,ring));}
	COLOR=col;
}
