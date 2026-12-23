extends RefCounted
const Arms=preload("res://noche/armas.gd")
const Arte=preload("res://noche/arcade/recursos_propios/atlas_sprite.gd")
const MAX_CAJAS=36
const NOMBRES=["CARTUCHOS","BALAS","COHETES"]
const COLORES=[Color("#b43d29"),Color("#e2b950"),Color("#eb683d")]
var cajas:Array=[]
var bajas:=0
var recogidas:=0
var reloj:=0.
var acumulado:=0.
var vista:Node3D
var cuerpo:MultiMeshInstance3D
var cinta:MultiMeshInstance3D
var rng=RandomNumberGenerator.new()
func _init():rng.randomize()
func tipo(gun:int)->int:
 if gun in [Arms.SHOTGUN,Arms.DOBLE]:return 0
 if gun==Arms.RIFLE:return 1
 if gun==Arms.LANZACOHETES:return 2
 return -1
func baja(p,e):
 bajas+=1
 if bajas%2!=1 and not e.get("elite_arcade",false) and not e.get("jefe_arcade",false):return
 var k=tipo(p.gun)
 # Nunca autofinancia cohetes con sus propias bajas. Sólo premios escasos.
 if k==2:k=-1
 var disponible=1
 if k<0 or rng.randf()<.35:k=rng.randi_range(0,disponible)
 var at:Vector3=e.get("p",p.p)
 caja(at,k)
 if e.get("elite_arcade",false):
  var extra_tipo=2 if p.owned&(1<<Arms.LANZACOHETES) and rng.randf()<.35 else rng.randi_range(0,disponible)
  caja(at+Vector3(.55,0,.3),extra_tipo)
func caja(at:Vector3,k:int):
 if k<0 or k>=NOMBRES.size():return
 if cajas.size()>=MAX_CAJAS:cajas.pop_front()
 cajas.append({"p":at,"k":k,"t":70.})
func reponer(p,k:int)->bool:
 var cambio=false
 match k:
  0:
   var previo:int=p.ammo
   p.ammo=mini(96,p.ammo+8)
   cambio=p.ammo>previo
   cambio=extra(p,Arms.DOBLE,4) or cambio
  1:
   var previo:int=p.reserve
   p.reserve=mini(210,p.reserve+22)
   cambio=p.reserve>previo
  2:
   cambio=extra(p,Arms.LANZACOHETES,1)
 return cambio
func extra(p,gun:int,cuanto:int)->bool:
 if gun not in [Arms.DOBLE,Arms.LANZACOHETES]:return false
 if gun==Arms.LANZACOHETES and not p.owned&(1<<gun):return false
 var previo:int=p.arcade_reserva[gun]
 p.arcade_reserva[gun]=mini(Arms.ARCADE_RES_MAX[gun],previo+cuanto)
 return p.arcade_reserva[gun]>previo
func actualizar(sim,p,dt):
 reloj+=dt;acumulado+=dt
 if acumulado<.1:return
 var paso=acumulado;acumulado=0.
 for c in cajas.duplicate():
  c.t-=paso
  if c.t<=0.:cajas.erase(c);continue
  if c.p.distance_squared_to(p.p)<1.55*1.55 and sim.level.visible(p.p+Vector3.UP*.35,c.p+Vector3.UP*.35) and recoger(p,c):
   cajas.erase(c);recogidas+=1;p.collect+=1;p.note=1.6;p.msg="MUNICIÓN · "+NOMBRES[c.k]
   if recogidas%4==0 and not c.has("gun"):p.arcade_granadas=mini(5,p.get("arcade_granadas",0)+1)
func lote(parent:Node3D,size_:Vector3,col:Color,variar:bool)->MultiMeshInstance3D:
 var mesh=BoxMesh.new();mesh.size=size_
 var mat=StandardMaterial3D.new();mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED;mat.albedo_color=col;mat.vertex_color_use_as_albedo=variar
 mesh.material=mat
 var mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.use_colors=variar;mm.mesh=mesh;mm.instance_count=MAX_CAJAS;mm.visible_instance_count=0
 var inst=MultiMeshInstance3D.new();inst.multimesh=mm;inst.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;parent.add_child(inst)
 return inst
func montar(parent:Node3D):
 if parent.has_node("BotinMunicion"):parent.get_node("BotinMunicion").free()
 vista=Node3D.new();vista.name="BotinMunicion";parent.add_child(vista)
 cuerpo=Arte.lote(vista,Arte.OBJETOS,Arte.COLS,Arte.FILAS,MAX_CAJAS)
 cinta=null
 if not cuerpo:
  cuerpo=lote(vista,Vector3(.45,.24,.31),Color.WHITE,true)
  cinta=lote(vista,Vector3(.12,.25,.32),Color("#25232a"),false)
func render():
 if not is_instance_valid(vista):return
 cuerpo.multimesh.visible_instance_count=cajas.size()
 if is_instance_valid(cinta):cinta.multimesh.visible_instance_count=cajas.size()
 var cam=vista.get_viewport().get_camera_3d()
 for i in cajas.size():
  var c=cajas[i]
  if not is_instance_valid(cinta):
   Arte.poner(cuerpo,i,c.k,c.p+Vector3.UP*(.27+.075*sin(reloj*2.+i)),Vector2(.76,.76),cam)
  else:
   var at:Vector3=c.p+Vector3.UP*(.20+.075*sin(reloj*2.+i))
   var t=Transform3D(Basis(Vector3.UP,reloj*.85+i),at)
   cuerpo.multimesh.set_instance_transform(i,t);cuerpo.multimesh.set_instance_color(i,COLORES[c.k])
   cinta.multimesh.set_instance_transform(i,t)

func recoger(p,c)->bool:
 if not c.has("gun"):return reponer(p,c.k)
 var gun:int=c.gun;var amount:int=c.amount
 match gun:
  Arms.SHOTGUN:
   var take=mini(amount,96-p.ammo)
   if take<=0:return false
   p.ammo+=take
  Arms.RIFLE:
   var take=mini(amount,210-p.reserve)
   if take<=0:return false
   p.reserve+=take
  _:
   return extra(p,gun,amount)
 return true
func soltar(p,front:Vector3,nivel):
 var k=tipo(p.gun)
 if k<0:return
 var amount=0
 match p.gun:
  Arms.SHOTGUN:amount=mini(8,maxi(0,p.ammo-p.tube));p.ammo-=amount
  Arms.RIFLE:amount=mini(22,p.reserve);p.reserve-=amount
  _:
   amount=mini(maxi(1,Arms.ARCADE_CARGA[p.gun]),p.arcade_reserva[p.gun])
   p.arcade_reserva[p.gun]-=amount
 if amount<=0:return
 caja(nivel.slide(p.p,front*2.1),k);cajas.back().gun=p.gun;cajas.back().amount=amount;cajas.back().t=90.
