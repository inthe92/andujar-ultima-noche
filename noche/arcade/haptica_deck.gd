extends RefCounted
# Vibración de la Deck por capas. En un móvil cada suceso es un zumbido suelto;
# aquí hay golpes que caen, motores que ronronean y un latido, y se mezclan.
# No toca la simulación: sólo la mira.
const Arms=preload("res://noche/armas.gd")
const Efectos=preload("res://noche/arcade/efectos_graficos.gd")
const Llamas=preload("res://noche/arcade/lanzallamas.gd")
const FUERZAS=["NO","SUAVE","NORMAL","FUERTE"]
const GANANCIA=[0.,.42,.72,1.]
const CAP=14
const CADA=70 # ms entre envíos
const LATIDO_DESDE=30
var fuerza:=2
var golpes:Array=[] # [empieza, dura, fino, grave, se apaga]
var fondo:=Vector2.ZERO
var ahora:=0.
var enviado:=Vector2.ZERO
var enviado_ms:=0
var mando:=-1
var antes:={}
var latido:=0.

# Fino es el motor agudo y grave el gordo. Dos golpes a la vez no se suman:
# manda el mayor, y así una explosión se nota aunque estés disparando.
func golpe(fino:float,grave:float,dura:float,espera:=0.,cae:=true):
 if golpes.size()>=CAP:golpes.remove_at(0)
 golpes.append([ahora+espera,maxf(.03,dura),fino,grave,cae])

func nivel()->Vector2:
 var v=fondo
 for z in golpes:
  var u=(ahora-z[0])/z[1]
  if u<0. or u>=1.:continue
  var k=pow(1.-u,1.4) if z[4] else 1.
  v=v.max(Vector2(z[2],z[3])*k)
 return (v*GANANCIA[fuerza]).clamp(Vector2.ZERO,Vector2.ONE)

# Lo que ya emitía el juego, con más cuerpo: los actuadores de la Deck son
# suaves y un pulso de 20 ms ni se siente.
func recibir(tipo:int,perfil:Vector3):
 if perfil.z<=0.:return
 golpe(minf(1.,perfil.x*1.2),minf(1.,perfil.y*1.3),maxf(.045,perfil.z*1.6))
 if tipo==8:golpe(1.,1.,.30,.05)

func callar():
 golpes.clear();fondo=Vector2.ZERO;antes={}
 if mando>=0 and mando in Input.get_connected_joypads():Input.stop_joy_vibration(mando)
 enviado=Vector2.ZERO;enviado_ms=0

func subida(clave:String,valor)->bool:
 var hay=antes.has(clave);var previo=antes.get(clave)
 antes[clave]=valor
 return hay and previo!=valor

