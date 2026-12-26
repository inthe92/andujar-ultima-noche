extends RefCounted
# Cooperativo del Arcade, de dos a cuatro. El anfitrión lleva la partida entera y
# reparte copias (espejo.gd); cada invitado manda sus mandos y sólo adelanta su
# propio paso para que la cámara no espere a la red. Con un jugador no hace nada.
const Espejo=preload("res://noche/arcade/espejo.gd")
const Walk=preload("res://noche/marcha.gd")
const Infierno=preload("res://noche/arcade/infierno_balas.gd")
const UP=Vector3.UP
const PUERTO=24589
const FARO=24588 # donde se anuncian las partidas de la red local
const SENA="ANDOOMJAR"
const VERSION=2 # sube si cambia lo que viaja: no se mezclan versiones
const MAXIMO=4
const CADA=3 # pasos entre copias: veinte por segundo
const CAIDA=14. # segundos en el suelo
const AYUDA=2.3 # a esta distancia un compañero te levanta
const RAPIDO=5.
const RELEVO=6.
const PULSOS=["jump","kick","grenade","light","roll","esquive","shield","taunt","unload","dropammo","bomba","reload"]
var espejo=Espejo.new()
var semilla:=0
var partida:=0
var oidos:Array=[]
var yo:=1
var pendientes:Array=[]
var orden_mandos:=0
var recibidas:=0
var bytes_total:=0
var completo:=false # el invitado ya tiene una copia entera
# Descubrimiento en la red local.
var oreja:PacketPeerUDP
var voz:PacketPeerUDP
var hallados:Dictionary={}
var latido:=0.
var nombre:=""
var espera_mejora:=0.

# --- Reglas de la partida, en el anfitrión -----------------------------------
static func varios(sim)->bool:return sim.players.size()>1
static func en_pie(sim)->Array:return sim.players.values().filter(func(p):return p.hp>0)
static func cerca(sim,at:Vector3,otro):
 if sim.players.size()<2 or not at.is_finite():return otro
 var mejor=INF;var r=otro
 for p in sim.players.values():
  if p.hp<=0:continue
  var q:float=p.p.distance_squared_to(at)
  if q<mejor:mejor=q;r=p
 return r
# A quién mira ahora la horda: se turnan, salvo en mitad de una cinemática.
static func guia(sim,d,dt:float):
 if not varios(sim):
  var p=sim.players.get(1)
  return p if p!=null and p.hp>0 else null
 var l=en_pie(sim)
 if l.is_empty():return null
 if d.bomba.fase!="":
  for p in l:
   if p.get("arcade_pilota",false):return p
 if not d.toma():d.relevo-=dt
 if d.relevo<=0.:d.relevo=RELEVO;d.turno_guia+=1
 return l[posmod(d.turno_guia,l.size())]
# Más manos, más demonios y jefes más duros: no el doble, que también estorban.
static func horda(sim)->float:return 1.+.55*(sim.players.size()-1)
static func jefe(sim)->float:return 1.+.70*(sim.players.size()-1)
# Lo que el director hace con un jugador, para los demás. Con dt=0 el mundo no
# avanza dos veces: sólo se mira quién coge qué.
static func demas(sim,d,p,dt:float):
 for q in sim.players.values():
  if is_same(q,p) or q.hp<=0:continue
  q.arcade_caos=p.arcade_caos
  if d.bendiciones.activa:d.bendiciones.aplicar(d,q);q.hp=mini(q.hp,q.arcade_vida_max)
  d.acciones.actualizar(sim,d,q,0.)
  if d.presentacion.activa() or d.bomba.manda():q.safe=maxf(q.safe,.7);q.v*=0.
  for n in d.leyendas.nubes:
   if n.tic==.6 and n.t>.5 and absf(q.p.y-n.p.y)<1.6 and Vector2(q.p.x-n.p.x,q.p.z-n.p.z).length()<d.leyendas.NUBE_RADIO:sim.wound(q,6,n.p-q.p)
  balas(sim,d.infierno,q)
