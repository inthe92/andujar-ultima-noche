extends RefCounted
# Jefes sacados de leyendas de Andújar. Se van turnando: ninguno repite hasta que
# han salido todos, también entre partidas. Todos avisan antes de golpear: o con la postura o con un círculo en
# el suelo que no te sigue. Se mueven solos; partida.gd sólo les cede el turno.
const Arte=preload("res://noche/arcade/recursos_propios/atlas_sprite.gd")
const Clan=preload("res://noche/cofradia.gd")
const Fogonero=preload("res://noche/arcade/fogonero.gd")
const UP=Vector3.UP
const TIROS="res://noche/arcade/recursos_propios/proyectiles_leyendas.png"
const CELDA=112
const OLAS=[3,7,12,17]
const JEFES=["nodriza","serpiente","comediante","atlante","decapitado","bruja","olivo","compania"]
# Los que van en pareja necesitan un arsenal mínimo.
const DESDE={"atlante":7,"decapitado":7}
const PAREJAS={"atlante":["atlante",.62,.62],"decapitado":["egilona",.80,.45]}
const ENTRADA={"nodriza":"LA NODRIZA DE LA CASA CUNA","serpiente":"LA SERPIENTE DE LA JUDERÍA","comediante":"EL COMEDIANTE APESTADO","atlante":"LOS ATLANTES DE DON GOME","decapitado":"EL DECAPITADO Y EGILONA","bruja":"LA BRUJA DE ANDÚJAR","olivo":"EL BANDOLERO DEL OLIVO","compania":"LA SANTA COMPAÑA DEL ALTOZANO","fogonero":"EL FOGONERO"}
# Quién más tiene que estar cargado cuando salen.
const SEQUITO={"atlante":["atlante"],"decapitado":["decapitado","egilona"],"compania":["compania","anima"]}
const FURIA={"atlante":"ATLANTE ENFURECIDO","decapitado":"DECAPITADO SIN CONSUELO","egilona":"EGILONA DE LUTO"}
# Primera celda de estos proyectiles dentro de la numeración de los rituales.
const LLAVES=12
const VENENO=13
const PIEDRA=14
const CABEZA=15
const PESTE=16
const CALAVERA=17
const ACEITUNAS=18
const LLAMA=19
const RAICES=20 # sólo dibujo, no es un proyectil
const BRASA=21
const SOPLO=22
# prep y dura en segundos; de y a, distancia a la que lo intenta.
const ATAQUES={
 "nodriza":{
  "llaves":{"prep":.75,"dura":.40,"poses":["ACCION1","ACCION2"],"de":4.2,"a":19.,"tipo":"abanico","n":3,"abre":.17,"arte":LLAVES,"clase":4,"vel":11.},
  "brazos":{"prep":.80,"dura":.45,"poses":["ACCION5","ACCION6"],"de":0.,"a":4.6,"tipo":"cono","radio":4.6,"arco":.45},
  "grito":{"prep":.85,"dura":.90,"poses":["ACCION3","ACCION4"],"de":0.,"a":22.,"tipo":"grito","cada":11.}},
 "serpiente":{
  "mordisco":{"prep":.60,"dura":.35,"poses":["ACCION1","ACCION2"],"de":0.,"a":4.2,"tipo":"cono","radio":4.2,"arco":.35,"salto":1.1},
  "veneno":{"prep":.70,"dura":.45,"poses":["ACCION3","ACCION4"],"de":3.8,"a":18.,"tipo":"abanico","n":3,"abre":.13,"arte":VENENO,"clase":5,"vel":12.},
  "tierra":{"prep":.55,"dura":.55,"poses":["ACCION5","ACCION6"],"de":0.,"a":40.,"tipo":"tierra","radio":2.7,"cada":7.}},
 "bruja":{
  "calavera":{"prep":.75,"dura":.45,"poses":["ACCION1","ACCION2"],"de":3.4,"a":20.,"tipo":"abanico","n":1,"abre":.34,"arte":CALAVERA,"clase":5,"vel":8.5,"sigue":1.1},
  "cuervos":{"prep":.80,"dura":.55,"poses":["ACCION3","ACCION4"],"de":0.,"a":16.,"tipo":"abanico","n":5,"abre":.24,"arte":8,"clase":4,"vel":9.5},
  "humo":{"prep":.60,"dura":.45,"poses":["ACCION5","ACCION6"],"de":0.,"a":40.,"tipo":"humo","cada":6.5}},
 "olivo":{
  "trabuco":{"prep":.85,"dura":.45,"poses":["ACCION1","ACCION2"],"de":3.6,"a":15.,"tipo":"abanico","n":5,"abre":.12,"arte":ACEITUNAS,"clase":4,"vel":13.},
  "ramas":{"prep":.95,"dura":.55,"poses":["ACCION3","ACCION4"],"de":0.,"a":4.4,"tipo":"area","radio":3.9},
  "raices":{"prep":.90,"dura":.40,"poses":["ACCION5","ACCION6"],"de":3.,"a":22.,"tipo":"raices","radio":2.3,"cada":5.}},
 "compania":{
  "cruz":{"prep":1.0,"dura":.55,"poses":["ACCION1","ACCION2"],"de":0.,"a":4.4,"tipo":"area","radio":3.9},
  "barrido":{"prep":.75,"dura":.45,"poses":["ACCION1","ACCION6"],"de":0.,"a":4.4,"tipo":"cono","radio":4.4,"arco":.20},
  "llama":{"prep":.75,"dura":.45,"poses":["ACCION3","ACCION4"],"de":3.6,"a":19.,"tipo":"abanico","n":3,"abre":.18,"arte":LLAMA,"clase":5,"vel":10.},
  "campana":{"prep":.90,"dura":.90,"poses":["ACCION5","ACCION5"],"de":0.,"a":24.,"tipo":"grito","siervo":"anima","cada":10.}},
 "atlante":{
  "mazazo":{"prep":1.0,"dura":.55,"poses":["ACCION1","ACCION2"],"de":0.,"a":4.2,"tipo":"area","radio":3.7},
  "barrido":{"prep":.85,"dura":.45,"poses":["ACCION3","ACCION4"],"de":0.,"a":4.4,"tipo":"cono","radio":4.4,"arco":.20},
  "pedrada":{"prep":.90,"dura":.45,"poses":["ACCION5","ACCION6"],"de":5.,"a":20.,"tipo":"abanico","n":1,"abre":0.,"arte":PIEDRA,"clase":4,"vel":13.}},
 "decapitado":{
  "tajo":{"prep":.70,"dura":.40,"poses":["ACCION1","ACCION2"],"de":0.,"a":3.9,"tipo":"cono","radio":3.9,"arco":.25,"salto":.8},
  "cabeza":{"prep":.70,"dura":.35,"poses":["ACCION3","ACCION4"],"de":3.6,"a":17.,"tipo":"cabeza","arte":CABEZA,"clase":4,"vel":13.}},
 "egilona":{
  "cura":{"prep":1.7,"dura":.80,"poses":["ACCION1","ACCION2"],"de":0.,"a":40.,"tipo":"cura","cada":9.},
  "llanto":{"prep":.90,"dura":.60,"poses":["ACCION1","ACCION3"],"de":0.,"a":4.2,"tipo":"area","radio":3.6},
  "pena":{"prep":.75,"dura":.45,"poses":["ACCION1","ACCION3"],"de":4.,"a":18.,"tipo":"abanico","n":3,"abre":.20,"arte":2,"clase":5,"vel":9.}},
 "comediante":{
  "bastonazo":{"prep":.60,"dura":.40,"poses":["ACCION1","ACCION6"],"de":0.,"a":3.8,"tipo":"cono","radio":3.8,"arco":.25,"salto":.9},
  "chispas":{"prep":.75,"dura":.45,"poses":["ACCION1","ACCION2"],"de":3.4,"a":18.,"tipo":"abanico","n":3,"abre":.16,"arte":0,"clase":4,"vel":10.},
  "peste":{"prep":.65,"dura":.80,"poses":["ACCION3","ACCION5"],"de":2.5,"a":18.,"tipo":"peste","arte":PESTE,"clase":6,"vel":7.,"cada":5.}},
 # No entra en el turno de los demás: es el final de La Subida. Sus tipos, en fogonero.gd.
 "fogonero":{
  "mazazo":{"prep":1.0,"dura":.60,"poses":["ALZA","GOLPE"],"de":0.,"a":5.,"tipo":"area","radio":4.3},
  "latigo":{"prep":.85,"dura":.50,"poses":["LATIGO","BARRE"],"de":0.,"a":5.4,"tipo":"cono","radio":5.4,"arco":.20},
  "gancho":{"prep":.95,"dura":2.,"poses":["VOLTEA","GANCHO"],"de":5.5,"a":15.,"tipo":"gancho","cada":7.},
  "horno":{"prep":1.0,"dura":1.3,"poses":["ABRE","BOLAS"],"de":4.,"a":22.,"tipo":"abanico","n":3,"abre":.20,"arte":BRASA,"clase":5,"vel":9.},
  "aliento":{"prep":.90,"dura":1.7,"poses":["PRENDE","ALIENTO"],"de":0.,"a":9.,"tipo":"aliento","arte":SOPLO,"clase":5,"vel":11.,"cada":6.,"fase":1},
  "carrera":{"prep":.85,"dura":3.,"poses":["CARGA","CORRE"],"de":6.,"a":17.,"tipo":"carrera","cada":6.,"fase":1}}
}
const RESPIRO=.80 # entre un ataque y otro
const FASE_RAPIDA=2
const CURA=.10
const TOPES=[1.,.70,.35,.10] # la cura no deshace un derribo ya ganado
const CORTE=.05
const MAX_SIERVOS=3
const SIERVOS_TOTAL=9
const TUNEL=9.5
const NUBES=5
const NUBE_VIDA=4.5
const NUBE_RADIO=1.65
const HUELLAS=64
const HUELLA_VIDA=45.
const BROTE_VIDA=.9
const BROTES=15
static var vistos:Array=[] # los que ya han salido en esta vuelta
static var ruta:="" # vacía: sólo memoria
var orden:Array=[]
var jefes:Array=[]
var nubes:Array=[]
var cabezas:Dictionary={}
var pestes:Array=[]
var siguen:Array=[]
var brotes:Array=[]
var huellas:Array=[]
var huella_t:=0.
var leccion:=false
var fogon:=false # este mapa acaba con el Fogonero
var fijo:Dictionary={} # oleada -> jefe que siempre sale en ella
var siervos:=0
var nivel
var apagon:=0.
var apagado:=0.
var hilo:Array=[]
var vista:Node3D
var sprites:Array=[]
var puas:Array=[]
var pisadas:MultiMeshInstance3D
var rayo:MeshInstance3D
var nana:AudioStreamPlayer3D
var brillo_base:=-1.
var ambiente_base:=-1.

