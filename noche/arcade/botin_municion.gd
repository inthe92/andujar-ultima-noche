extends RefCounted
const Arms=preload("res://noche/armas.gd")
const Arte=preload("res://noche/arcade/recursos_propios/atlas_sprite.gd")
const Caida=preload("res://noche/arcade/caida.gd")
const MAX_CAJAS=36
const CADA_ESPECIAL=7
const CRANEOS=4 # Índice lógico, visual del atlas CALAVERA.
const ARMAS_BOTIN=[Arms.SHOTGUN,Arms.RIFLE,Arms.DOBLE,Arms.LANZACOHETES,Arms.BALLESTA]
# Umbrales de suministro de combate, por debajo de los máximos de inventario.
const OBJETIVOS={Arms.SHOTGUN:48,Arms.RIFLE:100,Arms.DOBLE:12,Arms.LANZACOHETES:2,Arms.BALLESTA:4}
const FRECUENCIAS={Arms.SHOTGUN:.32,Arms.RIFLE:.22,Arms.DOBLE:.12,Arms.LANZACOHETES:.055,Arms.BALLESTA:.085}
const LOTES={Arms.SHOTGUN:8,Arms.RIFLE:22,Arms.DOBLE:4,Arms.LANZACOHETES:1,Arms.BALLESTA:1}
const ABUNDANCIA_OLA=.12
const NOMBRES=["CARTUCHOS","BALAS","COHETES","BOTIQUÍN","CRÁNEOS"]
const COLORES=[Color("#b43d29"),Color("#e2b950"),Color("#eb683d"),Color("#eaf1dd"),Color("#e5c4a0")]
var cajas:Array=[]
# La horda se queda en 90 enemigos desde la ola 15, pero con más vida: el
# suministro acompaña para no acabar la partida a golpe de pistola.
var ronda:=1
func abundancia()->float:return 1.+ABUNDANCIA_OLA*clampi(ronda-12,0,8)
var bajas:=0
var normales:=0
var desbrozadas:=0
var recogidas:=0
# Cajas soltadas por la horda, para el petardo de regalo. Las que tira el propio
# jugador no cuentan: si no, tirar y recoger daría petardos sin fin.
const CAJAS_POR_PETARDO=4
const MAX_PETARDOS=5
var para_petardo:=0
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
 if gun==Arms.BALLESTA:return CRANEOS
 return -1
func marcar(e):
 if e.get("jefe_arcade",false) or e.get("elite_arcade",false):return
 normales+=1
 if normales%CADA_ESPECIAL==0:e.municion_arcade=true
func stock(p,gun:int)->int:
 match gun:
  Arms.SHOTGUN:return p.ammo # incluye cartuchos cargados
  Arms.RIFLE:return p.reserve+p.rifle
  _:return p.arcade_cargas[gun]+p.arcade_reserva[gun]
func pendiente(gun:int)->int:
 var n=0
 for c in cajas:
  if c.get("gun",-1)==gun:n+=int(c.get("amount",0))
 return n
func necesidad(p,gun:int)->int:
 if not p.owned&(1<<gun):return 0
 return maxi(0,OBJETIVOS[gun]-stock(p,gun)-pendiente(gun))
func elegir(p)->int:
 var gun=-1
 var mejor=0.
 for arma in ARMAS_BOTIN:
  var falta=necesidad(p,arma)
  if falta<=0:continue
  var peso=float(falta)/float(OBJETIVOS[arma])
  # Si dos armas están igualmente escasas, ayudamos primero a la equipada.
  if arma==p.gun:peso+=.08
  if peso>mejor:gun=arma;mejor=peso
 return gun
# invita: la baja completa una ronda y suelta caja seguro, doble si ya la daba.
# Devuelve lo que ha caído al suelo.
func baja(p,e,invita=false)->String:
 bajas+=1
 var arma:int=e.get("arcade_baja_arma",-1)
 # Motosierra: recompensa corta distancia con curación física, no vida gratis.
 # No acumular en el suelo más de lo que hace falta.
 var tope:int=p.get("arcade_vida_max",100)
 if arma==Arms.BRUSH and p.hp<=tope-22 and not p.get("arcade_sed",false) and cajas.size()<MAX_CAJAS:
  var vida_pendiente=0
  for c in cajas:
   if c.k==Arte.BOTIQUIN:vida_pendiente+=int(c.get("amount",0))
  var falta_vida=mini(12,tope-p.hp-vida_pendiente)
  if falta_vida>0 and vida_pendiente<24:
   caja(e.get("p",p.p),Arte.BOTIQUIN)
   cajas.back().amount=falta_vida;cajas.back().t=18.
   return NOMBRES[Arte.BOTIQUIN]
 # Desbrozadora: barrido útil en grupos; cada cuatro bajas activa suministro.
 var corte_premio=false
 if arma==Arms.DESBROZADORA:
  desbrozadas+=1;corte_premio=desbrozadas%4==0
 var gun=elegir(p)
 if gun<0 or cajas.size()>=MAX_CAJAS:return ""
 var falta=necesidad(p,gun)
 var especial=corte_premio or e.get("municion_arcade",false) or e.get("elite_arcade",false) or e.get("jefe_arcade",false)
 # Incluso un enemigo corriente puede dar suministro, con mayor probabilidad
 # cuanto más escasa sea la munición. No se premia una reserva ya cubierta.
 if not especial and not invita and rng.randf()>abundancia()*lerpf(float(FRECUENCIAS[gun])*.15,float(FRECUENCIAS[gun]),float(falta)/float(OBJETIVOS[gun])):return ""
 var at:Vector3=e.get("p",p.p)
 caja(at,tipo(gun))
 cajas.back().gun=gun;cajas.back().amount=mini(LOTES[gun]*(2 if invita and especial else 1),falta)
 cajas.back().t=24.;cajas.back().botin_adaptativo=true
 # La invitación no cuenta además para el petardo de cada cuatro cajas.
 if invita:cajas.back().invitada=true
 return NOMBRES[tipo(gun)]
