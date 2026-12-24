extends RefCounted
# Especies exclusivas del arcade. k conserva el contrato de la IA original;
# las propiedades separadas describen su tamaño y comportamiento ficticios.
# Únicamente los diseños propios de Andújar. Los sprites externos anteriores
# quedan fuera del elenco activo, también si se instaló un PK3 privado.
const ROOT_PROPIO="res://noche/arcade/recursos_propios/"
const Bordes=preload("res://noche/arcade/bordes.gd")
const Clan=preload("res://noche/cofradia.gd")
const ESPECIES={
 "romero":{"nombre":"ROMERO INFERNAL","ola":1,"k":0,"hp":64,"alto":2.14,"radio":.42,"vel":2.80,"lanz":true,"alcance":15.,"hold":7.5,"cd":2.55,"bolt":4,"dmg":11},
 "romera":{"nombre":"ROMERA INFERNAL","ola":2,"k":1,"hp":76,"alto":2.02,"radio":.40,"vel":3.25,"lanz":true,"alcance":16.,"hold":8.,"cd":2.48,"bolt":5,"dmg":13},
 "cofrade":{"nombre":"COFRADE INFERNAL","ola":4,"k":2,"hp":125,"alto":2.52,"radio":.54,"vel":2.35,"lanz":true,"alcance":16.,"hold":9.,"cd":3.10,"bolt":4,"dmg":18},
 "caballo":{"nombre":"CORCEL DEL INFIERNO","ola":6,"k":3,"hp":100,"alto":2.62,"radio":.68,"vel":4.45,"lanz":true,"alcance":10.5,"hold":3.2,"cd":2.75,"bolt":4,"dmg":16},
 "paloma":{"nombre":"PALOMA INFERNAL","ola":3,"k":5,"hp":36,"alto":.98,"radio":.36,"vel":4.85,"lanz":true,"alcance":12.,"hold":5.0,"cd":2.25,"bolt":5,"dmg":8,"flota":1.55},
 "cofrade_maza":{"nombre":"COFRADE DE LA MAZA","ola":7,"k":2,"hp":235,"alto":2.84,"radio":.67,"vel":1.85,"lanz":false,"alcance":3.0,"hold":1.35,"cd":2.85,"bolt":-1,"dmg":24}
}
const MAZA_WINDUP=.78
const MAZA_RELEASE=.42
const MAZA_MAX_VIVOS=2
const MAZA_MAX_OLA=2
const MAX_CADAVERES=36
const MAX_CENIZAS=8
const DURACION_CENIZA=2.2
const DURACION_MUERTE=1.70
var manifest:Dictionary={}
var raiz_recursos:=ROOT_PROPIO
static var cache:Dictionary={}
var vistos:Dictionary={}
var maza_ola=-1
var maza_apariciones=0

var cadaveres:Array[Sprite3D]=[]
var muertes:Array=[]
var orden_muerte:=0
var raiz:Node3D
func cargar():
 manifest.clear();vistos.clear();maza_ola=-1;maza_apariciones=0
 for alias in ESPECIES:
  var path=ROOT_PROPIO+alias+".json"
  if not FileAccess.file_exists(path):continue
  var raw=JSON.parse_string(FileAccess.get_file_as_string(path))
  if hoja_direccional(raw):manifest[alias]=raw

# Una hoja frontal o un recorte incompleto no puede entrar en la horda.
func hoja_direccional(raw)->bool:
 if not raw is Dictionary:return false
 var files:Dictionary=raw.get("files",{})
 var states:Dictionary=raw.get("states",{})
 var frames:Dictionary=raw.get("frames",{})
 if files.is_empty() or states.get("walk",[]).is_empty() or states.get("attack",[]).is_empty():return false
 for estado in ["walk","idle","attack","attack_alt","attack_sweep"]:
  for frame in states.get(estado,[]):
   var opciones:Dictionary=frames.get(frame,{})
   for ang in range(1,9):
    var ref:Dictionary=opciones.get(str(ang),{})
    if not files.has(ref.get("name","")):return false
 for item in files.values():
  if not ResourceLoader.exists(ROOT_PROPIO+str(item.file),"Texture2D"):return false
 return true

func nombre(alias:String)->String:
 return ESPECIES.get(alias,{}).get("nombre",alias)