func barajar(rng:RandomNumberGenerator):
 var bolsa:Array=JEFES.duplicate()
 for i in range(bolsa.size()-1,0,-1):
  var j=rng.randi_range(0,i);var x=bolsa[i];bolsa[i]=bolsa[j];bolsa[j]=x
 # Primero los que faltan por salir en esta vuelta.
 bolsa=bolsa.filter(func(a):return a not in vistos)+bolsa.filter(func(a):return a in vistos)
 # La primera leyenda sale en la ola 3: nada de parejas.
 for i in bolsa.size():
  if DESDE.get(bolsa[i],0)<=OLAS[0]:bolsa.push_front(bolsa.pop_at(i));break
 orden=bolsa.slice(0,OLAS.size())
# Sólo cuenta quien llega a pisar la plaza, no a quien le tocaba más tarde.
static func presentar(alias:String):
 if alias not in JEFES or alias in vistos:return
 vistos.append(alias)
 if vistos.size()>=JEFES.size():vistos=[alias]
 if ruta.is_empty():return
 var f=FileAccess.open(ruta,FileAccess.WRITE)
 if f:f.store_string(JSON.stringify({"vistos":vistos}))
static func recordar(path:String):
 ruta=path;vistos=[]
 if not FileAccess.file_exists(ruta):return
 var json=JSON.new()
 if json.parse(FileAccess.get_file_as_string(ruta))!=OK or not json.data is Dictionary:return
 var leidos=json.data.get("vistos")
 if leidos is Array:
  for a in JEFES:
   if a in leidos and vistos.size()<JEFES.size()-1:vistos.append(a)
