shader_type spatial;
// Mantiene la base nocturna original; solo los pavimentos del Centro reciben los focos próximos.
render_mode cull_disabled, ambient_light_disabled;
#include "res://noche/luz.gdshaderinc"
uniform sampler2D sheet : source_color, filter_nearest_mipmap, repeat_enable;
uniform sampler2D grano : filter_linear_mipmap, repeat_enable;
#include "res://noche/suelos.gdshaderinc"
uniform float encharca = 1.;
uniform float humedad : hint_range(0.,1.) = .70;
// Máscara discreta del Centro; otros mapas conservan el material anterior.
uniform sampler2D mascara_charcos : filter_linear, repeat_disable;
uniform bool charcos_activos = false;
uniform vec2 origen_charcos = vec2(-64.,-101.);
uniform vec2 tam_charcos = vec2(168.,225.);
// xyz: posición mundial de la luminaria; w: intensidad actual de su sustitución local.
uniform vec4 foco_0 = vec4(0.);
uniform vec4 foco_1 = vec4(0.);
// Reflejo analítico de hasta seis luminarias visibles: no requiere SSR.
uniform vec4 reflejos[6];

void vertex() {
 world = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz;
}

float cobertura(vec4 foco) {
 return foco.w * (1. - smoothstep(2., 7.3, length(world.xz - foco.xz)));
}

void fragment() {
 vec4 tinta = COLOR * textureGrad(sheet, repartir(UV, grano), dFdx(UV), dFdy(UV));
 if (tinta.a < .5) discard;
 vec2 p = world.xz;
 float manchas = texture(grano, p * .073).r * .62 + texture(grano, p * .217 + .31).g * .38;
 float poros = texture(grano, p * 1.41).b;
 tinta.rgb *= mugre(manchas);
 float mojado_base = humedad * smoothstep(.25, .60, manchas) * (.74 + .26 * poros) * encharca;
 vec2 agua_uv = (p-origen_charcos)/tam_charcos;
 float agua = 0.;
 if (charcos_activos && all(greaterThanEqual(agua_uv,vec2(0.))) && all(lessThanEqual(agua_uv,vec2(1.)))) agua=texture(mascara_charcos,agua_uv).r;
 // Film húmedo alrededor y agua más lisa en el núcleo.
 float orilla=smoothstep(.03,.46,agua);
 float nucleo=smoothstep(.38,.84,agua);
 float mojado=mix(mojado_base,.98,orilla);
 float relevo = clamp(max(cobertura(foco_0), cobertura(foco_1)), 0., 1.);
 vec3 noche = luz(tinta.rgb, world, CAMERA_POSITION_WORLD, true);
 // Las zonas sin focos conservan íntegramente la iluminación anterior.
 vec3 brillo = vec3(0.);
 vec3 ojo = CAMERA_POSITION_WORLD;
 // Una luminaria sobre el suelo tiene su imagen virtual bajo él. La
 // intersección del rayo ojo-imagen marca la franja especular en el suelo.
 for (int i=0; i<6; i++) {
  vec4 f = reflejos[i];
  if (f.w <= .001) continue;
  vec2 tramo = f.xz - ojo.xz;
  float d = length(tramo);
  if (d < .5) continue;
  vec2 eje = tramo / d;
  float t = clamp((ojo.y-world.y) / max(.3, ojo.y+f.y-2.*world.y), 0., 1.);
  vec2 punto = ojo.xz + tramo * t;
  vec2 delta = p - punto;
  float ancho = .15 + .014 * d;
  float largo = .46 + .081 * d;
  vec2 q = vec2(dot(delta, vec2(-eje.y,eje.x))/ancho, dot(delta,eje)/largo);
  float forma = exp(-dot(q,q)*1.5);
  float velo = exp(-dot(q,q)*.36);
  // Mantener el reflejo virtual de la luminaria, más coherente sobre
  // agua lisa que sobre piedra rugosa. La multiplicación lo recorta al charco.
  float intensidad=mix((.45+.55*poros),1.52,nucleo);
  brillo += vec3(1.,.51,.19) * f.w * (forma*.76+velo*.13) * mojado * intensidad;
 }
 // Reflejo frío muy suave del cielo a ras de suelo, exclusivamente en el agua.
 float rasante=pow(1.-clamp(normalize(ojo-world).y,0.,1.),2.);
 float borde=max(0.,smoothstep(.06,.38,agua)-smoothstep(.48,.86,agua));
 vec3 cielo=vec3(.025,.037,.060)*rasante*nucleo;
 EMISSION = noche * (1. - .38 * relevo) * (1. - .11 * mojado) * (1.-.34*nucleo-.11*borde) + brillo + cielo;
 ALBEDO = tinta.rgb * mix(.83, .67, mojado) * (1.-.34*nucleo);
 ROUGHNESS = mix(mix(.94, .19, mojado),.075,nucleo);
 METALLIC = 0.;
 SPECULAR = mix(.13, .80, mojado);
 // Las mallas procedurales del suelo no traían normales. Restituir la normal en
 // espacio de cámara; un ligero relieve rompe el brillo en los adoquines.
 vec2 micro = vec2(texture(grano, p * 1.7 + .13).g, poros) - .5;
 // Normal real de las rampas y plano de calzada, con microrelieve.
 vec3 plano=normalize(cross(dFdx(world),dFdy(world)));
 if(plano.y<0.)plano=-plano;
 vec3 n=normalize(plano+vec3(micro.x*.11,0.,micro.y*.11)*(1.-.86*nucleo));
 NORMAL=normalize((VIEW_MATRIX*vec4(n,0.)).xyz);
}

void light() {
 float nl = max(dot(NORMAL, LIGHT), 0.);
 vec3 color = LIGHT_COLOR / PI;
 DIFFUSE_LIGHT += ALBEDO * color * ATTENUATION * nl * 1.3;
 // El destello especular cambia con el ángulo real de la cámara y queda
 // recortado por la misma sombra que la iluminación difusa.
 float wet = clamp((.94 - ROUGHNESS) / .75, 0., 1.);
 float fresnel = .24 + .76 * pow(1. - max(dot(NORMAL, VIEW), 0.), 3.);
 float shiny = pow(max(dot(reflect(-LIGHT, NORMAL), VIEW), 0.), mix(23., 86., wet));
 SPECULAR_LIGHT += color * ATTENUATION * nl * shiny * wet * fresnel * 4.0;
}
