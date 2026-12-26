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
var trepador=preload("res://noche/arcade/trepador.gd").new()
const PARTE_TREPA=.4 # de los que salen del río, donde hay muro
const HOJA="res://noche/arcade/recursos_propios/lava/salpicaduras.webp"
var rio:Array=[] # {"de","a"}: del cauce a un nodo de la orilla o del tablero
var azar:=RandomNumberGenerator.new() # aparte: no cambia el sorteo de la horda
var sonidos:Array=[]
var raiz:Node3D
var sprites:Array[Sprite3D]=[]

# Se calcula una vez por mapa: a qué sitio pisable se llega de un salto desde el río.
func preparar(d,l):
 rio.clear();sonidos.clear();azar.seed=1809
 if d.campo==null or not d.campo.doble or d.cuesta!=null:return # la cuesta pone los suyos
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
 if l.has_method("muros"):trepador.reiniciar(d);trepador.desde=2;rio.append_array(l.muros())
const BRINCO=1.1 # lo que se alza de más quien salta desde tierra: libra pretiles
static func arco(de:Vector3,a:Vector3,mas:=0.)->Vector2: # velocidad vertical y tiempo de vuelo
 var cima=maxf(de.y,a.y)+(2.3 if a.y-de.y>3. else 1.5)+mas;var y=de.y-.8;var vy=sqrt(2.*G*(cima-y))
 return Vector2(vy,vy/G+sqrt(2.*(cima-a.y)/G))
static func sitio(de:Vector3,a:Vector3,v:Vector2,u:float)->Vector3:
 var p=de.lerp(a,clampf(u/v.y,0.,1.));p.y=de.y-.8+v.x*u-.5*G*u*u;return p
# Nada en el camino: ni pretil, ni arco, ni árbol.
static func libre(l,de:Vector3,a:Vector3,mas:=0.)->bool:
 var v=arco(de,a,mas)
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
 var muros:Array=lista.filter(func(s):return s.has("trepa"))
 if not muros.is_empty():
  lista=lista.filter(func(s):return not s.has("trepa"))
  if d.ronda>=trepador.desde and trepador.vivos(sim)<trepador.TOPE and (lista.is_empty() or azar.randf()<PARTE_TREPA):lista=muros
 if lista.is_empty():return {}
 # Mejor donde se vea: es media gracia. Y nunca dos encima.
 var frente=Vector3(sin(p.dir.x),0,-cos(p.dir.x))
 for intento in 10:
  var s:Dictionary=lista[azar.randi()%lista.size()]
  if intento<6 and frente.dot((s.a-p.p).normalized())<.2:continue
  if sim.level.blocked(s.a,.54) or not s.has("trepa") and not libre(sim.level,s.de,s.a,s.get("mas",0.)):continue
  if sim.enemies.any(func(e):return e.life>0 and (e.p.distance_to(s.a)<1.5 or e.has("brote") and e.brote.de.distance_to(s.de)<1.6)):continue
  return s
 return {}
func echar(sim,e,s:Dictionary):
 if s.has("trepa"):trepador.empezar(sim,sim.arcade,e,s);return
 var v=arco(s.de,s.a,s.get("mas",0.))
 e.brote={"de":s.de,"a":s.a,"v":v,"t0":sim.timer};e.p=s.de-UP*(float(e.get("brutal_altura",1.9))+.4);e.vy=0.;e.stride=0.
 if s.has("seco"):e.brote.seco=true;e.p=s.de-UP*.8
func mover(sim,e):
 if e.brote.has("trepa"):trepador.trepar(sim,e,sonidos);return
 var b=e.brote;var u:float=sim.timer-b.t0-(b.get("agacha",AGACHA) if b.has("seco") else BURBUJA)
 if e.get("brutal","") in trepador.FAMILIA:trepador.volar(e,u)
 if u<0.:e.stride=0.;return
 if not e.get("brote_roto",false):
  e.brote_roto=true
  if b.has("seco"):return
  if sim.players.values().any(func(q):return q.p.distance_to(b.de)<24.):sonidos.append(["siseo",-5.,.6]);sonidos.append(["descarga",-9.,.55])
 if u<b.v.y:e.p=sitio(b.de,b.a,b.v,u);return
 e.p=b.a+UP*float(e.get("brutal_flota",0.));soltar(e);e.home=b.a;e.way=b.a;e.goal=b.a;e.path=0.;e.delay=maxf(.3,e.delay-1.)
 if e.has("trepa_pose"):trepador.caer(sim,sim.arcade,e,b.get("zarpa",false))
# Brinco en seco: donde el mapa tiene piedras en el aire, quien persigue y llega al pie
# de un tramo de salto se agacha y salta. Los jefes no: no caben.
const AGACHA=.34
func brincar(sim,e):
 var l=sim.level
 if not "brincos" in l or l.brincos.is_empty() or e.get("jefe_arcade",false) or e.get("charge",0.)>0. or sim.timer<float(e.get("brinco_t",0.)):return
 e.brinco_t=sim.timer+.22+.02*(int(e.id)%5)
 var red:AStar3D=l.nodes;var pie:int=red.get_closest_point(e.p)
 if pie<0 or red.get_point_position(pie).distance_to(e.p)>1.4:return
 var ruta=red.get_id_path(pie,red.get_closest_point(e.goal))
 if ruta.size()<2 or not l.brincos.has(Vector2i(ruta[0],ruta[1])):return
 # En la piedra se cae donde haya sitio.
 for id in (l.nodos_piedra[l.de_piedra[ruta[1]]] if l.de_piedra.has(ruta[1]) else [ruta[1]]):
  var a:Vector3=red.get_point_position(id);var de:Vector3=e.p+UP*.8
  if sim.enemies.any(func(o):return o.id!=e.id and o.life>0. and (o.brote.a if o.has("brote") else o.p).distance_to(a)<1.) or not libre(l,de,a,BRINCO):continue
  e.brote={"de":de,"a":a,"v":arco(de,a,BRINCO),"t0":sim.timer,"seco":true};e.brinco_t=sim.timer+3.;e.vy=0.;return
func soltar(e):
 e.erase("brote");e.erase("brote_roto");e.vy=0.
# Muerto en el aire: cae a plomo, a la lava si es lo que hay debajo.
func caer(sim,e):
 # Colgado del muro, se escurre ahí mismo: no hay caída que dibujar.
 if e.brote.has("trepa"):soltar(e);e.p.y=sim.level.surface(e.p.x,e.p.z,e.p.y);return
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
  if not e.has("brote") or e.brote.has("seco") or e.brote.has("trepa"):continue
  var t:float=sim.timer-e.brote.t0
  if t<0. or t>BURBUJA+.62:continue
  var s=sprites[k];k+=1;s.visible=true
  s.frame=0 if t<BURBUJA*.42 else (1 if t<BURBUJA else (2 if t<BURBUJA+.30 else 3))
  var lado:float=3.*clampf(float(e.get("brutal_radio",.55))/.55,.9,1.5)*(.45+.55*smoothstep(0.,BURBUJA*.8,t));s.pixel_size=lado/384.
  # El charco pintado queda bajo la superficie.
  s.position=e.brote.de+UP*lado*(.5-.115)
 for i in range(k,sprites.size()):sprites[i].visible=false