static func valido(v)->bool:
 return v is Array and v.size()==OLAS.size() and v.all(func(a):return a is String and a in JEFES)
func jefe_de(ronda:int)->String:
 if fijo.has(ronda):return fijo[ronda]
 var i=OLAS.find(ronda)
 return orden[i] if i>=0 and i<orden.size() else ""
func limpiar():
 jefes.clear();nubes.clear();cabezas.clear();pestes.clear();siguen.clear();brotes.clear();huellas.clear();hilo.clear();siervos=0;apagon=0.;huella_t=0.
static var todas:=false # en ordenador se leen todas en la pantalla de carga
# Las láminas del jefe se cargan de una en una desde la oleada anterior.
func precargar(dem,ronda:int):
 var pronto={"anima":true}
 for o in [ronda,ronda+1]:
  var a=jefe_de(o)
  for alias in SEQUITO.get(a,[a]):pronto[alias]=true
 if not todas:
  for alias in JEFES+["egilona"]:
   if not pronto.has(alias):dem.olvidar(alias)
 for o in [ronda,ronda+1]:
  var a=jefe_de(o)
  if a.is_empty():continue
  for alias in SEQUITO.get(a,[a]):
   if not dem.manifest.has(alias):continue
   for frame in dem.manifest[alias].files:
    if not dem.cache.has(dem.ROOT_PROPIO+alias+"/"+frame) and not dem.cola_precarga.slice(dem.siguiente_precarga).any(func(f):return f.alias==alias and f.frame==frame):
     dem.cola_precarga.insert(dem.siguiente_precarga,{"alias":alias,"frame":frame,"ola":ronda})

# --- Entrada y caída ---------------------------------------------------------
func preparar(e):
 e.ley={"ataque":"","ultimo":"","paso":0,"t":0.,"fase":0,"espera":{},"vida":0.,"rumbo":Vector3.BACK,"sitio":Vector3.ZERO,"repite":0,"ciego":0.}
 e.pose_ley="";e.enterrado=false;e.enfurecido=false
 jefes.append(e)
 if e.brutal=="nodriza":apagon=2.6
func pareja_viva(e):
 for o in jefes:
  if o.id!=e.id and o.life>0.:return o
 return null
# Devuelve true si aún queda otro jefe en pie.
var caidas:Array=[] # las que acaban de caer, para abrir su mejora
func baja(d,e)->bool:
 caidas.append(e.brutal)
 var o=pareja_viva(e)
 if o!=null:
  o.enfurecido=true;o.brutal_velocidad*=1.35;o.jefe_nombre=FURIA.get(o.brutal,o.jefe_nombre)
  if o.get("jefe_stun",0.)<=0.:cancelar(o);o.delay=.35
  return true
 if e.brutal=="nodriza":rastro(d,e)
 return false
func cancelar(e):
 var l=e.ley
 l.ataque="";l.paso=0;l.t=0.;l.repite=0
 e.pose_ley="";e.charge=0.;e.release=0.
 if e.enterrado:e.enterrado=false;e.arcade_held=false
 cabezas.erase(e.id)

# --- Comportamiento ----------------------------------------------------------
func visible(sim,e,p)->bool:
 return p.hp>0 and p.p.y>=0. and sim.level.visible(e.p+UP*1.4,p.p+UP*1.08)
