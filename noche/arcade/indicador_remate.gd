extends RefCounted
# Marcadores de HUD sin nodos, texturas, luces ni shaders nuevos.
# Únicamente para enemigos realmente debilitados; no anuncia una patada
# imposible contra un jefe ni a través de una pared.
const COLOR=Color("#efba4b")
const ACTIVO=Color("#fff0a6")
const FONDO=Color("#180d08e8")
const LIMITE=3
const DISTANCIA=10.
func candidatos(g,d)->Dictionary:
 var resultado={"objetivo":null,"marcas":[]}
 if g.state!="play" or g.map or g.remate_tercera_activo() or g.sim.visita_iglesia or not g.sim.players.has(1):return resultado
 var p:Dictionary=g.sim.players[1]
 if p.hp<=0:return resultado
 var ojo:Vector3=p.p+Vector3.UP*p.arcade_eye
 var frente=Vector3(sin(g.yaw),0,-cos(g.yaw))
 var objetivo=d.acciones.objetivo_remate(g.sim,p,frente)
 resultado.objetivo=objetivo
 var posibles=[]
 for e in g.sim.enemies:
  if not d.acciones.es_rematable(e):continue
  var dist=ojo.distance_squared_to(e.p+Vector3.UP*.7)
  if dist>DISTANCIA*DISTANCIA:continue
  var altura=float(e.get("brutal_altura",1.9))
  var cabeza:Vector3=e.p+Vector3.UP*(.80 if e.get("jefe_arcade",false) else altura+.24)
  # No hacer una consulta de visibilidad para enemigos fuera de pantalla.
  if g.camera.is_position_behind(cabeza) or not g.camera.is_position_in_frustum(cabeza):continue
  if not g.sim.level.visible(ojo,e.p+Vector3.UP*.7):continue
  posibles.append({"e":e,"at":cabeza,"dist":dist,"activo":objetivo!=null and e.id==objetivo.id})
 posibles.sort_custom(func(a,b):return a.activo if a.activo!=b.activo else a.dist<b.dist)
 if posibles.size()>LIMITE:posibles.resize(LIMITE)
 resultado.marcas=posibles
 return resultado
func dibujar(g,d,w:float,y:float):
 if g.conduciendo():return
 if g.remate_tercera_activo():
  if g.perfil_deck:g.deck.mandos.aviso(g,g.deck.mandos.rotulo("rematar"),"OMITIR",Vector2(w*.5,y-24.),24.);return
  var tecla="B" if g.arcade_ultimo_mando else g.rotulo_tecla(KEY_Q)
  g.txt(tecla+" · OMITIR REMATE",w*.5,y-20.,clampi(int(w/75.),12,16),COLOR)
  return
 var datos=candidatos(g,d)
 var marcados:Array[Vector2]=[]
 var dim=Vector2(g.hud.get_viewport_rect().size)
 var escala=Vector2(w,g.hud.size.y)/dim if dim.x>0. and dim.y>0. else Vector2.ONE
 for m in datos.marcas:
  var pantalla:Vector2=g.camera.unproject_position(m.at)*escala
  if pantalla.x<18. or pantalla.x>w-18. or pantalla.y<43. or pantalla.y>y-20.:continue
  if marcados.any(func(q):return q.distance_squared_to(pantalla)<36.*36.):continue
  marcados.append(pantalla)
  var radio=13. if m.activo else 9.
  # Diamante dorado con un signo de admiración negro: único identificador.
  g.diamond(pantalla,radio+3.,FONDO)
  g.diamond(pantalla,radio,ACTIVO if m.activo else COLOR)
  g.bar(pantalla.x-1.6,pantalla.y-radio*.55,3.2,radio*.70,Color("#24140d"))
  g.bar(pantalla.x-1.6,pantalla.y+radio*.35,3.2,3.2,Color("#24140d"))
 if datos.objetivo!=null:
  var cy=y*.64
  if g.perfil_deck:
   g.deck.mandos.aviso(g,g.deck.mandos.rotulo("rematar"),"EJECUTAR" if datos.objetivo.get("jefe_arcade",false) else "REMATAR",Vector2(w*.5,cy-3.),36.,true)
   return
  var tecla="B" if g.arcade_ultimo_mando else g.rotulo_tecla(KEY_Q)
  g.bar(w*.5-88.,cy-19.,176.,28.,FONDO)
  g.bar(w*.5-88.,cy+9.,176.,2.,COLOR)
  g.txt(tecla+(" · EJECUTAR" if datos.objetivo.get("jefe_arcade",false) else " · REMATAR"),w*.5,cy+3.,clampi(int(w/61.),14,20),ACTIVO)

# Entrada y dibujo utilizan exactamente el mismo rectángulo seguro.
func rect_tactil(g)->Rect2:
 var w:float=g.hud.size.x;var h:float=g.hud.size.y
 var ancho=minf(w*.43,218.);var alto=clampf(h*.10,45.,64.)
 return Rect2((w-ancho)*.5,h*.62-alto*.5,ancho,alto)
func objetivo_tactil(g):
 if not g.touch or g.state!="play" or g.map or g.sim.visita_iglesia:return null
 return g.sim.arcade.acciones.objetivo_remate(g.sim,g.sim.players[1],Vector3(sin(g.yaw),0,-cos(g.yaw)))
