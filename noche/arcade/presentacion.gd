extends RefCounted
# Presentación de cada jefe: la cámara vuela hasta él, hace su gesto, cae el
# rótulo con su nombre y vuelve a tus ojos. Sale siempre con la calle ya limpia,
# así que no corta ninguna pelea, y se salta disparando.
const UP=Vector3.UP
const Archivo=preload("res://noche/arcade/archivo_leyendas.gd")
const T_IDA=.55
const T_VUELTA=.42
const T_GESTO=.95 # cuándo ruge y cae el nombre
# Cuánto se queda la cámara con él, vuelo aparte.
const LARGA=2.45 # leyendas y jefes de cada cinco oleadas
const CORTA=1.15 # el jefe corriente de oleada
const FINAL=3.3 # La Falsa Virgen
const RESPIRO=.65 # al volver, lo que tarda en poder atacar
const LEMAS={"virgen_noche":"SAN MIGUEL · LA ÚLTIMA MISA","fogonero":"LA SUBIDA · EL HORNO DEL INFIERNO"}
var jefes:Array=[]
var fase:="" # ida, toma, vuelta
var t:=0.
var dura:=LARGA
var nombre:=""
var lema:=""
var foco:=Vector3.ZERO
var alto:=3.4
var sitio:=Vector3.ZERO # dónde se planta la cámara
var girar:=false # al volver, tus ojos ya miran al jefe
var corte:=false # sin línea limpia hasta él, se corta en vez de volar
var hecho:=false # ya ha rugido
var lado:=1.
var reloj:=0.
var sonidos:Array=[]
var poses:Array=[]
var suelto:=false # sólo la salta una pulsación nueva, no el dedo que ya venía disparando
var apretado:=false

func activa()->bool:return fase!=""
func limpiar():
 soltar();fase="";t=0.;jefes.clear();sonidos.clear()
func soltar():
 for e in jefes:
  if e.has("ley"):e.pose_ley=""
  e.charge=0.;e.release=0.;e.presenta=false;e.delay=maxf(e.delay,RESPIRO)

func empezar(sim,d,p):
 jefes=sim.enemies.filter(func(e):return e.life>0. and e.get("jefe_arcade",false))
 if jefes.is_empty():return
 var e=jefes[0];var otro=d.leyendas.pareja_viva(e) if e.has("ley") else null
 var final:bool=d.iglesia;var leyenda:bool=e.has("ley")
 dura=FINAL if final else (LARGA if leyenda or e.get("elite_arcade",false) else CORTA)
 foco=e.p;alto=e.brutal_altura
 nombre=str(d.leyendas.ENTRADA[e.brutal]) if leyenda else e.jefe_nombre
 lema=d.campo.NOMBRE+" · "+d.ultima() if d.campo!=null and e.brutal=="virgen_noche" else LEMAS.get(e.brutal,"JEFE DE LA OLEADA %d"%d.ronda)
 if leyenda:
  var i=Archivo.indice(e.brutal)
  if i>=0:lema=str(Archivo.FICHAS[i].sitio).to_upper()
 # Los dos de una pareja salen juntos en el mismo plano.
 if otro!=null:
  juntar(sim,d,p,e,otro)
  if otro.p.distance_to(e.p)<7.:foco=(e.p+otro.p)*.5;alto+=e.p.distance_to(otro.p)*.22
  else:jefes=[e]
 if not encuadrar(sim,p):jefes.clear();return
 for o in jefes:
  # Quietos y de cara a la cámara mientras dure.
  o.presenta=true;o.charge=0.;o.release=0.;o.stride=0.
  var v=sitio-o.p;v.y=0.
  if v.length_squared()>.01:o.brutal_rumbo=v.normalized()
 poses=[];
 for o in jefes:poses.append(gesto_de(d,o))
 fase="ida";t=0.;hecho=false;girar=false;suelto=false;lado=1. if d.rng.randf()<.5 else -1.
 d.anuncio="";d.aviso=0.;sonidos.append(["cerrojo",-4.,.5])
# El segundo de la pareja aparece al lado del primero, visto desde donde estás.
func juntar(sim,d,p,e,otro):
 var hacia:Vector3=p.p-e.p;hacia.y=0.
 hacia=hacia.normalized() if hacia.length()>.5 else Vector3.BACK
 for lejos in [3.1,3.8,2.5]:
  for giro in [PI*.5,-PI*.5,PI*.36,-PI*.36,PI*.66,-PI*.66]:
   var q:Vector3=e.p+hacia.rotated(UP,giro)*lejos;q.y=sim.level.surface(q.x,q.z,e.p.y+.2)
   if absf(q.y-e.p.y)>.4 or sim.level.blocked(q,otro.get("brutal_radio",.8)) or not sim.level.visible(e.p+UP,q+UP):continue
   otro.p=q;d.pentagramas.aparecer(q,otro.get("brutal_radio",.8));return
# Las leyendas tienen postura propia: se enseña la más vistosa de las suyas.
func gesto_de(d,o)->Array:
 if not o.has("ley"):return []
 var filas:Dictionary=d.leyendas.ATAQUES[o.brutal]
 for tipo in ["grito","area","raices","cabeza","cura"]:
  for a in filas:
   if filas[a].tipo==tipo:return filas[a].poses
 return filas.values()[0].poses