func ritmo(e)->float:
 return (.82 if int(e.jefe_fase)>=FASE_RAPIDA else 1.)*(.75 if e.enfurecido else 1.)
func mover(sim,d,e,dt:float):
 var l=e.ley
 if not sim.players.has(1):return
 var p=sim.players[1]
 e.awake=true;e.last_seen=p.p;e.memory=60.
 if int(e.jefe_fase)!=int(l.fase):l.fase=int(e.jefe_fase);cancelar(e);Fogonero.rugir(sim,d,e)
 if e.brutal=="fogonero" and Fogonero.rugiendo(sim,e,dt):return
 for k in l.espera:l.espera[k]=maxf(0.,l.espera[k]-dt)
 var ve=visible(sim,e,p);var dist:float=e.p.distance_to(p.p)
 if l.ataque=="":
  e.delay=maxf(0.,e.delay-dt)
  l.ciego=0. if ve else l.ciego+dt
  if p.hp>0 and e.delay<=0.:
   var a=elegir(sim,d,e,ve,dist)
   if a!="":iniciar(sim,d,e,p,a);return
  mirar(e,p)
  var walk:Vector3=sim.combat_heading(e,p.p,dist,dt) if ve else sim.seek(e,p.p,dt)
  sim.move_enemy(e,walk,dt)
  return
 var row:Dictionary=ATAQUES[e.brutal][l.ataque]
 if row.tipo in Fogonero.TIPOS:Fogonero.mover(self,sim,d,e,p,row,dt);return
 l.t-=dt
 match int(l.paso):
  0: # aviso
   e.charge=maxf(.01,l.t)
   if row.tipo=="cura" and l.vida-e.life>e.jefe_vida*CORTE:
    cancelar(e);e.delay=1.6;l.espera["cura"]=4.
    d.anuncio="¡CURA CORTADA!";d.aviso=1.4
    return
   if row.tipo in ["cono","area"] or l.t>.25:mirar(e,p,row.tipo in ["cono","area"])
   if l.t<=0.:golpear(sim,d,e,p,row)
  1: # golpe
   e.release=maxf(.01,l.t)
   if row.get("salto",0.)>0. and l.t>row.dura*.45:sim.move_enemy(e,l.rumbo,dt,row.salto/(row.dura*.55));return
   if l.t<=0.:terminar(sim,d,e,p,row);return
  2:tunel(sim,d,e,p,dt)
  3: # va a salir: círculo fijo en el suelo
   e.charge=maxf(.01,l.t)
   if l.t<=0.:emerger(sim,d,e,p,row)
  4: # la cabeza sigue en el aire
   e.pose_ley="ACCION5"
   if not cabezas.has(e.id) or l.t<=0.:l.paso=1;l.t=.32;e.pose_ley="ACCION6"
 if int(l.paso)!=2 and l.ataque!="":sim.move_enemy(e,Vector3.ZERO,dt)
func mirar(e,p,fijo:=false):
 if fijo:e.brutal_rumbo=e.ley.rumbo;return
 var v:Vector3=p.p-e.p;v.y=0.
 if v.length_squared()>.01:e.brutal_rumbo=v.normalized()
func elegir(sim,d,e,ve:bool,dist:float)->String:
 var l=e.ley;var bolsa:Array=[]
 for a in ATAQUES[e.brutal]:
  var row:Dictionary=ATAQUES[e.brutal][a]
  if float(l.espera.get(a,0.))>0. or dist<row.de or dist>row.a or int(e.jefe_fase)<int(row.get("fase",0)):continue
  match row.tipo:
   "carrera":
    if not ve or not Fogonero.despejado(sim,e,sim.players[1]):continue
   "tierra","humo":
    # También es su manera de llegar si te escondes.
    if not ve and l.ciego<1.8:continue
   "grito":
    if not ve or siervos>=SIERVOS_TOTAL or d.vivos(sim)-1>=MAX_SIERVOS:continue
   "cura":
    var o=pareja_viva(e)
    if o==null or o.get("jefe_stun",0.)>0. or o.life>=o.jefe_vida*TOPES[int(o.jefe_fase)]*.92:continue
    return a
   _:
    if not ve:continue
  bolsa.append(a)
 if bolsa.size()>1:bolsa.erase(l.ultimo)
 return bolsa[d.rng.randi_range(0,bolsa.size()-1)] if not bolsa.is_empty() else ""
func iniciar(sim,d,e,p,a:String):
 var l=e.ley;var row:Dictionary=ATAQUES[e.brutal][a]
 var rumbo:Vector3=p.p-e.p;rumbo.y=0.
 l.rumbo=rumbo.normalized() if rumbo.length_squared()>.01 else Vector3.BACK
 l.ataque=a;l.ultimo=a;l.paso=0;l.t=row.prep*ritmo(e);l.vida=e.life
 l.repite=1 if a=="tierra" and int(e.jefe_fase)>=1 else (1+mini(2,int(e.jefe_fase)) if a=="raices" else 0)
 if row.has("cada"):l.espera[a]=row.cada
 e.brutal_rumbo=l.rumbo;e.charge=l.t;e.release=0.;e.pose_ley=row.poses[0];e.stride=0.
 # Sin sitio para avisar en el suelo no hay golpe.
 if row.tipo=="area" and not d.resaca.area.iniciar(e.id,e.p,row.radio,l.t):cancelar(e);e.delay=.2
 if row.tipo=="raices":brotar(sim,d,e,p,row)
 if e.brutal=="fogonero":Fogonero.iniciar(d,e,a)
