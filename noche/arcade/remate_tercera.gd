extends RefCounted
# Capa cinematográfica. La baja y sus recompensas se resuelven una vez,
# luego Arena congela su simulación y este reloj visual entrega la toma.
const DURACION=preload("res://noche/arcade/brutal_acciones.gd").DURACION_REMATE
const CONTACTO=preload("res://noche/arcade/brutal_acciones.gd").CONTACTO_PUNO/DURACION
const ROOT="res://noche/arcade/recursos_propios/remate_protagonista/"
const CELL=Vector2(256,288)
const PIVOTE=Vector2(108,278)
const PIXEL=1.86/250.
const HUMANOIDES=["romero","romera","cofrade","cofrade_maza","nazareno_fuego","tamborilero_animas","mayordomo_caos","herrero_yunque","puntero_cruz","borracha_infernal"]
var heroe:Sprite3D
var normal:Texture2D
var golpe:Texture2D
var ultimo_seq:=0
var en_curso:=false
var origen:=Vector3.ZERO
var victima:=Vector3.ZERO
var frente:=Vector3.FORWARD
var camara:=Vector3.ZERO
var foco:=Vector3.ZERO
var lado:=1.
var base:Transform3D
var fov_base:=68.
var fotograma:=-1
var vista_normal:=-1
var direccion_fija:=Vector2.ZERO
var hp_previo:=0.
var armadura_previa:=0.
var victima_id:=-1

func activo()->bool:return en_curso

func cancelar(g,restaurar=true):
 if en_curso and restaurar and is_instance_valid(g.camera):
  g.camera.global_transform=base
  g.camera.fov=fov_base
 en_curso=false;fotograma=-1;vista_normal=-1;victima_id=-1
 if is_instance_valid(heroe):heroe.hide()

# La segunda pulsación real Q/B omite la toma y su animación FPP,
# sin repetir daño ni recompensa ni inmovilizar al jugador.
func omitir(g):
 if g.arcade_mode and g.sim!=null and g.sim.players.has(1):
  g.sim.players[1].arcade_remate_fx=0.
 cancelar(g)

func nuevo_evento(p:Dictionary)->bool:
 var event:Dictionary=p.get("arcade_remate_evento",{})
 var seq=int(event.get("seq",0))
 return seq>0 and seq!=ultimo_seq

func reiniciar(g):
 cancelar(g)
 ultimo_seq=0

func disponible(g)->bool:
 return g.arcade_mode and not OS.has_feature("web") and not OS.has_feature("mobile") and not g.touch and not g.net and not g.automatic and not g.map and g.state=="play" and g.hp>0 and g.sim!=null and not g.sim.visita_iglesia and not g.sim.arcade.iglesia

# Revisar primero un plano lateral con espacio libre. Si hay pared, un coche
# o una esquina que tape al jugador/la víctima, probar el otro lado o FPP.
# Los sprites de hoguera no tienen collider de la anchura de las llamas.
# Una llama entre cámara y actor taparía la secuencia aunque el raycast fuese
# válido. Rechazar también puntos junto a la hoguera, nunca ocultar el fuego.
func sin_hoguera(nivel,desde:Vector3,hasta:Vector3)->bool:
 var lista=nivel.get("fires")
 if not lista is Array:return true
 var a=Vector2(desde.x,desde.z);var b=Vector2(hasta.x,hasta.z)
 for fuego in lista:
  var origen:Vector3=fuego[0]
  var radio=maxf(.55,float(fuego[1])*.64+.28)
  var p=Vector2(origen.x,origen.z)
  if p.distance_to(Geometry2D.get_closest_point_to_segment(p,a,b))<radio:return false
 return true

func encuadre(nivel,at:Vector3,target:Vector3,eye:Vector3)->Dictionary:
 var dir=target-at;dir.y=0.
 if dir.length_squared()<.22*.22 or dir.length()>2.4 or absf(target.y-at.y)>.38:return {}
 dir=dir.normalized()
 var lateral=dir.cross(Vector3.UP)
 var center=(at+target)*.5+Vector3.UP*.94
 for distancia in [2.85,3.15,2.55]:
  for sign_ in [1.,-1.]:
   var punto=center+lateral*distancia*sign_-dir*.48+Vector3.UP*.62
   if nivel.blocked(punto,.18):continue
   if not nivel.visible(eye,punto):continue
   if not sin_hoguera(nivel,punto,at) or not sin_hoguera(nivel,punto,target):continue
   if not nivel.visible(punto,at+Vector3.UP*.20) or not nivel.visible(punto,at+Vector3.UP*1.63):continue
   if not nivel.visible(punto,target+Vector3.UP*.3) or not nivel.visible(punto,target+Vector3.UP*1.35):continue
   return {"p":punto,"foco":center,"lado":sign_,"frente":dir}
 return {}

func preparar_arte(g)->bool:
 if not normal:normal=load(ROOT+"ocho_direcciones.png") as Texture2D
 if not golpe:golpe=load(ROOT+"golpe.png") as Texture2D
 if not normal or not golpe:return false
 if not is_instance_valid(heroe):
  heroe=Sprite3D.new()
  heroe.name="ProtagonistaRemateArcade"
  heroe.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y
  heroe.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
  heroe.alpha_scissor_threshold=.4
  heroe.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
  heroe.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  heroe.region_enabled=true
  heroe.pixel_size=PIXEL
  heroe.hide()
  g.add_child(heroe)
 return true

