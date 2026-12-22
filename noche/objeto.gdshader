shader_type spatial;
render_mode unshaded, cull_disabled;
#include "res://noche/luz.gdshaderinc"
uniform sampler2D sheet : source_color, filter_nearest_mipmap, repeat_disable;
uniform bool lamp;
uniform bool fixed_plane;
uniform bool crossed;
#include "res://noche/atrezzo/atlas/recorte.gdshaderinc"
uniform int mascara;
uniform bool water;
uniform bool reward;
uniform bool bell;
uniform vec3 tint : source_color = vec3(1.);
varying float seed;

void vertex() {
 vec3 base = MODEL_MATRIX[3].xyz;
 seed = dot(base.xz, vec2(0.73, 0.51));
 vec3 right = normalize(vec3(INV_VIEW_MATRIX[0].x, 0., INV_VIEW_MATRIX[0].z));
 float bob = bell ? .45 + .075 * sin(TIME * 2.8 + seed) : (lamp ? -.035 : .035);
 world = base + right * VERTEX.x * length(MODEL_MATRIX[0].xyz)
       + vec3(0., bob + VERTEX.y * length(MODEL_MATRIX[1].xyz), 0.);
 if (fixed_plane) world = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz;
 POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(world, 1.);
}

void fragment() {
 vec4 art = mascara>0 ? textureLod(sheet, UV, 0.) : texture(sheet, UV);
 if (water ? art.a<.26 : recortar(art, mascara)) discard;
 vec3 ink = art.rgb;
 vec3 paint = luz(ink, world, CAMERA_POSITION_WORLD, false);
 paint = mix(paint, ink, mix(.24,.075,noche_cine));
 if (lamp) {
  float glass = smoothstep(.5,.92, ink.r) * smoothstep(.18,.50, ink.g);
  vec3 emission = ink * vec3(1.3,1.15,.88);
  if (crossed) emission *= COLOR.rgb * COLOR.a;
  paint = mix(paint, emission, glass);
 }
 if (water) {
  float glint = sin(floor(TIME*9.) * .84 + seed + floor(world.y*28.) + floor(UV.x*780.));
  float blue = smoothstep(.05,.4,ink.b - ink.r);
  paint = mix(paint, ink * (.93 + .25*glint) + vec3(.02,.08,.14)*max(0.,glint), blue);
 }
 if (reward) {
  paint = mix(paint, ink, .74);
  if (bell) {
   float metal = dot(ink, vec3(.48,.4,.12));
   paint = mix(ink, tint * metal * 1.28, .85) + tint * (.04+.025*sin(TIME*3.));
  }
 }
 ALBEDO = paint;
}
