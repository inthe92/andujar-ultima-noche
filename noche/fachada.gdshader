shader_type spatial;
render_mode unshaded, cull_disabled;
#include "res://noche/interiores.gdshaderinc"
#include "res://noche/apliques_misa.gdshaderinc"
#include "res://noche/relieve_fachada.gdshaderinc"

uniform sampler2D sheet : source_color, filter_nearest_mipmap, repeat_enable;
uniform sampler2D relief : filter_nearest_mipmap, repeat_enable;
uniform sampler2D surfaces : filter_nearest_mipmap, repeat_enable;
uniform sampler2D heat : filter_linear, repeat_disable;

// 0 uses the architectural atlas, 1 uses brickwork, 2 uses cut stone.
uniform int surface_kind;
uniform bool residencial=false;
uniform bool tiene_cristales = false;
uniform bool tiene_huecos = false;
uniform sampler2D mapa_huecos : filter_nearest, repeat_disable;
uniform sampler2D datos_huecos : filter_nearest, repeat_disable;
uniform sampler2D mascara_cristales : filter_linear_mipmap, repeat_disable;
uniform float interiores : hint_range(0.,1.) = .88;
uniform float reflejo_cristales : hint_range(0.,1.) = .68;
uniform vec4 luces_cristales[6];
uniform float paleta_arcade : hint_range(0.,1.) = 0.;
uniform float noche_cine : hint_range(0.,1.) = 0.;
uniform float red_tiempo=0.;
uniform float red_intensidad=0.;
float pulso_ventana(vec3 p){
 float fase=dot(floor(p*1.6),vec3(.91,.67,.73));
 float onda=.76+.13*sin(red_tiempo*.75+fase)+.09*sin(red_tiempo*1.32+fase*1.93);
 return mix(1.,onda,red_intensidad);
}
uniform float luz_interior : hint_range(0., 2.) = 0.78;
// Las láminas de los monumentos ya traen su sombra pintada: se compensa la noche.
uniform vec3 ganancia = vec3(1.0);
uniform float limestone : hint_range(0.0, 1.0) = 0.0;
// Metros que mide la lámina repetida de sillares o caliza; 0 deja el grano de siempre.
uniform float obra = 0.0;
varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 dp_x = dFdx(world);
	vec3 dp_y = dFdy(world);
	vec2 uv_x = dFdx(UV);
	vec2 uv_y = dFdy(UV);
	vec3 eye_ray = CAMERA_POSITION_WORLD - world;
	vec3 face = normalize(cross(dp_x, dp_y));
	face = dot(face, eye_ray) < 0.0 ? -face : face;
	vec3 across = normalize(cross(vec3(0.0, 1.0, 0.0), face));
	float uv_direction = sign(uv_x.x * uv_y.y - uv_x.y * uv_y.x);
	vec3 tangent = normalize((dp_x * uv_y.y - dp_y * uv_x.y) * uv_direction);
	vec3 down = normalize((dp_y * uv_x.x - dp_x * uv_y.x) * uv_direction);

	vec2 muestra=UV;
	bool sin_toldo=false;
	if (residencial && noche_cine>0.5) {
		// Retirar exclusivamente el toldo pintado del atlas. La lona real
		// reutiliza la textura original en su malla proyectada.
		vec2 px=UV*vec2(1536.,1024.);
		vec2 q=mod(px,vec2(384.,512.));
		float bloque=floor(px.x/384.)+4.*floor(px.y/512.);
		bool verde=bloque==2. && q.x>33. && q.x<352. && ((q.y>14. && q.y<42.) || (q.y>128. && q.y<156.) || (q.y>242. && q.y<270.));
		bool azul=bloque==3. && q.x>13. && q.x<373. && q.y>366. && q.y<418.;
		bool rojo=bloque==7. && q.x>13. && q.x<376. && q.y>332. && q.y<397.;
		if (verde || azul || rojo) {
			sin_toldo=true;
			vec2 origen=floor(px/vec2(384.,512.))*vec2(384.,512.);
			vec2 base=verde?vec2(6.,49.):(azul?vec2(5.,327.):vec2(5.,302.));
			muestra=(origen+base+mod(q,vec2(15.,29.)))/vec2(1536.,1024.);
		}
	}
	bool sin_barandilla=false; bool vidrio_repuesto=false;
	if (residencial && noche_cine>0.5 && !sin_toldo) muestra=quitar_relieve(UV,sin_barandilla,vidrio_repuesto);
	vec4 ink = surface_kind == 2 || obra > 0.0 ? vec4(1.0) : texture(sheet, muestra);
	vec4 surface = surface_kind == 0 ? texture(relief, muestra) : vec4(0.5, 0.5, 1.0, 1.0);
	if (sin_barandilla)surface=vec4(.5,.5,.92,1.);
	if (sin_toldo) {
		ink.rgb=mix(ink.rgb,vec3(.36,.29,.23),.83);
		surface=vec4(.5,.5,.9,1.);
	}
	vec2 metres = vec2(dot(world, across), -world.y);
	vec4 grains = texture(surfaces, metres * 0.39 + vec2(dot(world, face) * 0.12, 0.27));
	vec4 weather = texture(surfaces, metres * vec2(0.103, 0.199) + vec2(0.39, 0.17));
	if (ink.a < 0.50) {
		discard;
	}

	float stone = limestone;
	float clay = smoothstep(0.14, 0.53, ink.r - ink.g) * smoothstep(0.42, 0.62, ink.r);
	float mineral = mix(mix(grains.r, grains.g, clay), mix(grains.r, grains.b, 0.46), stone);
	float recess = 1.0 - surface.a;
	float ground_damp = (1.0 - smoothstep(0.1, 1.15, world.y)) * (0.34 + 0.54 * weather.r);
	float streak = smoothstep(0.27, 0.68, weather.a);
	float weathering = (0.72 + mineral * 0.51) * (0.74 + 0.53 * weather.r);
	weathering *= 1.0 - ground_damp * 0.48 - streak * 0.18;
	vec3 albedo = ink.rgb * COLOR.rgb * mix(0.87 + grains.a * 0.27, weathering, surface.a);
	albedo *= ganancia;
	if (obra > 0.0) {
		vec2 trozo = vec2(metres.x, -world.y) / obra;
		if (abs(face.y) > 0.7) {
			trozo = world.xz / obra;
		} else {
			// En molduras y pilastras estrechas cada pieza ocupa el ancho entero, sin cortes a medias.
			float canto = length(vec2(dp_x.y, dp_y.y)) / max(length(vec2(uv_x.y, uv_y.y)), 1e-6);
			float frente = length(vec2(dot(dp_x, across), dot(dp_y, across))) / max(length(vec2(uv_x.x, uv_y.x)), 1e-6);
			if (surface_kind == 2 && canto < 0.75) trozo.y = UV.y * 0.25;
			if (surface_kind == 2 && frente < 0.75) trozo.x = UV.x * 0.5 + 0.25 * mod(floor(trozo.y * 4.0), 2.0);
			else if (surface_kind == 1 || frente >= 0.75) {
				// Cada hilada se corre un número entero de piezas: el dibujo no se repite en columnas.
				vec2 reja = surface_kind == 1 ? vec2(3.0, 6.0) : vec2(2.0, 4.0);
				trozo.x += floor(fract(sin(floor(trozo.y * reja.y) * 12.99) * 4375.5) * reja.x) / reja.x;
			}
		}
		vec2 sx = dp_x.y == 0.0 && dp_y.y == 0.0 ? dFdx(world.xz) : dFdx(vec2(metres.x, world.y));
		vec2 sy = dp_x.y == 0.0 && dp_y.y == 0.0 ? dFdy(world.xz) : dFdy(vec2(metres.x, world.y));
		albedo = textureGrad(sheet, trozo, sx / obra, sy / obra).rgb;
		albedo *= mix(vec3(1.0), COLOR.rgb / max(dot(COLOR.rgb, vec3(0.333)), 0.05), 0.55) * ganancia;
		albedo *= (0.80 + 0.36 * weather.r) * (1.0 - 0.20 * streak);
		albedo *= mix(vec3(1.0), vec3(0.62, 0.74, 0.50), min(1.0, ground_damp * 1.15));
	} else if (surface_kind == 1) {
		// Mortar grooves and chipped edges come from the full-size tile, with
		// the former atlas contributing only its base palette.
		float masonry = mix(grains.g, grains.b, stone);
		albedo = COLOR.rgb * mix(mix(vec3(0.24, 0.12, 0.075), vec3(0.26, 0.24, 0.215), stone), mix(vec3(1.0, 0.81, 0.64), vec3(0.94, 0.92, 0.86), stone), masonry);
		albedo *= (0.68 + 0.61 * weather.r) * (0.98 - 0.26 * ground_damp);
	} else if (surface_kind == 2) {
		float edge = smoothstep(0.0, 0.29, UV.y) * (1.0 - smoothstep(0.76, 1.0, UV.y));
		albedo *= 0.61 + 0.39 * edge;
		albedo += vec3(0.14, 0.10, 0.06) * (1.0 - smoothstep(0.0, 0.17, UV.y)) * (0.38 + mineral);
	}

	albedo=mix(albedo,vec3(dot(albedo,vec3(.2126,.7152,.0722))),paleta_arcade*.14);
	vec2 profile = (surface.rg - vec2(0.5)) * 2.0;
	vec3 normal = surface_kind == 0 ? normalize(face + tangent * profile.x + down * profile.y) : face;
	float lunar = 0.64 + 0.47 * max(0.0, dot(normal, normalize(vec3(0.54, 0.58, -0.61))));
	float bevel = 0.75 + 0.25 * dot(normal, face);
	vec2 glow = texture(heat, (world.xz + vec2(60.5, 256.5)) / 768.0).rg;
	float flicker = 0.91 + 0.079 * sin(TIME * 9.0 + glow.y * 12.0) + 0.039 * cos(TIME * 21.0 + world.x * 0.72);
	flicker=mix(flicker,1.,smoothstep(.98,1.,glow.y));
	float fire = glow.x * flicker * max(0.26, 1.0 - max(0.0, world.y - 3.0) * 0.103);
	fire*=mix(1.,.86,paleta_arcade);
	float fire_response = 0.63 + 0.37 * max(0.0, dot(normal, normalize(face - vec3(0.0, 1.15, 0.0))));
	float near_fill = (1.0 - smoothstep(0.9, 14.0, length(eye_ray))) * mix(0.31,0.09,noche_cine);
	vec3 moon = albedo * (mix(vec3(0.30,0.39,0.55),vec3(0.33,0.40,0.50),noche_cine) * lunar + vec3(0.7, 0.79, 0.88) * near_fill);
	// Arcade: las fachadas se leen de noche, sin pasar de la luz de los enemigos.
	moon*=mix(1.,1.7,paleta_arcade);
	vec3 ember = (albedo * 0.92 + vec3(0.025, 0.016, 0.012)) * mix(vec3(1.0, 0.45, 0.22),vec3(1.13,0.19,0.15),paleta_arcade*.30) * fire * fire_response;
	float reflection = pow(max(0.0, dot(normal, normalize(eye_ray))), 4.0);
	vec3 glass = (vec3(0.26, 0.105, 0.052) * fire * reflection
		+ vec3(0.014, 0.021, 0.032) * (1.0 - reflection * 0.7)) * recess;
	ALBEDO = (((moon + ember) * bevel + glass) * surface.b + vec3(0.006, 0.009, 0.018))*mix(vec3(1.),vec3(.90,.94,1.06),paleta_arcade);

 // Identificación por hueco a resolución original del atlas. La tabla
 // conserva sus límites exactos aunque una ventana tenga varios cuarterones.

 if (tiene_huecos && interiores>.001 && abs(face.y)<.2 && length(eye_ray)<27. && !sin_toldo && (!sin_barandilla || vidrio_repuesto)) {
  int id=int(round(texture(mapa_huecos,UV).r*255.));
  if(id==0 && vidrio_repuesto)id=int(round(texture(mapa_huecos,muestra).r*255.));
  if(id>0){
   vec3 a=round(texelFetch(datos_huecos,ivec2(id,0),0).rgb*255.);
   vec3 b=round(texelFetch(datos_huecos,ivec2(id,1),0).rgb*255.);
   vec3 c=round(texelFetch(datos_huecos,ivec2(id,2),0).rgb*255.);
   float fuerza=texelFetch(datos_huecos,ivec2(id,3),0).r;
   vec2 mn=vec2(a.x*256.+a.y,b.y*256.+b.z);
   vec2 mx=vec2(a.z*256.+b.x,c.x*256.+c.y);
   vec2 size=vec2(textureSize(mapa_huecos,0));
   // Trabajar en texeles, no UV normalizadas: el determinante UV de
   // un cristal a centímetros de la cámara puede ser menor de 1e-8.
   // Limitarlo a ese valor encogía la habitación de forma distinta en
   // cada píxel, curvando muebles y juntas del suelo.
   vec2 px_dx=uv_x*size, px_dy=uv_y*size;
   float det_px=px_dx.x*px_dy.y-px_dx.y*px_dy.x;
   float det_safe=max(abs(det_px),1e-12);
   vec3 por_x=(dp_x*px_dy.y-dp_y*px_dx.y)*sign(det_px)/det_safe;
   vec3 por_y=(dp_y*px_dx.x-dp_x*px_dy.x)*sign(det_px)/det_safe;
   vec2 extension=max(mx-mn,vec2(1.));
   float ancho=max(.01,length(por_x)*extension.x);
   float altura=max(.01,length(por_y)*extension.y);
   vec2 local=(UV*size-mn)/extension;
   // Una sola cámara virtual por plano. El pequeño retroceso evita
   // exagerar el paralaje a centímetros del vidrio sin deformar la sala.
   float frente=max(0.,dot(eye_ray,face));
   float extra=max(0.,1.15-frente);
   extra*=smoothstep(0.,.28,extra);
   vec3 v=normalize(eye_ray);
   vec3 v_interior=normalize(eye_ray+face*extra);
   vec3 r=normalize(vec3(dot(-v_interior,tangent),dot(-v_interior,-down),dot(v_interior,face)));
   float tipo=c.z;
   float distancia=length(eye_ray);
   float mezcla=fuerza*interiores*smoothstep(.04,.32,dot(v,face))*(1.-smoothstep(19.,27.,distancia));
   if(tipo==6.){
    // Contraventana cerrada: sombra de retranqueo, no una falsa transparencia.
    vec2 shift=local+r.xy*.045/max(.18,r.z);
    float marco=smoothstep(.0,.10,min(min(shift.x,1.-shift.x),min(shift.y,1.-shift.y)));
    ALBEDO*=mix(1.,.48+.38*marco,mezcla);
   }else{
    float fondo=tipo==1.?4.15:tipo==2.?5.:tipo==3.?2.7:tipo==4.?3.6:tipo==7.?.85:1.55;
    // Reconstruir el origen de la estancia ANTES de limitar el rayo.
    // La semilla y las dimensiones no deben variar entre cuarterones.
    vec3 origen=world-por_x*(UV.x*size.x-mn.x)-por_y*(UV.y*size.y-mx.y);
    vec3 o=vec3(clamp(local.x,.0002,.9998)*ancho,clamp(1.-local.y,.0002,.9998)*altura,.003);
    if(tipo==1. || tipo==2.){
     // El cristal es una abertura, no toda la habitación. El suelo
     // queda bajo el alféizar y hay margen real para las sillas laterales.
     float margen=max(.42,(3.3-ancho)*.5);
     float alfeizar=clamp(origen.y,.06,1.15);
     o.x+=margen;
     o.y+=alfeizar;
     ancho+=2.*margen;
     altura=max(2.65,altura+alfeizar+.30);
    }else if(tipo==3. || tipo==4.){
     float alfeizar=altura>1.8?.08:.72;
     o.x+=.34;
     o.y+=alfeizar;
     ancho+=.68;
     altura=max(2.65,altura+alfeizar+.32);
    }
    float semilla=hash_interior(floor(origen.xz+.5)+vec2(floor(origen.y+.5)*7.1,float(id)*3.));
    vec3 cuarto;
    if(tipo==1. || tipo==2.)cuarto=habitacion_virtual(o,r,vec3(ancho,altura,fondo),tipo==2.?7.:1.,semilla,surfaces);
    else cuarto=estancia_urbana(o,r,vec3(ancho,altura,fondo),tipo,semilla,surfaces);
    if(tipo==3. && semilla>.61){
     // Luz ambiente dentro de la estancia, no pegada al plano del cristal.
     // Su intensidad se modula por la superficie que ha alcanzado el rayo.
     cuarto+=vec3(.39,.17,.055)*(.38+clamp(length(cuarto)*2.0,0.,.62));
    }
    if(tipo==4. && semilla>.76)cuarto+=vec3(.11,.14,.15)*(.38+clamp(length(cuarto)*2.,0.,.62));
    // Las cortinas y las vidrieras conservan parte de su dibujo original.
    float tejido=tipo==7.?.49:tipo==3.?.92:tipo==5.?.82:1.;
    ALBEDO=mix(ALBEDO,cuarto*.92*pulso_ventana(origen)+ALBEDO*.10,mezcla*tejido);
   }
  }
 }

	// Vidrio dieléctrico: máscara pintada por paño, reflexión aproximada
	// del cielo y de las luminarias reales (sin un segundo render de la ciudad).
	if (tiene_cristales && reflejo_cristales > .001 && surface_kind == 0 && (!sin_barandilla || vidrio_repuesto)) {
		float pane_mask = texture(mascara_cristales, vidrio_repuesto?muestra:UV).r;
		if (pane_mask > .015) {
			vec3 v = normalize(eye_ray);
			float fresnel = .42 + .58 * pow(1.0-max(0.0,dot(face,v)),3.0);
			vec3 r = reflect(-v, face);
			float suciedad = mix(.48,.92,weather.r)*mix(.77,1.0,grains.g);
			float cielo = smoothstep(-.18,.43,r.y);
			float perfil_cielo = smoothstep(.015,.16,r.y + .045*sin(atan(r.x,r.z)*8.0));
			vec3 brillo = mix(vec3(.024,.033,.052),vec3(.125,.175,.260),cielo) * mix(.66,1.0,perfil_cielo);
			// Color difuso de las lámparas y del fuego en la calle reflejada.
			float calor = texture(heat,(world.xz+r.xz*4.5+vec2(60.5,256.5))/768.0).r;
			brillo += vec3(.38,.17,.052)*calor*(.5+.5*(1.-cielo));
			for (int i=0;i<6;i++) {
				vec4 f = luces_cristales[i];
				if (f.w<=.001) continue;
				vec3 d = f.xyz-world;
				float len = length(d);
				if (len<.2 || len>22. || dot(d,face)<0.) continue;
				float alineacion=max(0.,dot(r,d/len));
				float punto=pow(alineacion,40.0)+.23*pow(alineacion,9.);
				brillo+=vec3(1.20,.55,.18)*punto*f.w*(1.-smoothstep(8.,22.,len));
			}
			float factor=pane_mask*suciedad*reflejo_cristales*fresnel*(1.-smoothstep(32.,50.,length(eye_ray)));
			ALBEDO=ALBEDO*(1.-.17*factor)+brillo*factor;
		}
	}

	// Iluminación pintada sólo como LOD lejano; evitar líneas naranjas
 // en los bordes de los cuarterones al activar las habitaciones cercanas.
 float luz_plana=tiene_huecos?1.-smoothstep(.0,.35,interiores)*(1.-smoothstep(19.,27.,length(eye_ray))):1.;
 // Coordenadas de balcones dentro de las ocho fachadas del Centro.
	if (residencial && abs(face.y)<.2 && (!sin_barandilla || vidrio_repuesto)) {
		vec2 atlas=muestra*vec2(480.,320.);
		float block=floor(atlas.x/120.)+4.*floor(atlas.y/160.);
		vec2 q=mod(atlas,vec2(120.,160.));
		vec2 win=(q-vec2(8.,3.))/vec2(34.5,35.);
		if (block==0.) win=(q-vec2(8.,7.))/vec2(35.,42.);
		if (block==1.) win=(q-vec2(8.,3.))/vec2(35.,35.);
		if (block==6.) win=(q-vec2(2.,11.))/vec2(39.,40.);
		vec2 pane=fract(win);
		float seed=fract(sin(dot(floor(win),vec2(19.2,33.7))+block*3.1+floor(dot(world,face)+.5))*459.87);
		float light=smoothstep(.58,.85,seed)*(1.-smoothstep(.23,.48,ink.g));
		float frame=step(.164,abs(pane.x-.5))+step(.215,abs(pane.y-.46));
		if (win.y>=0. && win.y<(block==0.?2.:3.) && block!=5. && block!=7. && frame<.5) {
			float mullion=smoothstep(.014,.032,abs(pane.x-.5)) * smoothstep(.015,.04,abs(pane.y-.43));
			ALBEDO+=vec3(1.65,.61,.16)*luz_interior*light*pulso_ventana(vec3(floor(win),seed*13.+block))*mullion*(.58+ink.g*2.)*luz_plana;
		}
        // El mirador tiene dos plantas altas y ventanas de anchuras distintas;
        // emplear las máscaras de cada cristal evita iluminación fuera del marco.
        if(block==7. && tiene_cristales && q.y<91.5){
            float pane_mask=texture(mascara_cristales,muestra).r;
            float fila=q.y<49.?0.:1.;
            float grupo=q.x<32.?0.:(q.x>88.?2.:1.);
            float v=fract(sin(dot(vec2(grupo,fila),vec2(19.2,33.7))+floor(dot(world,face)+.5)*.8)*459.87);
            float encendido=smoothstep(.43,.75,v);
            ALBEDO+=vec3(1.55,.61,.17)*pane_mask*encendido*luz_interior*pulso_ventana(vec3(grupo,fila,v*13.+block))*luz_plana;
        }
	}

 ALBEDO+=albedo*luz_apliques_misa(world,face)*.68;
}