func caja(at:Vector3,k:int):
 if k<0 or k>=NOMBRES.size():return
 if cajas.size()>=MAX_CAJAS:cajas.pop_front()
 cajas.append({"p":at,"k":k,"t":70.,"suelto":true})
func reponer(p,k:int)->bool:
 var cambio=false
 match k:
  0:
   var previo:int=p.ammo
   if p.owned&(1<<Arms.SHOTGUN):p.ammo=mini(Arms.ARCADE_MAX_CARTUCHOS,p.ammo+8)
   cambio=p.ammo>previo
   cambio=extra(p,Arms.DOBLE,4) or cambio
  1:
   var previo:int=p.reserve
   if p.owned&(1<<Arms.RIFLE):p.reserve=mini(Arms.ARCADE_MAX_BALAS,p.reserve+22)
   cambio=p.reserve>previo
  2:
   cambio=extra(p,Arms.LANZACOHETES,1)
  CRANEOS:
   cambio=extra(p,Arms.BALLESTA,1)
 return cambio
func extra(p,gun:int,cuanto:int)->bool:
 if gun not in [Arms.DOBLE,Arms.LANZACOHETES,Arms.BALLESTA]:return false
 if not p.owned&(1<<gun):return false
 var previo:int=p.arcade_reserva[gun]
 p.arcade_reserva[gun]=mini(Arms.ARCADE_RES_MAX[gun],previo+cuanto)
 return p.arcade_reserva[gun]>previo
func actualizar(sim,p,dt):
 reloj+=dt;acumulado+=dt
 for c in cajas:Caida.avanzar(sim.level,c,dt)
 if acumulado<.1:return
 var paso=acumulado;acumulado=0.
 for c in cajas.duplicate():
  c.t-=paso
  if c.t<=0. or (c.k==Arte.BOTIQUIN and p.hp>=100 and sim.players.size()<2):cajas.erase(c);continue
  if sim.players.size()<2 and c.get("botin_adaptativo",false) and (not p.owned&(1<<c.gun) or stock(p,c.gun)>=OBJETIVOS[c.gun]):
   cajas.erase(c);continue
  if c.p.distance_squared_to(p.p)<1.55*1.55 and sim.level.visible(p.p+Vector3.UP*.35,c.p+Vector3.UP*.35) and recoger(p,c):
   cajas.erase(c);recogidas+=1;p.collect+=1;p.note=1.6;p.msg=("SALUD +"+str(c.amount)) if c.k==Arte.BOTIQUIN else "MUNICIÓN · "+NOMBRES[c.k]
   if c.get("botin_adaptativo",false) and not c.get("invitada",false) and int(p.get("arcade_granadas",0))<MAX_PETARDOS:
    para_petardo+=1
    if para_petardo>=CAJAS_POR_PETARDO:
     para_petardo=0;p.arcade_granadas=int(p.get("arcade_granadas",0))+1;p.msg+=" · PETARDO +1"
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
   Arte.poner(cuerpo,i,Arte.CALAVERA if c.k==CRANEOS else c.k,c.p+Vector3.UP*(float(c.get("cae",0.))+.27+.075*sin(reloj*2.+i)),Vector2(.76,.76),cam)
  else:
   var at:Vector3=c.p+Vector3.UP*(float(c.get("cae",0.))+.20+.075*sin(reloj*2.+i))
   var t=Transform3D(Basis(Vector3.UP,reloj*.85+i),at)
   cuerpo.multimesh.set_instance_transform(i,t);cuerpo.multimesh.set_instance_color(i,COLORES[c.k])
   cinta.multimesh.set_instance_transform(i,t)

func recoger(p,c)->bool:
 if c.k==Arte.BOTIQUIN:
  var tope:int=p.get("arcade_vida_max",100)
  if p.hp>=tope or p.get("arcade_sed",false):return false
  p.hp=mini(tope,p.hp+int(c.get("amount",12)));return true
 if not c.has("gun"):return reponer(p,c.k)
 var gun:int=c.gun;var amount:int=c.amount
 if not p.owned&(1<<gun):return false
 match gun:
  Arms.SHOTGUN:
   var take=mini(amount,Arms.ARCADE_MAX_CARTUCHOS-p.ammo)
   if take<=0:return false
   p.ammo+=take
  Arms.RIFLE:
   var take=mini(amount,Arms.ARCADE_MAX_BALAS-p.reserve)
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
