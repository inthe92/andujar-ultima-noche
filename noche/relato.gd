extends Node3D
# Solo existe en la historia. Las instancias editadas del centro conservan su posición.
const M=preload("res://noche/historia.gd")
const Assets=preload("res://noche/baliza.gd")
const UI=preload("res://noche/diario.gd")
var encounter=preload("res://noche/aljibe.gd").new(false)
var chopper=preload("res://noche/ambiente/helicoptero.gd").new()
const CORTES=[Vector2(2.45,2.61),Vector2(3.43,3.8),Vector2(4.25,4.7)]
var music=AudioStreamPlayer3D.new()
# Tiempo absoluto de Historia al pasar de la celebración al silencio.
var inicio_romeria=-1.
const ConfigAudio=preload("res://noche/ambiente/config_audio.gd")
var rotor=AudioStreamPlayer3D.new()
var noise=AudioStreamPlayer3D.new()
var gate=Node3D.new()
var signs=[]
var lamps=[]
var traces=[]
var hallazgo
const Cuerpo=preload("res://noche/infectados/cuerpo_caido.gd")
var cuerpos=[]
var vallas=[]
var pending=[]
var fires=[]
var ladder:Sprite3D
var ladder_state=-1
var rest_ladder:Transform3D
var coil=MeshInstance3D.new()
var damage=[]
var pavement=ShaderMaterial.new()
var floating=[]
var civilians={}
var agentes={}
var pieles_parasitos={}
const PielParasitos=preload("res://noche/infectados/enjambre/piel_historia.gd")
var voces=preload("res://noche/infectados/voces.gd").new()
const Personaje=preload("res://noche/infectados/reparto/personaje.gd")
const Agente3D=preload("res://noche/infectados/agente_3d.gd")
var box:Sprite3D
var pilot=Sprite3D.new()
var beacons=Node3D.new()
var hazard=MeshInstance3D.new()
var was=-1
var failure=false
var tramo_fallo=[]
var pulse=0.
var ripple_played=false
var previous_act=0
var menu=UI.new()

func handle(g,event):
 return menu.handle(g,event)

func paint(g):
 menu.paint(g)

func ending(g):
 menu.ending(g)

func sprite(region,height,point):
 var s=Sprite3D.new()
 s.texture=Assets.RESCUE
 s.region_enabled=true
 s.region_rect=region
 s.pixel_size=height/region.size.y
 s.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
 s.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y
 s.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
 s.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 s.position=point+Vector3.UP*(height*.5+.035)
 s.visibility_range_end=45.
 add_child(s)
 return s

func prop(parent,scene,at,angle):
 var item=scene.instantiate()
 # Las colisiones de la valla se resuelven en la simulación, no en PhysicsServer.
 if item.has_node("Barrera"):item.get_node("Barrera").free()
 item.position=at
 item.rotation.y=angle
 parent.add_child(item)
 return item

func sound(parent,source,clip,at,reach,db):
 parent.add_child(source)
 source.stream=clip
 source.position=at
 source.max_distance=118.
 source.unit_size=reach
 source.volume_db=db
 source.max_db=db+3.