func elegir(ronda:int,pendientes:int,rng:RandomNumberGenerator,elite:bool,pesados=0)->String:
 if manifest.is_empty():return ""
 if elite:
  var elegido="romero" if ronda%10==5 else "romera"
  if ronda<15:elegido="cofrade" if ronda>=4 else "romero"
  if manifest.has(elegido):return elegido
  for a in ["romero","romera","cofrade","caballo"]:
   if manifest.has(a):return a
  return ""
 # Pesado independiente: garantiza su presentación en la ola 7 y un máximo
 # de dos apariciones por ola y dos vivos. No entra en la rotación de jefes.
 if maza_ola!=ronda:maza_ola=ronda;maza_apariciones=0
 if manifest.has("cofrade_maza") and ronda>=ESPECIES.cofrade_maza.ola and pesados<MAZA_MAX_VIVOS and maza_apariciones<MAZA_MAX_OLA:
  if not vistos.has("cofrade_maza") or pendientes%23==0:
   vistos["cofrade_maza"]=true;maza_apariciones+=1;return "cofrade_maza"
 var opciones:Array=[]
 for alias in ESPECIES:
  if alias=="cofrade_maza" or not manifest.has(alias) or ESPECIES[alias].ola>ronda:continue
  if not vistos.has(alias):
   vistos[alias]=true;return alias
  opciones.append(alias)
 # Todos los actores normales usan la misma dirección artística.
 if opciones.is_empty():return ""
 return opciones[rng.randi_range(0,opciones.size()-1)]
func configurar(e,alias:String,ronda:int):
 var row=ESPECIES[alias]
 e.brutal=alias
 e.brutal_altura=row.alto
 e.brutal_radio=row.radio
 e.brutal_velocidad=row.vel
 e.brutal_alcance=row.alcance
 e.brutal_hold=row.hold
 e.brutal_cd=row.cd
 e.brutal_bolt=row.bolt
 e.brutal_dmg=ceili(row.dmg*minf(1.50,1.10+.025*ronda))
 e.brutal_flota=row.get("flota",0.)
 e.brutal_rumbo=Vector3.BACK
 e.brutal_cadaver=false
 e.lanzador_arcade=row.lanz
 e.life=roundi(row.hp*minf(1.7,.70+.045*ronda))
 if alias=="cofrade_maza":
  e.maza_tipo=0;e.maza_secuencia=0;e.maza_rumbo=Vector3.BACK

# La maza cambia de modo al comenzar cada nuevo ataque, no durante su fase.
# El rumbo queda fijado al avisar: salir del arco, alejarse o cubrirse evita daño.
func preparar_maza(e,target:Dictionary,dt:float)->int:
 if e.charge>0.:
  e.charge=maxf(0.,e.charge-dt)
  if e.charge>0.:return 1
  e.delay=e.brutal_cd;e.release=MAZA_RELEASE
  return 2
 if e.release>0.:return 1
 if target.is_empty() or e.delay>0. or e.flash>0. or e.p.distance_to(target.p)>e.brutal_alcance:return 0
 var rumbo:Vector3=target.p-e.p;rumbo.y=0.
 if rumbo.length_squared()<.001:return 0
 e.maza_rumbo=rumbo.normalized();e.brutal_rumbo=e.maza_rumbo
 e.maza_tipo=e.maza_secuencia%2;e.maza_secuencia+=1
 e.charge=MAZA_WINDUP;e.aim=target.p+Vector3.UP*1.08
 return 1

func golpe_maza(sim,d,e,target):
 var barrido=e.get("maza_tipo",0)==1
 var radio=3.0 if barrido else 2.35
 var origen:Vector3=e.p
 var rumbo:Vector3=e.get("maza_rumbo",Vector3.BACK)
 # Efecto visual en el pool común; sin luz, sin partículas ni proyectiles.
 d.resaca.fx(origen+rumbo*.7 if barrido else origen,origen,Color("#ff963e") if barrido else Color("#ff5a37"),radio)
 if target==null:return
 var delta:Vector3=target.p-origen
 if absf(delta.y)>.95:return
 delta.y=0.
 if delta.length()>radio:return
 if barrido and delta.length_squared()>.01 and delta.normalized().dot(rumbo)<.25:return
 if not sim.level.visible(origen+Vector3.UP*.8,target.p+Vector3.UP*.7):return
 if target.has("life"):
  if sim.players.has(1):d.resaca.dano(sim,d,sim.players[1],target,e.brutal_dmg)
 else:sim.wound(target,e.brutal_dmg if not barrido else maxi(1,e.brutal_dmg-4),origen-target.p)

func textura(alias:String,nombre:String)->Texture2D:
 var k=ROOT_PROPIO+alias+"/"+nombre
 if cache.has(k):return cache[k]
 var item:Dictionary=manifest[alias].files[nombre]
 var tex:Texture2D
 var path=ROOT_PROPIO+str(item.file)
 if ResourceLoader.exists(path,"Texture2D"):tex=ResourceLoader.load(path,"Texture2D")
 if tex!=null:cache[k]=tex
 return tex
func precargar():
 # PNG pequeños originales, una sola vez; nunca se lee disco en cada frame.
 for alias in manifest:
  for frame in manifest[alias].files:textura(alias,frame)
