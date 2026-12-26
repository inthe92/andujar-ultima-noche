extends RefCounted
# Copia del estado del anfitrión en cada invitado. Se leen las variables de cada
# módulo del Arcade y sólo viaja lo que ha cambiado desde el envío anterior; el
# canal es fiable y ordenado, así que nunca hace falta pedir nada de nuevo.
# Los demonios, jugadores y proyectiles que otro módulo tenga apuntados viajan
# como referencia: al llegar vuelven a ser el mismo objeto, no una copia.
const MODULOS=["pentagramas","acciones","pickups","botin","cohetes","resaca","debilidades","bendiciones","cofres","lanzallamas","bomba","presentacion","leyendas","infierno","grietas","zonas"]
const HIJOS=["resaca.graficos","resaca.area","resaca.proyectiles","bendiciones.mejora","bendiciones.balas"]
# Mapas fijos, cachés y lo que cada pantalla decide por su cuenta.
const FUERA={
 "":["puntos","nodos_aparicion","vecinos_aparicion","distancias_aparicion","ancla_aparicion","grupos","separaciones","natal","iglesia"],
 "bomba":["vetados","suelto","apretado","lejos","girar","previo","hongos_","escolta","sonidos"],"infierno":["previa","tactil","sonidos"],"presentacion":["sonidos","suelto","apretado"],"grietas":["sonidos","quema","mallas","espera"],
 "resaca":["rings"],"lanzallamas":["boca","enemigos"],"pickups":["encendidas"],
 "bendiciones.mejora":["abierta","tanda","tandas"],"leyendas":["sprites","puas","apagado","brillo_base","ambiente_base"]}
const LOCAL=["previa","red","visto","watch_pos","watch_dist","watch_lejos","watch_atasco","watch_piso","path","way","goal","home"]
static var nombres:Dictionary={}
var ultimo:Dictionary={}
var fichas:Dictionary={} # demonio -> clave -> valor enviado
var gente:Dictionary={}
var enemigos:Dictionary={}
var jugadores:Array=[]
var tiros:Array=[]

func olvidar():ultimo.clear();fichas.clear();gente.clear()

static func objetos(d)->Dictionary:
 var r={"":d}
 for m in MODULOS:r[m]=d.get(m)
 for m in HIJOS:
  var par=m.split(".");var o=d.get(par[0])
  r[m]=o.get(par[1]) if o else null
 return r
static func campos(ruta:String,o)->Array:
 if nombres.has(ruta):return nombres[ruta]
 var fuera:Array=FUERA.get(ruta,[]);var l=[]
 for q in o.get_script().get_script_property_list():
  if q.usage&PROPERTY_USAGE_SCRIPT_VARIABLE==0 or q.type in [TYPE_OBJECT,TYPE_CALLABLE,TYPE_SIGNAL,TYPE_RID] or q.name in fuera:continue
  l.append(q.name)
 nombres[ruta]=l
 return l

# --- Anfitrión ---------------------------------------------------------------
func preparar_refs(sim):
 enemigos.clear()
 for e in sim.enemies:enemigos[int(e.id)]=e
 jugadores=sim.players.keys();tiros=sim.bolts
# Sin objetos del motor: sólo datos. null si no se puede mandar.
func plano(sim,v,dentro:=true):
 match typeof(v):
  TYPE_OBJECT,TYPE_CALLABLE,TYPE_SIGNAL,TYPE_RID:return null
  TYPE_DICTIONARY:
   if dentro:
    if v.has("k") and v.has("life") and v.has("id") and enemigos.has(int(v.id)) and is_same(enemigos[int(v.id)],v):return {"·e":int(v.id)}
    if v.has("hp") and v.has("owned"):
     for id in jugadores:
      if is_same(sim.players[id],v):return {"·p":id}
    if v.has("kind") and v.has("v"):
     for i in tiros.size():
      if is_same(tiros[i],v):return {"·b":i}
   var r={}
   for k in v:
    if k is String and k in LOCAL:continue
    var t=typeof(v[k])
    if t in [TYPE_OBJECT,TYPE_CALLABLE,TYPE_SIGNAL,TYPE_RID]:continue
    r[k]=plano(sim,v[k]) if t in [TYPE_DICTIONARY,TYPE_ARRAY] else v[k]
   return r
  TYPE_ARRAY:
   var r=[]
   for x in v:r.append(plano(sim,x) if typeof(x) in [TYPE_DICTIONARY,TYPE_ARRAY,TYPE_OBJECT] else x)
   return r
 return v
