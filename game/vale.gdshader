shader_type spatial;
uniform sampler2D campo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D relva : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D trilha : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D n_campo : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D n_relva : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D n_trilha : hint_normal, filter_linear_mipmap, repeat_enable;
float segment(vec2 p,vec2 a,vec2 b){
 vec2 v=b-a;
 return length(p-a-v*clamp(dot(p-a,v)/dot(v,v),0.0,1.0));
}
void fragment(){
 vec2 p=(UV-.5)*190.0;
 vec2 a=vec2(0.,35.),b=vec2(-23.,14.),c=vec2(22.,1.),d=vec2(-17.,-20.),e=vec2(0.,-43.);
 float dist=min(min(segment(p,a,b),segment(p,b,c)),min(segment(p,c,d),segment(p,d,e)));
 dist=min(dist,min(segment(p,vec2(4.,39.),vec2(44.,34.)),segment(p,vec2(44.,34.),vec2(64.,18.))));
 dist=min(dist,min(segment(p,vec2(64.,18.),vec2(54.,4.)),segment(p,vec2(54.,4.),vec2(60.,-23.))));
 float w=sin(p.x*0.34+p.y*0.18)*0.48+cos(p.y*0.51-p.x*0.14)*0.32+sin(p.x*1.4+p.y)*0.12;
 vec2 u=p/6.4;
 vec2 v=p/4.1+0.04*w;
 vec2 t=p/3.4;
 float grass=smoothstep(-0.55,0.75,w);
 float edge=texture(relva,v).g;
 float road=1.-smoothstep(0.64,1.72,dist+w*.32+edge*.48);
 vec3 base=mix(texture(campo,u).rgb,texture(relva,v).rgb,grass);
 float luma=dot(base,vec3(.26,.63,.11));
 base=mix(vec3(luma),base,.69)*vec3(.87,1.1,1.04);
 vec3 soil=texture(trilha,t).rgb*vec3(.95,.97,1.);
 ALBEDO=mix(base,soil,road);
 NORMAL_MAP=mix(mix(texture(n_campo,u).rgb,texture(n_relva,v).rgb,grass),texture(n_trilha,t).rgb,road);
 NORMAL_MAP_DEPTH=.48;
 SPECULAR=.16;
 ROUGHNESS=.91;
}