# El círculo se queda donde estabas: moverse basta.
func brotar(sim,d,e,p,row:Dictionary):
 e.ley.sitio=Vector3(p.p.x,sim.level.surface(p.p.x,p.p.z,p.p.y),p.p.z)
 if not d.resaca.area.iniciar(e.id,e.ley.sitio,row.radio,e.ley.t):cancelar(e);e.delay=.2
func golpear(sim,d,e,p,row:Dictionary):
 var l=e.ley
 l.paso=1;l.t=row.dura;e.charge=0.;e.release=row.dura;e.pose_ley=row.poses[1]
 match row.tipo:
  "cono":
   d.resaca.fx(e.p+l.rumbo*.8,e.p,Color("#ff963e"),row.radio)
   herir(sim,e,e.p,row.radio,l.rumbo,row.arco)
  "area":
   d.resaca.fx(e.p,e.p,Color("#ff5a37"),row.radio);d.resaca.area.impacto(e.id,e.p,row.radio)
   herir(sim,e,e.p,row.radio)
  "abanico":
   disparar(sim,e,p,row,row.n+(2 if int(e.jefe_fase)>=FASE_RAPIDA and (row.n>1 or row.has("sigue")) else (1 if e.enfurecido else 0)))
  "cabeza":
   var b=disparar(sim,e,p,row,1)
   if not b.is_empty():
    b.life=3.2;cabezas[e.id]={"b":b,"ida":clampf(e.p.distance_to(p.p)/row.vel+.18,.35,1.15)}
  "peste":
   for i in (2 if int(e.jefe_fase)>=1 else 1):
    var b=disparar(sim,e,p,row,1,float(i)*.5*(1. if d.rng.randf()<.5 else -1.))
    if not b.is_empty():pestes.append(b)
  "grito":
   apagon=maxf(apagon,2.);d.resaca.fx(e.p,e.p,Color("#c9b8ff"),7.)
   llamar(sim,d,e,p,row.get("siervo",""))
  "raices":
   d.resaca.fx(l.sitio,l.sitio,Color("#c98a4a"),row.radio);d.resaca.area.impacto(e.id,l.sitio,row.radio)
   herir(sim,e,l.sitio,row.radio)
   for i in 5:
    var giro=TAU*float(i)/5.+d.rng.randf()*.5;var at:Vector3=l.sitio+Vector3(cos(giro),0,sin(giro))*row.radio*(.35 if i==0 else .72)
    if brotes.size()>=BROTES:brotes.pop_front()
    brotes.append({"p":Vector3(at.x,sim.level.surface(at.x,at.z,l.sitio.y),at.z),"t":BROTE_VIDA,"lado":i%2==0})
  "humo":
   var at=escondite(sim,d,e,p)
   for q in [e.p,at]:
    d.resaca.graficos.crear(q+UP*1.1,d.resaca.graficos.HUMO,3.6)
   e.p=at;e.vy=0.;e.stride=0.;mirar(e,p)
  "cura":
   var o=pareja_viva(e)
   if o!=null:
    o.life=maxf(o.life,minf(o.life+o.jefe_vida*CURA,o.jefe_vida*TOPES[int(o.jefe_fase)]))
    d.resaca.fx(o.p,o.p,Color("#ffd84a"),2.6)
    hilo=[e.id,o.id,row.dura]
  "tierra":
   e.enterrado=true;e.arcade_held=true;e.release=0.;l.paso=2;l.t=1.15*ritmo(e);l.polvo=0.
   d.resaca.graficos.crear(e.p+UP*.6,d.resaca.graficos.HUMO,3.)
func terminar(sim,d,e,p,row:Dictionary):
 var l=e.ley
 if row.tipo=="cabeza" and cabezas.has(e.id):l.paso=4;l.t=3.;e.release=0.;return
 if row.tipo=="raices" and l.repite>0 and p.hp>0:
  l.repite-=1;l.paso=0;l.t=.62*ritmo(e);e.charge=l.t;e.pose_ley=row.poses[0];e.release=0.
  brotar(sim,d,e,p,row);return
 if row.tipo=="tierra" and l.repite>0 and p.hp>0:
  l.repite-=1;l.paso=0;l.t=.35;e.pose_ley=row.poses[0];e.release=0.;return
 cancelar(e);e.delay=RESPIRO*ritmo(e)
# Reaparece a la vista y a media distancia, nunca encima.
func escondite(sim,d,e,p)->Vector3:
 var mejor:Vector3=e.p;var nota=-INF
 for i in 40:
  if d.puntos.is_empty():break
  var q:Vector3=d.puntos[d.rng.randi_range(0,d.puntos.size()-1)]
  var lejos:float=q.distance_to(p.p)
  if lejos<5. or lejos>14. or sim.level.blocked(q,.8):continue
  if not sim.level.visible(q+UP*1.4,p.p+UP*1.08):continue
  var n:float=minf(q.distance_to(e.p),10.)-absf(lejos-8.)
  if n>nota:nota=n;mejor=q
 return mejor
