extends RefCounted
# Alternativa de controles del videojuego, explícita y local. No modifica
# velocidad, daño, cadencia, enemigos, oleadas ni guardados de progreso.
const PERFIL="user://arcade_clasico.cfg"
const Arms=preload("res://noche/armas.gd")
const Clan=preload("res://noche/cofradia.gd")
var activo:bool=false
var persistir:bool
var ruta:String
signal cambiado(valor:bool)

func _init(persistencia:bool=true,archivo:String=PERFIL):
 persistir=persistencia;ruta=archivo
 if not persistir:return
 var cfg=ConfigFile.new()
 if cfg.load(ruta)==OK:activo=bool(cfg.get_value("arcade","clasico",false))

func cambiar()->bool:
 activo=not activo
 if persistir:
  var cfg=ConfigFile.new()
  cfg.set_value("arcade","clasico",activo)
  cfg.save(ruta)
 cambiado.emit(activo)
 return activo

# El modo clásico sólo corrige la altura en el instante de un disparo real.
# No gira horizontalmente, no orienta la cámara, no encuentra blancos que
# estén fuera de la silueta horizontal de la acción ni atraviesa paredes.
# Conserva la dirección horizontal si ésta ya alcanza el objetivo.
static func direccion_disparo(sim,p,dir:Vector2)->Vector2:
 var mejor:float=INF
 var angulo:float=0.
 var ojo:Vector3=p.p+Vector3.UP*float(p.get("arcade_eye",1.48))
 var right=Vector3(cos(dir.x),0.,sin(dir.x))
 var front=Vector3(right.z,0.,-right.x)
 var gun:int=p.gun
 if gun<0 or gun>=Arms.ARCADE_ALCANCE.size():return Vector2(dir.x,0.)
 var alcance:float=Arms.ARCADE_ALCANCE[gun]*(float(p.get("arcade_alcance",1.)) if Arms.firearm(gun) else 1.)
 if gun==Arms.SHAKER:alcance=minf(alcance,2.25)
 for e in sim.enemies:
  if e.life<=0 or e.get("arcade_held",false):continue
  var base:Vector3=e.p
  var delta=base-ojo
  var d=delta.dot(front)
  if d<=.04 or d>alcance or d>=mejor:continue
  var x=delta.dot(right)
  var altura:float=e.get("brutal_altura",Clan.HEIGHT[e.k])
  var radio:float=e.get("brutal_radio",Clan.SIZE[e.k])+minf(.42,.017*d)
  if altura<=.08:continue
  var margen= .48 if gun==Arms.BRUSH else (.60 if gun==Arms.SHAKER else (.95 if gun==Arms.DESBROZADORA else (.80 if gun==Arms.DOBLE else (.13 if gun>=Arms.COUNT else 0.))))
  if absf(x)>radio+margen:continue
  if not Arms.firearm(gun) and Vector2(d,x).length()>alcance:continue
  var nivel=-delta.y
  if nivel>=0. and nivel<=altura and sim.level.visible(ojo,base+Vector3.UP*clampf(nivel,.05,altura-.025)):
   mejor=d;angulo=0.
   continue
  # El punto de asistencia es el cuerpo, nunca una zona de daño especial.
  for fraccion in [.58,.32,.72]:
   var centro=base+Vector3.UP*(altura*fraccion)
   var a=atan2(centro.y-ojo.y,d)
   if absf(a)>1.19:continue
   if not sim.level.visible(ojo,centro):continue
   mejor=d;angulo=a;break
 # Barriles destructibles existentes también quedan accesibles desde la
 # vista nivelada y siempre por delante de los objetivos más lejanos.
 if sim.arcade and sim.arcade.acciones:
  for b in sim.arcade.acciones.barriles:
   if not b.vivo:continue
   var centro:Vector3=b.p+Vector3.UP*.55
   var delta=centro-ojo
   var d=delta.dot(front)
   if d<=.04 or d>minf(alcance,30.) or d>=mejor or absf(delta.dot(right))>.65:continue
   if not sim.level.visible(ojo,centro):continue
   var a=atan2(delta.y,d)
   if absf(a)>1.19:continue
   mejor=d;angulo=0. if absf(delta.y)<=.65 else a
 return Vector2(dir.x,angulo)