static func balas(sim,f,q):
 if f.n==0 or q.safe>0. or float(q.get("arcade_roll",0.))>0.:return
 var pies:float=q.p.y+.12;var cara:float=q.p.y+float(q.get("arcade_eye",1.48))+.05
 for i in range(f.n-1,-1,-1):
  if f.espera[i]>0.:continue
  var a:Vector3=f.pos[i];var dx=a.x-q.p.x;var dz=a.z-q.p.z
  var dy=a.y-clampf(a.y,pies,cara)
  if dx*dx+dz*dz+dy*dy>pow(Infierno.RADIO+Infierno.CUERPO,2.):continue
  sim.wound(q,f.dano[i],-f.vel[i]);f.estallar(i);f.quitar(i);return
# Turno para mirar botín y objetos: uno distinto en cada repaso.
static func toca(sim,d,p):
 if not varios(sim):return p
 var l=en_pie(sim)
 return l[posmod(sim.tick,l.size())] if not l.is_empty() else p
# En el suelo. Un compañero al lado te levanta; si no, vuelves a los catorce segundos.
static func caido(sim,p,dt:float):
 var d=sim.arcade;var l=en_pie(sim)
 if l.is_empty():d.derrota=true;return
 if not p.has("arcade_suelo") or float(p.arcade_suelo)<=0.:p.arcade_suelo=CAIDA;p.arcade_escudo=-1;p.v=Vector3.ZERO
 var quien=cerca(sim,p.p,l[0]);var junto:bool=quien.p.distance_to(p.p)<AYUDA
 p.arcade_levanta=junto
 p.arcade_suelo-=dt*(RAPIDO if junto else 1.)
 if p.arcade_suelo>0. or d.toma():return
 p.arcade_suelo=0.;p.hp=mini(60 if junto else 45,p.get("arcade_vida_max",100));p.safe=2.5;p.hurt=0.;p.vy=0.;p.impulso_aire=false
 if not junto:p.p=hueco(sim,quien.p)
static func hueco(sim,at:Vector3)->Vector3:
 for i in 8:
  var q=sim.level.slide(at,Vector3(cos(i*TAU/8.),0,sin(i*TAU/8.))*1.4)
  if not sim.level.blocked(q,.36) and q.distance_to(at)>.7:return Vector3(q.x,sim.level.surface(q.x,q.z,at.y+.2),q.z)
 return at
# Quien entra a mitad de partida lleva lo que ya se había ganado el equipo.
static func incorporar(sim,q):
 var d=sim.arcade;var l=en_pie(sim).filter(func(o):return not is_same(o,q))
 if l.is_empty():return
 var o=l[0];q.p=hueco(sim,o.p);q.owned=o.owned;q.dir=o.dir
 q.ammo=maxi(int(o.ammo/2),0);q.reserve=int(o.reserve/2);q.arcade_reserva=o.arcade_reserva.map(func(x):return int(x/2))
 q.arcade_cargas=o.arcade_cargas.duplicate();q.tube=o.tube;q.rifle=o.rifle;q.safe=3.
 if d.bendiciones.activa:d.bendiciones.aplicar(d,q)

# --- Anfitrión: envíos -------------------------------------------------------
func empezar_partida(g):
 partida+=1;espejo.olvidar();oidos.clear();espera_mejora=0.
 g.sim.arcade.derrota=false
func mandos(g,id:int,bytes:PackedByteArray):
 if bytes.size()>512 or not g.sim.players.has(id):return
 var m=bytes_to_var(bytes)
 if not m is Array or m.size()!=6 or not m[1] is Vector2 or not m[2] is Vector2 or not m[1].is_finite() or not m[2].is_finite() or not m[3] is int or not m[4] is int:return
 var antes:Dictionary=g.inputs.get(id,{})
 if int(antes.get("orden",-1))>=int(m[0]):return
 var b:int=m[3]
 var i={"orden":int(m[0]),"axes":m[1].limit_length(1.),"dir":Vector2(wrapf(m[2].x,-PI,PI),clampf(m[2].y,-1.19,1.19)),"gun":clampi(m[4],0,31),"tick":g.sim.tick,
  "fire":bool(b&1),"ads":bool(b&2),"crouch":bool(b&4),"sprint":bool(b&8),"fast":bool(b&8),"clasico":bool(b&16),"jump":false,"reload":false}
 for k in PULSOS:
  if antes.has(k) and k not in i:i[k]=antes[k]
  elif antes.get(k) is bool and antes[k]:i[k]=true
 g.inputs[id]=i