# Sólo las claves nuevas o distintas de una ficha; las que se van, aparte.
func cambios(sim,v:Dictionary,antes:Dictionary)->Array:
 var r={};var idas=[]
 for k in v:
  if k is String and k in LOCAL:continue
  var x=v[k];var t=typeof(x)
  if t in [TYPE_OBJECT,TYPE_CALLABLE,TYPE_SIGNAL,TYPE_RID]:continue
  if t in [TYPE_DICTIONARY,TYPE_ARRAY]:x=plano(sim,x)
  if not antes.has(k) or typeof(antes[k])!=typeof(x) or antes[k]!=x:r[k]=x;antes[k]=x
 for k in antes.keys():
  if not v.has(k):idas.append(k);antes.erase(k)
 return [r,idas]
func escribir(sim,partida:int,semilla:int,oidos:Array)->PackedByteArray:
 preparar_refs(sim)
 var d=sim.arcade;var m={"a":oidos,"t":sim.tick,"n":partida,"s":semilla,"i":d.iglesia,"z":"santuario" if d.al_aire else "plaza","f":sim.finished,"r":sim.timer}
 var q={};var de=objetos(d)
 for ruta in de:
  var o=de[ruta]
  if o==null:continue
  for c in campos(ruta,o):
   var v=o.get(c)
   if typeof(v)==TYPE_OBJECT:continue
   if ruta=="infierno" and typeof(v)>=TYPE_PACKED_BYTE_ARRAY:v=v.slice(0,o.n)
   elif typeof(v) in [TYPE_DICTIONARY,TYPE_ARRAY]:v=plano(sim,v)
   var clave=ruta+"/"+c
   if ultimo.has(clave) and typeof(ultimo[clave])==typeof(v) and ultimo[clave]==v:continue
   ultimo[clave]=v;q[clave]=v
 m.q=q
 var orden=PackedInt32Array();var e_={}
 for e in sim.enemies:
  orden.append(e.id)
  if not fichas.has(e.id):fichas[e.id]={}
  var c=cambios(sim,e,fichas[e.id])
  if not c[0].is_empty() or not c[1].is_empty():e_[e.id]=c
 for id in fichas.keys():
  if not enemigos.has(id):fichas.erase(id)
 m.o=orden;m.e=e_
 var p_={}
 for id in sim.players:
  if not gente.has(id):gente[id]={}
  p_[id]=cambios(sim,sim.players[id],gente[id])
 for id in gente.keys():
  if not sim.players.has(id):gente.erase(id)
 m.p=p_
 m.b=sim.bolts.map(func(b):return plano(sim,b,false))
 m.d=plano(sim,sim.drops,false)
 m.w=sim.items.map(func(x):return x.wait>0.)
 var crudo=var_to_bytes(m);var b=PackedByteArray();b.resize(4);b.encode_u32(0,crudo.size())
 b.append_array(crudo.compress(FileAccess.COMPRESSION_ZSTD))
 return b

# --- Invitado ----------------------------------------------------------------
static func leer(bytes:PackedByteArray)->Dictionary:
 if bytes.size()<8 or bytes.size()>1<<21:return {}
 var largo=bytes.decode_u32(0)
 if largo<8 or largo>1<<23:return {}
 var crudo=bytes.slice(4).decompress(largo,FileAccess.COMPRESSION_ZSTD)
 if crudo.is_empty():return {}
 var m=bytes_to_var(crudo)
 return m if m is Dictionary and m.has_all(["t","n","s","q","o","e","p","b"]) else {}