func observar(g):
 fondo=Vector2.ZERO
 if g.state!="play" or not g.sim or g.sim.arcade==null or not g.sim.players.has(g.me):return
 var p=g.sim.players[g.me];var d=g.sim.arcade
 var ronco=.5+.5*sin(ahora*41.)
 # Motores: la motosierra ruge mientras cortas y el lanzallamas sopla.
 if p.hp>0 and p.gun in [Arms.BRUSH,Arms.DESBROZADORA] and p.shot>0.:fondo=Vector2(.40+.16*ronco,.30 if p.gun==Arms.BRUSH else .46)
 if Llamas.activo(p) and float(p.get("arcade_chorro",0.))>0.:fondo=fondo.max(Vector2(.34+.20*randf(),.26+.14*ronco))
 # La bomba infernal: sube apretando, se calla arriba, y cae encima.
 var b=d.bomba
 match b.fase:
  "plantar":fondo=fondo.max(Vector2(.10,.22))
  "subir":fondo=fondo.max(Vector2(.45,.35)+Vector2(.45,.50)*clampf(b.t/b.T_SUBIR,0.,1.))
  "caer":fondo=fondo.max(Vector2(.15,.25)+Vector2(.55,.65)*clampf(b.t/b.T_CAER,0.,1.))
  "onda":fondo=fondo.max(Vector2(.30,.85)*clampf(1.-b.t/2.4,0.,1.))
 if subida("bomba",b.fase) and b.fase=="onda":golpe(1.,1.,1.1,0.,false);golpe(.8,1.,1.6,1.1)
 # Entrada de un jefe: un golpe al plantarse y el rugido.
 var pres=d.presentacion if "presentacion" in d else null
 if pres!=null:
  if subida("jefe",pres.fase) and pres.fase=="toma":golpe(.35,1.,.32)
  if subida("rugido",pres.hecho) and pres.hecho:golpe(.75,1.,.75);golpe(.4,.8,.35,.80)
 if subida("ola",d.ronda) and d.ronda>0:golpe(.2,.75,.22);golpe(.2,.75,.30,.30)
 # Cuerpo: propulsores, caídas, esquive, patada y peine que entra.
 var aire=bool(p.get("impulso_aire",false))
 if subida("aire",aire):golpe(.7,1.,.36) if aire else golpe(.35,.9,.18)
 var vy=float(p.get("vy",0.));var antes_vy=float(antes.get("vy",0.));antes.vy=vy
 if not aire and antes_vy<-5.5 and vy>-1.:golpe(.15,clampf(-antes_vy*.055,.25,.85),.13)
 if subida("esquive",float(p.get("arcade_roll",0.))>0.) and p.arcade_roll>0.:golpe(.55,.25,.11)
 if subida("roce",int(d.infierno.roces)) and d.infierno.racha>0:golpe(.0,.34,.045)
 if subida("patada",float(p.get("arcade_kick",0.))>0.) and p.arcade_kick>0.:golpe(.25,.6,.09)
 var etapa=int(p.get("stage_r",0));var cargadas=Arms.loaded(p) if Arms.firearm(p.gun) else 0
 var paso=subida("etapa",[p.gun,etapa]);var entra=cargadas>int(antes.get("cargadas",cargadas));antes.cargadas=cargadas
 if entra:golpe(.55,.30,.055)
 elif paso and etapa!=Arms.IDLE:golpe(.38,.10,.035)
 # Explosiones: cada una se nota una vez, y menos cuanto más lejos.
 for f in d.resaca.graficos.activos:
  if f.tipo!=Efectos.EXPLOSION or f.has("notada"):continue
  f.notada=true
  var cerca=clampf(1.-(f.p.distance_to(g.pos)-2.)/22.,0.,1.)
  if cerca>0.:golpe(.55*cerca,minf(1.,(.45+f.tam*.16)*cerca+.1),.16+.10*minf(3.,f.tam))
 # Con poca vida, el corazón: más deprisa cuanto menos queda.
 if p.hp>0 and p.hp<=LATIDO_DESDE:
  if ahora>=latido:
   latido=ahora+lerpf(.62,1.05,float(p.hp)/LATIDO_DESDE)
   golpe(.05,.62,.075);golpe(.05,.42,.080,.17)

func avanzar(g):
 ahora=Time.get_ticks_msec()/1000.
 golpes=golpes.filter(func(z):return ahora<z[0]+z[1])
 observar(g)
 enviar(nivel())

func enviar(v:Vector2):
 if DisplayServer.get_name()=="headless":return
 var pads=Input.get_connected_joypads()
 if pads.is_empty():return
 var ms=Time.get_ticks_msec();var quieto=v.length()<.03
 if quieto:
  if enviado!=Vector2.ZERO:Input.stop_joy_vibration(pads[0]);enviado=Vector2.ZERO
  return
 # Un salto brusco sale al momento; lo demás, al ritmo que aguanta el motor.
 if ms-enviado_ms<CADA and v.x-enviado.x<.12 and v.y-enviado.y<.12:return
 mando=pads[0];enviado=v;enviado_ms=ms
 Input.start_joy_vibration(mando,v.x,v.y,.16)