func iniciar(g,event:Dictionary)->bool:
 if not disponible(g) or not HUMANOIDES.has(event.get("alias","")) or event.get("jefe",false) or float(event.get("flota",0.))>.22:return false
 if not g.sim.arcade.demonios.manifest.has(event.alias):return false
 var at:Vector3=event.origen
 var target:Vector3=event.victima
 if at.distance_to(g.pos)>.45:return false
 var nivel=g.sim.level
 # No encuadrar al jugador saltando ni sobre una cornisa móvil.
 if absf(at.y-nivel.surface(at.x,at.z,at.y))>.2:return false
 var plan=encuadre(nivel,at,target,g.camera.global_position)
 if plan.is_empty() or not preparar_arte(g):return false
 origen=at;victima=target;frente=plan.frente
 camara=plan.p;foco=plan.foco;lado=plan.lado
 direccion_fija=Vector2(g.yaw,g.pitch)
 var p:Dictionary=g.sim.players[1]
 hp_previo=float(p.hp);armadura_previa=float(p.armour)
 victima_id=int(event.id)
 event.contacto=preload("res://noche/arcade/brutal_acciones.gd").CONTACTO_PUNO
 p.arcade_kick_fx=0. # el golpe ya tiene su representación cinematográfica
 en_curso=true;fotograma=-1;vista_normal=-1
 return true

func mostrar(at:Vector3,progreso:float):
 # 6 fotogramas auténticos, separados del demonio genérico de la hoja.
 # Posición del pie constante y orientación de ataque hacia víctima real.
 # Preparación, contacto mantenido y recuperación legible dentro de 1.28 s.
 # El golpe real ocupa aproximadamente 0.39–0.66 s.
 var nuevo=0 if progreso<.14 else (1 if progreso<CONTACTO else (2 if progreso<.52 else (3 if progreso<.68 else (4 if progreso<.87 else 5))))
 # Primera/última fracción usa la vista direccional auténtica; el puño
 # durante el impacto es el que aparece en la hoja separada de remates.
 var reposo=progreso<.065 or progreso>.965
 if reposo:
  var hacia=camara-at
  var ang=Vector2(frente.x,frente.z).angle_to(Vector2(hacia.x,hacia.z))
  var v=posmod(-roundi(ang/(TAU/8.)),8)
  if vista_normal!=v or heroe.texture!=normal:
   heroe.texture=normal
   heroe.region_rect=Rect2(Vector2(v%4,v/4)*CELL,CELL)
   heroe.flip_h=false
   heroe.offset=Vector2(CELL.x*.5-PIVOTE.x,0)
   vista_normal=v
 elif nuevo!=fotograma or heroe.texture!=golpe:
  heroe.texture=golpe
  heroe.region_rect=Rect2(Vector2(nuevo%3,nuevo/3)*CELL,CELL)
  heroe.flip_h=lado<0.
  heroe.offset=Vector2((CELL.x*.5-PIVOTE.x)*(-1. if lado<0. else 1.),0.)
  fotograma=nuevo
 # El alcance de la patada es 2,4m. El actor visual se inclina/avanza
 # durante el contacto para que el puño llegue a la víctima real; jamás
 # mueve el jugador físico congelado ni atraviesa una pared.
 var separacion=Vector2(victima.x-at.x,victima.z-at.z).length()
 var alcance=maxf(0.,separacion-1.02)
 var avance=alcance*smoothstep(.10,.30,progreso)*(1.-smoothstep(.55,.88,progreso))
 heroe.position=at+frente*avance+Vector3.UP*(PIVOTE.y-CELL.y*.5)*PIXEL
 heroe.show()

# Se invoca después de calcular la cámara FPP real, una vez por fotograma.
# No aplica un postprocesado permanente ni hace raycasts fuera de remates.
func actualizar(g):
 if not is_instance_valid(g.camera):return
 base=g.camera.global_transform;fov_base=g.camera.fov
 if g.sim==null or not g.sim.players.has(1):
  cancelar(g,false);return
 var p:Dictionary=g.sim.players[1]
 var event:Dictionary=p.get("arcade_remate_evento",{})
 var seq=int(event.get("seq",0))
 var restante=float(p.get("arcade_remate_fx",0.))
 if seq>0 and seq!=ultimo_seq:
  ultimo_seq=seq
  if en_curso:cancelar(g,false)
  if restante>DURACION-.25:iniciar(g,event)
 if not en_curso:return
 if not disponible(g) or restante<=0. or g.pos.distance_to(origen)>.62 or p.hp<=0:
  cancelar(g,false);return
 # Protección adicional ante un cambio externo de estado (muerte/daño,
 # reinicio). En la toma no corre sim.step, así que no hay ataques nuevos.
 if float(p.hp)<hp_previo or float(p.armour)<armadura_previa:
  p.arcade_remate_fx=0.;cancelar(g,false);return
 hp_previo=float(p.hp);armadura_previa=float(p.armour)
 var nivel=g.sim.level
 if not nivel.visible(camara,g.pos+Vector3.UP*.75):
  p.arcade_remate_fx=0.;cancelar(g,false);return
 aplicar_vista(g,restante)

func aplicar_vista(g,restante:float):
 g.camera.global_position=camara
 g.camera.look_at(foco,Vector3.UP)
 g.camera.fov=63.
 mostrar(g.pos,clampf(1.-restante/DURACION,0.,.999))

# Este es el único reloj que avanza durante la toma. Ninguna llamada a
# sim.step, director, movimiento, disparos, cooldowns o misiones.
func avanzar_visual(g,dt:float):
 if not en_curso:return
 if not disponible(g) or not g.sim.players.has(1):
  omitir(g);return
 var p:Dictionary=g.sim.players[1]
 if p.hp<=0 or float(p.hp)<hp_previo or float(p.armour)<armadura_previa:
  omitir(g);return
 var restante=maxf(0.,float(p.get("arcade_remate_fx",0.))-clampf(dt,0.,.10))
 p.arcade_remate_fx=restante
 if restante<=0.:
  cancelar(g);return
 aplicar_vista(g,restante)