func gesto(g,id:int,bytes:PackedByteArray):
 if bytes.size()>512:return
 var m=bytes_to_var(bytes)
 if not m is Dictionary:return
 if m.has("carta"):elegir(g,id,int(m.carta));return
 if not g.inputs.has(id):return
 for k in m:
  if k is String and k in PULSOS and (m[k] is bool or m[k] is int or (m[k] is Vector2 and m[k].is_finite())):g.inputs[id][k]=m[k].limit_length(1.) if m[k] is Vector2 else m[k]
# La primera carta que elija cualquiera vale para todos. -1 cambia la mano.
func elegir(g,id:int,i:int):
 var d=g.sim.arcade;var b=d.bendiciones;var p=g.sim.players.get(id)
 if p==null or b.oferta.is_empty() or not b.mejora.lista(b):return
 if i<0:b.otras(d,p);return
 var id_:String=b.elegir(d,p,i)
 if id_.is_empty():return
 espera_mejora=0.
 # Raciones y petardos también para el resto.
 for q in g.sim.players.values():
  if is_same(q,p):continue
  match id_:
   "r_vida":q.hp=mini(q.arcade_vida_max,q.hp+50) if q.hp>0 else q.hp;q.armour=mini(100,q.armour+50)
   "r_traca":q.arcade_granadas+=3
   "r_balas":b.municion(q,1.)
   "traca":q.arcade_granadas+=2
func tras_paso(g,_dt:float):
 var sim=g.sim;var d=sim.arcade
 for id in g.inputs:
  if id==1:continue
  for k in PULSOS:
   if g.inputs[id].get(k) is bool:g.inputs[id][k]=false
   else:g.inputs[id].erase(k)
 if g.multiplayer.get_peers().is_empty():oidos.clear();return
 if sim.tick%CADA==0 or sim.finished or d.derrota:
  var b=espejo.escribir(sim,partida,semilla,oidos);oidos.clear();bytes_total+=b.size();g.espejo_red.rpc(b)
# Mientras hay cartas sobre la mesa la oleada no empieza; a los treinta segundos
# sin que nadie elija, sale la primera.
func aguardar(g,dt:float):
 var d=g.sim.arcade
 if not d.bendiciones.mejora.lista(d.bendiciones) or not varios(g.sim):return
 d.pausa=maxf(d.pausa,3.);espera_mejora+=dt
 if espera_mejora>30.:elegir(g,1 if g.sim.players[1].hp>0 else g.sim.players.keys()[0],0)

# --- Invitado ----------------------------------------------------------------
func enviar(g,c:Dictionary):
 orden_mandos+=1
 var b=int(c.fire)|int(c.get("ads",false))<<1|int(c.get("crouch",false))<<2|int(c.get("sprint",false))<<3|int(c.get("clasico",false))<<4
 g.mandos_red.rpc_id(1,var_to_bytes([orden_mandos,c.axes,c.dir,b,int(c.gun),0]))
 var m={}
 for k in PULSOS:
  if c.has(k) and not (c[k] is bool and not c[k]) and not (c[k] is int and c[k]==0):m[k]=c[k]
 if not m.is_empty():g.gesto_red.rpc_id(1,var_to_bytes(m))
func recibir(g,bytes:PackedByteArray):
 var m=Espejo.leer(bytes)
 if m.is_empty():return
 recibidas+=1;bytes_total+=bytes.size()
 if m.n!=partida or not completo:
  # Partida nueva: mismo mapa, mismos sitios. Y desde la primera copia entera.
  if not m.q.has("/ronda"):return
  partida=m.n;semilla=m.s;completo=true
  g.cambiar_mapa(str(m.get("z","plaza")));g.preparar_invitado(m.s)
 if m.i and not g.sim.arcade.iglesia:
  if g.entrar_iglesia_arcade():g.sim.arcade.iglesia=true
 espejo.aplicar(g.sim,m,yo,func(e):g.sim.arcade.demonios.registrar_muerte(e))
 for s in m.a:
  if s is Array and s.size()==3:g.audio(String(s[0]),float(s[1]),float(s[2]))
 g.reflect()
