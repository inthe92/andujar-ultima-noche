extends RefCounted
## Un único punto de control local de Arcade entre oleadas. Nunca serializa objetos.
const Caida=preload("res://noche/arcade/caida.gd")
const Arms=preload("res://noche/armas.gd")
const Bendiciones=preload("res://noche/arcade/bendiciones.gd")
const Leyendas=preload("res://noche/arcade/leyendas.gd")
const ARCHIVO="user://arcade-checkpoint.dat"
const VERSION=1
const FINAL=20
const MAPAS=["plaza","santuario","puente"]
const LIMITE=128*1024
# Los topes de lectura son más altos que los de juego (96 y 210) para no
# rechazar un guardado antiguo.
# Sólo estado de juego durable; no IDs de enemigos ni animaciones o proyectiles.
const ENTEROS={"hp":100,"armour":100,"owned":Arms.ARCADE_MASCARA,"gun":Arms.ARCADE_COUNT-1,"ammo":120,"tube":Arms.TUBE,"mag":Arms.PISTOL,"rifle":30,"reserve":360,"brush_left":Arms.BRUSH_LIFE,"brush_spares":Arms.MAX_HEADS,"brush_blood":4,"shaker_blood":4,"kills":10000000,"collect":10000000,"shots":10000000,"leaps":10000000,"arcade_granadas":5,"arcade_arma_preberserk":Arms.ARCADE_COUNT-1}
const NUMEROS={"shaker_battery":100.,"shaker_recover":20.,"arcade_berserk":15.,"arcade_invul":15.}
const DIR_ENTEROS={"puntuacion":2000000000,"combo":10000000,"mejor_combo":10000000,"caos_activaciones":10000000}
const ACCIONES=["bajas","patadas","remates","infighting"]
const BOTIN=["bajas","normales","desbrozadas","recogidas"]
var ruta:String
var datos:Dictionary={}
var persistido=false

func _init(path:String=ARCHIVO):
 ruta=path
 if not FileAccess.file_exists(ruta):return
 var f=FileAccess.open(ruta,FileAccess.READ)
 if not f or f.get_length()>LIMITE or f.get_length()<4:return
 var leido=f.get_var(false)
 f.close()
 if valido(leido):datos=leido;persistido=true

static func entero(v,lo:int,hi:int)->bool:
 return v is int and v>=lo and v<=hi
static func numero(v,lo:float,hi:float)->bool:
 return (v is float or v is int) and is_finite(float(v)) and float(v)>=lo and float(v)<=hi
static func lugar(v)->bool:
 return v is Vector3 and v.is_finite() and v.length()<2000.
static func lista(v,n:int)->bool:return v is Array and v.size()<=n

