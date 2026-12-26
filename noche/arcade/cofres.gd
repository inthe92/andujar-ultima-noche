extends RefCounted
# Cofres que se rompen de un golpe: tiro, patada o explosión. Están arrimados a las
# fachadas, lejos del centro de la pelea: retirarse a por uno tiene premio.
# Dan lo que más falta te haga en ese momento y vuelven a llenarse al rato.
const Arms=preload("res://noche/armas.gd")
const Arte=preload("res://noche/arcade/recursos_propios/atlas_sprite.gd")
const Acciones=preload("res://noche/arcade/brutal_acciones.gd")
const UP=Vector3.UP
const MAX_TEJADO=7
const MAX=14+MAX_TEJADO # los de la calle y los de los tejados
const ESPERA=55. # segundos hasta volver, y sólo si no estás mirando
const VIDA=30
const APURO=35 # con esta vida, la guía de pantalla lleva a lo más cercano que cura
const ANCLAS=[Vector3(-56,0,62),Vector3(-54,0,94),Vector3(-22,0,92),Vector3(-22,0,60),Vector3(-18,0,30),Vector3(16,0,8),Vector3(-6,0,10),Vector3(14,0,30),Vector3(8,0,84),Vector3(34,0,66),Vector3(48,0,42),Vector3(30,0,-12),Vector3(24,0,-44),Vector3(2,0,-66)]
var lista:Array=[]
var rotos:=0
var vista:MultiMeshInstance3D
var acumulado:=0.
func preparar(level,puntos:Array,objetos:Array,barriles:Array,anclas:Array=ANCLAS):
 lista=[]
 for ancla in anclas:
  var mejor=Vector3.INF;var nota=INF
  for q in puntos:
   var dist:float=q.distance_to(ancla)
   if dist>16. or not Acciones.sitio_barril(level,q,objetos):continue
   # Junto a una pared, no en mitad de la calle.
   var s=dist+(0. if level.blocked(q,2.1) else 9.)
   if s>=nota or barriles.any(func(b):return b.p.distance_squared_to(q)<16.) or lista.any(func(c):return c.p.distance_squared_to(q)<64.):continue
   nota=s;mejor=q
  if mejor!=Vector3.INF:lista.append({"p":mejor,"t":0.})
func actualizar(sim,p,dt:float):
 acumulado+=dt
 if acumulado<.25:return
 var paso=acumulado;acumulado=0.
 for c in lista:
  if c.t<=0.:continue
  c.t=maxf(.01,c.t-paso)
  if c.t<=.01 and (c.p.distance_to(p.p)>14. or not sim.level.visible(p.p+UP*1.4,c.p+UP*.5)):c.t=0.
func romper(d,p,c):
 if c.t>0.:return
 c.t=ESPERA;rotos+=1
 d.resaca.fx(c.p,c.p,Color("#d59a4c"),1.1)
 d.resaca.graficos.crear(c.p+UP*.5,d.resaca.graficos.HUMO if "HUMO" in d.resaca.graficos else d.resaca.graficos.EXPLOSION,1.1)
 var b=d.botin;var algo=false;var tope:int=p.get("arcade_vida_max",100)
 var cura:bool=p.hp<tope*.8 and not p.get("arcade_sed",false)
 var gun:int=b.elegir(p)
 if cura:
  b.caja(c.p+Vector3(-.35,0,0),Arte.BOTIQUIN);b.cajas.back().amount=VIDA;b.cajas.back().t=30.;algo=true
 if gun>=0:
  b.caja(c.p+Vector3(.35,0,0) if cura else c.p,b.tipo(gun))
  b.cajas.back().gun=gun;b.cajas.back().amount=b.LOTES[gun]*2;b.cajas.back().t=30.;algo=true
 # Si vas sobrado, el cofre nunca sale vacío.
 d.anuncio="¡COFRE!" if algo else "¡COFRE!  "+d.convidar(p);d.aviso=1.2
# El primero en la línea de tiro, si no hay un enemigo antes. No gasta la bala.
func disparar(sim,d,p,eye:Vector3,front:Vector3,rows:Array):
 var primero=INF
 for row in rows:primero=minf(primero,row[0])
 var alcance:float=30. if Arms.firearm(p.gun) else 2.6
 var elegido=null
 for c in lista:
  if c.t>0.:continue
  var delta:Vector3=c.p+UP*.45-eye;var avance=delta.dot(front)
  if avance<0. or avance>alcance or avance>=primero:continue
  if absf(delta.y-tan(p.dir.y)*avance)>.65 or (delta-front*avance).slide(UP).length()>.6:continue
  if not sim.level.visible(eye,c.p+UP*.5):continue
  primero=avance;elegido=c
 if elegido!=null:romper(d,p,elegido)
func patada(sim,d,p,front:Vector3)->bool:
 for c in lista:
  if c.t>0.:continue
  var delta:Vector3=c.p-p.p
  if absf(delta.y)>1.2:continue
  delta.y=0.
  if delta.length()<2.4 and front.dot(delta.normalized())>.45 and sim.level.visible(p.p+UP*.8,c.p+UP*.5):romper(d,p,c);return true
 return false
func explosion(sim,d,p,at:Vector3,radio:float):
 for c in lista:
  if c.t<=0. and c.p.distance_squared_to(at)<radio*radio and sim.level.visible(at+UP*.5,c.p+UP*.5):romper(d,p,c)
# Lo más cercano que cura: cofre entero, botiquín fijo o bolsa en el suelo.
func cura_cerca(d,p)->Dictionary:
 if p.get("arcade_sed",false):return {}
 var mejor=Vector3.INF;var dist=INF
 for grupo in [lista,d.pickups.objetos,d.botin.cajas]:
  for c in grupo:
   if grupo==d.pickups.objetos and (c.k!=Arte.BOTIQUIN or c.has("secreto") or c.t!=0.):continue
   if grupo==d.botin.cajas and c.k!=Arte.BOTIQUIN:continue
   if grupo==lista and c.t>0.:continue
   if absf(c.p.y-p.p.y)>5. or not d.pickups.a_mano(c.p):continue # en otro piso no es lo más cercano
   var q:float=c.p.distance_to(p.p)
   if q<dist:dist=q;mejor=c.p
 return {"p":mejor,"dist":dist} if mejor!=Vector3.INF else {}
func montar(parent:Node3D):
 if parent.has_node("CofresArcade"):parent.get_node("CofresArcade").free()
 var raiz=Node3D.new();raiz.name="CofresArcade";parent.add_child(raiz)
 vista=Arte.lote(raiz,Arte.OBJETOS,Arte.COLS,Arte.FILAS,MAX)
func render():
 if not is_instance_valid(vista):return
 var cam=vista.get_viewport().get_camera_3d();var n=0
 for c in lista:
  if c.t>0. or n>=MAX:continue
  Arte.poner(vista,n,Arte.BAUL,c.p+UP*.56,Vector2(1.25,1.25),cam);n+=1
 vista.multimesh.visible_instance_count=n