# Cada pantalla se ve a sí misma como el jugador 1; el anfitrión ocupa su número.
static func mio(id:int,yo:int)->int:return 1 if id==yo else (yo if id==1 else id)
func vivo(sim,v,yo:int):
 if v is Dictionary:
  if v.size()==1:
   if v.has("·e"):return enemigos.get(v["·e"],{"id":-1,"life":0.,"p":Vector3.ZERO,"k":0,"brutal":"romero","brutal_altura":1.8})
   if v.has("·p"):return sim.players.get(mio(v["·p"],yo),{})
   if v.has("·b"):return sim.bolts[v["·b"]] if v["·b"]<sim.bolts.size() else {}
  for k in v:
   if typeof(v[k]) in [TYPE_DICTIONARY,TYPE_ARRAY]:v[k]=vivo(sim,v[k],yo)
 elif v is Array:
  for i in v.size():
   if typeof(v[i]) in [TYPE_DICTIONARY,TYPE_ARRAY]:v[i]=vivo(sim,v[i],yo)
 return v
func aplicar(sim,m:Dictionary,yo:int,muere:Callable):
 var d=sim.arcade
 sim.tick=m.t;sim.timer=m.r;sim.finished=m.f
 var hay={}
 for id in m.p:
  var k=mio(id,yo);hay[k]=true
  var nuevo:bool=not sim.players.has(k) or not sim.players[k].has("visto")
  if nuevo:sim.players[k]={"visto":true,"was_down":false}
  var p=sim.players[k];var c:Dictionary=m.p[id][0]
  if c.has("p"):
   p.red=c.p;c.erase("p")
   if nuevo or not p.has("p"):p.p=p.red
  if k==1 and not nuevo:
   # Lo que ya va por delante en esta pantalla no retrocede a lo de hace un instante.
   c.erase("dir");p.red_v=c.get("v",p.get("red_v",Vector3.ZERO));c.erase("v");p.red_vy=c.get("vy",p.get("red_vy",0.));c.erase("vy")
  p.merge(c,true)
  for x in m.p[id][1]:p.erase(x)
 for k in sim.players.keys():
  if not hay.has(k):sim.players.erase(k)
 enemigos.clear()
 for e in sim.enemies:enemigos[int(e.id)]=e
 var lista=[]
 for id in m.o:
  var e=enemigos.get(id)
  var c=m.e.get(id,[{},[]])
  if e==null:
   if not c[0].has("p"):continue
   e={"id":id};enemigos[id]=e
  var antes:float=float(e.get("life",0.))
  if c[0].has("p"):
   e.red=c[0].p
   if e.has("p") and e.p.distance_squared_to(e.red)<9.:c[0].erase("p")
  e.merge(c[0],true)
  for x in c[1]:e.erase(x)
  lista.append(e)
  if antes>0. and float(e.life)<=0.:muere.call(e)
 sim.enemies.assign(lista)
 enemigos.clear()
 for e in sim.enemies:enemigos[int(e.id)]=e
 sim.bolts.assign(m.b);sim.drops.assign(m.d)
 for i in mini(sim.items.size(),m.w.size()):sim.items[i].wait=1. if m.w[i] else 0.
 for e in sim.enemies:
  for k in m.e.get(e.id,[{}])[0]:
   if typeof(e[k]) in [TYPE_DICTIONARY,TYPE_ARRAY]:e[k]=vivo(sim,e[k],yo)
 for k in sim.players:
  var p=sim.players[k]
  for x in p:
   if typeof(p[x]) in [TYPE_DICTIONARY,TYPE_ARRAY]:p[x]=vivo(sim,p[x],yo)
 var de=objetos(d)
 for clave in m.q:
  var corte:int=clave.find("/");var o=de.get(clave.substr(0,corte));var c:String=clave.substr(corte+1)
  if o==null:continue
  var v=vivo(sim,m.q[clave],yo);var hoy=o.get(c)
  if typeof(v)==TYPE_ARRAY and typeof(hoy)==TYPE_ARRAY:hoy.assign(v)
  elif typeof(v)>=TYPE_PACKED_BYTE_ARRAY and clave.begins_with("infierno/"):
   for i in v.size():hoy[i]=v[i]
   o.set(c,hoy)
  else:o.set(c,v)
