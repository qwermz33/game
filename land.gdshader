shader_type spatial;
uniform int era;
varying vec3 pos;
float hash(vec3 p){
	p=fract(p*.1031);p+=dot(p,p.yzx+33.33);return fract((p.x+p.y)*p.z);
}
float noise3(vec3 p){
	vec3 f=fract(p); f=f*f*(3.-2.*f);vec3 i=floor(p);
	vec3 x=vec3(1.,0.,0.),y=x.zxy,z=x.yzx;
	return mix(mix(mix(hash(i),hash(i+x),f.x),mix(hash(i+y),hash(i+x+y),f.x),f.y),mix(mix(hash(i+z),hash(i+z+x),f.x),mix(hash(i+z+y),hash(i+z+x+y),f.x),f.y),f.z);
}
void vertex(){
	pos=VERTEX;
	VERTEX+=NORMAL*(.16*sin(pos.x*.8)*cos(pos.z*.65)+.04*sin(pos.y*3.));
}
void fragment(){
	vec3 p=normalize(pos);
	float shore=abs(p.z+.092*sin(p.x*14.)+.044*cos(p.y*18.));
	float n=.60*noise3(pos*.25)+.27*noise3(pos*1.2)+.13*noise3(pos*6.);
	vec3 grass=mix(vec3(.018,.155,.095),vec3(.39,.75,.19),n);
	if(p.x+p.y*.25<-.2 || era==2){grass=mix(vec3(.28,.067,.028),vec3(.96,.61,.18),n);}
	if(era==3){grass=mix(vec3(.039,.065,.16),vec3(.18,.37,.45),n);}
	grass=mix(grass,vec3(.87,.64,.34),1.-smoothstep(.043,.056,shore));
	float line=sin(shore*535.+TIME*2.+n*9.);
	vec3 sea=mix(vec3(.006,.126,.26),vec3(.023,.66,.68),shore*21.+.12*line);
	sea+=vec3(.48)*smoothstep(.033,.043,shore)*smoothstep(.38,.93,line);
	ALBEDO=mix(sea,grass,smoothstep(.04,.043,shore));
	ROUGHNESS=mix(.28,.89,smoothstep(.035,.044,shore));
}
