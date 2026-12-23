extends RefCounted
# Ayuda exclusivamente a la cámara de este videojuego. No cambia la
# simulación, los impactos, ni la velocidad de los disparos.
const Clan=preload("res://noche/cofradia.gd")
const RADIO=18.
const CONO=deg_to_rad(6.)
const VELOCIDAD=deg_to_rad(28.)

static func ajustar(sim,p,dir:Vector2,dt:float)->Vector2:
 var ojo:Vector3=p.p+Vector3.UP*float(p.get("arcade_eye",1.48))
 var mejor=CONO
 var objetivo=Vector2.ZERO
 for e in sim.enemies:
  if e.life<=0 or e.get("arcade_held",false):continue
  var alto=float(e.get("brutal_altura",Clan.display_height(e.k)))
  var centro:Vector3=e.p+Vector3.UP*alto*.58
  var delta=centro-ojo
  if delta.length_squared()>RADIO*RADIO:continue
  var horizontal=Vector2(delta.x,delta.z).length()
  if horizontal<.35:continue
  var rumbo=Vector2(atan2(delta.x,-delta.z),atan2(delta.y,horizontal))
  var error=Vector2(angle_difference(dir.x,rumbo.x),rumbo.y-dir.y)
  var ang=error.length()
  if ang>=mejor:continue
  if not sim.level.visible(ojo,centro):continue
  mejor=ang;objetivo=error
 if mejor==CONO:return dir
 # Suave corrección por fotograma, sin salto al objetivo ni bloqueo de
 # cámara: si se sale del cono, el movimiento vuelve a ser completamente libre.
 var paso=objetivo.limit_length(VELOCIDAD*minf(dt,.05))*clampf(1.-mejor/CONO,.2,1.)
 return Vector2(dir.x+paso.x,clampf(dir.y+paso.y,-1.19,1.19))
