extends RefCounted
# Los demonios salen de la lava: del río donde lo hay y, en todos los mapas, de las
# grietas abiertas. Primero se hincha una burbuja, luego revienta y saltan a tierra.
# En el aire se les puede disparar. Cada demonio lleva su salto en `brote`; aquí no
# se guarda nada más, así que en cooperativo viaja con él.
const UP=Vector3.UP
const G=21.5
const BURBUJA=.95 # aviso antes de saltar
const PARTE_RIO=.55
const PARTE_GRIETA=.38
const TOPE=6 # saltando a la vez
const HOJA="res://noche/arcade/recursos_propios/lava/salpicaduras.webp"
var rio:Array=[] # {"de","a"}: del cauce a un nodo de la orilla o del tablero
var azar:=RandomNumberGenerator.new() # aparte: no cambia el sorteo de la horda
var sonidos:Array=[]
var raiz:Node3D
var sprites:Array[Sprite3D]=[]

# Se calcula una vez por mapa: a qué sitio pisable se llega de un salto desde el río.
func preparar(d,l):
 rio.clear();sonidos.clear();azar.seed=1809
 if d.campo==null or not d.campo.doble:return
 var lava:Array=[]
 for z in range(-36,37,2):
  for x in range(-30,31,2):
   var q=Vector3(x+l.ORIGEN.x,l.LAVA,z)
   if l.cota(q.x,q.z)<l.LAVA-.35 and l.tablero(q.x,q.z)==-INF:lava.append(q)
 for a in d.puntos:
  var alto:bool=a.y>l.LAVA+4.;var mejor=null;var nota=INF
  for q in lava:
   var r=Vector2(q.x-a.x,q.z-a.z).length()
   if r<2.8 or r>(9.5 if alto else 6.5):continue
   var n=absf(r-(6. if alto else 4.))+azar.randf()
   if n<nota and libre(l,q,a):nota=n;mejor=q
  if mejor!=null:rio.append({"de":mejor,"a":a})
static func arco(de:Vector3,a:Vector3)->Vector2: # velocidad vertical y tiempo de vuelo
 var cima=maxf(de.y,a.y)+(2.3 if a.y-de.y>3. else 1.5);var y=de.y-.8;var vy=sqrt(2.*G*(cima-y))
 return Vector2(vy,vy/G+sqrt(2.*(cima-a.y)/G))
static func sitio(de:Vector3,a:Vector3,v:Vector2,u:float)->Vector3:
 var p=de.lerp(a,clampf(u/v.y,0.,1.));p.y=de.y-.8+v.x*u-.5*G*u*u;return p
# Nada en el camino: ni pretil, ni arco, ni árbol.
static func libre(l,de:Vector3,a:Vector3)->bool:
 var v=arco(de,a)
 for i in range(3,14):
  var q=sitio(de,a,v,v.y*i/14.)
  if (l.tapado(q,.42) if l.has_method("tapado") else l.blocked(Vector3(q.x,a.y,q.z),.42)):return false
 return true

# De dónde sale el próximo: {} si le toca aparecer como siempre.
func elegir(sim,d,p)->Dictionary:
 if d.bajo_techo() or sim.enemies.filter(func(e):return e.has("brote")).size()>=TOPE:return {}
 var suerte=azar.randf();var lista:Array=[]
 if suerte<PARTE_RIO and not rio.is_empty():
  lista=rio.filter(func(s):var r:float=s.a.distance_to(p.p);return r>5.5 and r<22. and absf(s.a.y-p.p.y)<5.)
 if lista.is_empty() and suerte<PARTE_GRIETA:
  for c in d.grietas.lista:
   if not c.rota or d.grietas.boca(c,d.grietas.reloj)<.9:continue
   var de:Vector3=c.pts[c.pts.size()/2]
   if de.distance_to(p.p)<5. or de.distance_to(p.p)>20.:continue
   for v in d.vecinos_aparicion:
    var r:float=v.p.distance_to(de)
    if r>1.6 and r<4.5 and v.p.distance_to(p.p)>4.5 and absf(v.p.y-de.y)<1.2:lista.append({"de":de,"a":v.p})
 if lista.is_empty():return {}
 # Mejor donde se vea: es media gracia. Y nunca dos encima.
 var frente=Vector3(sin(p.dir.x),0,-cos(p.dir.x))
 for intento in 10:
  var s:Dictionary=lista[azar.randi()%lista.size()]
  if intento<6 and frente.dot((s.a-p.p).normalized())<.2:continue
  if sim.level.blocked(s.a,.54) or not libre(sim.level,s.de,s.a):continue
  if sim.enemies.any(func(e):return e.life>0 and (e.p.distance_to(s.a)<1.5 or e.has("brote") and e.brote.de.distance_to(s.de)<1.6)):continue
  return s
 return {}
func echar(sim,e,s:Dictionary):
 var v=arco(s.de,s.a)
 e.brote={"de":s.de,"a":s.a,"v":v,"t0":sim.timer};e.p=s.de-UP*(float(e.get("brutal_altura",1.9))+.4);e.vy=0.;e.stride=0.
func mover(sim,e):
 var b=e.brote;var u:float=sim.timer-b.t0-BURBUJA
 if u<0.:e.stride=0.;return
 if not e.get("brote_roto",false):
  e.brote_roto=true
  if sim.players.values().any(func(q):return q.p.distance_to(b.de)<24.):sonidos.append(["siseo",-5.,.6]);sonidos.append(["descarga",-9.,.55])
 if u<b.v.y:e.p=sitio(b.de,b.a,b.v,u);return
 e.p=b.a+UP*float(e.get("brutal_flota",0.));soltar(e);e.home=b.a;e.way=b.a;e.goal=b.a;e.path=0.;e.delay=maxf(.3,e.delay-1.)
func soltar(e):
 e.erase("brote");e.erase("brote_roto");e.vy=0.
# Muerto en el aire: cae a plomo, a la lava si es lo que hay debajo.
func caer(sim,e):
 e.brutal_flota=maxf(.02,e.p.y-sim.level.surface(e.p.x,e.p.z,e.p.y));soltar(e)
func limpiar():sonidos.clear()

# --- Dibujo ---------------------------------------------------------------------
func montar(parent:Node3D):
 if parent.has_node("Caldera"):parent.get_node("Caldera").free()
 raiz=Node3D.new();raiz.name="Caldera";parent.add_child(raiz);sprites.clear()
 for i in TOPE:
  var s=Sprite3D.new();s.texture=load(HOJA);s.hframes=4;s.vframes=2;s.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y;s.shaded=false;s.visible=false
  s.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD;s.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS;s.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  raiz.add_child(s);sprites.append(s)
func render(sim):
 if not is_instance_valid(raiz):return
 var k=0
 for e in sim.enemies:
  if k>=sprites.size():break
  if not e.has("brote"):continue
  var t:float=sim.timer-e.brote.t0
  if t<0. or t>BURBUJA+.62:continue
  var s=sprites[k];k+=1;s.visible=true
  s.frame=0 if t<BURBUJA*.42 else (1 if t<BURBUJA else (2 if t<BURBUJA+.30 else 3))
  var lado:float=3.*clampf(float(e.get("brutal_radio",.55))/.55,.9,1.5)*(.45+.55*smoothstep(0.,BURBUJA*.8,t));s.pixel_size=lado/384.
  # El charco pintado queda bajo la superficie.
  s.position=e.brote.de+UP*lado*(.5-.115)
 for i in range(k,sprites.size()):sprites[i].visible=false