func setup(g):
 voces.preparar(self)
 var m=g.sim.rescue
 g.siege.hide()
 # Los vehículos del mapa conservan su modelo original en todos los actos.
 for item in g.find_children("*","Node3D",true,false):
  var file=item.scene_file_path.get_file()
  if file=="VallaPolicia.tscn":
   var rail=prop(item.get_parent(),preload("res://noche/atrezzo/Calle/VallaJardin.tscn"),item.position,item.rotation.y)
   rail.scale=item.scale*1.085
   vallas.append([rail,item])
  if file=="Hoguera.tscn":fires.append(item)
  if file=="FarolMural.tscn" or item.is_in_group("farola_ollerias") or item.is_in_group("aplique_ollerias"):
   lamps.append([item,item.modulate])
  if item.name.begins_with("Caballo") or item.name.begins_with("CharcoSangre") or item.name.begins_with("RastroSangre"):
   traces.append(item)

 hallazgo=M.HALLAZGO.instantiate()
 add_child(hallazgo)
 var sentado=hallazgo.get_node("AgenteCaido")
 sentado.position=m.cadaver_at
 sentado.rotation.y=atan2(m.cadaver_rumbo.x,m.cadaver_rumbo.z)
 sentado.inicial=sentado.transform
 sentado.reposar()
 hallazgo.get_node("Pistola").position=m.pistola+Vector3.UP*.029
 hallazgo.get_node("Charco").position=m.cadaver_at+Vector3.UP*.009
 var rastro_inicio=hallazgo.get_node("Arrastre7").position
 for i in range(8,11):
  var marca=hallazgo.get_node("Arrastre"+str(i))
  var at=rastro_inicio.lerp(m.cadaver_at,float(i-7)/3.)
  marca.position=Vector3(at.x,.012,at.z)
  var d=m.cadaver_at-rastro_inicio
  marca.rotation.y=atan2(d.x,d.z)
 for i in [M.VOCES,M.RELOJ,M.TRUCO,M.AGENTE]:
  if i==M.VOCES:
   var ines=Personaje.new()
   add_child(ines)
   ines.preparar(Personaje.INES,g)
   ines.position=m.targets[i]
   civilians[i]=ines
  elif i==M.AGENTE:
   var person=preload("res://noche/infectados/policia/HombreAgente.glb").instantiate()
   add_child(person)
   person.position=m.targets[i]
   Agente3D.vestir(person)
   civilians[i]=person
   person.get_node("AnimationPlayer").play("Guardia")
   var badge=Label3D.new()
   badge.text="POLICÍA"
   badge.font_size=28
   badge.pixel_size=.004
   badge.position=Vector3.UP*2.04
   badge.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y
   badge.modulate=Color("acc9df")
   badge.visibility_range_end=9.
   person.add_child(badge)
  else:
   var person=sprite(Assets.POSES[civilians.size()],1.2,m.targets[i])
   civilians[i]=person
   person.flip_h=i==M.RELOJ
 # Mostrador abierto en el acceso a la fiesta.
 signs.append(prop(self,preload("res://noche/atrezzo/Feria/BarracaChurros.tscn"),Vector3(42.15,0,-11.65),.702))
 # La fachada y terraza de El Dulce Aroma quedan despejadas.
 for stall in signs:
  var bulb=OmniLight3D.new()
  stall.add_child(bulb)
  bulb.position=Vector3(0,2.1,0)
  bulb.light_color=Color("ffbb75")
  bulb.omni_range=5.
  bulb.light_energy=1.35
 add_child(gate)
 for i in range(-2,3):
  prop(gate,preload("res://noche/atrezzo/Calle/VallaPolicia.tscn"),M.GATE+M.NORMAL.cross(Vector3.UP)*i*2.15,atan2(M.NORMAL.x,M.NORMAL.z))
 box=g.get_node("Telefonica/Cuadro")
 ladder=g.get_node("Telefonica/Apoyo/Escalera")
 rest_ladder=ladder.transform
 pilot.texture=box.texture
 pilot.region_enabled=true
 pilot.region_rect=Rect2(59,27,7,7)
 pilot.pixel_size=box.pixel_size
 pilot.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
 pilot.modulate=Color(.18,4.,1.)
 pilot.position=Vector3(.152,.268,.012)
 box.add_child(pilot)
 for n in 3:
  var chair=prop(self,preload("res://noche/atrezzo/Terraza/SillaTerraza.tscn"),Vector3(-8+n*1.6,0,29+n*1.9),.77*n)
  floating.append(chair)
  var bottle=prop(self,preload("res://noche/atrezzo/Terraza/TercioAmbar.tscn"),Vector3(-7+n*1.6,0,28+n*1.9),0.)
  floating.append(bottle)
 # Las cuatro fisuras comparten la textura y la iluminación del pavimento.
 pavement.shader=preload("res://noche/piedra.gdshader")
 pavement.set_shader_parameter("sheet",preload("res://noche/suelo_fracturado.png"))
 pavement.set_shader_parameter("street",true)
 pavement.set_shader_parameter("heat",g.city.heat)
 damage.append(crack(Vector3(29,.055,-45),Vector3(4,.055,-76),1.45))
 damage.append(crack(Vector3(5,.055,12),Vector3(-17,.055,39),1.75))
 damage.append(crack(Vector3(-32,.065,55),Vector3(-37,.065,107),2.15))
 damage.append(crack(m.Roof.PAD+Vector3(-3,.045,-1),m.Roof.PAD+Vector3(7,.045,2),.49))
 add_child(encounter)
 # El primer indicio en la plaza solo deja entrever el lomo bajo los adoquines.
 var model=encounter.snake.coiled_body
 coil.mesh=model.mesh
 coil.material_override=model.material_override
 coil.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(coil)
 for at in m.barriers:
  var cover=Node3D.new()
  cover.transform=Transform3D(m.Roof.FRAME.basis,at)
  add_child(cover)
  var metal=m.Roof.get_node("Azotea/PretilTrasero").material_override
  for shape in [[.1,2.5,.2,.53],[.63,2.4,.94,.42],[1.14,2.46,.1,.47]]:
   var piece=g.part(cover,Vector3.UP*shape[0],Vector3(shape[1],shape[2],shape[3]),"534f51")
   piece.material_override=metal
  for x in [-1.12,-.56,0.,.56,1.12]:
   g.part(cover,Vector3(x,.66,0),Vector3(.065,.92,.445),"403737")
 add_child(chopper)
 add_child(beacons)
 beacons.position=m.Roof.PAD
 for side in [-1,1]:
  var torch=sprite(Assets.FLARE,.92,beacons.position+Vector3.RIGHT*side*2.8)
  torch.reparent(beacons)
  var light=OmniLight3D.new()
  light.position=Vector3(side*2.8,1.,0)
  light.omni_range=7.
  light.light_color=Color("ff4725")
  light.light_energy=3.
  beacons.add_child(light)
 var ring=TorusMesh.new()
 ring.inner_radius=2.57
 ring.outer_radius=2.72
 ring.rings=40
 ring.ring_segments=4
 hazard.mesh=ring
 var mat=StandardMaterial3D.new()
 mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 mat.albedo_color=Color("b1e457")
 hazard.material_override=mat
 add_child(hazard)
 # El tema de YuE se decodifica en flujo.
 music.playback_type=AudioServer.PLAYBACK_TYPE_STREAM
 sound(self,music,load("res://noche/romeria.ogg") if ResourceLoader.exists("res://noche/romeria.ogg") else null,M.ALTAVOCES,42.,-8.)
 music.max_distance=0.
 music.attenuation_filter_cutoff_hz=2800.
 music.attenuation_filter_db=-15.
 music.panning_strength=.6
 sound(self,noise,preload("res://noche/ambiente/lejano.ogg"),Vector3.ZERO,15.,-11.)
 sound(chopper,rotor,preload("res://noche/ambiente/rotor.ogg"),Vector3.ZERO,24.,-11.)
 advance(g,0.)

