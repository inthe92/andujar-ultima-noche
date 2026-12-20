shader_type sky;

uniform sampler2D atlas : filter_linear, repeat_enable;
uniform vec3 horizonte : source_color = vec3(.22,.26,.30);
uniform vec3 cenit : source_color = vec3(.026,.05,.106);
uniform vec3 cirros : source_color = vec3(.19,.254,.32);
uniform float estrellas : hint_range(0.,2.) = 1.32;
uniform float cobertura : hint_range(0.,1.) = .78;
uniform float viento : hint_range(0.,.025,.0001) = .002;
uniform float azimut : hint_range(-180.,180.) = -166.;
uniform float altura : hint_range(0.,85.) = 25.6;
uniform float radio : hint_range(1.,14.) = 6.2;
uniform vec3 luna : source_color = vec3(1.,.092,.036);
uniform vec3 halo_lunar : source_color = vec3(.71,.056,.028);
uniform float eclipse : hint_range(0.,1.) = .7;
uniform float corona : hint_range(0.,2.) = 1.;

void sky() {
 vec3 d = normalize(floor(EYEDIR * 540. + .5) / 540.);
 float a = radians(azimut);
 float b = radians(altura);
 vec3 pole = vec3(sin(a)*cos(b),sin(b),-cos(a)*cos(b));
 vec3 east = vec3(cos(a),0.,sin(a));
 vec3 north = cross(east,pole);
 vec2 p = vec2(dot(d,east),dot(d,north)) / sin(radians(radio));
 float r = length(d-pole) / sin(radians(radio));
 float clear_air = smoothstep(.015,.44,d.y);
 vec3 night = mix(horizonte,cenit,smoothstep(.0,.68,d.y));

 // Proyección estereográfica continua en el hemisferio superior.
 vec2 sky_uv = d.xz / (1. + max(d.y,0.));
 vec2 cell = sky_uv * 1.2;
 float stars = texture(atlas,(floor(cell*512.)+.5)/512.).b;
 vec2 flow = vec2(TIME*viento,0.);
 vec2 q = d.xz / (.24 + max(d.y,0.)) * .34;
 float cloud = texture(atlas,q+flow).r * .73 + texture(atlas,2.4*q-flow*.48).r * .27;
 float veil = smoothstep(.30,.73,cloud) * cobertura;
 float haze = exp(-1.65*max(0.,r-1.));
 night += vec3(.87,.94,1.) * stars * estrellas * clear_air;
 night += halo_lunar * corona * (.59*haze+.21*exp(-.48*r));

 if (r<1.01) {
  vec2 disk = floor(p*72.)/72.;
  float terrain = texture(atlas,vec2(.5)+disk*.48).g;
  float shadow = length(disk - vec2(.23,.18));
  float light = smoothstep(eclipse-.31,eclipse+.43,shadow);
  float relief = .32+1.23*terrain;
  float edge = smoothstep(.88,1.,r);
  vec3 umbra = vec3(.016,.01,.024) + luna * (.05+.13*terrain);
  vec3 face = mix(umbra,luna*relief,light);
  face += vec3(1.,.22,.072)*edge*(.3+.72*light);
  night = mix(face,night,smoothstep(.994,1.008,r));
 }
 vec3 mist = cirros * (.38+.8*cloud) + halo_lunar * haze * (.49+cloud*.55)*corona;
 night = mix(night,mist,veil*mix(1.,.48,1.-smoothstep(.85,1.7,r)));
 COLOR = mix(horizonte,night,smoothstep(.015,.26,d.y));
}