func valido(s)->bool:
 if not s is Dictionary or s.get("version")!=VERSION or not entero(s.get("ola"),1,FINAL-1):return false
 # Los guardados anteriores a las cartas no traen esta clave y siguen valiendo.
 if s.has("bendiciones") and not Bendiciones.valido(s.bendiciones):return false
 if s.has("leyendas") and not Leyendas.valido(s.leyendas):return false
 if not numero(s.get("tiempo"),0.,3600000.) or not lugar(s.get("pos")):return false
 # Sin nombre de mapa es la ciudad: así se guardaba cuando sólo había uno.
 if s.has("mapa") and not s.mapa in MAPAS:return false
 var dir=s.get("dir")
 if not dir is Vector2 or not dir.is_finite() or absf(dir.x)>100000. or absf(dir.y)>1.2:return false
 var p=s.get("jugador");var d=s.get("director")
 if not p is Dictionary or not d is Dictionary:return false
 for k in ENTEROS:
  if not entero(p.get(k),-1 if k=="arcade_arma_preberserk" else (1 if k=="hp" else 0),int(ENTEROS[k])):return false
 for k in NUMEROS:
  if not numero(p.get(k),0.,float(NUMEROS[k])):return false
 # La bomba llegó después: los guardados que no la nombran siguen valiendo.
 if p.has("arcade_bomba") and not entero(p.arcade_bomba,0,1):return false
 if d.has("bomba_proxima") and not entero(d.bomba_proxima,0,1000):return false
 if not p.get("arcade_linterna") is bool or p.owned&~Arms.ARCADE_MASCARA or not p.owned&1 or p.tube>p.ammo:return false
 if p.gun==Arms.SHAKER:
  if p.arcade_berserk<=0. or p.arcade_arma_preberserk not in Arms.ARCADE_ACTIVAS or not p.owned&(1<<p.arcade_arma_preberserk):return false
 elif p.gun not in Arms.ARCADE_ACTIVAS or not p.owned&(1<<p.gun):return false
 for k in ["arcade_cargas","arcade_reserva"]:
  if not lista(p.get(k),Arms.ARCADE_COUNT) or p[k].size()!=Arms.ARCADE_COUNT:return false
  for i in Arms.ARCADE_COUNT:
   if not entero(p[k][i],0,Arms.ARCADE_CARGA[i] if k=="arcade_cargas" else Arms.ARCADE_RES_MAX[i]):return false
 for k in DIR_ENTEROS:
  if not entero(d.get(k),0,int(DIR_ENTEROS[k])):return false
 if not numero(d.get("combo_tiempo"),0.,16.) or not numero(d.get("caos_tiempo"),0.,15.) or not entero(s.get("creditos"),0,2000000000):return false
 for key in ["acciones","botin"]:
  if not s.get(key) is Dictionary:return false
  for k in (ACCIONES if key=="acciones" else BOTIN):
   if not entero(s[key].get(k),0,10000000):return false
 for key in ["objetos","items","barriles","cajas","premios","arboles"]:
  if not lista(s.get(key),256):return false
 for row in s.objetos:
  if not row is Dictionary or not lugar(row.get("p")) or not entero(row.get("gun"),-1,Arms.ARCADE_COUNT-1) or not entero(row.get("k"),-1,100) or not entero(row.get("secreto"),-1,4) or not numero(row.get("t"),-1.,300.):return false
 for row in s.items:
  if not row is Dictionary or not lugar(row.get("p")) or not entero(row.get("kind"),0,4) or not numero(row.get("wait"),0.,300.):return false
 for row in s.barriles:
  if not row is Dictionary or not lugar(row.get("p")) or not row.get("vivo") is bool:return false
 if s.cajas.size()>36 or s.premios.size()>8 or s.barriles.size()>8:return false
 for row in s.cajas:
  if not row is Dictionary or not lugar(row.get("p")) or not entero(row.get("k"),0,4) or not numero(row.get("t"),0.,90.):return false
  if row.has("gun") and (not entero(row.gun,0,Arms.ARCADE_COUNT-1) or row.gun not in [Arms.SHOTGUN,Arms.RIFLE,Arms.DOBLE,Arms.LANZACOHETES,Arms.BALLESTA] or not entero(row.get("amount"),1,120)):return false
  if row.has("botin_adaptativo") and (not row.botin_adaptativo is bool or not row.has("gun")):return false
  if row.has("amount") and not entero(row.amount,1,120):return false
 for row in s.premios:
  if not row is Dictionary or not lugar(row.get("p")) or not entero(row.get("k"),0,5) or row.k==4 or not numero(row.get("t"),0.,45.):return false
 for row in s.arboles:
  if not row is Dictionary or not lugar(row.get("p")) or not entero(row.get("estado"),0,5) or not numero(row.get("t"),0.,20.):return false
 return true

func disponible()->bool:return not datos.is_empty()
func mapa()->String:return str(datos.get("mapa",MAPAS[0]))
func siguiente()->int:return int(datos.get("ola",0))+1
var quieto:=false # un mapa en pruebas no toca lo guardado
func borrar():
 if quieto:return
 datos.clear();persistido=false
 if FileAccess.file_exists(ruta):
  # Si no se puede borrar, intentar invalidar el fichero sin escribir otro.
  if DirAccess.remove_absolute(ruta)!=OK:
   var f=FileAccess.open(ruta,FileAccess.WRITE)
   if f:f.store_var({});f.close()

func punto_seguro(sim,p:Vector3)->Vector3:
 var d=sim.arcade
 # Conservar la calle y la orientación; no volver a aparecer en pleno salto.
 var suelo=Vector3(p.x,sim.level.surface(p.x,p.z,p.y if d.al_aire else 0.),p.z)
 var id=sim.level.nodes.get_closest_point(suelo)
 if id>=0 and d.nodos_aparicion.has(id):
  var q=sim.level.nodes.get_point_position(id)
  if q.distance_squared_to(suelo)<16. and not sim.level.blocked(suelo) and sim.level.visible(q,suelo):return suelo
  if not sim.level.blocked(q):return q
 return d.natal

