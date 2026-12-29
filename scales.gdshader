shader_type spatial;
uniform vec3 pigment : source_color;
varying vec3 local;
void vertex(){
	local = VERTEX;
	VERTEX.x *= 1.0+.022*sin(TIME*3.2+local.z*5.);
}
void fragment(){
	vec3 p=local;
	float stripe=smoothstep(.35,.68,sin(26.*p.z+sin(11.*p.x)+p.y*4.));
	float edge=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),2.);
	float flank=smoothstep(.06,.32,abs(p.x));
	float speck=1.-smoothstep(.09,.17,length(fract(p.zy*8.)-.5));
	ALBEDO=mix(pigment*.85,pigment*1.35+.08,smoothstep(-.44,.44,p.y));
	ALBEDO*=1.-.39*stripe*flank;
	EMISSION=vec3(.11,.54,.52)*(edge+.85*speck*flank)+pigment*.15;
	ROUGHNESS=.29;
	SPECULAR=.48;
}