# Bajo los adoquines: el polvo delata por dónde viene.
func tunel(sim,d,e,p,dt:float):
 var l=e.ley
 var v:Vector3=p.p-e.p;v.y=0.
 if v.length()>.6:sim.move_enemy(e,sim.seek(e,p.p,dt),dt,TUNEL)
 e.stride=0.;l.polvo-=dt
 if l.polvo<=0.:
  l.polvo=.13;d.resaca.graficos.crear(e.p+UP*.35,d.resaca.graficos.HUMO,1.5)
 if l.t>0.:return
 var row:Dictionary=ATAQUES.serpiente.tierra
 var at:Vector3=Vector3(p.p.x,sim.level.surface(p.p.x,p.p.z,p.p.y),p.p.z)
 if sim.level.blocked(at,.8) or absf(at.y-e.p.y)>1.2:
  var cerca=INF
  for q in d.puntos:
   var m:float=q.distance_squared_to(p.p)
   if m<cerca and not sim.level.blocked(q,.8):cerca=m;at=q
 e.p=at;e.vy=0.;l.sitio=at;l.paso=3;l.t=.78*ritmo(e);e.charge=l.t
 d.resaca.area.iniciar(e.id,at,row.radio,l.t)
func emerger(sim,d,e,p,row:Dictionary):
 var l=e.ley
 e.enterrado=false;e.arcade_held=false;e.p=l.sitio
 l.paso=1;l.t=row.dura;e.charge=0.;e.release=row.dura;e.pose_ley=row.poses[1];mirar(e,p)
 d.resaca.area.impacto(e.id,e.p,row.radio);d.resaca.fx(e.p,e.p,Color("#ff5a37"),row.radio)
 d.resaca.graficos.crear(e.p+UP*.7,d.resaca.graficos.HUMO,3.4)
 herir(sim,e,e.p,row.radio)
func herir(sim,e,origen:Vector3,radio:float,rumbo:=Vector3.ZERO,arco:=-1.):
 for q in sim.players.values():
  var delta:Vector3=q.p-origen
  if q.hp<=0 or absf(delta.y)>1.1:continue
  delta.y=0.
  if delta.length()>radio or (arco>-1. and delta.length_squared()>.16 and delta.normalized().dot(rumbo)<arco):continue
  if sim.level.visible(origen+UP*.8,q.p+UP*.7):sim.wound(q,e.brutal_dmg,origen-q.p)
func disparar(sim,e,p,row:Dictionary,n:int,giro:=0.)->Dictionary:
 var at:Vector3=e.p+UP*e.brutal_altura*.55
 var hacia:Vector3=p.p+UP*1.08-at;var b:Dictionary={}
 for i in n:
  if sim.bolts.size()>=Clan.BOLT_CAP:break
  var rumbo=hacia.normalized().rotated(UP,giro+(float(i)-float(n-1)*.5)*float(row.get("abre",0.)))
  b={"kind":row.clase,"p":at,"v":rumbo*row.vel,"g":0.,"life":minf(4.,hacia.length()/row.vel+.45),"dmg":e.brutal_dmg,"owner":e.id,"familia":e.brutal,"arte_proyectil":row.arte}
  sim.bolts.append(b)
  if row.has("sigue"):siguen.append([b,float(row.sigue)])
 return b
# El grito trae refuerzos y los azuza.
func llamar(sim,d,e,p,alias:=""):
 for i in 2 if int(e.jefe_fase)<FASE_RAPIDA else 3:
  if siervos>=SIERVOS_TOTAL or d.vivos(sim)-1>=MAX_SIERVOS:break
  var at:Vector3=d.punto(sim,p)
  if at==Vector3.INF:break
  siervos+=1
  if alias!="":d.nacer(sim,p,at,alias);continue
  var s=d.nacer(sim,p,at,["romero","romera"][d.rng.randi_range(0,1)])
  s.lanzador_arcade=false;s.brutal_bolt=-1;s.brutal_hold=1.35;s.brutal_alcance=2.1;s.brutal_velocidad*=1.25

# --- Lo que queda suelto -------------------------------------------------------
func actualizar(sim,d,p,dt:float):
 nivel=sim.level
 apagon=maxf(0.,apagon-dt)
 for id in cabezas.keys():
  var c=cabezas[id];var dueno=null
  for e in jefes:
   if e.id==id and e.life>0.:dueno=e
  if dueno==null or not sim.bolts.any(func(b):return is_same(b,c.b)):
   cabezas.erase(id);continue
  c.ida-=dt
  if c.ida<=0.:
   var mano:Vector3=dueno.p+UP*dueno.brutal_altura*.55
   if c.b.p.distance_to(mano)<1.:
    for i in sim.bolts.size():
     if is_same(sim.bolts[i],c.b):sim.bolts.remove_at(i);break
    cabezas.erase(id)
   else:c.b.v=(mano-c.b.p).normalized()*15.
 # La calavera corrige el rumbo un momento y luego sigue recta.
 for i in range(siguen.size()-1,-1,-1):
  var c=siguen[i];c[1]-=dt
  if c[1]<=0. or not sim.bolts.any(func(b):return is_same(b,c[0])):siguen.remove_at(i);continue
  var v:Vector3=c[0].v;var meta:Vector3=(p.p+UP*1.08-c[0].p).normalized();var va=v.normalized()
  var giro=va.angle_to(meta)
  if giro>.001 and giro<PI-.01:c[0].v=va.slerp(meta,minf(1.,1.1*dt/giro))*v.length()
 for i in range(brotes.size()-1,-1,-1):
  brotes[i].t-=dt
  if brotes[i].t<=0.:brotes.remove_at(i)
 # La nube se queda donde acaba el proyectil.
 for i in range(pestes.size()-1,-1,-1):
  var b=pestes[i]
  if sim.bolts.any(func(o):return is_same(o,b)):continue
  pestes.remove_at(i)
  if nubes.size()>=NUBES:nubes.pop_front()
  nubes.append({"p":Vector3(b.p.x,sim.level.surface(b.p.x,b.p.z,b.p.y),b.p.z),"t":NUBE_VIDA,"tic":.35})
 for i in range(nubes.size()-1,-1,-1):
  var n=nubes[i];n.t-=dt;n.tic-=dt
  if n.t<=0.:nubes.remove_at(i);continue
  if n.tic>0.:continue
  n.tic=.6
  var v:Vector3=p.p-n.p
  if n.t>.5 and absf(v.y)<1.6 and Vector2(v.x,v.z).length()<NUBE_RADIO:sim.wound(p,6,-v)
 if not hilo.is_empty():
  hilo[2]-=dt
  if hilo[2]<=0.:hilo=[]
 if not huellas.is_empty():
  huella_t+=dt
  if huella_t>HUELLA_VIDA:huellas.clear()
