shader_type sky;
uniform sampler2D clouds : filter_linear_mipmap, repeat_enable;
void sky(){
 vec2 uv=SKY_COORDS;
 uv.y=min(uv.y,0.495);
 vec3 radiance=max(textureLod(clouds,uv,0.0).rgb,vec3(0.0));
 float peak=max(max(radiance.r,radiance.g),radiance.b);
 vec3 daylight=radiance*(1.44/(1.0+peak*0.88));
 COLOR=mix(vec3(0.56,0.67,0.78),daylight,smoothstep(-0.025,0.18,EYEDIR.y));
}
