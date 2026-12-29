shader_type spatial;
varying vec3 tint;
varying float fade;
void vertex(){
	vec3 pos=MODEL_MATRIX[3].xyz;
	float r=length(pos.xz);
	fade=smoothstep(1.7,3.8,r);
	if(pos.y > -2. && dot(pos.xz,CAMERA_POSITION_WORLD.xz)>0.){
		float d=length(pos.xz-normalize(CAMERA_POSITION_WORLD.xz+vec2(.0001))*dot(pos.xz,normalize(CAMERA_POSITION_WORLD.xz+vec2(.0001))));
		fade*=max(smoothstep(.7,2.4,d),smoothstep(8.,11.,r));
	}
	VERTEX.y=(VERTEX.y+.5)*fade-.5;
	VERTEX.x+=.048*sin(TIME*1.7+pos.x*2.)*(VERTEX.y+.5);
	tint=COLOR.rgb;
}
void fragment(){
	ALBEDO=tint;
	ROUGHNESS=.88;
}