# Al caer la Nodriza callan los niños; sus pisadas llevan a lo que guardaban.
func rastro(d,e):
 var l=nivel
 if l==null:return
 var mejor:Array=[];var desde=l.nodes.get_closest_point(e.p)
 if desde<0:return
 var lejos=d.puntos.filter(func(q):return q.distance_to(e.p)>9. and q.distance_to(e.p)<17.)
 for i in mini(14,lejos.size()):
  var q:Vector3=lejos[d.rng.randi_range(0,lejos.size()-1)]
  var ruta=l.nodes.get_point_path(desde,l.nodes.get_closest_point(q))
  var largo=0.
  for j in range(1,ruta.size()):largo+=ruta[j].distance_to(ruta[j-1])
  if ruta.size()>1 and largo<28. and largo>8. and (mejor.is_empty() or not l.visible(e.p+UP,q+UP)):mejor=Array(ruta)
 if mejor.is_empty():return
 huellas.clear();huella_t=0.
 var resto=.6;var pie=1.
 for j in range(1,mejor.size()):
  var a:Vector3=mejor[j-1];var b:Vector3=mejor[j];var tramo=a.distance_to(b)
  if tramo<.01:continue
  var rumbo=(b-a)/tramo
  while resto<tramo and huellas.size()<HUELLAS:
   var at=a+rumbo*resto+rumbo.cross(UP).normalized()*.13*pie
   at.y=l.surface(at.x,at.z,at.y)
   huellas.append([at,atan2(rumbo.x,rumbo.z),pie]);pie=-pie;resto+=.44
  resto-=tramo
 if d.acciones.premios.size()>=d.acciones.MAX_PREMIOS:d.acciones.premios.pop_front()
 d.acciones.premios.append({"p":mejor.back(),"k":d.rng.randi_range(0,2),"t":HUELLA_VIDA})
 d.anuncio="LOS NIÑOS CALLAN · SIGUE LAS HUELLAS";d.aviso=4.

# --- Presentación --------------------------------------------------------------
static func vuelo(sp:Sprite3D,b:Dictionary,camera:Camera3D,clock:float)->bool:
 var tex=Arte.textura(TIROS)
 if tex==null or not is_instance_valid(camera):return false
 var i=int(b.arte_proyectil)-LLAVES
 sp.set_meta("ritual",true);sp.visible=true;sp.position=b.p
 sp.texture=tex;sp.region_enabled=true;sp.region_rect=Rect2(i*CELDA,0,CELDA,CELDA)
 sp.offset=Vector2.ZERO;sp.flip_h=false;sp.flip_v=false;sp.modulate=Color.WHITE
 sp.pixel_size=[.95,.80,1.05,1.30,2.0,1.15,.80,1.05,1.,1.5,1.35][i]/float(CELDA)
 sp.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD;sp.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
 var giro=clock*[11.,0.,7.,0.,.8,0.,0.,0.,0.,0.,0.][i]
 var padre=sp.get_parent() as Node3D
 var base=padre.global_basis.orthonormalized() if is_instance_valid(padre) else Basis.IDENTITY
 sp.basis=base.inverse()*camera.global_basis.orthonormalized()*Basis(Vector3.BACK,giro)
 return true
static func huella()->Texture2D:
 var im=Image.create(12,20,false,Image.FORMAT_RGBA8)
 for y in 20:
  for x in 12:
   var planta=Vector2((x-5.5)/3.6,(y-12.)/3.9).length()<1.
   var talon=Vector2((x-5.)/2.6,(y-17.)/2.6).length()<1.
   var dedos=y in [4,5] and x in [2,3,5,6,8,9] or y==6 and x in [3,5,6,8]
   if planta or talon or dedos:im.set_pixel(x,y,Color.WHITE)
 return ImageTexture.create_from_image(im)