func guardar(sim)->bool:
 if quieto:return false
 var d=sim.arcade
 if d==null or not sim.players.has(1) or sim.visita_iglesia or d.iglesia or d.superadas<1 or d.superadas>=FINAL or d.ronda!=d.superadas or d.restantes(sim)!=0 or not d.jefe_derrotado or sim.players[1].hp<=0:return false
 var p=sim.players[1]
 var jugador={}
 for k in ENTEROS:jugador[k]=int(p.get(k,-1 if k=="arcade_arma_preberserk" else 0))
 for k in NUMEROS:jugador[k]=float(p.get(k,0.))
 jugador.arcade_linterna=bool(p.arcade_linterna)
 jugador.arcade_bomba=int(p.get("arcade_bomba",0))
 jugador.arcade_cargas=p.arcade_cargas.duplicate();jugador.arcade_reserva=p.arcade_reserva.duplicate()
 var director={}
 for k in DIR_ENTEROS:director[k]=d.get(k)
 for k in ["combo_tiempo","caos_tiempo"]:director[k]=d.get(k)
 director.bomba_proxima=d.bomba.proxima
 var acciones={};var botin={}
 for k in ACCIONES:acciones[k]=d.acciones.get(k)
 for k in BOTIN:botin[k]=d.botin.get(k)
 var s={"version":VERSION,"ola":d.superadas,"tiempo":sim.timer,"pos":punto_seguro(sim,p.p),"dir":Vector2(wrapf(p.dir.x,-PI,PI),p.dir.y),"jugador":jugador,"director":director,"creditos":d.zonas.creditos,"moneda":2,
  "objetos":d.pickups.objetos.map(func(row):return {"p":row.p,"gun":row.gun,"k":row.k,"secreto":row.get("secreto",-1),"t":row.t}),"items":sim.items.duplicate(true),"barriles":d.acciones.barriles.duplicate(true),"cajas":d.botin.cajas.duplicate(true),"premios":d.acciones.premios.duplicate(true),"arboles":d.naranjos.arboles.map(func(row):return {"p":row.p,"estado":row.estado,"t":row.t}),"acciones":acciones,"botin":botin}
 if d.al_aire:s.mapa=d.mapa
 if Leyendas.valido(d.leyendas.orden):s.leyendas=d.leyendas.orden.duplicate()
 if d.bendiciones.activa:s.bendiciones=d.bendiciones.guardar()
 if not valido(s):return false
 datos=s;persistido=false
 var temporal=ruta+".tmp"
 var f=FileAccess.open(temporal,FileAccess.WRITE)
 if f:
  f.store_var(s,false);f.flush()
  var ok=f.get_error()==OK
  f.close()
  if ok:
   persistido=DirAccess.rename_absolute(temporal,ruta)==OK
   if OS.has_feature("web") and not OS.is_userfs_persistent():persistido=false
  if FileAccess.file_exists(temporal):DirAccess.remove_absolute(temporal)
 return true # También se puede continuar en memoria si no hay almacenamiento.

func coincidencias(actual:Array,salvado:Array,claves:Array)->bool:
 if actual.size()!=salvado.size():return false
 for i in actual.size():
  for k in claves:
   if actual[i].get(k,-1)!=salvado[i].get(k,-1):return false
 return true

# Compatibilidad conservadora: las filas se identifican por tipo y posición.
# Primero conserva coincidencias exactas y luego permite una única pareja
# cercana (<=2m). Nunca adivina entre dos objetos ni repone consumibles.
func correspondencias(actual:Array,salvado:Array,claves:Array)->Array:
 if actual.size()!=salvado.size():return []
 if coincidencias(actual,salvado,["p"]+claves):return range(actual.size())
 var mapa:Array=[];mapa.resize(actual.size());mapa.fill(-1)
 var usados:Dictionary={}
 for i in actual.size():
  var candidatos=[]
  for j in salvado.size():
   if usados.has(j):continue
   if claves.any(func(k):return actual[i].get(k,-1)!=salvado[j].get(k,-1)):continue
   if actual[i].p==salvado[j].p:candidatos.append(j)
  if candidatos.size()==1:mapa[i]=candidatos[0];usados[candidatos[0]]=true
  elif candidatos.size()>1:return []
 for i in actual.size():
  if mapa[i]>=0:continue
  var candidatos=[]
  # Sólo hay una de cada arma: si ha cambiado de calle, sigue siendo la misma.
  if int(actual[i].get("gun",-1))>=0:
   for j in salvado.size():
    if not usados.has(j) and salvado[j].get("gun",-1)==actual[i].gun:candidatos.append(j)
   if candidatos.size()!=1:return []
   mapa[i]=candidatos[0];usados[candidatos[0]]=true
   continue
  for j in salvado.size():
   if usados.has(j):continue
   if claves.any(func(k):return actual[i].get(k,-1)!=salvado[j].get(k,-1)):continue
   if actual[i].p.distance_to(salvado[j].p)<=2.:candidatos.append(j)
  if candidatos.size()!=1:return []
  mapa[i]=candidatos[0];usados[candidatos[0]]=true
 return mapa

