extends RefCounted
# Combate y ondas físicas de Arcade. Las mejoras de la partida viven en
# bendiciones.gd y balas_rotas.gd; aquí sólo se aplica su daño.
const Fogonero=preload("res://noche/arcade/fogonero.gd")
const Arms=preload("res://noche/armas.gd")
const MAX_FX=18
# Con reliquias, un jefe no pierde más de esta parte de su vida por segundo.
const TOPE_JEFE=.04
const TOPE_DESDE=3
var efectos:Array=[]
var vista:Node3D
var rings:Array[MeshInstance3D]=[]
var graficos=preload("res://noche/arcade/efectos_graficos.gd").new()
var area=preload("res://noche/arcade/area_ritual.gd").new()
var proyectiles=preload("res://noche/arcade/proyectiles_rituales.gd").new()

func credito()->int:return 1
func poder()->float:return 1.
func chispa(at:Vector3):
 graficos.crear(at,graficos.IMPACTO,.66)
func impacto_arma(sim,d,p,e):
 if p.gun==Arms.BFG:pulso(sim,d,p,e.p,7.,100.,Color("#77ff65"))

# Papel de cada arma según enemigo y apertura de ataque. El daño nunca
# es cero contra los normales; el jugador puede improvisar si no tiene
# el arma ideal. La única regla absoluta es el remate de un jefe.
func multiplicador(e,gun:int)->float:
 if gun<0:return 1.
 var alias:String=e.get("brutal","")
 var apertura:bool=e.get("release",0.)>0.
 var corte:bool=gun in [Arms.BRUSH,Arms.DESBROZADORA]
 match alias:
  "tamborilero_animas":
   if gun in [Arms.SHOTGUN,Arms.DOBLE] and apertura:return 1.45
   if gun==Arms.RIFLE:return 1.2
  "romero":
   if gun in [Arms.SHOTGUN,Arms.DOBLE]:return 1.18
  "romera":
   if gun==Arms.RIFLE:return 1.35
   if gun==Arms.LANZACOHETES:return .9
  "paloma","cantora_saetas":
   if gun==Arms.RIFLE:return 1.5
   if gun==Arms.BALLESTA:return 1.35
   if corte:return .75
  "demonio_alada":
   if gun==Arms.BALLESTA:return 1.65 if apertura else 1.35
   if gun==Arms.RIFLE:return 1.35
   if corte:return .75
  "nodriza","egilona":
   if gun in [Arms.RIFLE,Arms.BALLESTA]:return 1.3
   if corte:return .75
  "serpiente":
   if gun in [Arms.SHOTGUN,Arms.DOBLE]:return 1.4 if apertura else 1.15
   if gun==Arms.SIDEARM:return .8
  "comediante":
   if gun==Arms.RIFLE:return 1.25
   if corte and apertura:return 1.4
  "decapitado":
   if gun in [Arms.SHOTGUN,Arms.DOBLE]:return 1.3
   if gun==Arms.SIDEARM:return .8
  "bruja":
   if gun==Arms.RIFLE:return 1.3
   if gun in [Arms.SHOTGUN,Arms.DOBLE] and apertura:return 1.3
  "olivo":
   if gun==Arms.LANZACOHETES:return 1.35
   if corte:return 1.4 if apertura else 1.2
   if gun==Arms.SIDEARM:return .75
  "compania":
   if gun in [Arms.SHOTGUN,Arms.DOBLE]:return 1.3
   if gun==Arms.SIDEARM:return .8
  "trepador","trepador_mayor":
   if gun in [Arms.SHOTGUN,Arms.DOBLE]:return 1.4 if apertura else 1.3
  "fogonero":
   if e.get("pose_ley","") in Fogonero.HORNO:return Fogonero.ABIERTO
   if gun==Arms.LANZACOHETES:return 1.2
  "tonelero":
   if gun in [Arms.RIFLE,Arms.BALLESTA]:return 1.25
  "carretero":
   if gun==Arms.LANZACOHETES:return 1.35
   if gun in [Arms.SHOTGUN,Arms.DOBLE]:return 1.2
  "jabali":
   if gun in [Arms.SHOTGUN,Arms.DOBLE]:return 1.35
  "anima":
   if gun in [Arms.SIDEARM,Arms.RIFLE]:return 1.25
  "atlante","caballo","portador_trono":
   if gun==Arms.LANZACOHETES:return 1.35
   if gun==Arms.SIDEARM:return .7
  "cofrade","cofrade_maza","mayordomo_caos","herrero_yunque","nazareno_fuego","puntero_cruz":
   if apertura:return 1.45 if gun in [Arms.SHOTGUN,Arms.DOBLE] or corte else 1.18
   if corte or gun in [Arms.LANZACOHETES,Arms.BALLESTA]:return 1.15
   if gun==Arms.DOBLE:return .9
   return .55 if alias in ["cofrade_maza","mayordomo_caos","herrero_yunque"] else .70
 return 1.
# Daño unificado: un jefe absorbe golpes fuertes, tiene dos derribos
# obligatorios y no pierde su identidad ni concede baja hasta el final.
func reducir_vida(e,cantidad:float,remate=false):
 if not e.get("jefe_arcade",false):
  e.life-=cantidad;return
 var total:float=float(e.jefe_vida)
 var fase:int=int(e.get("jefe_fase",0))
 var golpe=minf(cantidad*.72,total*.115)
 var umbrales=[.70,.35,.10]
 if e.get("jefe_stun",0.)>0.:
  if fase==3:
   # Ejecución contextual explícita durante la caída final. Ningún daño
   # convencional, incluidas las herramientas, la concede por accidente.
   if remate and e.jefe_stun<=e.jefe_stun_total-.45:e.life=0.
   return
  var suelo:float=total*umbrales[fase]
  if e.has("jefe_aguante"):suelo=(suelo+total*umbrales[fase-1])*.5
  e.life=maxf(suelo,e.life-golpe*.55)
  return
 if e.has("jefe_aguante"):
  golpe=minf(golpe,e.jefe_aguante);e.jefe_aguante-=golpe
 e.life-=golpe
 if fase<3 and e.life<=total*umbrales[fase]:
  e.life=total*umbrales[fase];e.jefe_fase=fase+1
  e.jefe_stun_total=8.0 if e.jefe_fase==3 else 2.0
  e.jefe_stun=e.jefe_stun_total;e.charge=0.;e.release=0.;e.stride=0.
  e.delay=0.8
