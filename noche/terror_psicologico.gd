extends Node3D
# Capa exclusivamente audiovisual local. Los puntos no pertenecen a la simulación.
const M=preload("res://noche/historia.gd")
const CLIPS=[
 preload("res://noche/infectados/voces/lamento.wav"),
 preload("res://noche/infectados/voces/ronquido.wav"),
 preload("res://noche/infectados/voces/quejido.wav"),
 preload("res://noche/infectados/voces/bufido.wav"),
 preload("res://noche/infectados/voces/jadeo.wav")
]
var fuente:AudioStreamPlayer3D
var puntos:Array[Marker3D]=[]
var utilizados:Dictionary={}
var dentro:Dictionary={}
var cooldown:float=8.
var azar=RandomNumberGenerator.new()
var anterior=Vector3.INF
var ultimo_clip:int=-1
var disparos:int=0 # diagnóstico local; jamás afecta a los disparos de la partida.
var ultimo_punto:Marker3D
func preparar(g):
 var carpeta=g.get_node_or_null("Centro/TerrorPsicologico")
 if carpeta:
  for m in carpeta.get_children():
   if m is Marker3D and m.get_script()==preload("res://noche/punto_terror.gd"):puntos.append(m)
 fuente=AudioStreamPlayer3D.new()
 fuente.name="EcoInfectado"
 fuente.bus=&"Master"
 fuente.attenuation_model=AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
 fuente.unit_size=3.8
 fuente.max_distance=19.
 fuente.max_db=-5.
 fuente.panning_strength=1.
 add_child(fuente)
 azar.randomize()
 reiniciar()
func interrumpir():
 if is_instance_valid(fuente) and fuente.playing:fuente.stop()
 anterior=Vector3.INF
 dentro.clear()
func reiniciar():
 interrumpir()
 utilizados.clear()
 cooldown=8.
 ultimo_clip=-1
 ultimo_punto=null
 disparos=0
func permitido(g)->bool:
 if not g.district or g.net or g.pvp or g.state!="play" or g.map or g.muted or g.automatic or g.screenshots or g.hp<=0:return false
 if g.san_miguel_overlay!=null or (g.portada and g.portada.visible) or (g.cajas and g.cajas.showing>=0):return false
 if g.get_tree().paused or AudioServer.is_bus_mute(0):return false
 if g.tour:return true
 if not g.story_view or not g.sim.rescue:return false
 var m=g.sim.rescue
 return not m.reading and m.step_id>=M.VOCES and m.step_id<M.SENAL
func libre_de_combate(g)->bool:
 if g.tour:return true
 if g.firing or g.flash>.04 or g.hurt>.04:return false
 for e in g.sim.enemies:
  if e.life>0 and e.awake and e.p.distance_squared_to(g.pos)<12.*12.:return false
 return true
func horizontal(p:Vector3)->Vector3:return Vector3(p.x,0.,p.z)
func elegir_pos(g)->Vector3:
 # El cono trasero se calcula una sola vez; la fuente nunca sigue a la
 # cámara ni cambia de sitio si el jugador se gira para buscarla.
 var atras=Vector3(-sin(g.yaw),0.,cos(g.yaw))
 var ojo=g.pos+Vector3.UP*1.48
 var lado=1. if azar.randf()>.5 else -1.
 var opciones:Array[Vector3]=[]
 for d in [5.1,4.,6.1,3.]:
  for giro in [.40,.67,-.40,-.67,0.]:
   var p=ojo+atras.rotated(Vector3.UP,float(giro)*lado)*float(d)
   p.y=g.pos.y+azar.randf_range(1.05,1.56)
   if g.district.inside(g.district.xy(p)) and not g.district.blocked(p,.12):
    opciones.append(p)
    # Preferir una esquina o elemento que amortigüe el sonido sin atravesarlo.
    if not g.district.visible(ojo,p):return p
 if not opciones.is_empty():return opciones[0]
 # Si está pegado al borde, el eco puede venir de un patio/interior
 # fuera de la zona transitable y se atenúa como sonido detrás del muro.
 return ojo+atras.rotated(Vector3.UP,.42*lado)*3.2
func sonar(g,m):
 if fuente.playing:return
 var idx=azar.randi_range(0,CLIPS.size()-2)
 if idx>=ultimo_clip and ultimo_clip>=0:idx+=1
 if ultimo_clip<0:idx=azar.randi_range(0,CLIPS.size()-1)
 ultimo_clip=idx
 fuente.stream=CLIPS[idx]
 fuente.global_position=elegir_pos(g)
 fuente.pitch_scale=azar.randf_range(.83,1.10)
 var libre=g.district.visible(g.pos+Vector3.UP*1.48,fuente.global_position)
 fuente.attenuation_filter_cutoff_hz=8500. if libre else 1350.
 fuente.attenuation_filter_db=-8. if libre else -24.
 fuente.volume_db=azar.randf_range(-10.,-7.)+m.ajuste_volumen-(0. if libre else 5.)
 fuente.play()
 utilizados[m.get_instance_id()]=true
 cooldown=azar.randf_range(26.,38.)
 ultimo_punto=m
 disparos+=1
func avanzar(g,dt):
 if not permitido(g):
  interrumpir()
  return
 cooldown=maxf(0.,cooldown-minf(dt,.25))
 var p=horizontal(g.pos)
 var relocalizado=not anterior.is_finite() or anterior.distance_to(p)>5.
 var paso=0. if relocalizado else p.distance_to(anterior)
 anterior=p
 for m in puntos:
  if not is_instance_valid(m) or not m.habilitado:continue
  var id=m.get_instance_id()
  var distancia=p.distance_to(horizontal(m.global_position))
  var estaba=dentro.get(id,false)
  var ahora=distancia<=m.radio and absf(g.pos.y-m.global_position.y)<1.9
  # Histéresis: no armar y desarmar en cada fotograma cerca del límite.
  if estaba and distancia<=m.radio+.8 and absf(g.pos.y-m.global_position.y)<1.9:ahora=true
  dentro[id]=ahora
  if relocalizado or estaba or not ahora or paso<.008 or cooldown>0. or utilizados.has(id):continue
  if fuente.playing or not libre_de_combate(g):continue
  sonar(g,m)