# Un sitio despejado delante de él: primero en la línea que os une, luego en abanico.
func encuadrar(sim,p)->bool:
 var hacia:Vector3=p.p-foco;hacia.y=0.
 if hacia.length()<2.:hacia=Vector3.BACK
 hacia=hacia.normalized();var ojo:Vector3=p.p+UP*1.48;var pecho=foco+UP*alto*.55
 var arboles:Array=sim.level.trees if "trees" in sim.level else []
 # Primero sin ningún naranjo por medio; si no hay manera, con él.
 for paso in 60:
  var lejos:float=[alto*1.75,alto*1.4,alto*1.1][int(paso/10)%3]
  var giro:float=[0.,.4,-.4,.8,-.8,1.3,-1.3,2.,-2.,PI][paso%10]
  var q:Vector3=foco+hacia.rotated(UP,giro)*lejos
  if paso<30 and arboles.any(func(a):return tapa(a[0],q,foco)):continue
  var suelo:float=sim.level.surface(q.x,q.z,foco.y+.3)
  if absf(suelo-foco.y)>1.2:continue
  q.y=suelo
  if sim.level.blocked(q,.45):continue
  q.y+=.95
  if not sim.level.visible(q,pecho) or not sim.level.visible(q,foco+UP*alto*.9):continue
  # Que ninguna columna ni esquina le coma un costado durante el travelling.
  var costado=(foco-q).cross(UP).normalized();var limpio=true
  for z in [-1.,1.]:
   if sim.level.blocked(q-UP*.95+costado*z*.7,.3) or not sim.level.visible(q+costado*z*.7,pecho+costado*z*1.35) or not sim.level.visible(q-costado*z*.7,pecho+costado*z*1.35):limpio=false
  if not limpio and lejos>alto*1.2:continue
  sitio=q;corte=not sim.level.visible(ojo,q);return true
 return false

# Un árbol estorba si su copa se mete entre la cámara y el jefe.
static func tapa(arbol:Vector3,desde:Vector3,hasta:Vector3)->bool:
 var a=Vector2(desde.x,desde.z);var b=Vector2(hasta.x,hasta.z);var o=Vector2(arbol.x,arbol.z)
 return Geometry2D.get_closest_point_to_segment(o,a,b).distance_to(o)<2.1 and o.distance_to(b)>1.

func entrada(p,input:Dictionary,dt:float)->Dictionary:
 if fase=="":
  # El gatillo que sigue apretado al volver no cuenta como otro toque.
  if apretado:p.was_down=bool(input.fire);apretado=false
  return input
 if fase!="vuelta" and (fase=="toma" or t>.35):
  for k in ["fire","jump","kick","roll","grenade"]:
   if input.get(k,false) and (k!="fire" or suelto):pasar("vuelta");break
 suelto=suelto or not input.fire;apretado=input.fire
 var quieto=input.duplicate()
 quieto.axes=Vector2.ZERO;quieto.fire=false;quieto.jump=false;quieto.reload=false;quieto.dir=p.dir
 for k in ["kick","grenade","roll","shield","taunt","unload","dropammo","bomba"]:quieto.erase(k)
 return quieto
func pasar(f:String):
 fase=f;t=0.
 if f=="vuelta":girar=true
func actualizar(sim,d,p,dt:float):
 reloj+=dt
 if fase=="":return
 t+=dt;p.safe=maxf(p.safe,.7);p.v*=0.
 if p.hp<=0 or jefes.any(func(e):return e.life<=0. or not sim.enemies.any(func(o):return is_same(o,e))):soltar();fase="";return
 var pasado=t if fase=="ida" else T_IDA+t
 if fase!="vuelta":
  for i in jefes.size():posar(jefes[i],poses[i],pasado)
  if not hecho and pasado>=T_GESTO:rugir(d)
 match fase:
  "ida":
   if t>=T_IDA:pasar("toma")
  "toma":
   if t>=dura:pasar("vuelta");sonidos.append(["cerrojo",-6.,.8])
  "vuelta":
   for e in jefes:
    e.charge=0.;e.release=0.
    if e.has("ley"):e.pose_ley=""
   if t>=T_VUELTA:soltar();fase="";t=0.
# Prepara, golpea y se queda plantado: con sus propios dibujos de ataque.
func posar(e,mias:Array,u:float):
 var carga:bool=u>T_GESTO-.42 and u<T_GESTO;var golpe:bool=u>=T_GESTO and u<T_GESTO+.75
 if e.has("ley"):e.pose_ley=mias[0] if carga else (mias[1] if golpe else "");return
 var prep:float=e.get("brutal_windup",.4);var dado:float=e.get("brutal_release",.3)
 e.charge=maxf(.01,prep*(T_GESTO-u)/.42) if carga else 0.
 e.release=maxf(.01,dado*(1.-(u-T_GESTO)/.75)) if golpe else 0.