func info_frame(e,cam:Vector3,reloj:float,final=false)->Dictionary:
 var alias:String=e.get("brutal","")
 if not manifest.has(alias):return {}
 var data:Dictionary=manifest[alias]
 var estado="walk"
 var fase=0.
 if final or e.life<=0:
  estado="death";fase=1. if final else clampf(e.get("fase_muerte_visual",1.-e.dead/1.05),0.,.999)
 elif e.get("jefe_stun",0.)>0.:
  estado="death"
  var duracion:float=e.get("jefe_stun_total",2.6)
  var tiempo:float=clampf(duracion-e.jefe_stun,0.,duracion)
  var tramo:float=smoothstep(0.,.65,tiempo)*(1.-smoothstep(duracion-.95,duracion,tiempo))
  # Sólo se usan los primeros fotogramas de caída; jamás los de ceniza.
  var ultimo:int=maxi(1,int(data.states.death.size())-4)
  fase=(float(roundi(tramo*ultimo))+.25)/float(data.states.death.size())
 elif e.release>0. or (e.charge>0. and e.flash<=0.):
  estado="attack"
  # Cinco poses dibujadas: preparar, apuntar, fogonazo, retroceso, recuperar.
  # El fogonazo coincide con el release real de la simulación y no la carga.
  if e.release>0.:fase=.5 if e.release>.16 else (.7 if e.release>.07 else .95)
  else:fase=.1 if e.charge>.22 else .3
  if alias=="cofrade_maza":
   if e.get("maza_tipo",0)==1 and data.states.has("attack_sweep"):estado="attack_sweep"
   fase=lerpf(.50,.99,1.-clampf(e.release/MAZA_RELEASE,0.,1.)) if e.release>0. else lerpf(.03,.41,1.-clampf(e.charge/MAZA_WINDUP,0.,1.))
 elif e.flash>0.:
  estado="pain";fase=1.-clampf(e.flash/.12,0.,.999)
 elif alias=="paloma":fase=fposmod(reloj*2.7+float(e.id)*.19,1.)
 elif e.stride>.001:fase=fposmod(e.phase*.37,1.)
 elif data.states.has("idle"):estado="idle"

 var sec:Array=data.states.get(estado,[])
 if sec.is_empty():sec=data.states.walk
 var frame:String=sec[clampi(int(fase*sec.size()),0,sec.size()-1)]
 var ang=1
 if estado!="death":
  var rumbo:Vector3=e.get("brutal_rumbo",Vector3.BACK)
  var hacia=cam-e.p
  var a=Vector2(rumbo.x,rumbo.z);var b=Vector2(hacia.x,hacia.z)
  if a.length_squared()>.001 and b.length_squared()>.001:ang=1+posmod(roundi(a.angle_to(b)/(TAU/8.)),8)
 var opciones:Dictionary=data.frames[frame]
 var elegido=opciones.get("0",opciones.get(str(ang),opciones.get("1",opciones.values()[0])))
 var item:Dictionary=data.files[elegido.name]
 var tex=textura(alias,elegido.name)
 if tex==null:return {}
 return {"tex":tex,"item":item,"flip":elegido.flip,"escala":float(e.brutal_altura)/float(data.ref),"frame":frame,"angulo":ang}
func dibujar(sp:Sprite3D,e,cam:Vector3,reloj:float,final=false):
 var info=info_frame(e,cam,reloj,final)
 if info.is_empty():return false
 var data:Dictionary=info.item
 sp.texture=info.tex
 sp.region_enabled=true;sp.region_rect=Rect2(0,0,data.w,data.h)
 sp.pixel_size=info.escala;sp.flip_h=info.flip
 sp.alpha_scissor_threshold=.4
 sp.offset=Vector2((data.w*.5-data.ox)*(-1. if info.flip else 1.),0.)
 sp.position=e.p+Vector3.UP*(data.oy-data.h*.5)*info.escala
 if e.get("brutal","")=="cofrade_maza" and e.life>0 and e.charge<=0. and e.release<=0. and e.stride>.001:
  sp.position.y+=absf(sin(e.phase*.6))*.035
 Bordes.sprite(sp)
 sp.visible=true
 return true
func montar(parent:Node3D):
 if parent.has_node("CadaveresBrutal"):parent.get_node("CadaveresBrutal").free()
 cadaveres.clear();muertes.clear();orden_muerte=0
 raiz=Node3D.new();raiz.name="CadaveresBrutal";parent.add_child(raiz)
 for i in MAX_CADAVERES:
  var s=Sprite3D.new();s.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y;s.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
  s.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD;s.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  raiz.add_child(s);s.hide();cadaveres.append(s);muertes.append(null)

