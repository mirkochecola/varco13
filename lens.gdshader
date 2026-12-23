shader_type canvas_item;
render_mode unshaded;
uniform sampler2D screen : hint_screen_texture, filter_linear, repeat_disable;
uniform float dazzle = 0.;
uniform float hurt = 0.;
uniform float strength = 1.;
uniform float night = 0.;
uniform float tick = 0.;
float hash(vec2 p) {return fract(52.982 * fract(dot(p,vec2(.06711056,.00583715))));}
void fragment(){
 vec2 uv=SCREEN_UV, p=uv*2.-1.;
 float r=dot(p,p);
 vec2 q=.5+.5*p*(1.+strength*(.078*r-.095));
 vec2 f=p*(.00085+.00076*r)*strength;
 vec3 c=vec3(texture(screen,q+f).r,texture(screen,q).g,texture(screen,q-f).b);
 float l=dot(c,vec3(.22,.69,.09));
 c=mix(vec3(l),c,.82);
 c=pow(max(c,vec3(.0)),vec3(.94,.945,.95))*vec3(.988,1.015,1.025);
 c=(c-.17)*1.074+.176;
 c+=vec3(.002,.011,.014)*(1.-l);
 c*=1.-(.10+.068*strength)*r-.16*smoothstep(1.34,2.,r);
 c+=vec3(.48,.015,.006)*hurt*(r*.54+.24);
 c=mix(c,vec3(.022,.035,.041),night);
 c+=(hash(FRAGCOORD.xy+vec2(floor(tick*32.),8.))-.5)*(.027+.024*strength);
 COLOR=vec4(mix(c,vec3(.99,.98,.89),dazzle),1.);
}