func reponer_aguante(sim,dt:float):
 for e in sim.enemies:
  if e.has("jefe_aguante"):e.jefe_aguante=minf(e.jefe_vida*TOPE_JEFE*.5,e.jefe_aguante+e.jefe_vida*TOPE_JEFE*dt)
# rival: el golpe es de otro demonio. Cuenta como baja, pero no marca acierto.
func dano(sim,d,p,e,cantidad:float,gun=-1,ejecucion=false,rival=false):
 if e.life<=0 or e.get("enterrado",false):return
 var efecto:int=0 if rival else d.debilidades.medir(self,e,gun)
 var m:float=multiplicador(e,gun)
 # El fuego, las ánimas y las explosiones también ganan con lo que sube tu daño: así se alimentan.
 if not rival and not ejecucion:cantidad*=float(p.get("arcade_dano",1.))
 if gun>=0 and not rival:cantidad*=d.bendiciones.golpe(m)
 if not ejecucion and e.get("brutal","") in d.cuadrilla.GREMIO:
  cantidad=d.cuadrilla.dano(sim,d,p,e,cantidad*m,gun,rival)/m
  if e.life<=0:return
 reducir_vida(e,cantidad*m,ejecucion)
 e.flash=.15
 e.golpes=int(e.get("golpes",0))+1
 e.impacto=e.p+Vector3.UP*e.get("brutal_altura",1.75)*.6
 if not rival:preload("res://noche/arcade/feedback.gd").registrar(p,3 if e.life<=0 else 1,1,efecto)
 if not rival:d.debilidades.golpe(self,d.demonios,p,e,gun,efecto)
 e.awake=true
 if e.life>0:return
 e.dead=1.05 if e.has("brutal") else .66;e.death=0;e.cut=false
 p.kills+=1
 d.baja(p,e)
func visibles(sim,origen:Vector3,radio:float)->Array:
 var candidatos=[]
 for e in sim.enemies:
  if e.life<=0 or e.get("arcade_held",false) or origen.distance_squared_to(e.p)>radio*radio:continue
  if sim.level.visible(origen+Vector3.UP*.65,e.p+Vector3.UP*.9):candidatos.append(e)
 candidatos.sort_custom(func(a,b):return a.p.distance_squared_to(origen)<b.p.distance_squared_to(origen))
 return candidatos
func fx(a:Vector3,b:Vector3,col:Color,radio=0.):
 if efectos.size()>=MAX_FX:efectos.pop_front()
 efectos.append({"a":a,"b":b,"c":col,"r":radio,"t":.28})
func pulso(sim,d,p,at:Vector3,radio:float,impacto:float,col:Color,gun=-1):
 fx(at,at,col,radio)
 graficos.crear(at+Vector3.UP*.65,graficos.EXPLOSION,clampf(radio*.92,1.8,4.2))
 d.infierno.explosion(at,radio)
 if d.naranjos:d.naranjos.encender_area(at,radio,impacto)
 # Una explosión es un solo acierto: manda la baja y el mejor de sus efectos.
 var efectos_golpe=[];var antes:int=p.kills
 for e in visibles(sim,at,radio):
  efectos_golpe.append(d.debilidades.medir(self,e,gun));dano(sim,d,p,e,impacto,gun)
 if not efectos_golpe.is_empty():
  p.arcade_confirm_kind=3 if p.kills>antes else 1
  p.arcade_confirm_count=efectos_golpe.size();p.arcade_confirm_efecto=d.debilidades.resumir(efectos_golpe)

func actualizar(_sim,_d,_p,dt):
 graficos.actualizar(dt)
 area.actualizar(_sim,dt)
 proyectiles.actualizar(dt)
 for e in efectos:e.t-=dt
 while not efectos.is_empty() and efectos[0].t<=0.:efectos.pop_front()

func montar(parent:Node3D):
 graficos.montar(parent)
 area.limpiar();area.montar(parent)
 proyectiles.montar(parent)
 if parent.has_node("PoderesResaca"):parent.get_node("PoderesResaca").free()
 vista=Node3D.new();vista.name="PoderesResaca";parent.add_child(vista)
 rings.clear()
 var torus=TorusMesh.new();torus.inner_radius=.93;torus.outer_radius=1.;torus.rings=24;torus.ring_segments=5
 for i in MAX_FX:
  var n=MeshInstance3D.new();n.mesh=torus
  var mat=StandardMaterial3D.new();mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  n.material_override=mat;n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  vista.add_child(n);n.hide();rings.append(n)
func render(_p):
 graficos.render(_p)
 area.render(_p)
 proyectiles.render(_p)
 if not is_instance_valid(vista):return
 for i in rings.size():
  var ring=rings[i]
  ring.visible=i<efectos.size() and efectos[i].r>0.
  if not ring.visible:continue
  var e=efectos[i]
  var radio=maxf(.01,e.r*(1.-e.t/.28))
  ring.material_override.albedo_color=e.c
  ring.position=e.a+Vector3.UP*.19;ring.scale=Vector3(radio,.6,radio)