func rugir(d):
 hecho=true
 for e in jefes:
  sonidos.append(["grito",2.,.40+.06*jefes.find(e)])
  for k in 2:
   var fuera=Vector3(e.brutal_rumbo).cross(UP)*(k*2.-1.)*(e.brutal_radio+.75)
   d.resaca.graficos.crear(e.p+fuera+UP*.8,d.resaca.graficos.EXPLOSION,2.6)
 sonidos.append(["bomba",-3.,.62]);sonidos.append(["impacto",-1.,.5])

# --- Cámara -------------------------------------------------------------------
func camara(g):
 if fase=="":return
 if girar:
  girar=false;var v:Vector3=foco-g.pos
  if Vector2(v.x,v.z).length()>.5:
   g.yaw=atan2(v.x,-v.z);g.pitch=0.;g.sim.players[1].dir=Vector2(g.yaw,0.);g.camera.rotation=Vector3(0,-g.yaw,0)
 var cam:Camera3D=g.camera;var ojos:Transform3D=cam.global_transform;var fov:float=cam.fov
 var vertical:bool=g.hud.size.y>g.hud.size.x
 var pasado=t if fase=="ida" else (T_IDA+t if fase=="toma" else T_IDA+dura)
 # Avanza despacio hacia él sin pararse nunca, con un golpe de zoom al rugir.
 var u=clampf(pasado/(T_IDA+dura),0.,1.);var hacia=(foco-sitio)*Vector3(1,0,1)
 var at=sitio+hacia*(.02+.20*u)+hacia.normalized().cross(UP)*lado*lerpf(.65,-.35,u)+UP*lerpf(0.,.25,u)
 var mira=foco+UP*alto*lerpf(.50,.60,u)
 var toma=Transform3D(Basis.looking_at(mira-at,UP),at)
 var rugido=exp(-maxf(0.,pasado-T_GESTO)*3.2) if hecho else 0.
 var fin=(62. if not vertical else 84.)-7.*u-9.*rugido
 if rugido>.02:
  toma.origin+=toma.basis.x*sin(reloj*73.)*.07*rugido+toma.basis.y*sin(reloj*91.)*.07*rugido
 var w:=1.
 if fase=="ida":w=smoothstep(0.,1.,t/T_IDA)
 elif fase=="vuelta":w=1.-smoothstep(0.,1.,t/T_VUELTA)
 if corte:w=roundf(w)
 cam.global_transform=ojos.orthonormalized().interpolate_with(toma.orthonormalized(),w);cam.fov=lerpf(fov,fin,w)

# --- Rótulo ---------------------------------------------------------------------
func dibujar(g,w:float,h:float):
 var c=g.hud;var decor=g.arcade_hud.decor
 var entra=1.
 if fase=="ida":entra=smoothstep(0.,1.,t/T_IDA)
 elif fase=="vuelta":entra=1.-smoothstep(0.,.7,t/T_VUELTA)
 var franja=roundf(h*(.115 if w>h else .085)*entra)
 c.draw_rect(Rect2(0,0,w,franja),Color.BLACK);c.draw_rect(Rect2(0,h-franja,w,franja),Color.BLACK)
 if corte:
  # Corte seco con un parpadeo a negro, sin atravesar edificios.
  var medio=T_IDA*.5 if fase=="ida" else T_VUELTA*.5
  var negro=1.-smoothstep(0.,.10,absf(t-medio)) if fase!="toma" else 0.
  if negro>0.:c.draw_rect(Rect2(0,0,w,h),Color(0,0,0,negro))
 if fase!="vuelta" and w>h and g.clock>0.:decor.texto_fino(g,"FUEGO · SALTAR",w-86.,h-franja*.5+5.,160.,14,Color(.62,.55,.50,entra))
 if not hecho or fase=="vuelta":return
 var pasado=t+(T_IDA if fase=="toma" else 0.)-T_GESTO
 var golpe=1.-smoothstep(0.,.16,pasado)
 if golpe>0.:c.draw_rect(Rect2(0,franja,w,h-franja*2.),Color(1.,.30,.08,.30*golpe))
 # El nombre entra grande y cae a su sitio; debajo, de dónde sale.
 var y=h-franja-h*(.085 if w>h else .10)
 var letra=roundi(clampf(minf(w*.070,h*.115),30.,68.)*(1.+.9*golpe))
 var ancho=w*.92
 var banda=clampf(letra*2.3,70.,150.)
 for i in 9:
  var k=1.-absf(i-4.)/5.
  c.draw_rect(Rect2(0,y-banda*.62+i*banda/9.,w,banda/9.+1.),Color(.05,0.,0.,.62*k))
 decor.titulo(g,nombre,w*.5,y,ancho,letra,Color(1.,.80,.36))
 var hilo=w*.30*smoothstep(.10,.45,pasado)
 c.draw_rect(Rect2(w*.5-hilo,y+letra*.22,hilo*2.,2.),Color(.86,.16,.06))
 if pasado>.26:decor.titulo(g,lema,w*.5,y+letra*.22+24.,ancho,clampi(roundi(letra*.36),15,24),Color(.95,.86,.78))