# El acontecimiento visual nace con la baja real, no depende de que el
# enemigo siga en la lista de simulación al llegar el siguiente fotograma.
func registrar_muerte(e)->bool:
 if e.get("arcade_muerte_registrada",false):return true
 if cadaveres.is_empty() or not e.has("p") or not e.has("id") or not e.has("k"):return false
 var indice=-1
 var ceniza_vieja=-1
 var animacion_vieja=-1
 for i in muertes.size():
  if muertes[i]==null:indice=i;break
  if muertes[i].terminada:
   if ceniza_vieja<0 or muertes[i].orden<muertes[ceniza_vieja].orden:ceniza_vieja=i
  elif animacion_vieja<0 or muertes[i].orden<muertes[animacion_vieja].orden:animacion_vieja=i
 if indice<0:indice=ceniza_vieja if ceniza_vieja>=0 else animacion_vieja
 if indice<0:return false
 e.arcade_muerte_registrada=true
 var copia:Dictionary=e.duplicate()
 copia.life=0
 orden_muerte+=1
 muertes[indice]={"e":copia,"t":0.,"orden":orden_muerte,"terminada":false,"t_ceniza":0.,"propio":manifest.has(copia.get("brutal","")),"origen":copia.p}
 cadaveres[indice].hide()
 return true

func ceniza_generica(sp:Sprite3D,e:Dictionary,cam:Vector3,reloj:float,suelo:float):
 if manifest.is_empty():sp.hide();return
 var ceniza=e.duplicate()
 ceniza.brutal=manifest.keys()[0]
 ceniza.brutal_altura=float(e.get("brutal_altura",Clan.display_height(e.k)))
 ceniza.p.y=suelo
 sp.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y;sp.basis=Basis.IDENTITY
 if dibujar(sp,ceniza,cam,reloj,true):sp.modulate=Color.WHITE

func avanzar_muertes(dt:float,cam:Vector3,reloj:float,nivel):
 if muertes.is_empty():return
 for i in muertes.size():
  var m=muertes[i]
  if m==null:continue
  if m.terminada:
   m.t_ceniza+=clampf(dt,0.,.12)
   if m.t_ceniza>=DURACION_CENIZA:
    cadaveres[i].hide();muertes[i]=null
   continue
  # Una pausa de nivel o un fotograma web lento no elimina la caída.
  m.t=minf(DURACION_MUERTE,m.t+clampf(dt,0.,.12))
  var fase=clampf(m.t/DURACION_MUERTE,0.,1.)
  var e:Dictionary=m.e
  if not m.has("suelo"):m.suelo=nivel.surface(m.origen.x,m.origen.z,m.origen.y)
  var suelo:float=m.suelo
  var sp=cadaveres[i]
  if m.propio:
   e.fase_muerte_visual=fase
   e.p=m.origen
   if m.origen.y>suelo+.05:e.p.y=lerpf(m.origen.y,suelo,smoothstep(0.,.38,fase))
   sp.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y;sp.basis=Basis.IDENTITY;sp.modulate=Color.WHITE
   dibujar(sp,e,cam,reloj,fase>=1.)
  elif fase<.60:
   # Infectados antiguos sin hoja de muerte propia: caída de la silueta
   # retro y oscurecimiento, sin reutilizar un monstruo prestado.
   var h:float=float(e.get("brutal_altura",Clan.display_height(e.k)))
   sp.billboard=BaseMaterial3D.BILLBOARD_DISABLED;sp.region_enabled=true;sp.offset=Vector2.ZERO
   Clan.dress(sp,e.k,false,Clan.Pose.DOWN,0.,h/Clan.display_height(e.k))
   var a=smoothstep(.04,.53,fase)*PI*.5
   var rumbo=cam-m.origen;rumbo.y=0.
   var yaw=atan2(rumbo.x,rumbo.z)
   sp.basis=Basis(Vector3.UP,yaw)*Basis(Vector3.RIGHT,-a)
   sp.position=Vector3(m.origen.x,suelo+.045+h*.5*cos(a),m.origen.z)
   sp.modulate=Color.WHITE.lerp(Color(.38,.17,.10),smoothstep(.35,.60,fase))
   Bordes.sprite(sp)
   sp.show()
  else:
   ceniza_generica(sp,e,cam,reloj,suelo)
  if fase>=1.:m.terminada=true
 # 36 animaciones simultáneas; sólo 8 cenizas breves, con caducidad.
 var finales:Array[int]=[]
 for i in muertes.size():
  if muertes[i]!=null and muertes[i].terminada:finales.append(i)
 if finales.size()>MAX_CENIZAS:
  finales.sort_custom(func(a,b):return muertes[a].orden<muertes[b].orden)
  for i in finales.size()-MAX_CENIZAS:
   var idx=finales[i];cadaveres[idx].hide();muertes[idx]=null