func crack(a,b,width):
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var side=(b-a).normalized().cross(Vector3.UP)
 var length=a.distance_to(b)
 var n=ceili(length*1.8)
 for i in n+1:
  var u=float(i)/n
  var centre=a.lerp(b,u)+side*width*(.23*sin(i*.36)+.047*sin(i*7.9))
  var radius=width*.78*pow(maxf(0.,sin(PI*u)),.55)
  for j in 2:
   st.set_uv(Vector2(j,u*length/(width*5.)))
   st.set_color(Color.WHITE)
   st.add_vertex(centre+side*(2*j-1)*radius)
  if i>0:
   var k=2*i
   for index in [k-2,k-1,k,k,k-1,k+1]:st.add_index(index)
 var piece=MeshInstance3D.new()
 piece.mesh=st.commit()
 piece.material_override=pavement
 piece.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(piece)
 return piece

func parpadeo_ollerias(m):
 var t=m.elapsed-m.fallo_ollerias
 if m.step_id!=M.VOCES or m.fallo_ollerias<0. or t>=3.6:
  for row in tramo_fallo:row[0].modulate=row[1]
  tramo_fallo.clear()
  return
 if tramo_fallo.is_empty():
  # Desde el fondo de Ollerías hacia el jugador. Elegir por posición, nunca por nombre.
  var eje=(m.pistola-m.foco_ollerias).normalized()
  for row in lamps:
   var poste=row[0]
   if not poste.is_in_group("farola_ollerias"):continue
   var delta=poste.global_position-m.foco_ollerias
   var distancia=delta.dot(eje)
   if distancia< -11. or distancia>18. or (delta-eje*distancia).length()>7.:continue
   tramo_fallo.append([poste,row[1],(distancia+11.)*.035])
 for row in tramo_fallo:
  var s=t-row[2]
  # Tres caídas irregulares y una recuperación suave, sin destellos por encima del reposo.
  var caida=smoothstep(.0,.07,s)*(1.-smoothstep(.19,.35,s))
  caida+=.76*smoothstep(.59,.73,s)*(1.-smoothstep(.85,1.04,s))
  caida+=.91*smoothstep(1.47,1.55,s)*(1.-smoothstep(1.89,2.47,s))
  var base=row[1]
  row[0].modulate=Color(base*(1.-caida),base.a)

