extends RefCounted
# Pickups de mapa (independientes de las cajas temporales de los enemigos).
const Arms=preload("res://noche/armas.gd")
const Arte=preload("res://noche/arcade/recursos_propios/atlas_sprite.gd")
const TEX="res://noche/arcade/recursos_propios/pickups_armas.png"
const MAX_ARMAS=6
const MAX_SUMINISTROS=31
const SECRETOS=[Vector3(-19,0,-58),Vector3(53,0,-35),Vector3(-24,0,20),Vector3(55,0,67),Vector3(-45,0,86)]
const ARTE_SECRETOS=[Arte.CRUZ,Arte.BAUL,Arte.ESCUDO,Arte.COMBUSTIBLE,Arte.ARMADURA]
const RADIO=1.35
# Recorrido aproximado desde Ollerías hasta Plaza de España y ramales.
# Cada ancla se ajusta al nodo alcanzable libre más cercano.
const ANCLAS=[Vector3(-3,0,-77),Vector3(10,0,-58),Vector3(29,0,-37),Vector3(33,0,-9),Vector3(3,0,12),Vector3(50,0,22),Vector3(-12,0,43),Vector3(26,0,67),Vector3(-32,0,100)]
var objetos:Array=[]
var tiempo:=0.
var acumulado:=0.
var vista:Node3D
var armas:MultiMeshInstance3D
var suministros:MultiMeshInstance3D
func libre(l,puntos:Array,at:Vector3,min_dist:float)->Vector3:
 var mejor=Vector3.INF;var score=INF
 for q in puntos:
  if l.blocked(q,.48) or objetos.any(func(d):return d.p.distance_squared_to(q)<min_dist*min_dist):continue
  var dist=q.distance_squared_to(at)
  if dist<score:score=dist;mejor=q
 return mejor
func agregar(l,puntos,at,gun:int,k:int,espera:float,min_dist:float):
 var q=libre(l,puntos,at,min_dist)
 if q==Vector3.INF:return
 objetos.append({"p":q,"gun":gun,"k":k,"espera":espera,"t":0.})
func preparar(l,puntos:Array,natal:Vector3):
 objetos.clear();tiempo=0.;acumulado=0.
 # Seis armas propias en calles separadas, pistola inicial.
 var ids=[Arms.SHOTGUN,Arms.BRUSH,Arms.RIFLE,Arms.DOBLE,Arms.DESBROZADORA,Arms.LANZACOHETES]
 var sitios=[0,2,4,8,6,7]
 for i in ids.size():
  agregar(l,puntos,ANCLAS[sitios[i]],ids[i],-1,0.,6.)
 for i in ANCLAS.size():
  var k:int=[0,0,1,1,1,0,1,1,0][i]
  agregar(l,puntos,ANCLAS[i]+Vector3(4 if i%2==0 else -4,0,3),-1,k,48.,3.)
  agregar(l,puntos,ANCLAS[i]+Vector3(-6 if i%2==0 else 6,0,-4),-1,k,58.,3.)
 for i in [0,2,4,6,8]:
  agregar(l,puntos,ANCLAS[i]+Vector3(0,0,7),-1,Arte.BOTIQUIN,70.,3.)
 agregar(l,puntos,Vector3(20,0,35),-1,Arte.MEDALLA,80.,3.)
 # Tesoros de un solo uso, alejados de la línea principal de suministros.
 # La búsqueda se restringe a puntos conectados y libres como los pickups normales.
 agregar(l,puntos,Vector3(24,0,78),-1,2,0.,4.)
 agregar(l,puntos,Vector3(-36,0,108),-1,2,0.,4.)
 for i in SECRETOS.size():
  var q=libre(l,puntos,SECRETOS[i],7.)
  if q!=Vector3.INF and q.distance_squared_to(natal)>15.*15.:
   objetos.append({"p":q,"gun":-1,"k":ARTE_SECRETOS[i],"secreto":i,"espera":0.,"t":0.})
