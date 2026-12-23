shader_type sky;
float h(vec2 p) {
	vec3 v=fract(p.xyx*vec3(.1031,.103,.0973));
	v+=dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}
float noise(vec2 p) {
	vec2 i=floor(p);
	vec2 r=fract(p);
	r=r*r*(3.-2.*r);
	return mix(mix(h(i),h(i+vec2(1.,0.)),r.x),mix(h(i+vec2(0.,1.)),h(i+1.),r.x),r.y);
}
void sky() {
	float up=max(0.,EYEDIR.y);
	vec2 p=EYEDIR.xz/(up+.12)*vec2(3.2,4.5);
	float v=.53*noise(p)+.255*noise(p*2.16)+.14*noise(p*4.5)+.075*noise(p*9.02);
	vec3 high=mix(vec3(.32,.43,.48),vec3(.73,.74,.71),smoothstep(.26,.65,v));
	vec3 low=vec3(.84,.72,.53);
	vec3 base=mix(low,high,smoothstep(.04,.44,up));
	float rim=clamp(dot(EYEDIR,normalize(vec3(-.42,.74,.54))),.0,1.);
	COLOR=base*(.74+.3*v)+vec3(1.,.87,.59)*pow(rim,24.)*.84;
}