func lighting(m,blackout):
 tramo_fallo.clear()
 failure=blackout
 for i in lamps.size():
  var row=lamps[i]
  var off=blackout or (m.act>=4 and i%3!=0)
  row[0].modulate=Color(.025,.025,.025) if off else row[1]
 for stall in signs:
  stall.modulate=Color(.18,.21,.23) if blackout or m.act>=4 else Color(.96,.82,.67)
  stall.get_child(0).visible=not blackout and m.act<4

func reset_preview(g):
 was=-1
 previous_act=0
 pending.clear()
 music.stop()
 noise.stop()
 rotor.stop()
 var m=g.sim.rescue
 apply_step(g,m)
 pending.clear()
 for pair in vallas:
  pair[0].visible=m.act==1
  pair[1].visible=m.act!=1

func apply_step(g,m):
 hallazgo.visible=m.act>=2
 if previous_act!=m.act:
  g.visitantes.visible=m.act>=2 and m.act<6
  if g.ghosts.active>=0:g.ghosts.finish()
  if m.act==2:
   g.ghosts.delay=48.
   g.ghosts.used|=1<<g.ghosts.ESQUINA
  if m.act==4:
   g.ghosts.delay=10.
   g.ghosts.used&=~(1<<g.ghosts.ESQUINA)
  lighting(m,false)
  if m.act==1:
   pending.clear()
   for pair in vallas:
    pair[0].show()
    pair[1].hide()
  elif m.act==2:
   pending=vallas.duplicate()
  for item in traces:item.visible=m.act>=2
  for item in fires:item.visible=m.act>=4
  for i in damage.size():damage[i].visible=m.act>=[2,4,5,5][i]
  for item in floating:item.visible=m.act>=4
  pulse=0.
  ripple_played=false
  previous_act=m.act
 gate.visible=m.closed()
 pilot.visible=m.powered
 if was>=0 and m.step_id>was and m.step_id in [M.CORTE,M.TRUCO,M.SUBIR,M.RESISTIR]:g.audio("recoge",-9.,.8)
 was=m.step_id

func limpiar_agentes():
 for piel in pieles_parasitos.values():piel.hide();piel.queue_free()
 pieles_parasitos.clear()
 voces.reiniciar()
 cuerpos.clear()
 if hallazgo:hallazgo.get_node("AgenteCaido").reposar()
 for item in agentes.values():
  item.actor.hide()
  item.actor.queue_free()
 agentes.clear()

func visualizar_parasitos(g):
 var activos={}
 for grupo in g.sim.parasitos.grupos:
  activos[grupo.id]=true
  if not pieles_parasitos.has(grupo.id):
   var piel=PielParasitos.new()
   add_child(piel);piel.preparar(grupo)
   pieles_parasitos[grupo.id]=piel
  var piel=pieles_parasitos[grupo.id]
  piel.visible=g.pos.distance_to(grupo.origen)<25.
  if piel.visible:piel.actualizar(grupo)
 for id in pieles_parasitos.keys():
  if activos.has(id):continue
  pieles_parasitos[id].hide()
  pieles_parasitos[id].queue_free()
  pieles_parasitos.erase(id)

func patrullas(g):
 visualizar_parasitos(g)
 for e in g.sim.enemies:
  if not e.has("mordisco") and not e.has("reparto"):continue
  if not agentes.has(e.id):
   var actor=Personaje.new() if e.has("reparto") else Agente3D.new()
   add_child(actor)
   if e.has("reparto"):actor.preparar(e.k,g)
   else:actor.preparar(e,g)
   agentes[e.id]={"actor":actor,"enemy":e}
   if e.has("mordisco"):agentes[e.id].pisada=preload("res://noche/infectados/pisada.gd").new(actor)
  var ficha=agentes[e.id]
  ficha.actor.actualizar(g,e)
  if ficha.has("pisada"):ficha.pisada.actualizar(ficha.actor,g)
 for item in agentes.values():
  if item.enemy.life<=0 and item.enemy.dead<=0. and not item.actor.caido:
   item.actor.caer(item.enemy,g,true)
   if item.has("pisada"):item.pisada.actualizar(item.actor,g)
  elif item.enemy.life>0 and g.sim.rescue.step_id>=M.SENAL:
   item.actor.hide()