func restaurar(sim)->bool:
 if not disponible() or not valido(datos) or sim.arcade==null or not sim.players.has(1) or sim.arcade.mapa!=mapa():return false
 var d=sim.arcade;var p=sim.players[1]
 # Validar todo antes de modificar el jugador. Si no es posible migrar
 # inequívocamente las recogidas, el menú conserva el guardado original.
 var objetos=correspondencias(d.pickups.objetos,datos.objetos,["k","gun","secreto"])
 var items=correspondencias(sim.items,datos.items,["kind"])
 if objetos.size()!=d.pickups.objetos.size() or objetos.size()!=datos.objetos.size() or items.size()!=sim.items.size() or items.size()!=datos.items.size():return false
 for k in datos.jugador:p[k]=datos.jugador[k].duplicate() if datos.jugador[k] is Array else datos.jugador[k]
 p.p=punto_seguro(sim,datos.pos);p.dir=datos.dir;p.v=Vector3.ZERO;p.vy=0.;p.safe=2.
 p.arcade_caos=float(datos.director.caos_tiempo)>0.
 for k in datos.director:
  if k!="bomba_proxima":d.set(k,datos.director[k])
 d.bomba.limpiar();d.bomba.proxima=int(datos.director.get("bomba_proxima",d.bomba.PRIMERA))
 # Los guardados de antes contaban cien créditos por demonio.
 d.zonas.creditos=datos.creditos if datos.get("moneda") is int else ceili(float(datos.creditos)/25.)
 d.bendiciones.restaurar(d,p,datos.get("bendiciones",{}))
 d.demonios.dar_por_vistas(datos.ola)
 d.leyendas.limpiar();d.infierno.limpiar();d.grietas.limpiar()
 if datos.has("leyendas"):d.leyendas.orden=datos.leyendas.duplicate()
 d.ronda=datos.ola;d.superadas=datos.ola;d.jefe_derrotado=true;d.pendientes=0;d.pausa=1.2 if d.bendiciones.oferta.is_empty() else d.REPOSO_OLA
 d.anuncio="PUNTO DE CONTROL · OLEADA %d"%siguiente();d.aviso=2.7
 sim.timer=datos.tiempo;sim.enemies.clear();sim.bolts.clear();sim.drops.clear()
 for i in d.pickups.objetos.size():d.pickups.objetos[i].t=datos.objetos[objetos[i]].t
 for i in sim.items.size():sim.items[i].wait=datos.items[items[i]].wait
 # Los barriles se mueven con la partida: vuelven donde estaban, salvo que ese
 # sitio lo ocupe ahora un arma o un objeto.
 var nuevos:Array=d.acciones.barriles;d.acciones.barriles=[]
 for i in datos.barriles.size():
  var b=datos.barriles[i].duplicate()
  if not d.acciones.sitio_barril(sim.level,b.p,d.pickups.objetos):
   if i>=nuevos.size():continue
   b.p=nuevos[i].p
  d.acciones.barriles.append(b)
 d.botin.cajas=datos.cajas.duplicate(true);d.acciones.premios=datos.premios.duplicate(true)
 # Lo guardado a media caída, o en el aire por una versión anterior, termina de caer.
 for fila in d.botin.cajas+d.acciones.premios:
  for k in ["cae","vcae","suelto"]:fila.erase(k)
  if absf(fila.p.y-Caida.sitio(sim.level,fila.p).y)>.05:fila.suelto=true
 for k in ACCIONES:d.acciones.set(k,datos.acciones[k])
 for k in BOTIN:d.botin.set(k,datos.botin[k])
 if coincidencias(d.naranjos.arboles,datos.arboles,["p"]):
  d.naranjos.activos.clear();d.naranjos.total_calcinados=0
  for i in d.naranjos.arboles.size():
   var row=d.naranjos.arboles[i]
   row.estado=datos.arboles[i].estado;row.t=datos.arboles[i].t
   if row.estado in [1,2,3,4]:d.naranjos.activos.append(i)
   elif row.estado==5:d.naranjos.total_calcinados+=1
  d.naranjos.refrescar_lote()
 return true
