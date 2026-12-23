shader_type spatial;
uniform vec3 dye : source_color;
varying vec3 coord;
float cell(vec3 p) { return fract(sin(dot(floor(p),vec3(11.13,71.313,17.92))) * 42314.23); }
void vertex(){coord=VERTEX;}
void fragment(){
 vec3 p=coord*vec3(34.,58.,37.);
 float mask=.59*cell(p*.33)+.29*cell(p*.76)+.12*cell(p);
 vec3 c=mix(vec3(.019,.024,.016),dye*.62,step(.32,mask));
 c=mix(c,dye,step(.52,mask));
 c=mix(c,dye*1.65,step(.68,mask));
 ALBEDO=c*(.83+.28*cell(p*7.));
 ROUGHNESS=.77;
}