func mover_cuerpos(g,dt):
 # El cadáver apoyado no se arrastra; se convierte en el mismo enemigo al coger el arma.
 for item in agentes.values():
  var actor=item.actor
  if not actor.caido or item.has("fisica") or item.enemy.k==Personaje.Clan.BIRD:continue
  var cuerpo=Cuerpo.new(actor,actor.huesos)
  if actor.ragdoll==null:cuerpo.asentar()
  item.fisica=cuerpo
  cuerpos.append(cuerpo)
 for cuerpo in cuerpos:cuerpo.avanzar(g.sim.players[1],g.district,dt)

func advance(g,dt):
 patrullas(g)
 var m=g.sim.rescue
 var running=g.state=="play" and not g.map and not m.reading
 var audible=running and not g.muted and DisplayServer.get_name()!="headless"
 if was!=m.step_id:apply_step(g,m)
 if running and hallazgo.visible:mover_cuerpos(g,dt)
 var arma=hallazgo.get_node("Pistola")
 arma.visible=m.step_id==M.VOCES and g.sim.players[1].owned==0
 hallazgo.get_node("AgenteCaido").visible=arma.visible
 if arma.visible:arma.get_node("Reflejo").modulate=Color(1.7,1.48,1.05,.22+.7*pow(.5+.5*sin(g.clock*2.7),4))
 # Las vallas cambian fuera del campo visual; los vehículos nunca cambian.
 for i in range(pending.size()-1,-1,-1):
  var pair=pending[i]
  var at=pair[0].global_position
  if at.distance_squared_to(g.pos)<42.*42. and not g.camera.is_position_behind(at):continue
  pair[0].hide()
  pair[1].show()
  pending.remove_at(i)
 for i in civilians:
  var dist=g.pos.distance_to(civilians[i].position)
  if i==M.VOCES:
   if dist<35. and m.step_id>=i and m.act<=4:
    civilians[i].hablar(g,dt if g.state=="play" and not g.map else 0.,m.reading and m.voice.begins_with("INÉS"))
  elif i==M.AGENTE:
   var dir=g.pos-civilians[i].position
   civilians[i].rotation.y=atan2(dir.x,dir.z)
   civilians[i].get_node("AnimationPlayer").speed_scale=1. if running and dist<22. and m.step_id>=i and m.act<=4 else 0.
  else:civilians[i].modulate.a=smoothstep(.42,.95,dist)
  civilians[i].visible=m.step_id>=i and m.act<=4 and dist>.45
 if ladder_state!=m.ladder:
  ladder_state=m.ladder
  ladder.visible=m.ladder!=M.LLEVAR
  if m.ladder==M.APOYADA:
   ladder.global_transform=Transform3D(box.global_basis.rotated(box.global_basis.x,-.23),Vector3(m.fuse_at.x,1.3,m.fuse_at.z)+m.normal_caja*.35)
  elif m.ladder==M.BUSCAR:
   ladder.transform=rest_ladder
 if m.step_id==M.CUADRO and m.puzzle:
  m.climb=minf(1.,m.climb+dt/1.1)
  var u=smoothstep(0.,1.,m.climb)
  var eye=m.fuse_at+m.normal_caja*1.34
  var facing=Transform3D(Basis.IDENTITY,eye).looking_at(m.fuse_at)
  g.camera.global_transform=g.camera.global_transform.interpolate_with(facing,u)

 var outage=m.act==2 and m.elapsed_act<2.1
 var flicker=outage and (sin(m.elapsed_act*23.)<-.1 or m.elapsed_act>1.3)
 if failure!=flicker:lighting(m,flicker)
 if running and not outage:parpadeo_ollerias(m)
 actualizar_romeria(g,m,audible)
 if noise.stream_paused==audible:noise.stream_paused=not audible
 coil.visible=m.act==5 and m.ripple>=0. and m.ripple<5.5
 if running and m.act in [2,3,4,5]:
  pulse-=dt
  var approach=1.-clampf(g.pos.distance_to(m.Roof.BASE)/110.,0.,1.)
  if pulse<=0. and not coil.visible:
   pulse=lerpf(7.,2.6,approach) if m.act==5 else 28.+sin(m.elapsed)*7.
   noise.position=g.pos+Vector3(sin(m.elapsed)*9.,-2.,cos(m.elapsed)*7.)
   noise.pitch_scale=.56 if m.act>=4 else .77
   noise.volume_db=-18.+approach*10. if m.act==5 else -17.
   if audible:noise.play()
  if m.act==5:
   var strength=(.005+.042*approach)*pow(maxf(0.,cos(m.elapsed*2.)),4.)
   g.camera.position+=Vector3(cos(m.elapsed*61.),sin(m.elapsed*48.),0)*strength
  if m.act in [2,4] and g.ghosts.active<0:
   var k=0 if m.act==2 else 3
   var pt=g.ghosts.anchors[k]+Vector3.UP
   var d=pt.distance_to(g.camera.global_position)
   if not (g.ghosts.used&(1<<k)) and d>15 and d<33 and g.ghosts.visible_from(g.camera,pt):g.ghosts.start(k)
 if coil.visible:
  var u=m.ripple/5.5
  coil.position=M.PIT+Vector3(-1.,-3.1+1.35*sin(u*PI),-9.+8.*u)
  coil.rotation.y=u*1.52
  # Un único retumbo por aparición, incluso al pausar y volver al juego.
  if audible and not ripple_played:
   ripple_played=true
   noise.position=coil.position
   noise.pitch_scale=.39
   noise.volume_db=-6.
   noise.play()
 if m.act>=4:
  for i in floating.size():
   floating[i].position.y=1.25+.46*sin(i+m.elapsed*.74)+.18*(i%2)
   floating[i].rotation.z=.38*sin(i*4.+m.elapsed*.35)
 beacons.visible=m.launched>0
 if beacons.visible:
  for light in beacons.get_children():
   if light is OmniLight3D:light.light_energy=3.+sin(m.elapsed*17.)*.35
 encounter.animate(m,m.elapsed,audible)
 hazard.visible=m.warning>0.
 hazard.position=m.venom+Vector3.UP*.09
 chopper.visible=m.evacuation<=16.
 if rotor.stream_paused==audible:rotor.stream_paused=not audible
 if chopper.visible:
  var u=smoothstep(0.,16.,m.evacuation)
  chopper.position=m.Roof.PAD+Vector3(-2.-42.*u,3.8+13.*u+.18*sin(m.elapsed*3.),2.+12.*u)
  chopper.spin(m.elapsed)
  if audible and not rotor.playing:rotor.play()
 elif rotor.playing:rotor.stop()