func interior(l,puntos:Array,natal:Vector3):
 objetos.clear();tiempo=0.;acumulado=0.
 for i in range(3):
  agregar(l,puntos,natal+Vector3((i-1)*3.,0,-3.),-1,i%2,42.,2.)
  agregar(l,puntos,natal+Vector3((i-1)*5.,0,-21.),-1,(i+1)%2,58.,2.)
 agregar(l,puntos,natal+Vector3(0,0,-11.),-1,Arte.BOTIQUIN,65.,2.)
 agregar(l,puntos,natal+Vector3(0,0,-29.),-1,Arte.MEDALLA,80.,2.)
 agregar(l,puntos,natal+Vector3(5,0,-24.),-1,2,0.,2.)
func ganar_arma(p,gun:int)->bool:
 if gun==Arms.SIDEARM or not gun in Arms.ARCADE_ACTIVAS or p.owned&(1<<gun):return false
 p.owned|=1<<gun
 match gun:
  Arms.SHOTGUN:p.tube=Arms.TUBE;p.ammo=mini(96,p.ammo+16)
  Arms.RIFLE:p.rifle=30;p.reserve=mini(210,p.reserve+35)
  _:
   if gun>=Arms.COUNT and Arms.firearm(gun):
    p.arcade_cargas[gun]=Arms.ARCADE_CARGA[gun]
    p.arcade_reserva[gun]=mini(Arms.ARCADE_RES_MAX[gun],p.arcade_reserva[gun]+Arms.ARCADE_RES_INI[gun])
 return true
func actualizar(sim,p,botin,dt):
 tiempo+=dt;acumulado+=dt
 if acumulado<.12:return
 var paso=acumulado;acumulado=0.
 for d in objetos:
  if d.t>0.:
   d.t=maxf(0.,d.t-paso)
   continue
  if d.t<0. or d.p.distance_squared_to(p.p)>RADIO*RADIO:continue
  if not sim.level.visible(p.p+Vector3.UP*.35,d.p+Vector3.UP*.35):continue
  var recogido=false;var mensaje=""
  if d.gun>=0:
   recogido=ganar_arma(p,d.gun);mensaje="¡ARMA ENCONTRADA · "+Arms.ARCADE_NAMES[d.gun]+"!"
  elif d.has("secreto"):
   sim.arcade.acciones.otorgar(sim.arcade,p,d.secreto,true)
   recogido=true;mensaje=sim.arcade.anuncio
  elif d.k==Arte.BOTIQUIN:
   if p.hp<100:p.hp=mini(100,p.hp+25);recogido=true;mensaje="BOTIQUÍN +25"
  elif d.k==Arte.MEDALLA:
   if p.armour<100:p.armour=mini(100,p.armour+25);recogido=true;mensaje="BLINDAJE +25"
  else:
   recogido=botin.reponer(p,d.k);mensaje="MUNICIÓN · "+botin.NOMBRES[d.k]
  if recogido:
   d.t=d.espera if d.espera>0. else -1.
   p.collect+=1;p.note=2.;p.msg=mensaje
func montar(parent:Node3D):
 if parent.has_node("PickupsMapa"):parent.get_node("PickupsMapa").free()
 vista=Node3D.new();vista.name="PickupsMapa";parent.add_child(vista)
 armas=Arte.lote(vista,TEX,3,3,MAX_ARMAS)
 suministros=Arte.lote(vista,Arte.OBJETOS,Arte.COLS,Arte.FILAS,MAX_SUMINISTROS)
func render():
 if not is_instance_valid(vista):return
 var cam=vista.get_viewport().get_camera_3d()
 var ai=0;var si=0
 for d in objetos:
  if d.t!=0.:continue
  var at:Vector3=d.p+Vector3.UP*(.40+.085*sin(tiempo*2.+d.p.x))
  if d.gun>=0 and armas:
   Arte.poner(armas,ai,2 if d.gun==Arms.DESBROZADORA else (4 if d.gun==Arms.LANZACOHETES else d.gun-1),at,Vector2(1.25,1.25),cam);ai+=1
  elif d.gun<0 and suministros:
   var celda:int=Arte.CHALECO if d.k==Arte.MEDALLA else d.k
   if d.k==Arte.BOTIQUIN and int(absf(d.p.x))%2==0:celda=Arte.CALIZ
   var tam:=.95 if d.has("secreto") else .75
   Arte.poner(suministros,si,celda,at,Vector2(tam,tam),cam);si+=1
 if armas:armas.multimesh.visible_instance_count=ai
 if suministros:suministros.multimesh.visible_instance_count=si
