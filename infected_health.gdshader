shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, shadows_disabled;
uniform float ratio = 1.0;
uniform vec3 blood : source_color = vec3(1.,.04,.006);
void vertex() {
    MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}
void fragment() {
    vec2 uv=UV;
    vec3 fill=uv.x<ratio?blood:vec3(.051,.031,.023);
    fill *= 1.-.39*uv.y;
    if(fract(uv.x*10.)<.012) fill=vec3(.05);
    if(uv.x<.006 || uv.x>.994 || uv.y<.13 || uv.y>.87) fill=vec3(.01);
    ALBEDO=fill;
}