# La canción pertenece a un altavoz del mundo. El fundido continúa aunque
# termine pronto la conversación de Ollerías o se recoja el arma.
func actualizar_romeria(g,m,audible):
 if music.stream==null or not ConfigAudio.ROMERIA:
  if music.playing:music.stop()
  return
 var t=0.
 if m.act==1:
  inicio_romeria=-1.
 elif m.act==2:
  inicio_romeria=m.elapsed-m.elapsed_act
  t=m.elapsed_act
 elif inicio_romeria>=0. and music.playing:
  # No volver a arrancar al cargar un acto tardío: reset_preview detiene
  # la fuente, y sólo una reproducción ya viva puede completar esta cola.
  t=maxf(0.,m.elapsed-inicio_romeria)
 else:
  if music.playing:music.stop()
  return
 if t>=ConfigAudio.ROMERIA_FADE_HASTA:
  if music.playing:music.stop()
  return
 var drop=0.
 for interval in CORTES:
  drop=maxf(drop,smoothstep(interval.x,interval.x+.09,t)*(1.-smoothstep(interval.y,interval.y+.24,t)))
 # Pequeños fallos eléctricos, y después una pérdida progresiva de
 # potencia y agudos durante 19 segundos, nunca un corte al cambiar de acto.
 var apagado=smoothstep(ConfigAudio.ROMERIA_FADE_DESDE,ConfigAudio.ROMERIA_FADE_HASTA,t)
 var gain=(1.-apagado)*(1.-drop*.65)
 var near=clampf(g.camera.global_position.distance_to(M.ALTAVOCES)/music.unit_size,.01,1.)
 music.volume_db=-8.+linear_to_db(maxf(.0001,gain*near))
 music.attenuation_filter_cutoff_hz=lerpf(2800.,850.,apagado)
 if not audible:
  if music.playing:music.stream_paused=true
  return
 if music.playing:
  music.stream_paused=false
 elif m.act<=2:
  # Si se carga un punto temprano, recuperar la posición aproximada
  # según el reloj guardado, sin reiniciar arbitrariamente desde el principio.
  music.stream_paused=false
  var duracion=music.stream.get_length()
  music.play(fposmod(m.elapsed,duracion) if duracion>0. else 0.)