func montar(parent:Node3D):
 limpiar();brillo_base=-1.;apagado=0.
 if parent.has_node("Leyendas"):parent.get_node("Leyendas").free()
 vista=Node3D.new();vista.name="Leyendas";parent.add_child(vista);sprites=[]
 for i in NUBES:
  var s=Sprite3D.new();s.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y;s.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
  s.texture=Arte.textura(TIROS);s.region_enabled=true;s.region_rect=Rect2((PESTE-LLAVES)*CELDA,0,CELDA,CELDA)
  vista.add_child(s);s.hide();sprites.append(s)
 puas=[]
 for i in BROTES:
  var s=Sprite3D.new();s.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y;s.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
  s.texture=Arte.textura(TIROS);s.region_enabled=true;s.region_rect=Rect2((RAICES-LLAVES)*CELDA,0,CELDA,CELDA)
  s.offset=Vector2(0,CELDA*.5);s.pixel_size=1.7/float(CELDA);s.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
  vista.add_child(s);s.hide();puas.append(s)
 if fogon:Fogonero.montar(vista,Arte.textura(TIROS),CELDA)
 var q=QuadMesh.new();q.size=Vector2(.17,.28)
 var mat=StandardMaterial3D.new();mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED;mat.albedo_texture=huella();mat.albedo_color=Color("#dfe6ff")
 mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR;mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST;q.material=mat
 var mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.mesh=q;mm.instance_count=HUELLAS;mm.visible_instance_count=0
 pisadas=MultiMeshInstance3D.new();pisadas.multimesh=mm;pisadas.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;vista.add_child(pisadas)
 var caja=BoxMesh.new();caja.size=Vector3(.07,.07,1.)
 var oro=StandardMaterial3D.new();oro.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED;oro.albedo_color=Color("#ffdf6b")
 rayo=MeshInstance3D.new();rayo.mesh=caja;rayo.material_override=oro;rayo.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;vista.add_child(rayo);rayo.hide()
 nana=AudioStreamPlayer3D.new();nana.name="Nana";nana.unit_size=9.;nana.max_distance=45.;nana.volume_db=-6.
 var ruta="res://noche/arcade/voces_cc0/nana.ogg"
 if ResourceLoader.exists(ruta):
  nana.stream=load(ruta)
  if nana.stream is AudioStreamOggVorbis:nana.stream.loop=true
 vista.add_child(nana)
func render(g,dt:float):
 if not is_instance_valid(vista):return
 for i in sprites.size():
  var s=sprites[i];s.visible=i<nubes.size()
  if not s.visible:continue
  var n=nubes[i];var edad:float=NUBE_VIDA-n.t
  var tam:float=3.5*clampf(.45+edad*2.2,0.,1.)*(1.+.05*sin(edad*4.+i))
  s.pixel_size=tam/float(CELDA);s.position=n.p+UP*tam*.42
  s.modulate=Color(1.,1.,1.,clampf(n.t*1.6,0.,.92))
 # Brotan de golpe y se hunden enteras, sin estirarse.
 for i in puas.size():
  var s=puas[i];s.visible=i<brotes.size()
  if not s.visible:continue
  var b=brotes[i];var edad:float=BROTE_VIDA-b.t
  s.flip_h=b.lado;s.position=b.p-UP*1.5*(1.-minf(clampf(edad/.09,0.,1.),clampf(b.t/.30,0.,1.)))
 var mm=pisadas.multimesh;var vistas=mini(huellas.size(),int(huella_t*9.));mm.visible_instance_count=vistas
 for i in vistas:
  var h=huellas[i]
  mm.set_instance_transform(i,Transform3D(Basis(UP,h[1]+PI)*Basis(Vector3.RIGHT,-PI*.5)*Basis.from_scale(Vector3(h[2],1.,1.)),h[0]+UP*.035))
 rayo.visible=false
 if not hilo.is_empty():
  var a=null;var b=null
  for e in jefes:
   if e.id==hilo[0]:a=e
   if e.id==hilo[1]:b=e
  if a!=null and b!=null and a.p.distance_to(b.p)>.5:
   var desde:Vector3=a.p+UP*1.7;var hasta:Vector3=b.p+UP*1.9
   rayo.visible=true;rayo.global_position=(desde+hasta)*.5;rayo.look_at(hasta,UP);rayo.scale=Vector3(1.,1.,desde.distance_to(hasta))
 var ama=null
 for e in jefes:
  if e.brutal=="nodriza" and e.life>0.:ama=e
 var suena:bool=ama!=null and g.state=="play" and not g.muted
 if suena:
  nana.global_position=ama.p+UP*2.
  if nana.stream!=null and not nana.playing:nana.play()
 elif nana.playing:nana.stop()
 Fogonero.render(self,g.sim)
 luz(g,dt)
# Las farolas flaquean: se oscurece la copia de la atmósfera propia de Arcade.
func luz(g,dt:float):
 var meta=1. if apagon>.35 else 0.
 if meta==0. and apagado==0.:return
 var env:Environment=g.city.cam.environment
 if env==null:return
 if brillo_base<0.:brillo_base=env.adjustment_brightness;ambiente_base=env.ambient_light_energy
 apagado=move_toward(apagado,meta,dt*(3.2 if meta>0. else 1.1))
 var a=apagado*(.86+.14*sin(apagon*23.)) if meta>0. else apagado
 env.adjustment_brightness=brillo_base*(1.-.42*a);env.ambient_light_energy=ambiente_base*(1.-.6*a)