# Entre copia y copia todo sigue su camino, y tu paso no espera al anfitrión.
func adelantar(g,c:Dictionary,dt:float):
 var sim=g.sim;var d=sim.arcade
 if not completo or not sim.players.has(1):return
 var k=1.-exp(-dt*15.)
 for e in sim.enemies:
  if e.has("red"):e.p=e.p.lerp(e.red,k) if e.p.distance_squared_to(e.red)<9. else e.red
 for id in sim.players:
  if id==1:continue
  var q=sim.players[id]
  if q.has("red"):q.p=q.p.lerp(q.red,k) if q.p.distance_squared_to(q.red)<9. else q.red
 for lista in [sim.bolts,d.lanzallamas.bolas,d.bendiciones.balas.animas]:
  for b in lista:
   if b.has("v"):b.p+=b.v*dt
 for b in d.cohetes.bolas:b.p+=b.dir*d.cohetes.PASO*dt
 for f in d.pentagramas.activos+d.resaca.graficos.activos:f.t+=dt
 var f=d.infierno
 f.reloj+=dt;d.grietas.reloj+=dt
 for i in f.n:
  f.previa[i]=f.pos[i]
  if f.espera[i]>0.:f.espera[i]-=dt
  else:f.pos[i]+=f.vel[i]*dt
 mover(sim,d,sim.players[1],c,dt)
func mover(sim,d,p,c:Dictionary,dt:float):
 if not p.has("red"):return
 if p.hp<=0 or d.toma():p.p=p.red;p.v=Vector3.ZERO;return
 p.dir=c.dir
 var suelo:float=sim.level.surface(p.p.x,p.p.z,p.p.y);var landed:bool=p.p.y<=suelo+.025
 p.vy=float(p.get("vy",0.))
 if p.get("impulso_aire",false):p.v=p.get("red_v",Vector3.ZERO);p.vy=p.get("red_vy",0.) if absf(p.vy-p.get("red_vy",0.))>3. else p.vy
 elif float(p.get("arcade_roll",0.))>0.:p.v=p.get("arcade_roll_dir",Vector3.ZERO)*8.6
 else:p.v=Walk.velocity(p.v,c.axes,p.dir.x,landed,dt,true,true)
 var k:float=1. if p.get("impulso_aire",false) else float(p.get("arcade_velocidad",1.))*float(p.get("arcade_marcha",1.))
 p.p=sim.level.slide(p.p,p.v*dt*k)
 if landed and c.jump:p.vy=8.75
 p.vy-=21.5*dt
 suelo=sim.level.surface(p.p.x,p.p.z,p.p.y);var y:float=p.p.y+p.vy*dt
 if landed and p.vy<=0. and y>7. and y-suelo<.3:y=suelo
 if y<=suelo:p.vy=0.
 p.p.y=maxf(suelo,y)
 # Corrección suave hacia lo que dice el anfitrión; si es mucha, sin rodeos.
 var falta:Vector3=p.red-p.p
 var lejos=falta.length()
 if lejos>3.2:p.p=p.red;p.v=p.get("red_v",Vector3.ZERO)
 elif lejos>.02:p.p+=falta*(1.-exp(-dt*(2.2 if p.v.length()>1. else 7.)))

# --- Encontrarse -------------------------------------------------------------
func anunciar(g,dt:float):
 latido-=dt
 if latido>0.:return
 latido=1.
 if voz==null:
  voz=PacketPeerUDP.new();voz.set_broadcast_enabled(true)
 var texto=JSON.stringify([SENA,VERSION,nombre,g.sim.players.size(),g.sim.arcade.ronda]).to_utf8_buffer()
 for ip in difusiones():
  voz.set_dest_address(ip,FARO);voz.put_packet(texto)
static func propias()->Array:
 return Array(IP.get_local_addresses()).filter(func(a):return a.count(".")==3 and not a.begins_with("127.") and not a.begins_with("169.254."))
static func difusiones()->Array:
 var l=["255.255.255.255"]
 for a in propias():
  var x=a.rsplit(".",true,1)[0]+".255"
  if x not in l:l.append(x)
 return l
func escuchar(dt:float):
 if oreja==null:
  oreja=PacketPeerUDP.new()
  if oreja.bind(FARO)!=OK:oreja=null;return
 while oreja.get_available_packet_count()>0:
  var b=oreja.get_packet();var ip=oreja.get_packet_ip()
  if b.size()>300:continue
  var m=JSON.parse_string(b.get_string_from_utf8())
  if not m is Array or m.size()!=5 or not m[0] is String or m[0]!=SENA or not m[1] is float or int(m[1])!=VERSION or not m[2] is String or not m[3] is float or not m[4] is float:continue
  hallados[ip]={"nombre":m[2].substr(0,18).to_upper(),"n":int(m[3]),"ola":int(m[4]),"t":3.5}
 for ip in hallados.keys():
  hallados[ip].t-=dt
  if hallados[ip].t<=0.:hallados.erase(ip)
func callar():
 if oreja:oreja.close();oreja=null
 if voz:voz.close();voz=null
 hallados.clear()
# Una IP o un nombre de equipo normal; nada de espacios ni rutas.
static func direccion(t:String)->bool:
 if t.is_valid_ip_address():return true
 var r=RegEx.create_from_string("^[A-Za-z0-9]([A-Za-z0-9-]{0,61}[A-Za-z0-9])?(\\.[A-Za-z0-9]([A-Za-z0-9-]{0,61}[A-Za-z0-9])?)*$")
 return t.length()<=60 and r.search(t)!=null
static func puede()->bool:return not OS.has_feature("web")
static func mote()->String:
 for v in ["USERNAME","USER"]:
  var x=OS.get_environment(v)
  if not x.is_empty():return x.substr(0,14)
 return OS.get_model_name().substr(0,14) if OS.has_feature("mobile") else "ROMERO"

# --- Lo que se ve de los demás -----------------------------------------------
# Nombre y vida sobre cada compañero; si ha caído y no lo tienes delante, una
# flecha en el borde. Y tu propia cuenta atrás cuando el que ha caído eres tú.
func dibujar(g,decor,w:float,h:float):
 var n=1;var lineas=0;var marco:Vector2=g.camera.get_viewport().get_visible_rect().size
 for id in g.sim.players:
  if id==1:continue
  n+=1
  var q=g.sim.players[id];var caido_:bool=q.hp<=0;var junto:bool=q.get("arcade_levanta",false)
  var tinte:Color=decor.SANGRE if caido_ or q.hp<=35 else decor.ORO
  var texto="ROMERO %d · %d"%[n,q.hp]
  if caido_:texto=("LEVANTANDO · %d" if junto else "¡LEVÁNTALO! · %d")%ceili(float(q.get("arcade_suelo",0.))/(RAPIDO if junto else 1.))
  var delta:Vector3=q.p-g.sim.players[1].p;var giro=wrapf(atan2(delta.x,-delta.z)-g.yaw,-PI,PI)
  var ancho=minf(w*.44,200.)
  if absf(giro)<PI*.42:
   var en:Vector2=g.camera.unproject_position(q.p+UP*(1.95 if not caido_ else .9))*Vector2(w,h)/marco
   if en.x>20. and en.x<w-20.:
    var y=clampf(en.y,h*.2,h*.7)
    decor.titulo(g,texto,clampf(en.x,ancho*.5,w-ancho*.5),y-6.,ancho,16,tinte)
    if not caido_:decor.mancha(Rect2(en.x-29.,y-1.,58.,5.),decor.NOCHE);decor.mancha(Rect2(en.x-28.,y,56.*clampf(q.hp/float(q.get("arcade_vida_max",100)),0.,1.),3.),tinte)
    continue
  if caido_:
   var margen=ancho*.5+10.;var y=h*.44+lineas*24.;lineas+=1
   decor.titulo(g,texto+"  ▶" if giro>0. else "◀  "+texto,w-margen if giro>0. else margen,y,ancho,15,tinte)
 var p=g.sim.players[1]
 if p.hp<=0 and g.sim.players.size()>1:
  var junto:bool=p.get("arcade_levanta",false)
  decor.titulo(g,"HAS CAÍDO",w*.5,h*.42,w*.8,40,decor.SANGRE)
  decor.titulo(g,("TE ESTÁN LEVANTANDO · %d" if junto else "UN COMPAÑERO PUEDE LEVANTARTE · %d")%ceili(float(p.get("arcade_suelo",0.))/(RAPIDO if junto else 1.)),w*.5,h*.47,w*.92,20,decor.ALMA)
