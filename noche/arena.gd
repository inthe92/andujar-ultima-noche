extends "res://noche/noche.gd"
const UI=preload("res://noche/interfaz.gd")
const Match=preload("res://noche/partida.gd")
var sim
var acciones_pulsadas:Dictionary={}
var haptica_arcade=preload("res://noche/arcade/haptica.gd").new()
var remate_tercera=preload("res://noche/arcade/remate_tercera.gd").new()
var ejecucion=preload("res://noche/arcade/ejecucion.gd").new()
var arcade_ultimo_mando:=false
var agachado_mando:=false
const PerfilDeck=preload("res://noche/arcade/perfil_deck.gd")
const RuedaDeck=preload("res://noche/arcade/rueda_deck.gd")
var deck
var rueda_deck
var luz_arma=preload("res://noche/arcade/luz_arma.gd").new()
var grafica # luces, escalado y freno de calidad: la Deck o un PC con Vulkan
var qa_local
var pos_previa:=Vector3.INF
var alto_previo:=0.

@export var encuentros_aislados=true
var portada
var cajas
var story_view
var visitantes
var visita_actor
var inventory
var ghosts
var district
const Mission=preload("res://noche/evacuacion.gd")
var beacon
var pvp=false
var in_reveal=false
var seen_retry=0
var seen_stage=0
var shelter_saved=false
var last_chapter=0
var seen_secrets=0
var ending_at=0.
var replay=false
var developer
var siege
var crowd=preload("res://noche/fauna.gd").new()
var facing=0.
var crystals=[]
var crates=[]
var orbs=[]
var avatars={}
var inputs={}
var net=false
var client=false
var linked=false
var me=1
var next_gun=1
var arsenal=15
var reload_seq=0
var last_reload={}
var local_stats=[0,0,0,0]
var bell_mask=0
var sync_test=false
var sync_weapon=-1
var ticks_test=0
const Packet=preload("res://noche/paquete.gd")
var waiting=false
# Cooperativo del Arcade: reglas, copias y salas de la red local.
const Coop=preload("res://noche/arcade/coop.gd")
var coop=Coop.new()
const Actualizador=preload("res://noche/actualizar/actualizador.gd")
var actualizador
var guardado_aparte
var cartas_vistas:Array=[]
var snapshots=0
var server_receives=0
var was_pause=false
var terror_psicologico
var voces_arcade
var musica_arcade
var diagnostico_arcade_tiempo=0.
var diagnostico_arcade_web
var clasico_arcade
var checkpoint_arcade
var taberna=preload("res://noche/arcade/taberna.gd").new() # en memoria mientras no se indique archivo
var menu_arcade=preload("res://noche/arcade/menu_principal.gd").new()
var iglesia_arcade
var visita_arcade_retorno={}
var visita_arcade_armada=true
var visita_arcade_salida_armada=false
var puerta_arcade:Label3D
var ambiente_antes_iglesia:Environment
var san_miguel_overlay:CanvasLayer
var san_miguel_music_paused=false
var san_miguel_process_mode=0

func remate_tercera_activo()->bool:
	return arcade_mode and (remate_tercera.activo() or conduciendo())
func conduciendo()->bool:return arcade_mode and sim!=null and sim.arcade!=null and sim.arcade.carreta!=null and sim.arcade.carreta.mando.vista>.12

# La congelación de una ejecución no depende de poder mostrar cámara externa.
func remate_congelado()->bool:
	return arcade_mode and not net and state=="play" and sim!=null and sim.players.has(1) and sim.players[1].hp>0 and float(sim.players[1].get("arcade_remate_fx",0.))>0. and int(sim.players[1].get("arcade_remate_seq",0))>0

# --- Mapas del Arcade -----------------------------------------------------------
# Se elige al empezar y dura toda la partida, con sus veinte oleadas. La ciudad
# siempre está cargada; el otro mapa se levanta la primera vez que se pide.
const Mapas=preload("res://noche/arcade/mapas.gd")
var mapas=Mapas.new() # en memoria mientras no se indique archivo
const Desbloqueos=preload("res://noche/arcade/desbloqueos.gd")
var desbloqueos=Desbloqueos.new() # igual
const DE_CIUDAD=["TejadosArcade","SubidasArcade","NaranjosIncendioArcade","CiudadMalditaArcade","DecoradoInfernal"]
# Cada mapa: su partida, lo que se dibuja y cómo se llama ese nodo.
const CAMPO={"santuario":["res://noche/arcade/santuario.gd","res://noche/arcade/santuario_obra.gd","Santuario"],"puente":["res://noche/arcade/puente.gd","res://noche/arcade/puente_obra.gd","Puente"],"subida":["res://noche/arcade/subida.gd","res://noche/arcade/subida_obra.gd","Subida"]}
var mapa:="plaza"
var ciudad
var campos:Dictionary={} # los mapas ya levantados
var santuario:
	get:return campos.get("santuario")
var escenario:Array=[] # lo que se ve de la ciudad: [nodo, visible]
var ciudad_oculta:=false
# Quien llama prepara la partida después.
func cambiar_mapa(id:String)->bool:
	if not arcade_mode or id==mapa or not Mapas.existe(id) or district==null:return false
	if ciudad==null:ciudad=district
	if CAMPO.has(id) and not campos.has(id):campos[id]=load(CAMPO[id][0]).new()
	mapa=id
	district=campos.get(id,ciudad)
	return true
func vestir_mapa():
	var fuera=mapa!="plaza"
	if fuera and not city.has_node(CAMPO[mapa][2]):city.add_child(load(CAMPO[mapa][1]).montar(campos[mapa]))
	for id in CAMPO:
		if city.has_node(CAMPO[id][2]):city.get_node(CAMPO[id][2]).visible=mapa==id
		if city.has_node("Subidas_"+id):city.get_node("Subidas_"+id).visible=mapa==id
	preload("res://noche/arcade/mar_lava.gd").nivelar(city,district if fuera else null)
	if city.has_node("Carreta") and sim.arcade.carreta==null:city.get_node("Carreta").free()
	if sim.arcade.carreta:sim.arcade.carreta.montar(city,city.get_node(CAMPO[mapa][2]).get_meta("calor"),sim.arcade.demonios)
	if carnage.sangre:carnage.sangre.iluminar(city.get_node(CAMPO[mapa][2]).get_meta("calor") if fuera else city.heat)
	if fuera==ciudad_oculta:return
	ciudad_oculta=fuera
	for fila in escenario:
		if not is_instance_valid(fila[0]):continue
		if fuera:fila[1]=fila[0].visible
		fila[0].visible=false if fuera else fila[1]
		if fila[0].owner==self:fila[0].process_mode=Node.PROCESS_MODE_DISABLED if fuera else Node.PROCESS_MODE_INHERIT
	for n in DE_CIUDAD:
		if city.has_node(n):city.get_node(n).visible=not fuera

func draw_arena(town):
	sim.level.render(town)
	if district:preload("res://noche/objetos.gd").dress($Centro,town.heat)

func _ready():
	var opts=PackedStringArray(Array(OS.get_cmdline_user_args()).filter(func(a):return not a.begins_with("--idioma=")))
	arcade_mode=has_node("Centro") and (opts.is_empty() or "--arcade" in opts or (opts.size()==1 and "--tactil" in opts))
	# Con posiciones interpoladas, el ajuste automático del motor sólo estorba.
	if arcade_mode:Engine.physics_jitter_fix=0.
	if arcade_mode:
		# Las ejecuciones automáticas de QA no escriben ni leen partidas reales.
		if not Array(opts).any(func(arg):return arg in ["--solo","--bot","--review","--net-test"]) and "--script" not in OS.get_cmdline_args():
			checkpoint_arcade=preload("res://noche/arcade/checkpoint.gd").new()
			taberna=taberna.get_script().new(taberna.ARCHIVO)
			mapas=Mapas.new(Mapas.ARCHIVO)
			desbloqueos=Desbloqueos.new(Desbloqueos.ARCHIVO)
			if not taberna.viejas.is_empty():desbloqueos.regalar(taberna.viejas)
			var probar:bool="--pruebas" in OS.get_cmdline_args() or (OS.has_feature("web") and str(JavaScriptBridge.eval("location.search",true)).contains("pruebas"))
			mapas.todo_abierto=probar or "--mapas-abiertos" in OS.get_cmdline_args()
			preload("res://noche/arcade/leyendas.gd").recordar("user://arcade-leyendas.json")
		clasico_arcade=preload("res://noche/arcade/clasico.gd").new(not Array(opts).any(func(arg):return arg in ["--solo","--bot","--review","--net-test"]))
		pad_input.clasico=clasico_arcade.activo
		clasico_arcade.cambiado.connect(_aplicar_clasico)
		giroscopio.configurar()
		perfil_deck=PerfilDeck.disponible(opts,(OS.has_feature("linux") or OS.has_feature("macos") or OS.has_feature("windows")) and not OS.has_feature("web"),(OS.get_environment("SteamDeck")=="1" or OS.has_feature("arcade_deck"))) and "--tactil" not in opts
		if perfil_deck:deck=PerfilDeck.new()
		if OS.has_feature("macos") and not perfil_deck and (OS.has_feature("arcade_qa") or "--qa-local" in opts):
			var QA=load("res://noche/arcade/qa_local.gd")
			if QA.disponible(opts,arcade_mode,true,perfil_deck,OS.has_feature("arcade_qa")):
				qa_local=QA.new();qa_local.iniciar()
				# Mismos valores visuales del export web Compatibility; conservar
				# Forward+ original y las otras plataformas sin cambios.
				if RenderingServer.get_current_rendering_method()=="gl_compatibility":
					var atmosfera=get_node_or_null("Atmosfera") as WorldEnvironment
					if atmosfera and atmosfera.environment:
						atmosfera.environment=atmosfera.environment.duplicate()
						atmosfera.environment.adjustment_brightness=.95
						atmosfera.environment.adjustment_contrast=1.06
						atmosfera.environment.ambient_light_energy=.31

	pvp="--dm" in opts
	sync_test="--net-test" in opts
	if sync_test:
		if "--shaker-test" in opts:sync_weapon=Arms.SHAKER
		elif "--brush-test" in opts:sync_weapon=Arms.BRUSH
	var open_centre=not pvp and (sin_npc or "--centro" in opts) and not get_tree().has_meta("map_selected") and not has_node("Centro")
	if (not sin_npc and "--travesia" in opts) or open_centre or "--modelos" in opts:
		set_process(false)
		set_physics_process(false)
		carnage.free()
		city.cam.free()
		city.free()
		hud.free()
		var destination="res://noche/centro.tscn" if open_centre else "res://noche/noche.tscn"
		if not sin_npc and open_centre and "--solo" in opts and "--vuelo" in opts and not Array(opts).any(func(arg):
			return arg in ["--refugio","--visita","--bot","--review","--sin-intro","--desarrollador","--host"] or arg.begins_with("--join=")):
			destination="res://noche/intro/intro.tscn"
		if "--modelos" in opts:destination="res://noche/infectados/Estudio.tscn"
		get_tree().change_scene_to_file.call_deferred(destination)
		return
	if has_node("Centro"):
		if arcade_mode:preload("res://noche/arcade/limpieza.gd").aplicar(self)
		district=preload("res://noche/centro.gd").new($Centro,true,arcade_mode)
		if not arcade_mode:
			terror_psicologico=preload("res://noche/terror_psicologico.gd").new()
			terror_psicologico.name="TerrorPsicologicoLocal"
			add_child(terror_psicologico)
			terror_psicologico.preparar(self)
		siege=preload("res://noche/ambiente/asedio.gd").new()
		add_child(siege)
		siege.setup(district,not arcade_mode)
		if sin_npc:
			district.has_roof=true
			district.Roof.show()
			district.Roof.gate.hide()
			siege.empty_city=true
		facing=district.origin_yaw
		var joining=Array(opts).any(func(arg):return arg.begins_with("--join="))
		tour="--visita" in opts and "--host" not in opts and not joining
		if sin_npc and not arcade_mode and not tour and not joining and not pvp and "--host" not in opts and ("--historia" in opts or (opts.is_empty() and get_tree().current_scene==self)):
			story_view=preload("res://noche/relato.gd").new()
			add_child(story_view)
		if story_view or (tour and ("--visita-fusilero" in opts or "--visita-peregrino" in opts)):
			visitantes=load("res://noche/infectados/visitantes/Encuentros.tscn").instantiate()
			add_child(visitantes)
			visitantes.visible=tour
			if tour:visita_actor=visitantes.get_node("Fusilero" if "--visita-fusilero" in opts else "Peregrino")
		if not sin_npc and ("--vuelo" in opts or "--solo" in opts or "--host" in opts or joining) and not tour:
			beacon=preload("res://noche/baliza.gd").new()
			add_child(beacon)
			beacon.setup(district)
		if not arcade_mode and not tour and not joining and "--host" not in opts and not pvp and (sin_npc or beacon):
			developer=preload("res://noche/desarrollador.gd").new()
			if story_view:developer.story()
			elif sin_npc:developer.exploration()
	sim=Match.new(district,sin_npc and not pvp)
	if arcade_mode:
		sim.activar_arcade(false)
		arcade_hud=preload("res://noche/arcade/hud.gd").new()
		# Quien ya ganó cuando sólo estaba la ciudad la tiene completada.
		if not mapas.ruta.is_empty() and arcade_hud.records.datos.victoria_ms>0:mapas.completar("plaza")
		hud_font=arcade_hud.decor.font # una sola tipografía en todo Arcade
		voces_arcade=preload("res://noche/arcade/voces_zombis.gd").new()
		add_child(voces_arcade)
		voces_arcade.preparar()
		musica_arcade=preload("res://noche/arcade/banda_sonora.gd").new()
		add_child(musica_arcade)
		musica_arcade.preparar()
	if pvp:
		sim.deathmatch()
		arsenal=1
	if district:
		crystals=district.bells
		crates=district.supplies
	else:
		build_arena_items()
	for i in Clan.BOLT_CAP:
		var bolt=Clan.icon()
		add_child(bolt)
		orbs.append(bolt)
	super._ready()
	if perfil_deck:
		rueda_deck=RuedaDeck.new()
		hud.add_child(rueda_deck);rueda_deck.preparar(self)
		deck.configurar(self,opts)
		grafica=deck
	elif arcade_mode and not "--tactil" in opts and OS.has_feature("pc") and not OS.has_feature("web") and DisplayServer.get_name()!="headless":
		grafica=PerfilDeck.new();grafica.configurar_pc(self)
	if perfil_deck:
		Input.joy_connection_changed.connect(_deck_mando_conexion)
	if arcade_mode and Actualizador.sirve() and has_node("/root/Carga"):
		actualizador=Actualizador.new();add_child(actualizador);actualizador.preparar(self,get_node("/root/Carga"))
	con_carga=arcade_mode and checkpoint_arcade!=null
	if arcade_mode:menu_arcade.configurar(self,checkpoint_arcade!=null)
	if actualizador:actualizador.empezar()
	if visitantes:visitantes.preparar(sprites[0][1].mesh)
	if district and sim.empty_city and not tour:
		inventory=preload("res://noche/inventario.gd").new()
		inventory.setup(self)
		if story_view:
			story_view.setup(self)
			cajas=preload("res://noche/suministros/recogida.gd").new()
			add_child(cajas)
			cajas.setup(self)
			sim.cristal=cajas.disparo.bind(self)
	if "--host" in opts:network("")
	for arg in opts:
		if arg.begins_with("--join="):network(arg.trim_prefix("--join="))
	if story_view and opts.is_empty():
		portada=preload("res://noche/portada/menu.gd").new()
		portada.abrir(self)
	elif developer and ("--desarrollador" in opts or get_tree().has_meta("developer_menu")):
		get_tree().remove_meta("developer_menu")
		open_developer()
	elif (net and not client) or (district and "--solo" in opts and not net):begin()
	if qa_local and state=="title":
		if DisplayServer.get_name()!="headless":await RenderingServer.frame_post_draw
		else:await get_tree().process_frame
		print("ARCADE MAC · aviso de entrada listo")

func previewing():
	return developer and developer.selected>=0

func open_developer():
	if state=="play":stop("pause")
	if inventory:inventory.sync()
	developer.opened=true
	hud.queue_redraw()

func close_developer():
	developer.opened=false
	if state=="title":begin()

func start_preview(point):
	developer.selected=point
	state="pause"
	close_developer()
	prepare()
	begin()
	update_view()

func build_arena_items():
	for i in 4:
		var root=Node3D.new()
		add_child(root)
		var tint=COLORS[i] if i<3 else "7df8ee"
		var point=sim.level.GOALS[i] if i<3 else sim.level.EXIT
		root.position=point
		var base=part(root,Vector3(0,.1,0),Vector3(1.96,.21,1.96),"302235")
		base.rotation.y=PI*.25
		part(root,Vector3(0,.21,0),Vector3(1.79,.037,1.79),tint).rotation.y=PI*.25
		part(root,Vector3(0,.24,0),Vector3(1.52,.04,1.52),"362031").rotation.y=PI*.25
		if pvp:
			var title=Label3D.new()
			title.text=Arms.NAMES[sim.duel.LOADOUT[i]]
			title.font_size=40
			title.pixel_size=.007
			title.modulate=GOLD
			title.billboard=BaseMaterial3D.BILLBOARD_ENABLED
			title.position.y=1.45
			root.add_child(title)
			crystals.append(root)
			continue
		var bell=Node3D.new()
		root.add_child(bell)
		bell.position.y=1.38
		for j in 7:
			var mesh=MeshInstance3D.new()
			var ring=CylinderMesh.new()
			ring.bottom_radius=[.64,.58,.49,.42,.39,.33,.23][j]
			ring.top_radius=[.64,.49,.42,.39,.33,.23,.06][j]
			ring.radial_segments=12
			ring.height=.137
			var mat=StandardMaterial3D.new()
			mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
			mat.albedo_color=Color(tint).darkened([.04,.47,.21,.33,.10,.26,.12][j])
			ring.material=mat
			mesh.mesh=ring
			mesh.position.y=j*.136
			bell.add_child(mesh)
		part(bell,Vector3(0,-.17,0),Vector3(.19,.28,.19),tint)
		part(bell,Vector3(0,.98,0),Vector3(.14,.28,.14),tint)
		crystals.append(root)
	for item in sim.items:crates.append(cache_box(item.kind))

func prepare():
	remate_tercera.reiniciar(self);ejecucion.limpiar()
	visita_arcade_retorno.clear()
	visita_arcade_armada=true
	visita_arcade_salida_armada=false
	if iglesia_arcade:
		if is_instance_valid(iglesia_arcade.escena):iglesia_arcade.escena.free()
		city.cam.environment=ambiente_antes_iglesia
		iglesia_arcade=null
	if voces_arcade:voces_arcade.reiniciar()
	if musica_arcade:musica_arcade.reiniciar()
	if terror_psicologico and not arcade_mode:terror_psicologico.reiniciar()
	if story_view:story_view.limpiar_agentes()
	if siege:siege.reset()
	if lines:lines.reset()
	carnage.reset()
	screen_damage.clear()
	hurt=0.
	cases.clear()
	previous_sound=[0,0.,0.]
	previous_head_left=0 if story_view else Arms.BRUSH_LIFE
	previous_head_spares=0
	head_break_fx=0.
	previous_shaker_battery=0. if story_view else Arms.SHAKER_BATTERY
	last_reload.clear()
	enemy_sounds.clear()
	var previous=sim
	if arcade_mode and previous and previous.arcade:previous.arcade.naranjos.desmontar()
	if arcade_mode and escenario.is_empty():
		for n in city.get_children()+get_children().filter(func(n):return n.owner==self):
			if n is Node3D and n!=city.cam:escenario.append([n,n.visible])
	sim=Match.new(district,sin_npc and not pvp)
	if arcade_mode:
		sim.activar_arcade()
		sim.arcade.abrir_iglesia=entrar_iglesia_arcade
		if not is_instance_valid(puerta_arcade):
			puerta_arcade=Label3D.new()
			puerta_arcade.text=Idioma.t("SAN MIGUEL · ENTRADA")
			puerta_arcade.font_size=42
			puerta_arcade.pixel_size=.012
			puerta_arcade.modulate=Color("#e7bd77")
			puerta_arcade.billboard=BaseMaterial3D.BILLBOARD_ENABLED
			puerta_arcade.visibility_range_end=18.
			city.add_child(puerta_arcade)
			if mapa=="plaza":puerta_arcade.position=entrada_san_miguel()+Vector3.UP*2.35
		puerta_arcade.visible=mapa=="plaza"
		if sim.impulsos and city.is_inside_tree():sim.impulsos.montar(city)
		if city.is_inside_tree():
			sim.arcade.zonas.montar(city);sim.arcade.tejados.montar(city,city.heat);if not city.has_node("MarLava"):preload("res://noche/arcade/mar_lava.gd").montar(city,ciudad if ciudad else district)
			if mapa=="plaza":sim.arcade.naranjos.montar(city,$Centro,district)
			sim.arcade.resaca.montar(city)
			sim.arcade.pentagramas.montar(city)
			sim.arcade.cohetes.montar(city)
			sim.arcade.bendiciones.balas.montar(city)
			sim.arcade.leyendas.montar(city);sim.arcade.infierno.montar(city);sim.arcade.grietas.montar(city);sim.arcade.caldera.montar(city)
			sim.arcade.botin.montar(city)
			sim.arcade.pickups.montar(city);sim.arcade.cofres.montar(city);sim.arcade.lanzallamas.montar(city);sim.arcade.bomba.montar(city)
			sim.arcade.demonios.montar(city);ejecucion.montar(city)
			sim.arcade.demonios.precargar_inicial()
			sim.arcade.acciones.montar(city,city.cam)
			vestir_mapa()
		facing=2.46
	if district and sim.empty_city and (encuentros_aislados or story_view) and not tour:
		if story_view:
			sim.rescue=preload("res://noche/historia.gd").new()
			sim.rescue.setup(district)
			if cajas:sim.cristal=cajas.disparo.bind(self)
		else:sim.isolated_encounters(null if previewing() else previous)
		if not ghosts:ghosts=preload("res://noche/apariciones.gd").new(self)
		elif ghosts.active>=0:ghosts.finish()
		if story_view:
			ghosts.used=0
			ghosts.delay=35.
		elif previewing():
			ghosts.used=0
			ghosts.delay=ghosts.random.randf_range(24.,42.)
	if pvp:
		sim.deathmatch()
		arsenal=1
	if beacon:
		sim.rescue=Mission.new()
		sim.rescue.setup(district)
		seen_retry=0
		seen_stage=0
		arsenal=1
		in_reveal=false
	bell_mask=0
	last_chapter=0
	seen_secrets=0
	sim.spawn(1)
	if arcade_mode:facing=sim.arcade.mirada_inicial()
	if district and sim.empty_city and not arcade_mode and not tour and not net and not pvp:
		var start=$InicioJuegoPelotas
		sim.players[1].p=start.global_position
		facing=atan2(-start.global_basis.z.x,start.global_basis.z.z)
	if story_view:
		in_reveal=false
		arsenal=0
		sim.rescue.desarmar(sim.players[1])
	if beacon and not previewing() and not replay and ("--refugio" in OS.get_cmdline_user_args() or shelter_saved or ("--continuar" in OS.get_cmdline_user_args() and FileAccess.file_exists("user://refugio.save"))):
		sim.rescue.resume_at_shelter(sim)
		bell_mask=31
	if district and not tour and not sin_npc:crowd.reset(self,district)
	if tour:
		sim.tour=true
		if "--espana" in OS.get_cmdline_user_args():
			sim.players[1].p=Vector3(-31,0,72)
			facing=-2.98
		if visita_actor:
			var frente=visita_actor.global_basis.z.normalized()
			sim.players[1].p=visita_actor.global_position+frente*2.35
			facing=atan2(-frente.x,frente.z)
			sim.players[1].dir.y=-.215
		sim.enemies.clear()
	if district:
		sim.players[1].dir.x=facing
	elif "--plaza" in OS.get_cmdline_user_args() and not net:
		sim.players[1].p=Vector3(40,0,16.9)
	elif "--policia" in OS.get_cmdline_user_args() and not net:
		# Last round for a quick look at all poses, only in this solo preview.
		var first=sim.enemies[0]
		var officer=sim.enemies.filter(func(e):return e.k==Clan.POLICE).front()
		first.p=officer.p
		first.home=first.p
		officer.p=Vector3(39.02,0,64.45)
		officer.home=officer.p
		# Let the reload finish in view before the rest of the group fires.
		for e in sim.enemies:e.delay+=3.
		officer.delay=.45
		sim.players[1].safe=1.
		officer.rounds=1
	elif "--descarga" in OS.get_cmdline_user_args() and not net:
		# Optional close encounter. Swap a romero for an existing volunteer.
		var first=sim.enemies[0]
		var medic=sim.enemies.filter(func(e):return e.k==Clan.RESCUE).front()
		first.p=medic.p
		first.home=first.p
		medic.p=Vector3(40.85,0,62.65)
		medic.home=medic.p
		medic.delay=1.32
	sim.online=net
	inputs.clear()
	if net and not client:
		for id in multiplayer.get_peers():sim.spawn(id)
	if previewing():
		developer.setup(sim)
		if story_view:story_view.reset_preview(self)
		bell_mask=sim.bells
		if beacon:
			beacon.previous=bell_mask
			beacon.escape_time.fill(0.)
			beacon.shot_time.fill(1.5 if sim.rescue.launched==15 else 0.)
			seen_stage=sim.rescue.stage()
		arsenal=sim.players[1].owned
	if beacon:sim.rescue.save_checkpoint(sim,previewing())
	next_gun=Arms.SIDEARM if arcade_mode else (sync_weapon if sync_weapon>=0 else (0 if beacon or pvp or sin_npc else Arms.SHOTGUN))
	if arcade_mode:
		arsenal=sim.players[1].owned
		if arcade_hud:arcade_hud.reiniciar()
	yaw=PI if beacon and sim.rescue.chapter else facing
	pitch=sim.players[1].dir.y if visita_actor else 0.
	if previewing():
		next_gun=sim.players[1].gun
		yaw=sim.players[1].dir.x
		pitch=sim.players[1].dir.y
	local_stats=[0,0,0,0]
	msg_time=0
	clear_input()
	reflect()
	update_view()

func checkpoint_disponible()->bool:
	return checkpoint_arcade!=null and checkpoint_arcade.disponible()

func checkpoint_siguiente()->int:
	return checkpoint_arcade.siguiente() if checkpoint_disponible() else 1

# Misma elección explícita para teclado, ratón, mando y pantalla táctil.
# Pantalla de carga: sólo en partidas de verdad, y una vez por mapa.
var con_carga:=false
var carga
var cargado:Dictionary={}
func tras_carga(destino:String,luego:Callable)->bool:
	if not con_carga or net or carga or cargado.has(destino):return false
	carga=preload("res://noche/arcade/pantalla_carga.gd").new();add_child(carga);carga.empezar(self,destino,luego);return true
func iniciar_arcade(continuar:bool,donde:=""):
	if not arcade_mode or state not in ["title","dead","won"]:return
	if net:
		# Otra ronda con los mismos: sólo la abre quien creó la partida.
		if client:menu_arcade.aviso="Empieza quien creó la partida.";return
		sim.arcade.semilla=(randi()&0x3fffffff)|1;coop.semilla=sim.arcade.semilla
		prepare();empezar_coop();return
	if continuar and checkpoint_disponible():donde=checkpoint_arcade.mapa()
	if tras_carga(donde if Mapas.existe(donde) else mapa,iniciar_arcade.bind(continuar,donde)):return
	if cambiar_mapa(donde) or state in ["dead","won"]:prepare()
	var recuperado=false
	if continuar and checkpoint_disponible():
		recuperado=checkpoint_arcade.restaurar(sim)
		if not recuperado:
			# Una actualización no puede destruir el único guardado sin decisión.
			stop("title")
			menu_arcade.aviso="MAPA INCOMPATIBLE · GUARDADO CONSERVADO"
			hud.queue_redraw()
			return
	else:
		if checkpoint_arcade:checkpoint_arcade.quieto=Mapas.de_prueba(mapa);checkpoint_arcade.borrar()
		taberna.nueva_partida()
		repartir_mejoras();sim.arcade.bendiciones.empezar(sim.arcade,sim.players[1],ventajas())
	if recuperado:
		repartir_mejoras()
		var p=sim.players[1]
		facing=p.dir.x;yaw=p.dir.x;pitch=p.dir.y
		next_gun=p.gun;arsenal=p.owned
		local_stats=[p.shots,p.collect,p.leaps,p.kills]
		reflect();update_view()
	clear_input();begin()
	if recuperado:say("PUNTO DE CONTROL · OLEADA %d"%checkpoint_siguiente(),2.7)
	hud.queue_redraw()

# Rectángulos compartidos por render e input para que no haya taps ambiguos.
func checkpoint_rect(index:int)->Rect2:
	if state=="title":return menu_arcade.rectangulo(self,1 if index==0 else 0)
	var w:float=hud.size.x;var h:float=hud.size.y
	var alto=clampf(h*.10,44.,62.)
	var ancho=minf(w*.43,340.) if w>=h else w*.76
	if w>=h:return Rect2(w*.5-ancho-7. if index==0 else w*.5+7.,h*.73,ancho,alto)
	return Rect2((w-ancho)*.5,h*.71+float(index)*(alto+8.),ancho,alto)

# Lo comprado y los mapas completados, que dan los huecos quintos.
func ventajas()->Dictionary:
	var v:Dictionary=taberna.niveles.duplicate()
	v["mapas"]=mini(9,mapas.hechos.keys().filter(func(m):return not Mapas.de_prueba(m)).size())
	return v
func repartir_mejoras():
	for m in mapas.hechos:desbloqueos.superar(m,sim.arcade.FINAL_OLA)
	sim.arcade.bendiciones.abiertas=desbloqueos.ganadas()
# Tras cada paso: oleada superada o leyenda vencida pueden abrir una mejora, y ya sale en esta partida.
func abrir_mejoras(superada:bool):
	var d=sim.arcade
	if not superada and d.leyendas.caidas.is_empty():return
	var nuevas:Array=desbloqueos.superar(mapa,d.superadas) if superada else []
	for a in d.leyendas.caidas:nuevas.append_array(desbloqueos.vencer(a))
	d.leyendas.caidas.clear()
	if nuevas.is_empty():return
	for id in nuevas:
		if id not in d.bendiciones.abiertas:d.bendiciones.abiertas.append(id)
	d.anuncio=("¡MEJORA NUEVA!  " if nuevas.size()<2 else "¡MEJORAS NUEVAS!  ")+" · ".join(nuevas.map(func(id):return d.bendiciones.CARTAS[id].nombre));d.aviso=3.4
func abrir_taberna():
	if state!="title":volver_menu_arcade()
	menu_arcade.abrir_taberna();hud.queue_redraw()

# El jefe ha caído: todo quieto y sin reloj hasta que se elige la mejora.
func abrir_mejora():
	cartas_vistas=sim.arcade.bendiciones.oferta.duplicate()
	stop("pause");menu_arcade.abrir_mejora(self);audio("recoge",-10.,.72);hud.queue_redraw()

func volver_menu_arcade():
	if net:cerrar_coop()
	# Conservar el último checkpoint; no convertir la pelea en guardado.
	stop("title")
	prepare()
	menu_arcade.reiniciar(self)
	hud.queue_redraw()

func salir_arcade():
	if OS.has_feature("web"):
		# Regresar a la portada del navegador, sin cerrar pestaña ni tocar la caché.
		JavaScriptBridge.eval("window.location.reload()",true)
	else:get_tree().quit()

func start_over():
	if client:return
	var start_tick=sim.tick
	prepare()
	sim.tick=start_tick

func retry_mission():
	sim.rescue.retry(sim)
	inputs.clear()
	reflect()
	update_view()

func stop(mode):
	remate_tercera.omitir(self)
	if qa_local and mode=="pause":qa_local.recordar_pausa(self)
	if arcade_mode:haptica_arcade.cancelar()
	super.stop(mode)
	if arcade_mode and mode in ["title","pause"]:menu_arcade.reiniciar(self)

func begin():
	if qa_local:qa_local.olvidar_pausa()
	pos_previa=Vector3.INF
	if state=="title":yaw=PI if beacon and sim.rescue.chapter else facing
	super.begin()
	if arcade_mode:
		say("¡QUE EMPIECE LA ROMERÍA!",2.);return
	if previewing() or sim.empty_city:msg_time=0.
	elif beacon and sim.rescue.chapter:say("REFUGIO  ·  ZONA SEGURA",2.)
	elif beacon and sim.rescue.retries:say("CONTROL  ·  "+Mission.STAGES[sim.rescue.stage()],1.8)
	elif beacon:say("ÚLTIMO VUELO  ·  RESCATA A CINCO CIVILES",3.4)
	elif pvp:say("TODOS CONTRA TODOS · 10 BAJAS",2.)
	elif not tour:say("ACTIVA TRES CAMPANAS  ·  ESCAPA POR EL PALACIO",3.4)

func network(host):
	var peer=ENetMultiplayerPeer.new()
	client=host!=""
	coop=Coop.new() if arcade_mode else coop
	var code=peer.create_client(host,24589) if client else peer.create_server(24589,3)
	if code!=OK:
		push_error("No se pudo iniciar ENet "+str(code))
		if sync_test:get_tree().quit(4)
		return
	net=true
	sim.online=true
	multiplayer.multiplayer_peer=peer
	if client:
		waiting=true
		multiplayer.connected_to_server.connect(func():
			me=multiplayer.get_unique_id()
			linked=true
			if arcade_mode:coop.yo=me;me=1
			print("CONECTADO ",me)
		)
		multiplayer.connection_failed.connect(disconnected)
		multiplayer.server_disconnected.connect(disconnected)
	else:
		multiplayer.peer_connected.connect(func(id):
			sim.spawn(id)
			linked=true
			if arcade_mode:
				coop.incorporar(sim,sim.players[id]);coop.espejo.olvidar()
				sim.arcade.anuncio="¡LLEGA OTRO ROMERO!";sim.arcade.aviso=2.
			print("ALTA ",id," ",sim.players[id].p)
		)
		multiplayer.peer_disconnected.connect(func(id):
			inputs.erase(id)
			sim.players.erase(id)
		)

func disconnected():
	linked=false
	if sync_test:
		get_tree().quit(5)
		return
	if "--net-test" in OS.get_cmdline_user_args():return
	var cortado=arcade_mode and client
	net=false
	client=false
	me=1
	multiplayer.multiplayer_peer=OfflineMultiplayerPeer.new()
	if arcade_mode:cerrar_coop(false)
	prepare()
	state="title"
	if cortado:menu_arcade.reiniciar(self);menu_arcade.aviso="Se perdió la conexión con la partida.";Input.mouse_mode=Input.MOUSE_MODE_VISIBLE;hud.queue_redraw()

# --- Cooperativo ---------------------------------------------------------------
# El guardado en solitario se aparta mientras dura: jugar en compañía ni lo
# continúa, ni lo pisa, ni lo cobra.
func crear_coop(donde:="")->bool:
	if not arcade_mode or net:return false
	if tras_carga(donde if Mapas.existe(donde) else mapa,crear_coop.bind(donde)):return true
	cambiar_mapa(donde)
	guardado_aparte=checkpoint_arcade;checkpoint_arcade=null
	sim.arcade.semilla=(randi()&0x3fffffff)|1
	network("")
	if not net:cerrar_coop();return false
	coop.semilla=sim.arcade.semilla;coop.nombre=Coop.mote()
	prepare()
	empezar_coop()
	return true
func empezar_coop():
	repartir_mejoras();sim.arcade.bendiciones.empezar(sim.arcade,sim.players[1],ventajas())
	for id in sim.players:
		if id!=1:sim.players[id].p=Coop.hueco(sim,sim.players[1].p)
	coop.empezar_partida(self)
	local_stats=[0,0,0,0]
	reflect();update_view();clear_input();begin()
func unirse_coop(ip:String)->bool:
	if not arcade_mode or net or not Coop.direccion(ip):return false
	guardado_aparte=checkpoint_arcade;checkpoint_arcade=null
	network(ip)
	if not net:cerrar_coop();return false
	return true
func cerrar_coop(cerrar=true):
	coop.callar()
	for id in avatars:avatars[id].queue_free()
	avatars.clear();inputs.clear()
	if cerrar and net:
		linked=false;multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer=OfflineMultiplayerPeer.new()
	for s in [multiplayer.connected_to_server,multiplayer.connection_failed,multiplayer.server_disconnected,multiplayer.peer_connected,multiplayer.peer_disconnected]:
		for c in s.get_connections():s.disconnect(c.callable)
	net=false;client=false;waiting=false;me=1
	sim.arcade.semilla=0
	if guardado_aparte!=null:checkpoint_arcade=guardado_aparte;guardado_aparte=null
# La primera copia trae la semilla: con ella el invitado levanta la misma ciudad.
func preparar_invitado(semilla:int):
	sim.arcade.semilla=semilla
	var antes=state
	if antes!="title":state="title"
	prepare()
	sim.players[1].erase("visto")
	waiting=false;local_stats=[0,0,0,0]
	begin()

@rpc("any_peer","call_remote","unreliable_ordered",1)
func mandos_red(bytes:PackedByteArray):
	if arcade_mode and net and not client:coop.mandos(self,multiplayer.get_remote_sender_id(),bytes)
@rpc("any_peer","call_remote","reliable",3)
func gesto_red(bytes:PackedByteArray):
	if arcade_mode and net and not client:coop.gesto(self,multiplayer.get_remote_sender_id(),bytes)
@rpc("authority","call_remote","reliable",4)
func espejo_red(bytes:PackedByteArray):
	if arcade_mode and client and linked:coop.recibir(self,bytes)

@rpc("any_peer","call_remote","unreliable_ordered",1)
func controls(axes:Vector2,dir:Vector2,fire_:bool,jump_:bool,fast_:bool,weapon_id:int,sequence:int):
	if client or not net or not axes.is_finite() or not dir.is_finite():return
	accept_input(multiplayer.get_remote_sender_id(),axes,dir,fire_,jump_,fast_,weapon_id,sequence)

func accept_input(id,axes,dir,fire_,jump_,fast_,weapon_id,sequence):
	if not id in sim.players:return
	server_receives+=1
	inputs[id]={"axes":axes.limit_length(1.),"dir":Vector2(wrapf(dir.x,-PI,PI),clampf(dir.y,-1.19,1.19)),"fire":fire_,"jump":jump_,"fast":fast_,"gun":clampi(weapon_id,0,Arms.COUNT-1),"reload":sequence!=last_reload.get(id,0) or inputs.get(id,{}).get("reload",false),"tick":sim.tick}
	last_reload[id]=sequence

@rpc("authority","call_remote","unreliable",2)
func snapshot(bytes:PackedByteArray):
	if not client or not linked:return
	if not Packet.apply(sim,bytes) or not sim.players.has(me):return
	if snapshots==0:print("Estado inicial ",bytes.size()," bytes")
	snapshots+=1
	if waiting:
		waiting=false
		if sync_test:begin()
	reflect()

func selected_weapon():
	return next_gun

func swap(direction=1):
	var choice=selected_weapon()
	if arcade_mode:
		var opciones=Arms.ARCADE_ACTIVAS
		var actual=maxi(0,opciones.find(choice))
		for i in opciones.size():
			actual=posmod(actual+direction,opciones.size())
			choice=opciones[actual]
			if arsenal&(1<<choice) and Arms.available(choice,shells,true) and not Arms.seca(weapon,choice):
				select_weapon(choice);return
		return
	for i in Arms.COUNT:
		choice=posmod(choice+direction,Arms.COUNT)
		if arsenal&(1<<choice) and Arms.available(choice,shells,false):
			select_weapon(choice);return

func request_weapon(desired):
	if arcade_mode and not desired in Arms.ARCADE_ACTIVAS:return
	if not arsenal&(1<<desired):
		say("BUSCA EL ARMA EN LA CIUDAD")
		return
	if arcade_mode and Arms.seca(weapon,desired):
		say("SIN MUNICIÓN · "+Arms.ARCADE_NAMES[desired])
		return
	next_gun=desired

# La primera visita al interior no cambia la simulación de Historia.
# SubViewport independiente: se conserva la partida exterior al salir.
func entrada_san_miguel()->Vector3:
	if not district:return Vector3.INF
	for e in district.edges:
		if e[3]=="san_miguel":
			var a:Vector3=e[0]
			var b:Vector3=e[1]
			var u=a.direction_to(b)
			return a.lerp(b,.555)+u.cross(Vector3.UP)*1.25
	return Vector3.INF
func cerca_san_miguel()->bool:
	return tour and not net and state=="play" and not map and pos.distance_to(entrada_san_miguel())<3.8
func abrir_san_miguel()->bool:
	if san_miguel_overlay!=null or not cerca_san_miguel():return false
	var capa=CanvasLayer.new()
	capa.name="VisitaSanMiguel"
	capa.layer=98
	capa.process_mode=Node.PROCESS_MODE_ALWAYS
	var cont=SubViewportContainer.new()
	cont.name="Interior"
	cont.stretch=true
	capa.add_child(cont)
	var vp=SubViewport.new()
	vp.name="MundoIglesia"
	vp.own_world_3d=true
	vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	cont.add_child(vp)
	var interior=load("res://noche/iglesia/SanMiguel.tscn").instantiate()
	interior.modo_embebido=true
	interior.salir.connect(cerrar_san_miguel.call_deferred)
	vp.add_child(interior)
	san_miguel_overlay=capa
	if terror_psicologico:terror_psicologico.interrumpir()
	san_miguel_process_mode=process_mode
	if music:
		san_miguel_music_paused=music.stream_paused
		music.stream_paused=true
	clear_input()
	process_mode=Node.PROCESS_MODE_DISABLED
	get_tree().root.add_child(capa)
	cont.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return true
func cerrar_san_miguel():
	if not is_instance_valid(san_miguel_overlay):return
	san_miguel_overlay.queue_free()
	san_miguel_overlay=null
	process_mode=san_miguel_process_mode
	if music:music.stream_paused=san_miguel_music_paused
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	clear_input()
	say("SAN MIGUEL · JARDINES",1.3)

func actualizar_puerta_arcade():
	if not arcade_mode or net or sim.finished or sim.arcade.iglesia or state!="play" or map or mapa!="plaza":return
	var p=sim.players[1]
	if p.hp<=0:return
	if sim.visita_iglesia:
		if sim.arcade.ronda==19 and sim.arcade.superadas>=19:
			if entrar_iglesia_arcade():sim.arcade.iglesia=true
			return
		var d=p.p.distance_to(iglesia_arcade.ENTRADA)
		if d>3.0:visita_arcade_salida_armada=true
		if visita_arcade_salida_armada and d<1.6 and p.p.z>iglesia_arcade.ENTRADA.z-.65:
			salir_visita_arcade()
		return
	var puerta=entrada_san_miguel()
	var distancia=p.p.distance_to(puerta)
	if distancia>3.1:visita_arcade_armada=true
	if visita_arcade_armada and distancia<1.45 and p.p.y<.65 and district.visible(p.p+Vector3.UP,puerta+Vector3.UP):
		if sim.arcade.ronda==19 and sim.arcade.superadas>=19:
			if entrar_iglesia_arcade():sim.arcade.iglesia=true
		else:entrar_visita_arcade()

func entrar_visita_arcade()->bool:
	if iglesia_arcade or sim.arcade.iglesia:return false
	var nivel=preload("res://noche/arcade/iglesia_final.gd").new()
	nivel.montar(city)
	if nivel.puntos.size()<40 or nivel.blocked(nivel.ENTRADA):
		nivel.escena.free();return false
	var p=sim.players[1]
	visita_arcade_retorno={"p":p.p,"dir":p.dir,"v":p.v,"vy":p.vy,"step":p.step}
	iglesia_arcade=nivel
	ambiente_antes_iglesia=city.cam.environment
	city.cam.environment=nivel.ambiente
	sim.level=nivel
	sim.visita_iglesia=true
	visita_arcade_armada=false
	visita_arcade_salida_armada=false
	p.p=nivel.ENTRADA;p.v=Vector3.ZERO;p.vy=0.;p.dir=Vector2.ZERO
	yaw=0.;pitch=0.
	var salida=Label3D.new()
	salida.text=Idioma.t("SALIDA A LA CIUDAD")
	salida.font_size=42;salida.pixel_size=.012
	salida.modulate=Color("#e7bd77")
	salida.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	nivel.escena.add_child(salida)
	salida.position=nivel.ENTRADA-nivel.ORIGEN+Vector3.UP*2.4+Vector3.BACK*.9
	clear_input()
	say("SAN MIGUEL · OLEADA EN PAUSA",2.)
	return true

func salir_visita_arcade():
	if not sim.visita_iglesia:return
	var p=sim.players[1]
	for k in visita_arcade_retorno:p[k]=visita_arcade_retorno[k]
	p.v=Vector3.ZERO;p.vy=0.
	yaw=p.dir.x;pitch=p.dir.y
	sim.level=district
	sim.visita_iglesia=false
	city.cam.environment=ambiente_antes_iglesia
	iglesia_arcade.escena.free()
	iglesia_arcade=null
	visita_arcade_retorno.clear()
	clear_input()
	say("VUELTA A LA CALLE",1.3)

# En el Santuario la última misa es en su propia iglesia, sin techo y con el
# cerro entero abierto: mismo mapa, sólo se limpia la calle y se entra en la nave.
func entrar_ruina()->bool:
	var d=sim.arcade
	d.natal=district.entrada_final;d.refrescar_puntos(district)
	sim.enemies.clear();sim.bolts.clear();sim.drops.clear()
	for q in sim.players.values():
		var primero=is_same(q,sim.players[1])
		if primero or not client:q.p=district.entrada_final if primero else Coop.hueco(sim,district.entrada_final)
		q.v=Vector3.ZERO;q.vy=0.;q.impulso_aire=false;q.arcade_roll=0.;q.safe=maxf(q.safe,1.5);q.arcade_escudo=-1;q.arcade_escudo_hp=0
		if not client and q.hp<=0:q.hp=60;q.arcade_suelo=0.
	sim.players[1].dir=Vector2(PI*.5,0.);yaw=PI*.5;pitch=0.
	if net and not client:coop.espejo.olvidar()
	d.acciones.granadas.clear();d.resaca.efectos.clear();d.resaca.graficos.limpiar();d.pentagramas.limpiar()
	d.cohetes.limpiar();d.lanzallamas.limpiar();d.bomba.limpiar();d.presentacion.limpiar();d.bendiciones.balas.limpiar();d.bendiciones.mejora.limpiar();d.bendiciones.cola.clear();d.leyendas.limpiar();d.infierno.limpiar();d.grietas.limpiar()
	carnage.reset();clear_input();enemy_sounds.clear()
	return true
func entrar_iglesia_arcade()->bool:
	if CAMPO.has(mapa):return entrar_ruina()
	if iglesia_arcade and not sim.visita_iglesia:return true
	if sim.visita_iglesia:salir_visita_arcade()
	var nivel=preload("res://noche/arcade/iglesia_final.gd").new()
	nivel.montar(city)
	var d=sim.arcade
	var anterior=d.natal
	d.natal=nivel.ENTRADA
	d.refrescar_puntos(nivel)
	if d.puntos.size()<40 or nivel.blocked(nivel.ENTRADA):
		nivel.escena.free();d.natal=anterior;d.refrescar_puntos(sim.level)
		return false
	iglesia_arcade=nivel
	if is_instance_valid(puerta_arcade):puerta_arcade.hide()
	ambiente_antes_iglesia=city.cam.environment
	city.cam.environment=nivel.ambiente
	var p=sim.players[1]
	# Mismo diccionario/jugador, mismos rangos, armas, reservas y créditos.
	# Sólo se limpia el estado espacial de la pantalla anterior.
	sim.level=nivel
	sim.enemies.clear();sim.bolts.clear();sim.drops.clear()
	sim.impulsos=null
	p.p=nivel.ENTRADA;p.v=Vector3.ZERO;p.vy=0.;p.dir=Vector2.ZERO
	p.elevated=false;p.on_ladder=false;p.impulso_aire=false;p.arcade_roll=0.
	p.safe=maxf(p.safe,1.5);p.arcade_escudo=-1;p.arcade_escudo_hp=0
	if net and not client:
		coop.espejo.olvidar()
		for q in sim.players.values():
			if is_same(q,p):continue
			q.p=Coop.hueco(sim,nivel.ENTRADA);q.v=Vector3.ZERO;q.vy=0.;q.impulso_aire=false;q.arcade_roll=0.;q.safe=maxf(q.safe,1.5);q.arcade_escudo=-1;q.arcade_escudo_hp=0
			if q.hp<=0:q.hp=60;q.arcade_suelo=0.
	yaw=0.;pitch=0.
	d.botin.cajas.clear();d.acciones.granadas.clear();d.acciones.premios.clear()
	d.acciones.barriles.clear();d.acciones.barril_desde.clear()
	d.resaca.efectos.clear()
	d.resaca.graficos.limpiar()
	d.pentagramas.limpiar()
	d.cohetes.limpiar();d.lanzallamas.limpiar();d.bomba.limpiar();d.presentacion.limpiar();d.bendiciones.balas.limpiar();d.bendiciones.mejora.limpiar();d.bendiciones.cola.clear();d.leyendas.limpiar();d.infierno.limpiar();d.grietas.limpiar()
	d.demonios.montar(city)
	d.naranjos.desmontar()
	for offset in [Vector3(-8,0,9),Vector3(8,0,-9),Vector3(8,0,9),Vector3(-8,0,-9)]:
		var at=nivel.ORIGEN+offset
		if not nivel.blocked(at,.82):d.acciones.barriles.append({"p":at,"vivo":true})
	# Sustituir objetos exteriores por suministros de la iglesia sin
	# alterar las reservas ni el arsenal de la partida previa.
	d.pickups.interior(nivel,d.puntos,p.p)
	d.cofres.preparar(nivel,d.puntos,d.pickups.objetos,d.acciones.barriles,[nivel.ORIGEN+Vector3(-10,0,2),nivel.ORIGEN+Vector3(10,0,-3)])
	carnage.reset()
	clear_input()
	enemy_sounds.clear()
	if siege:siege.reset()
	print("SAN MIGUEL ARCADE · ",d.puntos.size()," nodos alcanzables")
	return true

func _deck_mando_conexion(device:int,connected:bool):
	if not connected and deck and deck.gyro_id==device:deck.gyro_id=-1
	if not connected and is_instance_valid(rueda_deck) and rueda_deck.id_mando==device:rueda_deck.cancelar()

func lost_focus():
	if perfil_deck and state=="play" and not automatic and not screenshots:stop("pause")
	else:super.lost_focus()

func clear_input():
	if is_instance_valid(rueda_deck):rueda_deck.cancelar()
	super.clear_input()
	giroscopio.recenter()
	acciones_pulsadas.clear()
	agachado_mando=false

# Captura nativa de pantalla táctil para Arcade; conserva entrada de ratón,
# teclado y mando fuera del modo táctil. IDs independientes, también cuando
# otro dedo suelta un botón o llega una cancelación del navegador.
var giroscopio=preload("res://noche/arcade/giroscopio.gd").new()
var ultimo_toque_arcade:=-10000
var soplido_llamas:=0.
func aplicar_giroscopio(giro:Vector2):
	if not arcade_mode or not touch or state!="play" or automatic or screenshots or map:return
	if giro!=Vector2.ZERO:
		rotate_aim(Vector2(giro.x,giro.y*(-1. if pad_input.invert else 1.)))

func _aplicar_clasico(valor:bool):
	pad_input.clasico=valor
	clear_input();acciones_pulsadas.clear();agachado_mando=false
	if not valor:return
	pitch=0.
	if sim and sim.players.has(1):
		var p=sim.players[1]
		p.dir=Vector2(p.dir.x,0.)
		p.arcade_roll=0.;p.arcade_ads=false
	if is_instance_valid(camera) and state=="play":camera.rotation.x=0.

func rotate_aim(d):
	if arcade_mode and clasico_arcade and clasico_arcade.activo:
		yaw=wrapf(yaw+d.x,-PI,PI);pitch=0.
		return
	super.rotate_aim(d)

# En la Deck el dedo complementa al mando: menús, mejoras, rueda y bomba. Ni
# mueve ni apunta, y nunca cambia el juego a la vista de móvil.
func entrada_tactil_deck(event)->bool:
	if not (event is InputEventScreenTouch and event.pressed and not event.canceled):return true
	var en:Vector2=event.position
	if rueda_deck.bloqueada():
		if rueda_deck.abierta:rueda_deck.tocar(en)
		return true
	match state:
		"title","pause":menu_arcade.puntero(self,en)
		"dead":
			var hay=checkpoint_disponible()
			if checkpoint_rect(0).has_point(en):iniciar_arcade(hay)
			elif checkpoint_rect(1).has_point(en):
				if hay:iniciar_arcade(false)
				else:abrir_taberna()
		"won":
			if pad_input.rect_fin(0).has_point(en):sim.finished=false;clear_input();begin()
			elif pad_input.rect_fin(1).has_point(en):iniciar_arcade(false)
		"play":
			if remate_congelado() or sim.arcade.toma():return true
			if sim.arcade.bomba.lleva(weapon) and arcade_hud.rect_bomba_deck(self).has_point(en):acciones_pulsadas.bomba=true
			elif arcade_hud.rect_arma(self).has_point(en):rueda_deck.fijar(Time.get_ticks_msec())
			elif en.y<hud.size.y*.09 and absf(en.x-hud.size.x*.5)<hud.size.x*.18:stop("pause")
	return true

func boton_deck(accion:String):
	match accion:
		"saltar":jump=not clasico_arcade.activo
		"recargar":request_reload()
		"usar":acciones_pulsadas.shield=true
		"rematar":acciones_pulsadas.kick=true
		"petardo":acciones_pulsadas.grenade=true
		"bomba":acciones_pulsadas.bomba=true
		"luz":acciones_pulsadas.light=true
		"agacharse":agachado_mando=not agachado_mando
		"anterior":swap(-1)
		"esquivar_izq":acciones_pulsadas.roll=-1
		"esquivar_der":acciones_pulsadas.roll=1
		"esquivar":
			var pads=Input.get_connected_joypads()
			var palanca=Vector2(Input.get_joy_axis(pads[0],JOY_AXIS_LEFT_X),Input.get_joy_axis(pads[0],JOY_AXIS_LEFT_Y)) if not pads.is_empty() else Vector2.ZERO
			acciones_pulsadas.esquive=PerfilDeck.Mandos.esquive(palanca)
			acciones_pulsadas.roll=1
		"motosierra":
			# Como en el DOOM de ahora: un botón la saca y el mismo la guarda.
			var m=deck.mandos
			if gun!=Arms.BRUSH:m.arma_previa=gun;select_weapon(Arms.BRUSH)
			else:select_weapon(m.arma_previa if m.arma_previa>=0 and Arms.available(m.arma_previa,shells,true) else Arms.SIDEARM)

func esquive_tactil():
	var v:Vector2=pad_input.tomar_esquive()
	if v!=Vector2.ZERO:acciones_pulsadas.esquive=v;acciones_pulsadas.roll=1

func entrada_tactil_arcade(event)->bool:
	if not arcade_mode:return false
	if perfil_deck and (event is InputEventScreenTouch or event is InputEventScreenDrag):return entrada_tactil_deck(event)
	if event is InputEventMouseButton or event is InputEventMouseMotion:
		# Algunos navegadores mandan además el puntero sintético del mismo toque.
		if touch and (event.device==InputEvent.DEVICE_ID_EMULATION or Time.get_ticks_msec()-ultimo_toque_arcade<420):return true
		return false
	if not (event is InputEventScreenTouch or event is InputEventScreenDrag):return false
	touch=true;ultimo_toque_arcade=Time.get_ticks_msec();firing=false
	carnage.movil_ligero=true
	if carnage.sangre:carnage.sangre.movil=true
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	if pad_input.layout(hud.size):jump=false;giroscopio.recenter()
	if event is InputEventScreenTouch and (event.canceled or not event.pressed):
		if event.canceled:
			if pad_input.fire_id==event.index:pad_input.shot=false
			if pad_input.jump_id==event.index:jump=false
		if event.canceled:pad_input.doble=false
		pad_input.release(event.index)
		if state=="play":esquive_tactil()
		return true
	if event is InputEventScreenDrag:
		if state=="play":rotate_aim(pad_input.drag(event.index,event.position));esquive_tactil()
		return true
	if state=="won":
		if pad_input.rect_fin(0).has_point(event.position):sim.finished=false;clear_input();begin()
		elif pad_input.rect_fin(1).has_point(event.position):iniciar_arcade(false)
		return true
	if state in ["title","pause"]:
		menu_arcade.puntero(self,event.position);return true
	if state=="dead":
		if checkpoint_disponible():
			if checkpoint_rect(0).has_point(event.position):iniciar_arcade(true)
			elif checkpoint_rect(1).has_point(event.position):iniciar_arcade(false)
		elif checkpoint_rect(0).has_point(event.position):iniciar_arcade(false)
		elif checkpoint_rect(1).has_point(event.position):abrir_taberna()
		return true
	if state!="play":return true
	if arcade_hud and arcade_hud.indicador_remate.objetivo_tactil(self)!=null and arcade_hud.indicador_remate.rect_tactil(self).has_point(event.position):
		acciones_pulsadas.kick=true;return true
	if arcade_hud and sim.arcade.bomba.lleva(weapon) and arcade_hud.rect_bomba(self).has_point(event.position):
		acciones_pulsadas.bomba=true;return true
	var accion=pad_input.press(event.index,event.position,false)
	match accion:
		"pause":stop("pause")
		"jump":jump=not clasico_arcade.activo
		"reload":request_reload()
		"weapon":swap(1)
	return true

# Mientras dura un remate no se juega, pero sí se atiende a qué dedo o botón
# se aprieta o se suelta. Si no, al volver el arma callaba o disparaba sola.
func seguir_pulsaciones(event):
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		if not touch:firing=event.pressed
	elif event is InputEventScreenDrag:pad_input.drag(event.index,event.position)
	elif event is InputEventScreenTouch:
		if event.canceled or not event.pressed:pad_input.release(event.index)
		else:pad_input.press(event.index,event.position,false)

# Teclas elegidas en Ajustes; en consola, móvil y web son las de siempre.
func campo_vision()->float:return grafica.angulo() if grafica and grafica.pc else 68.
func rotulo_tecla(k:int)->String:return menu_arcade.pc.Teclas.nombre(menu_arcade.pc.teclas.de.get(k,k)) if teclas_pc() else OS.get_keycode_string(k)
func teclas_pc()->bool:return arcade_mode and menu_arcade.pc!=null
func tecla(k:int)->bool:return menu_arcade.pc.teclas.pulsada(k) if teclas_pc() else Input.is_key_pressed(k as Key)
func wants_sprint():
	return super.wants_sprint() if not teclas_pc() else state=="play" and not automatic and not map and (menu_arcade.pc.teclas.correr() or pad_input.sprinting())
func _notification(que):
	if not arcade_mode or menu_arcade==null or menu_arcade.pc==null:return
	if que==NOTIFICATION_APPLICATION_FOCUS_OUT and menu_arcade.pc.callar:AudioServer.set_bus_mute(0,true)
	elif que==NOTIFICATION_APPLICATION_FOCUS_IN:AudioServer.set_bus_mute(0,muted)

func _input(event):
	if carga:carga.entrada(event);return
	# Portátil con pantalla táctil: al volver al teclado se quitan los botones.
	if touch and grafica and grafica.pc and event is InputEventKey and event.pressed:touch=false
	if grafica and grafica.pc and event is InputEventKey and event.pressed and not event.echo and (event.keycode==KEY_F11 or (event.keycode==KEY_ENTER and event.alt_pressed)):
		grafica.pantalla(self,not grafica.completa);menu_arcade.guardar_prefs(self);return
	if teclas_pc() and state=="play":
		event=menu_arcade.pc.teclas.traducir(event)
		if event==null:return
	if arcade_mode:
		if event is InputEventJoypadButton and event.pressed or event is InputEventJoypadMotion and absf(event.axis_value)>.22:arcade_ultimo_mando=true
		elif event is InputEventKey and event.pressed or event is InputEventMouseButton and event.pressed or event is InputEventMouseMotion and event.relative.length_squared()>4.:arcade_ultimo_mando=false
		if remate_congelado():
			var saltar=(event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_Q) or (event is InputEventJoypadButton and event.pressed and (event.button_index==JOY_BUTTON_B or (perfil_deck and deck.mandos.accion(event.button_index)=="rematar")))
			if saltar:remate_tercera.omitir(self);get_viewport().set_input_as_handled();return
			var pausar=(event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_ESCAPE,KEY_P]) or (event is InputEventJoypadButton and event.pressed and event.button_index==JOY_BUTTON_START)
			if not pausar and (event is InputEventKey or event is InputEventJoypadButton or event is InputEventJoypadMotion or event is InputEventMouseMotion or event is InputEventMouseButton or event is InputEventScreenTouch or event is InputEventScreenDrag):
				seguir_pulsaciones(event);get_viewport().set_input_as_handled();return
	if qa_local and qa_local.entrada(self,event):
		get_viewport().set_input_as_handled()
		return
	if perfil_deck and is_instance_valid(rueda_deck) and not automatic and not screenshots:
		if event is InputEventJoypadButton and event.button_index==JOY_BUTTON_RIGHT_SHOULDER:
			if event.pressed and state=="play":
				rueda_deck.presionar(Time.get_ticks_msec(),event.device)
				firing=false;jump=false;reload_pressed=false;acciones_pulsadas.clear()
			elif not event.pressed and rueda_deck.id_mando==event.device:rueda_deck.liberar()
			return
		if event is InputEventKey and event.keycode==KEY_TAB:
			if event.pressed and not event.echo and state=="play":rueda_deck.presionar(Time.get_ticks_msec(),-1);firing=false
			elif not event.pressed and rueda_deck.tecla:rueda_deck.liberar()
			return
		if rueda_deck.bloqueada():
			if event is InputEventScreenTouch:entrada_tactil_deck(event);get_viewport().set_input_as_handled();return
			if event is InputEventMouseMotion:rueda_deck.apuntar(event.relative)
			if rueda_deck.fija and event is InputEventJoypadButton and event.pressed:
				if event.button_index==JOY_BUTTON_A:rueda_deck.liberar()
				elif event.button_index==JOY_BUTTON_B:rueda_deck.cancelar()
			if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
				if rueda_deck.fija:rueda_deck.tocar(event.position)
				elif rueda_deck.tecla:rueda_deck.liberar()
			if (event is InputEventJoypadButton and event.pressed and event.button_index==JOY_BUTTON_START) or (event is InputEventKey and event.pressed and event.keycode in [KEY_ESCAPE,KEY_P]):stop("pause")
			return
		if event is InputEventJoypadButton and event.pressed and event.button_index==JOY_BUTTON_Y and cerca_san_miguel() and not automatic:
			if abrir_san_miguel():return
	if arcade_mode and not automatic and not screenshots and entrada_tactil_arcade(event):
		hud.queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if arcade_mode and state in ["title","pause"] and not automatic and not screenshots:
		menu_arcade.entrada(self,event)
		hud.queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if arcade_mode and state=="won":
		var seguir=(event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_E) or (event is InputEventJoypadButton and event.pressed and event.button_index==JOY_BUTTON_Y)
		var repetir=(event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_ENTER) or (event is InputEventJoypadButton and event.pressed and event.button_index==JOY_BUTTON_A)
		if seguir:sim.finished=false;begin()
		elif repetir:iniciar_arcade(false)
		return
	if arcade_mode and state=="dead" and not checkpoint_disponible() and not automatic and not screenshots:
		var otra=(event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_ENTER,KEY_SPACE,KEY_R]) or (event is InputEventJoypadButton and event.pressed and event.button_index in [JOY_BUTTON_A,JOY_BUTTON_START])
		var barra=(event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_T) or (event is InputEventJoypadButton and event.pressed and event.button_index==JOY_BUTTON_Y)
		if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
			otra=checkpoint_rect(0).has_point(event.position);barra=checkpoint_rect(1).has_point(event.position)
		if otra:iniciar_arcade(false)
		elif barra:abrir_taberna()
		return
	if arcade_mode and state in ["title","dead"] and checkpoint_disponible() and not automatic and not screenshots:
		if event is InputEventKey and event.pressed and not event.echo:
			if event.keycode in [KEY_ENTER,KEY_SPACE]:iniciar_arcade(true)
			elif event.keycode in [KEY_N,KEY_R]:iniciar_arcade(false)
			return
		if event is InputEventJoypadButton and event.pressed:
			if event.button_index in [JOY_BUTTON_A,JOY_BUTTON_START]:iniciar_arcade(true)
			elif event.button_index==JOY_BUTTON_Y:iniciar_arcade(false)
			return
		if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
			if checkpoint_rect(0).has_point(event.position):iniciar_arcade(true)
			elif checkpoint_rect(1).has_point(event.position):iniciar_arcade(false)
			return
	if arcade_mode and event is InputEventJoypadButton and event.pressed:
		if state!="play" and event.button_index in [JOY_BUTTON_A,JOY_BUTTON_START]:
			if state=="dead":prepare()
			begin();return
		if state=="play" and perfil_deck:
			if event.button_index==JOY_BUTTON_START:stop("pause")
			else:boton_deck(deck.mandos.accion(event.button_index))
			return
		if state=="play":
			match event.button_index:
				JOY_BUTTON_START:stop("pause")
				JOY_BUTTON_A:jump=not clasico_arcade.activo
				JOY_BUTTON_X:request_reload()
				JOY_BUTTON_Y:acciones_pulsadas.shield=true
				JOY_BUTTON_B:acciones_pulsadas.kick=true
				JOY_BUTTON_DPAD_UP:acciones_pulsadas.grenade=true
				JOY_BUTTON_DPAD_DOWN:acciones_pulsadas.light=true
				JOY_BUTTON_DPAD_LEFT:acciones_pulsadas.roll=-1
				JOY_BUTTON_DPAD_RIGHT:acciones_pulsadas.roll=1
				JOY_BUTTON_RIGHT_STICK:acciones_pulsadas.bomba=true
				JOY_BUTTON_BACK:agachado_mando=not agachado_mando
				JOY_BUTTON_LEFT_SHOULDER:swap(-1)
				JOY_BUTTON_RIGHT_SHOULDER:swap(1)
			return
	if arcade_mode and state=="play":
		if clasico_arcade.activo and event is InputEventKey and event.keycode==KEY_SPACE:return
		if event is InputEventMouseMotion and not touch:
			if Input.mouse_mode==Input.MOUSE_MODE_CAPTURED or event.button_mask&MOUSE_BUTTON_MASK_LEFT:
				rotate_aim(event.relative*.00255*Vector2(pad_input.GAIN[pad_input.sensitivity[0]],pad_input.GAIN[pad_input.sensitivity[1]]*(-1. if pad_input.invert else 1.)))
			return
		if event is InputEventKey and event.pressed and not event.echo:
			match event.keycode:
				KEY_Q:acciones_pulsadas.kick=true;return
				KEY_G:acciones_pulsadas.grenade=true;return
				KEY_B:acciones_pulsadas.bomba=true;return
				KEY_F:acciones_pulsadas.light=true;return
				KEY_Z:acciones_pulsadas.roll=-1;return
				KEY_C:acciones_pulsadas.roll=1;return
				KEY_X:
					# Hacia donde ya corres; parado, hacia atrás.
					var v=Vector2(float(tecla(KEY_D))-float(tecla(KEY_A)),float(tecla(KEY_S))-float(tecla(KEY_W)))
					acciones_pulsadas.esquive=v.normalized() if v!=Vector2.ZERO else Vector2.DOWN
					acciones_pulsadas.roll=1;return
				KEY_V:acciones_pulsadas.shield=true;return
				KEY_H,KEY_J,KEY_K:acciones_pulsadas.taunt=true;return
				KEY_T:select_weapon(0);return
				KEY_U:acciones_pulsadas.unload=true;return
				KEY_O:acciones_pulsadas.dropammo=true;return
		if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_RIGHT:return
	if arcade_mode and event is InputEventKey and event.keycode in [KEY_M,KEY_TAB]:return
	if arcade_mode and event is InputEventKey and event.pressed and not event.echo and state=="play" and event.keycode in [KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_6,KEY_7,KEY_8,KEY_9,KEY_0]:
		if event.keycode>=KEY_1 and event.keycode<=KEY_1+Arms.ARCADE_ACTIVAS.size()-1:select_weapon(Arms.ARCADE_ACTIVAS[event.keycode-KEY_1])
		return
	if arcade_mode and event is InputEventKey and event.keycode==KEY_E:
		if event.pressed and not event.echo and state=="play":
			acciones_pulsadas.shield=true
		return
	var entrada_tecla=event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_E
	var entrada_mando=event is InputEventJoypadButton and event.pressed and event.button_index==JOY_BUTTON_Y
	if (entrada_tecla or entrada_mando) and cerca_san_miguel() and not automatic:
		if abrir_san_miguel():
			get_viewport().set_input_as_handled()
			return
	UI.entrada(event)
	if portada:
		if portada.visible:
			portada.evento(event)
			return
		if event is InputEventJoypadButton:
			portada.pad.evento(self,event)
			return
		if event is InputEventJoypadMotion:portada.pad.id=event.device
		if event is InputEventMouseMotion:
			event=event.duplicate()
			event.relative*=portada.prefs.gain()
	if cajas and cajas.handle(self,event):return
	if developer and not net:
		if developer.opened:
			developer.input(self,event)
			hud.queue_redraw()
			return
		var shortcut=event is InputEventKey and event.keycode==KEY_F8 and event.pressed and not event.echo
		var pointer=event is InputEventScreenTouch or (event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT)
		if shortcut or (state in ["pause","title"] and pointer and event.pressed and developer.shortcut(self).has_point(event.position)):
			open_developer()
			return
	if (beacon or pvp) and state=="won":
		var key=event is InputEventKey and event.keycode in [KEY_ENTER,KEY_SPACE] and not event.echo
		var tap=event is InputEventScreenTouch or (event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT)
		if (key or tap) and event.pressed and clock-ending_at>4. and not client:
			replay=true
			shelter_saved=false
			start_over()
			replay=false
			begin()
		return
	if story_view and not map and story_view.handle(self,event):
		get_viewport().set_input_as_handled()
		return
	if story_view and event is InputEventKey and event.keycode in [KEY_3,KEY_4,KEY_5]:return
	if inventory and state=="play" and not automatic and not screenshots and inventory.handle(event):
		get_viewport().set_input_as_handled()
		return
	super._input(event)
	if portada and state=="pause" and not portada.visible:portada.pausar()

func _physics_process(dt):
	if carga and carga.bloquea:return
	# Congelación local de la simulación del mundo, no Engine.time_scale.
	# La cámara/HUD de remate conservan su propio reloj en _process.
	if remate_congelado():
		# Lo que sigue pulsado, sigue pulsado al volver: no hay que soltar el fuego.
		acciones_pulsadas.clear();jump=false;reload_pressed=false;pad_input.shot=false
		return
	if arcade_mode:
		var estado_gyro=("pause" if menu_arcade.de_ajustes() and state in ["title","pause"] else ("title" if state=="pause" else state))
		var giro=giroscopio.procesar(estado_gyro,touch and not automatic and not screenshots)
		aplicar_giroscopio(giro)
	if cajas and cajas.showing>=0:return
	if screenshots or (client and waiting):return
	if sync_test:
		ticks_test+=1
		if ticks_test>1200:
			print("TIEMPO AGOTADO")
			get_tree().quit(6)
	var browsing=inventory!=null and map
	if (state!="play" or browsing) and not net:return
	if story_view and sim.rescue.reading:return
	var bloqueado_deck=perfil_deck and is_instance_valid(rueda_deck) and rueda_deck.bloqueada()
	if not browsing and not bloqueado_deck:pitch=clampf(pitch+dt*1.77*(float(Input.is_key_pressed(KEY_PAGEUP))-float(Input.is_key_pressed(KEY_PAGEDOWN))),-1.19,1.19)
	var axes=pad_input.stick+Vector2(float(tecla(KEY_D))-float(tecla(KEY_A)),float(tecla(KEY_S) or Input.is_key_pressed(KEY_DOWN))-float(tecla(KEY_W) or Input.is_key_pressed(KEY_UP)))
	var gatillo=false
	if bloqueado_deck:
		var controles=Input.get_connected_joypads()
		var mando=rueda_deck.id_mando
		var direccion=Vector2(Input.get_joy_axis(mando,JOY_AXIS_RIGHT_X),Input.get_joy_axis(mando,JOY_AXIS_RIGHT_Y)) if mando in controles else Vector2.ZERO
		rueda_deck.actualizar(Time.get_ticks_msec(),direccion)
	if arcade_mode and not browsing and state=="play" and not Input.get_connected_joypads().is_empty():
		var pad=Input.get_connected_joypads()[0]
		var stick=Vector2(Input.get_joy_axis(pad,JOY_AXIS_LEFT_X),Input.get_joy_axis(pad,JOY_AXIS_LEFT_Y))
		var aimed=Vector2(Input.get_joy_axis(pad,JOY_AXIS_RIGHT_X),Input.get_joy_axis(pad,JOY_AXIS_RIGHT_Y))
		if not bloqueado_deck:
			if perfil_deck:
				axes+=PerfilDeck.stick(stick,.13)
				var giro_deck=PerfilDeck.stick(aimed,.12,1.65)
				yaw+=giro_deck.x*dt*3.1*pad_input.GAIN[pad_input.sensitivity[0]]
				pitch=clampf(pitch-giro_deck.y*dt*2.3*pad_input.GAIN[pad_input.sensitivity[1]]*(-1. if pad_input.invert else 1.),-1.19,1.19)
				var delta_gyro:Vector2=deck.gyro(pad,dt)
				yaw=wrapf(yaw+delta_gyro.x,-PI,PI);pitch=clampf(pitch+delta_gyro.y*(-1. if pad_input.invert else 1.),-1.19,1.19)
			else:
				if stick.length()>.15:axes+=stick
				if aimed.length()>.15:
					yaw+=aimed.x*dt*2.7*pad_input.GAIN[pad_input.sensitivity[0]]
					pitch=clampf(pitch-aimed.y*dt*1.9*pad_input.GAIN[pad_input.sensitivity[1]]*(-1. if pad_input.invert else 1.),-1.19,1.19)
		gatillo=Input.get_joy_axis(pad,JOY_AXIS_TRIGGER_RIGHT)>.4
	if portada and not browsing and state=="play":
		axes+=portada.pad.axes(JOY_AXIS_LEFT_X)
		var giro=portada.pad.axes(JOY_AXIS_RIGHT_X)*dt*portada.prefs.gain()
		yaw+=giro.x*2.7
		pitch=clampf(pitch-giro.y*1.9,-1.19,1.19)
		gatillo=Input.get_joy_axis(portada.pad.id,JOY_AXIS_TRIGGER_RIGHT)>.45
	if not browsing and not bloqueado_deck:yaw+=dt*2.7*(float(Input.is_key_pressed(KEY_RIGHT))-float(Input.is_key_pressed(KEY_LEFT)))
	if state!="play" or browsing:axes=Vector2.ZERO
	if arcade_mode and not clasico_arcade.activo and touch and state=="play" and pad_input.ayuda_apuntado and (pad_input.aim_id>=0 or pad_input.fire_id>=0 or pad_input.shot):
		var ajuste=preload("res://noche/arcade/asistencia.gd").ajustar(sim,sim.players[1],Vector2(yaw,pitch),dt)
		yaw=ajuste.x;pitch=ajuste.y
	if arcade_mode and clasico_arcade.activo:pitch=0.
	var control={"axes":axes.limit_length(1.),"dir":Vector2(yaw,pitch),"fire":not tour and not browsing and state=="play" and (gatillo or firing or pad_input.firing_now() or (not arcade_mode and Input.is_key_pressed(KEY_CTRL))),"jump":jump,"fast":wants_sprint(),"gun":next_gun,"reload":reload_pressed}
	if arcade_mode:
		# En móvil, quedarse sin cargador no obliga a buscar un botón.
		# La simulación conserva tiempos, reservas y animaciones de PC.
		if touch and state=="play" and Arms.firearm(gun) and Arms.loaded(weapon)==0 and Arms.can_load(weapon) and weapon.stage_r==Arms.IDLE:
			control.reload=true
		control.merge(acciones_pulsadas,true)
		acciones_pulsadas.clear()
		control.ads=menu_arcade.pc.teclas.apuntar() if teclas_pc() else Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
		control.crouch=(menu_arcade.pc.teclas.agacharse() if teclas_pc() else Input.is_key_pressed(KEY_CTRL)) or agachado_mando
		control.sprint=(menu_arcade.pc.teclas.correr() if teclas_pc() else Input.is_key_pressed(KEY_SHIFT)) or (touch and pad_input.sprinting())
		if not Input.get_connected_joypads().is_empty():
			var pad=Input.get_connected_joypads()[0]
			control.ads=control.ads or Input.get_joy_axis(pad,JOY_AXIS_TRIGGER_LEFT)>.4
			control.sprint=control.sprint or Input.is_joy_button_pressed(pad,JOY_BUTTON_LEFT_STICK)
	if perfil_deck and is_instance_valid(rueda_deck):
		var fuego_presionado=gatillo or firing or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
		var fuego_habilitado=rueda_deck.fuego_permitido(fuego_presionado)
		control.fire=control.fire and fuego_habilitado
		if bloqueado_deck:
			control.axes=Vector2.ZERO;control.jump=false;control.reload=false;control.ads=false;control.fast=false;control.sprint=false
			for accion in ["kick","grenade","light","roll","esquive","shield","taunt","unload","dropammo","bomba"]:control.erase(accion)
	if arcade_mode and clasico_arcade.activo:
		# Sólo las acciones de locomoción avanzadas quedan desactivadas.
		# Armas/recarga/remates y plataformas automáticas conservan sus reglas.
		control.clasico=true;control.jump=false;control.ads=false;control.crouch=false;control.erase("roll")
	if story_view and arsenal==0:control.fire=false
	if reload_pressed:reload_seq+=1
	reload_pressed=false
	if sync_test:
		control.fire=true
		control.axes=Vector2(.33,-.28)
	jump=false
	if client and arcade_mode:
		if linked and coop.completo and multiplayer.multiplayer_peer.get_connection_status()==MultiplayerPeer.CONNECTION_CONNECTED:
			pos_previa=pos;alto_previo=weapon.get("arcade_eye",1.48)+rise
			for lista in [sim.enemies,sim.bolts,sim.arcade.cohetes.bolas,sim.arcade.acciones.granadas,sim.arcade.bendiciones.balas.animas]+([sim.arcade.carreta.bolas] if sim.arcade.carreta else []):Suave.recordar(lista)
			coop.enviar(self,control)
			coop.adelantar(self,control,dt)
			pos=sim.players[1].p;speed=sim.players[1].v
	elif client:
		if linked and multiplayer.multiplayer_peer.get_connection_status()==MultiplayerPeer.CONNECTION_CONNECTED:controls.rpc_id(1,control.axes,control.dir,control.fire,control.jump,control.fast,control.gun,reload_seq)
	else:
		inputs[1]=control
		for id in inputs.keys():
			if id!=1 and sim.tick-inputs[id].tick>14:inputs.erase(id)
		if arcade_mode:
			pos_previa=pos;alto_previo=weapon.get("arcade_eye",1.48)+rise
			for lista in [sim.enemies,sim.bolts,sim.arcade.cohetes.bolas,sim.arcade.acciones.granadas,sim.arcade.bendiciones.balas.animas]+([sim.arcade.carreta.bolas] if sim.arcade.carreta else []):Suave.recordar(lista)
		var checkpoint_antes:int=sim.arcade.superadas if arcade_mode else 0
		sim.step(inputs,dt)
		if arcade_mode:
			if checkpoint_arcade and sim.arcade.superadas>checkpoint_antes and checkpoint_arcade.guardar(sim):
				sim.arcade.anuncio+=" · GUARDADO" if checkpoint_arcade.persistido else " · PUNTO EN MEMORIA"
			# Una reliquia cogida entre oleadas entra en el punto de control.
			if sim.arcade.bendiciones.cambio:
				sim.arcade.bendiciones.cambio=false
				if checkpoint_arcade:checkpoint_arcade.guardar(sim)
			if sim.arcade.superadas>checkpoint_antes and sim.arcade.bendiciones.activa:taberna.cobrar(sim.arcade.zonas.creditos)
			if sim.arcade.bendiciones.activa:abrir_mejoras(sim.arcade.superadas>checkpoint_antes)
			actualizar_puerta_arcade()
		if portada and not previewing():portada.archivo.registrar(sim)
		if net and arcade_mode:
			coop.aguardar(self,dt);coop.tras_paso(self,dt);coop.anunciar(self,dt)
		for entry in inputs.values():entry.reload=false
		if net and not arcade_mode and (sim.tick%3==0 or sim.finished):
			if not multiplayer.get_peers().is_empty():snapshot.rpc(Packet.write(sim))
		reflect()
		# La toma nace en el mismo tick del golpe, incluso si el render tarda;
		# así WASD/stick sostenido no consume el remate antes de verlo.
		if arcade_mode and sim.players.has(1) and remate_tercera.nuevo_evento(sim.players[1]):update_view()
	if sync_test and sim.players.size()>= (4 if "--four" in OS.get_cmdline_user_args() else 2):
		var id=sim.players.keys().filter(func(k):return k!=1)[0]
		if sim.players.values().all(func(p):return p.shots>0 and (sync_weapon<0 or p.gun==sync_weapon)) and (snapshots>=25 or server_receives>=87*(sim.players.size()-1)):
			print("RED OK · jugadores ",sim.players.size()," · disparos ",sim.players[id].shots," · estados ",snapshots," · órdenes ",server_receives)
			sync_test=false
			get_tree().create_timer(1.2 if client else .4).timeout.connect(clean_end)

func clean_end():
	set_process(false)
	music.stop()
	if lines:lines.reset()
	set_physics_process(false)
	linked=false
	for sound in fx:sound.stop()
	brush_motor.stop()
	shaker_motor.stop()
	if siege:siege.reset()
	if net:multiplayer.multiplayer_peer.close()
	await get_tree().create_timer(.26).timeout
	get_tree().quit()

func reflect():
	if not me in sim.players:return
	var p=sim.players[me]
	if beacon:
		var m=sim.rescue
		if seen_retry!=m.retries:
			seen_retry=m.retries
			carnage.reset()
			screen_damage.clear()
			enemy_sounds.clear()
			beacon.previous=sim.bells
			beacon.escape_time.fill(0.)
			beacon.shot_time.fill(1.5 if m.launched==15 else 0.)
			next_gun=p.gun
			arsenal=p.owned
			local_stats=[p.shots,p.collect,p.leaps,p.kills]
			seen_secrets=m.secrets
			clear_input()
			yaw=p.dir.x if previewing() or m.stage()!=Mission.Stage.RESCUE else facing
			pitch=p.dir.y
			in_reveal=false
			say("CONTROL  ·  "+Mission.STAGES[m.stage()],1.8)
		var current_stage=m.stage()
		if seen_stage!=current_stage:
			seen_stage=current_stage
			if seen_stage!=Mission.Stage.SHELTER:say("PUNTO DE CONTROL  ·  "+Mission.STAGES[seen_stage],2.)
	pos=p.p
	speed=p.v
	killed=p.kills
	var lost_health=maxi(0,hp-p.hp)
	var lost_armour=maxi(0,armour-p.armour)
	if arcade_mode:
		var activo=state=="play" and not automatic and not screenshots and not map
		var evento=haptica_arcade.observar(p,local_stats,lost_health+lost_armour>0 and p.hurt>.035,activo)
		if evento>0:haptica_arcade.emitir(evento,p.gun,Time.get_ticks_msec()/1000. if perfil_deck else clock)

	if hp<=0 and p.hp>0:screen_damage.clear()
	if state=="play" and p.hurt>.035 and (lost_health+lost_armour>0 or p.hurt>hurt+.07):
		# A snapshot may arrive after the peak or with a simultaneous pickup.
		if lost_health+lost_armour==0:lost_health=5
		damage_feedback(lost_health,lost_armour,p.angle,p.shocked)
	armour=p.armour
	hp=p.hp
	if arcade_mode and gun==Arms.SHAKER and p.gun!=Arms.SHAKER:next_gun=p.gun
	if arcade_mode and p.has("arcade_relevo"):next_gun=p.arcade_relevo;p.erase("arcade_relevo")
	gun=p.gun
	shells=p.ammo
	if shells<=0 and gun==Arms.SIDEARM and next_gun==Arms.SHOTGUN:next_gun=Arms.SIDEARM
	flash=p.shot
	marker=p.hit
	cooldown=p.cool
	weapon=p
	var spare_gained=mechanism()
	hurt=p.hurt
	elapsed=sim.timer
	steps=p.step
	if local_stats[0]<p.shots:
		if arcade_mode and gun>=Arms.COUNT and voices.has("extra_"+str(gun)):audio("extra_"+str(gun),-4.)
		elif arcade_mode and gun==Arms.RIFLE and voices.has("fusil_arcade"):audio("fusil_arcade",-4.)
		elif arcade_mode and gun==Arms.SHAKER and voices.has("hacha_arcade"):audio("hacha_arcade",-5.)
		elif Arms.firearm(gun):audio("bomba" if gun in [Arms.SHOTGUN,Arms.RIFLE] else "pistola",-3.,1.22 if gun==Arms.RIFLE else 1.)
	if local_stats[1]<p.collect:
		audio("recoge",-5.,.85)
		say("CABEZAL DE REPUESTO +1" if spare_gained else p.msg)
	if arcade_mode:
		var gained=p.owned & ~arsenal
		arsenal=p.owned
		for i in Arms.ARCADE_ACTIVAS:
			if gained&(1<<i) and not Arms.berserk_activo(p):next_gun=i
	elif story_view:arsenal=p.owned
	if (beacon or pvp) and arsenal!=p.owned:
		if pvp and p.owned==1:next_gun=0
		var gained=p.owned & ~arsenal
		arsenal=p.owned
		for i in Arms.COUNT:
			if gained&(1<<i):
				next_gun=i
				say(Arms.NAMES[i]+" CONSEGUIDA")
	if local_stats[2]<p.leaps:audio("salto")
	if not story_view and not arcade_mode and local_stats[3]<p.kills:
		audio("grito",-15.,.72)
		if lines and not story_view and state=="play" and not tour and not muted and not map:lines.combat()
	local_stats=[p.shots,p.collect,p.leaps,p.kills]
	if beacon and seen_secrets!=sim.rescue.secrets:
		if sim.rescue.secrets & ~seen_secrets:say("SECRETO DESCUBIERTO",1.6)
		seen_secrets=sim.rescue.secrets
	if beacon and bell_mask!=sim.bells:
		var gained=sim.bells & ~bell_mask
		for i in 5:
			if gained&(1<<i):
				say("RESCATE  ·  +"+Mission.REWARDS[i]+" PARA EL EQUIPO",2.)
				audio("recoge",-6.,1.2)
	elif not beacon and lines and sim.bells==7 and bell_mask!=7 and state=="play" and not tour and not muted and not map:lines.objective()
	if beacon and sim.rescue.chapter:
		if last_chapter!=sim.rescue.chapter:
			last_chapter=sim.rescue.chapter
			if not sim.rescue.resumed:say("SERPIENTE ABATIDA · BAJA AL REFUGIO",3.)
		if pos.y< -3. and not shelter_saved and not previewing():
			shelter_saved=true
			var save=FileAccess.open("user://refugio.save",FileAccess.WRITE)
			if save:save.store_line("1")
			say("REFUGIO · ZONA SEGURA",2.)
	bell_mask=sim.bells
	stage=Mission.count(bell_mask)
	foes=[] if sim.visita_iglesia else sim.enemies
	for i in crystals.size():
		crystals[i].visible=sim.duel.cooldown[i]<=0. if pvp else not arcade_mode and not sim.empty_city and not beacon and not tour and ((not bool(bell_mask&(1<<i))) if i<3 else stage==3)
	for i in crates.size():
		# La ciudad deja cajas en la calle; los demás mapas no.
		if i>=sim.items.size():crates[i].visible=false;continue
		crates[i].visible=not (arcade_mode and sim.items[i].kind==1) and not (story_view and sim.items[i].kind in [0,1]) and not tour and not (sim.empty_city and sim.items[i].kind==2) and sim.items[i].wait<=0
		if not district:crates[i].position=sim.items[i].p+Vector3.UP*.38
	for j in orbs.size():
		orbs[j].visible=not sim.visita_iglesia and j<sim.bolts.size()
		if orbs[j].visible:Clan.animate(orbs[j],sim.bolts[j],camera,clock)
	if net:
		for id in avatars:avatars[id].visible=false
		for id in sim.players:
			if id==me:continue
			if not avatars.has(id):
				var actor=Node3D.new()
				add_child(actor)
				var slot=0 if id==1 else sim.players.keys().find(id)
				actor.add_child(preload("res://noche/equipo.gd").new(slot))
				avatar_brush(actor)
				avatar_shaker(actor)
				avatars[id]=actor
			avatars[id].visible=(sim.players[id].hp>0 or arcade_mode) and pos.distance_squared_to(sim.players[id].p)>(.04 if pvp else 1.21)
			avatars[id].position=sim.players[id].p
			avatars[id].rotation.y=-sim.players[id].dir.x
			var other=sim.players[id]
			var cutting_tool=other.gun==Arms.BRUSH
			avatars[id].get_node("Superviviente").pose(other,pos,yaw,not Arms.firearm(other.gun))
			if arcade_mode:
				# Tendido hasta que alguien lo levante.
				var cuerpo_=avatars[id].get_node("Superviviente");var tendido:bool=other.hp<=0
				cuerpo_.rotation.z=PI*.5 if tendido else 0.
				if tendido:cuerpo_.position.y=.42
			var brush=avatars[id].get_node("Desbrozadora")
			brush.visible=cutting_tool
			if cutting_tool:
				var hilo=brush.get_node("Hilo")
				hilo.visible=other.brush_left>0
				brush.get_node("Cabezal").visible=hilo.visible
				hilo.mesh.material.albedo_color=Color("c61e2a") if other.brush_blood else Color("ccc0aa")
			var shaker=avatars[id].get_node("Vareador")
			shaker.visible=other.gun==Arms.SHAKER
			if shaker.visible:animate_avatar_shaker(shaker,other)
	if state=="won" and client and not sim.finished:
		seen_secrets=0
		last_chapter=0
		next_gun=0 if beacon or pvp or sin_npc else Arms.SHOTGUN
		yaw=facing
		pitch=0.
		begin()
	if state=="play":
		if (hp<=0 and not net) or (net and arcade_mode and sim.arcade.derrota):
			if arcade_mode and not net and arcade_hud and not sim.finished and not Mapas.de_prueba(mapa):arcade_hud.guardar(sim.arcade.puntuacion,sim.arcade.ronda,sim.arcade.mejor_combo)
			if arcade_mode and not net and sim.arcade.bendiciones.activa:
				taberna.cobrar(sim.arcade.zonas.creditos)
				# Morir acaba la partida. Las empezadas antes de las cartas conservan su punto.
				if checkpoint_arcade and not sim.arcade.bendiciones.antigua:checkpoint_arcade.borrar()
			stop("dead")
		if sim.finished:
			if arcade_mode and sim.arcade.victoria:mapas.completar(mapa)
			if arcade_mode and checkpoint_arcade and sim.arcade.victoria:checkpoint_arcade.borrar()
			if arcade_mode and not net and arcade_hud and not Mapas.de_prueba(mapa):arcade_hud.guardar(sim.arcade.puntuacion,sim.arcade.ronda,sim.arcade.mejor_combo,maxi(1,roundi(sim.timer*1000.)) if sim.arcade.victoria and sim.arcade.superadas>=sim.arcade.FINAL_OLA else 0)
			if arcade_mode and not net and sim.arcade.bendiciones.activa:taberna.cobrar(sim.arcade.zonas.creditos)
			ending_at=clock
			stop("won")

func avatar_brush(actor):
	var tool=Node3D.new()
	tool.name="Desbrozadora"
	actor.add_child(tool)
	part(tool,Vector3(.08,.99,-.67),Vector3(.068,.068,1.50),"909198")
	part(tool,Vector3(.08,1.05,-.38),Vector3(.78,.075,.09),"8d8e96")
	for x in [-.29,.45]:
		part(tool,Vector3(x,1.14,-.38),Vector3(.085,.20,.09),"25212a")
	part(tool,Vector3(.24,.89,.14),Vector3(.39,.30,.31),"2a2730")
	part(tool,Vector3(.08,.98,-1.37),Vector3(.46,.13,.32),"2b2630")
	part(tool,Vector3(.08,.90,-1.46),Vector3(.24,.10,.23),"302e34").name="Cabezal"
	part(tool,Vector3(.08,.91,-1.46),Vector3(.56,.035,.040),"ccc0aa").name="Hilo"
	tool.visible=false

func avatar_shaker(actor):
	var tool=Node3D.new()
	tool.name="Vareador"
	actor.add_child(tool)
	tool.position=Vector3(.16,1.12,-.20)
	part(tool,Vector3(0,0,-.77),Vector3(.060,.060,1.82),"36353e")
	part(tool,Vector3(0,-.04,.04),Vector3(.14,.16,.28),"26252e")
	part(tool,Vector3(0,.038,-.32),Vector3(.064,.021,.22),"4fa8d1")
	part(tool,Vector3(0,0,-1.68),Vector3(.24,.17,.26),"282833")
	for i in 2:
		var side_=-1. if i==0 else 1.
		var comb=Node3D.new()
		comb.name="Peine"+str(i)
		comb.position=Vector3(.10*side_,0,-1.8)
		tool.add_child(comb)
		part(comb,Vector3(.13*side_,0,0),Vector3(.30,.065,.08),"303039")
		for rod_index in 4:
			var rod=part(comb,Vector3((.045+rod_index*.075)*side_,.01,-.32),Vector3(.027,.027,.69),"77747b")
			rod.name="Varilla"+str(rod_index)
			rod.rotation.y=side_*(.025+.035*rod_index)
	tool.visible=false

func animate_avatar_shaker(tool,p):
	var swing=.22*sin(clock*48.) if Arms.shaking(p) else 0.
	var tint=Color("9b2634") if p.shaker_blood else Color("77747b")
	for i in 2:
		var comb=tool.get_node("Peine"+str(i))
		comb.rotation.y=swing*(-1. if i==0 else 1.)
		for rod in 4:
			comb.get_node("Varilla"+str(rod)).mesh.material.albedo_color=tint

func _process(dt):
	if carga and carga.bloquea:return
	if perfil_deck and deck:deck.vibracion.avanzar(self)
	if remate_congelado():
		# Tanto FPP (web/móvil/jefes) como cámara externa tienen reloj visual propio.
		# El resto de la simulación y el reloj de partida permanecen congelados.
		var p:Dictionary=sim.players[1]
		var victima_id=int(p.get("arcade_remate_evento",{}).get("id",-1))
		# Al conectar el golpe, la toma se clava un instante.
		var visual_dt=ejecucion.compas(clampf(dt,0.,.10))
		if remate_tercera.activo():remate_tercera.avanzar_visual(self,visual_dt)
		else:
			p.arcade_remate_fx=maxf(0.,float(p.arcade_remate_fx)-visual_dt)
			fit_window()
		ejecucion.avanzar(self,visual_dt)
		if sim and sim.arcade and victima_id>=0:
			sim.arcade.demonios.avanzar_muertes(visual_dt,camera.global_position,clock,sim.level,victima_id)
			if carnage.has_method("avanzar_remate"):carnage.call("avanzar_remate",visual_dt,self)
		hud.queue_redraw()
		return
	if qa_local:qa_local.muestrear(state=="play",Time.get_ticks_usec())
	if grafica and (grafica.pc or is_instance_valid(rueda_deck)):grafica.actualizar(self)
	if terror_psicologico:terror_psicologico.avanzar(self,dt)
	if voces_arcade:voces_arcade.avanzar(self,dt)
	if story_view:story_view.voces.avanzar(self,dt)
	if portada and portada.visible:
		portada.tick(dt)
		return
	if cajas:
		cajas.update(self,dt)
		if cajas.showing>=0:
			hud.queue_redraw()
			return
	fit_window()
	if inventory:inventory.sync()
	if screenshots:return
	clock+=dt
	medir_tramo()
	if beacon:beacon.local_id=me
	if beacon:beacon.update(sim,clock,state=="play" and not map,minf(dt,.1))
	if siege and not story_view and not iglesia_arcade:siege.advance(minf(dt,.1),camera.global_position,yaw,pos.y>=0. and state=="play" and not map)
	if lines and not story_view and not arcade_mode:lines.advance(dt,state=="play" and not tour and not muted and not map and hp>0)
	screen_damage.advance(dt)
	msg_time=maxf(0,msg_time-dt)
	if not automatic and cerca_san_miguel() and msg_time<.25:say("SAN MIGUEL · E / Y PARA ENTRAR",1.2)
	if state=="title":
		yaw=facing+.08*sin(clock*.45)
		pitch=.01
	if not district:
		for box in crates:box.rotation.y=clock*1.72
		for root in crystals:
			root.get_child(3).position.y=1.34+.1*sin(clock*3)
			root.get_child(3).rotation.z=sin(clock*2)*.14
	for j in mini(orbs.size(),sim.bolts.size()):
		Clan.animate(orbs[j],sim.bolts[j],camera,clock)
		if arcade_mode:orbs[j].position+=Suave.punto(sim.bolts[j])-sim.bolts[j].p
	if state=="play":
		if district and not tour and not sin_npc:crowd.advance(sim,camera,minf(dt,.075))
		time_since_cry+=dt
		if not arcade_mode and not story_view and not sim.isolated and time_since_cry>4.:
			for e in foes:
				if e.awake and e.p.distance_to(pos)<10:
					audio("grito",-12.,Clan.VOICE[e.k])
					time_since_cry=0
					break
	var fiesta=story_view and sim.rescue.fiesta_activa()
	if arcade_mode and sim.players.has(1) and not sim.visita_iglesia:
		# Precarga acotada sólo durante portada, pausa entre oleadas o con margen de FPS.
		var d_pre=sim.arcade
		if state=="title" or (state=="play" and d_pre.pausa>0.):d_pre.demonios.precargar_paso(maxi(2,d_pre.ronda+2),2)
		elif state=="play" and Engine.get_frames_per_second()>=60:d_pre.demonios.precargar_paso(d_pre.ronda+1,1)
		# Informe local limitado: el navegador conserva la última fotografía del
		# estado por si recarga inesperadamente. No se envía al servidor.
		if OS.has_feature("web") and state=="play":
			diagnostico_arcade_tiempo+=dt
			if diagnostico_arcade_tiempo>=10.:
				diagnostico_arcade_tiempo=0.
				if diagnostico_arcade_web==null:diagnostico_arcade_web=JavaScriptBridge.get_interface("arcadeRuntimeDiagnostic")
				if diagnostico_arcade_web!=null:
					var d=sim.arcade
					diagnostico_arcade_web.update(JSON.stringify({"wave":d.ronda,"alive":d.vivos(sim),"pending":d.pendientes,"entities":sim.enemies.size(),"seconds":int(sim.timer),"fps":Engine.get_frames_per_second(),"textureMB":RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED)/1048576.,"memoryMB":OS.get_static_memory_usage()/1048576.}))
		if state=="play":ejecucion.avanzar(self,minf(dt,.1))
		if state=="title" and menu_arcade.vista=="coop" and not net:coop.escuchar(dt);hud.queue_redraw()
		if net:
			# Ya ha elegido alguien: fuera cartas, o a por la siguiente mano.
			if state=="pause" and menu_arcade.vista=="mejora":
				var mano_=sim.arcade.bendiciones.oferta
				if mano_.is_empty():menu_arcade.reiniciar(self);clear_input();begin()
				elif mano_!=cartas_vistas:cartas_vistas=mano_.duplicate();menu_arcade.abrir_mejora(self,true)
		if state=="play" and not map and not automatic and not screenshots and (hp>0 or net) and not sim.finished and sim.arcade.bendiciones.mejora.lista(sim.arcade.bendiciones):abrir_mejora()
		sim.arcade.demonios.avanzar_muertes(dt,pos,clock,sim.level)
		sim.arcade.resaca.render(sim.players[1])
		sim.arcade.pentagramas.render()
		sim.arcade.cohetes.render()
		sim.arcade.bendiciones.balas.render();sim.arcade.leyendas.render(self,dt);sim.arcade.infierno.render();sim.arcade.grietas.render();sim.arcade.caldera.render(sim)
		if sim.arcade.carreta:sim.arcade.carreta.render(self)
		sim.arcade.botin.render()
		sim.arcade.pickups.desde_arriba=conduciendo()
		sim.arcade.pickups.render();sim.arcade.cofres.render();sim.arcade.lanzallamas.render();sim.arcade.bomba.render(sim.arcade)
		if sim.arcade.acciones.raiz:sim.arcade.acciones.render(sim.players[1])
	if musica_arcade:musica_arcade.avanzar(self,dt)
	else:update_music(dt,fiesta,story_view and sim.rescue.reading)
	update_tool_motors(dt)
	if arcade_mode:
		for de in [sim.arcade.bomba,sim.arcade.presentacion,sim.arcade.infierno,sim.arcade.grietas,sim.arcade.caldera]+([sim.arcade.carreta] if sim.arcade.carreta else []):
			for s in de.sonidos:audio(s[0],s[1],s[2])
			if net and not client:coop.oidos.append_array(de.sonidos)
			de.sonidos.clear()
	if arcade_mode and sim.arcade.lanzallamas.chorro:
		soplido_llamas-=dt
		if soplido_llamas<=0.:soplido_llamas=.24;audio("siseo",-7.,.55)
	update_view()
	if grafica:grafica.luces.avanzar(self,dt)
	if arcade_mode and state=="play":luz_arma.avanzar(self,dt)
	if story_view:
		story_view.advance(self,minf(dt,.08))
		if sim.rescue.reading or sim.rescue.act not in [2,3,4]:return
	if ghosts and state=="play" and not map and hp>0 and not waiting:
		ghosts.advance(minf(dt,.08),camera,sim)

func objective():
	if beacon:
		var m=sim.rescue
		if m.held>=Mission.HOLD:
			if m.chapter and sobre_suelo_calle():
				if district.Roof.on_deck(pos):return district.Roof.PLATFORM
				return district.Roof.BASE
			if not m.chapter and not m.peak:
				if not district.Roof.on_deck(pos):
					if pos.y>=district.Roof.HEIGHT-.01:return district.Roof.TOP
					return district.Roof.BASE-district.Roof.FRAME.basis.x if sobre_suelo_calle() or pos.distance_to(district.Roof.BASE)<1. else district.Roof.BASE
				for e in sim.enemies:
					if e.life>0:return e.p
				return district.Roof.PAD
		if m.chapter:return Mission.EXIT if pos.y<0. or pos.distance_to(Mission.STAIRS)<1. else Mission.STAIRS
		if m.peak:return Mission.Pose.head(m,Mission.Pose.age(m)).origin
		if m.launched==15:return Mission.ZONE
		var goal=Mission.ZONE
		var distance=INF
		for i in (5 if stage<5 else 4):
			var mask=bell_mask if stage<5 else (m.found if m.found<15 else m.launched)
			if mask&(1<<i):continue
			var target=m.civilians[i] if stage<5 else (m.hidden[i] if m.found<15 else Mission.ZONE+Mission.PADS[i])
			if target.distance_to(pos)<distance:
				goal=target
				distance=target.distance_to(pos)
		return goal
	var best=INF
	var q=sim.level.EXIT
	for i in 3:
		var bell=sim.level.GOALS[i]
		if not bell_mask&(1<<i) and pos.distance_to(bell)<best:
			best=pos.distance_to(bell)
			q=bell
	return q

# Distinguir altura del andamio de la cota ordinaria de una acera.
func sobre_suelo_calle()->bool:
	return pos.y>(district.aceras.altura(pos) if district else 0.)+.1

# Cuánto ha avanzado la pantalla desde el último paso de la simulación.
func medir_tramo():
	Suave.tramo=clampf(Engine.get_physics_interpolation_fraction(),0.,1.) if arcade_mode and state=="play" and not map and pos_previa.is_finite() and not remate_congelado() else 1.

func update_view():
	if in_reveal and sim.rescue.entrance<=0.:
		var aim=Mission.Pose.look_from(sim.rescue,pos+Vector3.UP*1.48)
		yaw=aim.x
		pitch=aim.y
		in_reveal=false
	if arcade_mode and clasico_arcade.activo and state=="play":pitch=0.
	medir_tramo()
	super.update_view()
	if arcade_mode and clasico_arcade.activo and state=="play":camera.rotation.x=0.
	if Suave.tramo<1.:
		camera.position+=Suave.entre(pos_previa,pos)-pos
		camera.position.y+=(alto_previo-weapon.get("arcade_eye",1.48)-rise)*(1.-Suave.tramo)
	if arcade_mode and sim.arcade.carreta:sim.arcade.carreta.mando.camara(self)
	if arcade_mode:remate_tercera.actualizar(self);ejecucion.camara(self);sim.arcade.bomba.camara(self);sim.arcade.presentacion.camara(self)
	if not (beacon or story_view) or not sim.rescue or state!="play" or sim.rescue.entrance<=0.:return
	in_reveal=true
	for pair in sprites:
		for node in pair:node.visible=false
	for id in avatars:avatars[id].visible=false
	var t=Mission.INTRO-sim.rescue.entrance
	var shake=.24*sin(t*76.)*maxf(0.,1.-minf(absf(t-2.65),absf(t-Mission.CRASH))*2.)
	camera.fov=83. if hud.size.y>hud.size.x else 60.
	if t<1.6:
		camera.position=district.Roof.PAD+Vector3.UP*2.
		camera.look_at(Mission.PIT+Vector3.UP*2. if story_view else beacon.chopper.position.lerp(Mission.PIT+Vector3.UP*14.,.22),Vector3.UP)
	elif t>5.52:
		camera.position=district.Roof.PAD+Vector3.UP*(1.55+shake)
		camera.look_at(Mission.Pose.head(sim.rescue,3.).origin-Vector3.UP*1.35,Vector3.UP)
	else:
		camera.position=Vector3(-33.+t*.64,6.+shake,80.+t*.42)
		camera.look_at(Vector3(-38.,12.6-smoothstep(4.25,5.2,t)*1.3,108.),Vector3.UP)

func debrief():
	var m=sim.rescue
	var t=clock-ending_at
	var w=hud.size.x
	var h=hud.size.y
	bar(0,0,w,h,Color(0,0,0,smoothstep(0.,1.35,t)))
	if t<1.6:return
	var x=w*.5
	var scale_=minf(w/370.,h/326.)
	var top=h*.5-151.*scale_
	var left=x-164.*scale_
	var red=Color("da4832")
	for i in 64:
		bar(0,i*h/64.,w,h/64.+1,Color("3b1012").lerp(Color("080609"),i/63.))
	for i in range(0,int(h),4):bar(0,i,w,1,Color(0,0,0,.18))
	for y in [0,255]:
		bar(left,top+y*scale_,328*scale_,3*scale_,red)
		bar(left,top+(y+4)*scale_,328*scale_,1,GOLD)
	txt("ANDÚJAR   /   REFUGIO" if m.resumed else "ANDÚJAR   /   ÚLTIMO VUELO",x,top+26*scale_,int(12*scale_),GOLD)
	txt("NIVEL COMPLETADO",x,top+58*scale_,int(26*scale_),IVORY)
	var rows=[["BAJAS",m.kills,m.total],["CIVILES",Mission.count(sim.bells),5],["SECRETOS",Mission.count(m.secrets),3]]
	if m.resumed:rows=[["SECRETOS",Mission.count(m.secrets),1],["MÁUSER",int(bool(sim.players[me].owned&Mission.RIFLE_BIT)),1]]
	for i in rows.size():
		var row=rows[i]
		var y=top+(94+41*i+(20 if m.resumed else 0))*scale_
		var value=roundi(row[1]*smoothstep(1.7+i*.45,2.7+i*.45,t))
		txt(row[0],x-101*scale_,y,int(16*scale_),IVORY)
		txt("%d / %d"%[value,row[2]],x+105*scale_,y,int(17*scale_),GOLD)
		bar(left,y+7*scale_,328*scale_,4*scale_,Color("48292b"))
		bar(left,y+7*scale_,328*scale_*value/maxi(1,row[2]),4*scale_,red)
	var seconds=int(m.elapsed)
	txt(("TIEMPO EN REFUGIO" if m.resumed else "TIEMPO")+"   %02d:%02d"%[floori(seconds/60.),seconds%60],x,top+232*scale_,int(18*scale_),GOLD)
	if t>4.:txt("ESPERANDO AL ANFITRIÓN" if client else "TOCA O PULSA INTRO PARA REPETIR",x,top+289*scale_,int(13*scale_),IVORY)

func standings(final):
	var w=hud.size.x
	var h=hud.size.y
	var ids=sim.duel.order(sim.players)
	var sc=minf(w/350.,h/312.)
	var cx=w*.5
	var y=h*.5-140*sc
	bar(0,0,w,h,Color("090d17f1"))
	txt("LAS TRES CAMPANAS",cx,y+24*sc,int(17*sc),GOLD)
	var tied=ids.size()>1 and sim.players[ids[0]].kills==sim.players[ids[1]].kills and sim.duel.deaths[ids[0]]==sim.duel.deaths[ids[1]]
	var title="EMPATE" if tied else ("VICTORIA" if ids[0]==me else "DERROTA")
	txt(title if final else "DEATHMATCH",cx,y+57*sc,int(27*sc),IVORY)
	for i in 3:txt(["JUGADOR","BAJAS","MUERTES"][i],cx+[-65,52,115][i]*sc,y+88*sc,int(12*sc),GOLD)
	for i in ids.size():
		var id=ids[i]
		var alias="JUGADOR "+str(sim.players.keys().find(id)+1)
		var baseline=y+(115+i*31)*sc
		bar(cx-155*sc,baseline-19*sc,310*sc,26*sc,Color("604029") if id==me else Color("1f3240"))
		for j in 3:txt([alias.left(14),str(sim.players[id].kills),str(sim.duel.deaths[id])][j],cx+[-65,52,115][j]*sc,baseline,int(14*sc),IVORY)
	var prompt="10 BAJAS  ·  8 MINUTOS"
	if final:prompt="ESPERANDO AL ANFITRIÓN" if client else ("TOCA O PULSA INTRO PARA REPETIR" if clock-ending_at>4 else "FIN DE PARTIDA")
	txt(prompt,cx,y+260*sc,int(13*sc),GOLD)

func paint():
	if arcade_mode and arcade_hud:
		if vista_suave:
			vista_suave_medidas=Vector3.ZERO
			if state!="play" or (arcade_mode and sim.arcade.toma()):vista_suave.hide()
		arcade_hud.dibujar(self)
		if qa_local:qa_local.dibujar(self)
		return
	if portada and portada.visible:return
	if cajas and cajas.showing>=0:
		cajas.paint(self)
		return
	if developer and developer.opened:
		developer.draw(self)
		return
	if pvp and (state=="won" or (map and state=="play")):
		standings(state=="won")
		return
	if story_view and state in ["dead","won"]:
		story_view.ending(self)
		return
	if beacon and state=="won":
		debrief()
		return
	if (beacon or story_view) and sim.rescue and sim.rescue.entrance>0. and state=="play":
		var t=Mission.INTRO-sim.rescue.entrance
		var w=hud.size.x
		var h=hud.size.y
		var band=clampf(h*.105,28.,68.)
		bar(0,0,w,band,INK)
		bar(0,h-band,w,band,INK)
		txt("AZOTEA DEL AYUNTAMIENTO" if t<1.6 else "PLAZA DE ESPAÑA",w*.5,band*.5+5,14,GOLD)
		if t<1.6:
			txt("SEÑAL RECIBIDA" if story_view else "HELICÓPTERO EN APROXIMACIÓN",w*.5,h-band*.5+6,15,IVORY)
		else:
			var size_=clampi(int(w/15.),14,34)
			txt("◆   B O S S   ◆",w*.5,h-band-9,16,GOLD)
			txt("LA SERPIENTE DEL ALJIBE",w*.5,h-band*.5+size_*.34,size_,Color("ffad70"))
			bar(w*.5-minf(w*.38,250.),h-band,minf(w*.76,500.)*smoothstep(1.6,2.55,t),3,RED)
		return
	if inventory and state=="play":
		if map:
			bar(0,0,hud.size.x,hud.size.y,Color("05091066") if inventory.phone else Color("07090bed"))
		else:
			var armed=not story_view or (arsenal!=0 and not sim.rescue.puzzle)
			if armed:draw_gun(hud.size.x,hud.size.y,hud.size.y)
			screen_damage.veil(hud,hud.size,hp,clock)
			if armed and not (story_view and (sim.rescue.reading or sim.rescue.puzzle)):
				draw_reticle()
			if touch and not (story_view and sim.rescue.reading):inventory.draw_touch()
			if story_view:
				story_view.paint(self)
				cajas.paint(self)
		return
	super.paint()
	if developer and not portada and state in ["pause","title"]:developer.draw_shortcut(self)

func boss_meter(cx,vertical):
	var m=sim.rescue
	var fraction=clampf(m.boss.life/m.peak,0.,1.)
	var width=minf(440.,maxf(168.,hud.size.x-232.))
	var left=cx-width*.5
	var top=41. if vertical else 9.
	bar(left-6,top-5,width+12,45,Color("160e19e6"))
	txt("BOSS  ·  LA SERPIENTE DEL ALJIBE",cx,top+14,clampi(int(width/20),10,16),Color("ffdb9b"))
	bar(left,top+21,width,13,Color("cd8852"))
	bar(left+1,top+22,width-2,11,Color("3a1421"))
	bar(left+1,top+22,(width-2)*fraction,11,Color("cf2638"))
	bar(left+1,top+22,(width-2)*fraction,3,Color("ff7743"))
	for i in range(1,10):bar(left+width*i*.1,top+22,1,11,Color("390c1a"))
	txt("%d / %d"%[ceili(m.boss.life),m.peak],cx,top+32,12)
	var direction=Mission.Pose.head(m,Mission.Pose.age(m)).origin-pos
	var angle=angle_difference(yaw,atan2(direction.x,-direction.z))
	var hint="◀" if angle<0 else "▶"
	if absf(angle)>.64:txt(hint,cx+signf(angle)*(width*.5+14.),top+30,17,GOLD)
	if hp<=0:txt("REAPARECIENDO",cx,top+59,15,IVORY)
	elif m.warning>0. and pos.distance_to(m.venom)<2.7:txt("¡VENENO!  ·  ESQUIVA",cx,top+59,15,Color("caff45"))

func compass(cx,vertical):
	if pvp:
		var rest=ceili(sim.duel.remaining)
		var best=sim.players[sim.duel.order(sim.players)[0]].kills
		bar(cx-110,5,220,58,Color("101c29de"))
		txt("DEATHMATCH   %02d:%02d"%[rest/60,rest%60],cx,26,15,GOLD)
		txt("TÚ  %d    ·    LÍDER  %d / 10"%[killed,best],cx,49,14,IVORY)
		if hp<=0:txt("REAPARECES EN %d"%ceili(weapon.respawn),cx,86,16,RED)
		elif msg_time>0:txt(notice,cx,85,13,GOLD)
		return
	if beacon and sim.rescue.peak and not sim.rescue.chapter:
		boss_meter(cx,vertical)
		return
	var delta=objective()-pos
	var angle=angle_difference(yaw,atan2(delta.x,-delta.z))
	var bearing=Vector2.UP.rotated(angle)
	var guide=Vector2(cx,47)
	txt("REFUGIO · ZONA SEGURA" if pos.y<0. else sim.level.district(pos),cx,24,16)
	if tour or sim.empty_city:
		txt("VISITA LIBRE",cx,48,13,GOLD)
		return
	hud.draw_circle(guide,15,Color(.03,.02,.06,.75))
	hud.draw_colored_polygon(PackedVector2Array([guide+bearing*12,guide-bearing*7+bearing.orthogonal()*6,guide-bearing*7-bearing.orthogonal()*6]),GOLD)
	txt("%d m"%ceili(delta.length()),cx+53,53,14,GOLD)
	for k in (0 if beacon else 3):
		var anchor=Vector2(cx-82+k*23,47)
		diamond(anchor,10,INK)
		diamond(anchor,8,Color(COLORS[k]))
		if not bell_mask&(1<<k):diamond(anchor,5,INK)
	if hp<=0 and net:txt("REAPARECIENDO",cx,88,18,RED)
	elif beacon:
		var mission=sim.rescue
		var text="RESCATA CIVILES  ·  %d/5"%stage
		var progress=0.
		if stage==5:
			text="BUSCA BENGALAS  ·  %d/4"%Mission.count(mission.found)
			if mission.found==15:text="PISA LOS LANZADORES  ·  %d/4"%Mission.count(mission.launched)
			if mission.held>=Mission.HOLD:
				text="BUSCA LA ESCALERA LATERAL"
				if pos.distance_to(district.Roof.BASE)<2. or sobre_suelo_calle():text="AVANZA PARA SUBIR"
				if pos.y>=district.Roof.HEIGHT-.01:text="ENTRA EN LA AZOTEA"
				if district.Roof.on_deck(pos):
					var left=sim.enemies.filter(func(e):return e.life>0).size()
					text="ELIMINA A LOS POLICÍAS  ·  %d/2"%(2-left) if left else "VE AL HELIPUERTO"
					if mission.waiting>0.:
						text="ESPERA AL HELICÓPTERO"
						progress=mission.waiting/Mission.WAIT
			elif mission.launched==15:
				progress=mission.held/Mission.HOLD
				var left=ceili(Mission.HOLD-mission.held)
				text=("DEFIENDE LA PLAZA" if mission.defending else "VUELVE AL CÍRCULO")+"  ·  %d:%02d"%[left/60,left%60]
		if mission.chapter:
			progress=0.
			text="BAJA POR LA ESCALERA LATERAL" if sobre_suelo_calle() else "BAJA AL REFUGIO"
			if pos.y<0.:text="AVANZA HASTA EL FONDO"
		if msg_time>0 and (mission.wave==0 or mission.chapter or notice.contains("CONTROL")):text=notice
		for i in 5:
			if not (bell_mask&(1<<i)) and pos.distance_to(mission.civilians[i])<2.7:
				text="CUBRE AL CIVIL  ·  "+Mission.REWARDS[i]
				progress=mission.aid[i]/Mission.AID
		if mission.beside_car(pos) and not (arsenal&Mission.SHOTGUN_BIT):
			text="FORZAR CERRADURA  ·  %d s"%ceili(Mission.LOCK_SECONDS-mission.lock_time)
			progress=mission.lock_time/Mission.LOCK_SECONDS
		elif mission.alarm>Mission.SIREN.get_length()-2.5:
			text="¡ALARMA!  ·  VIENEN ZOMBIS"
			progress=0.
		txt(text,cx,79,13 if vertical else 15,CYAN)
		if progress>0.:
			bar(cx-84,85,168,6,INK)
			bar(cx-83,86,166*progress,4,CYAN)
	elif msg_time>0:txt(notice,cx,88,14 if vertical else 16,GOLD)
	elif stage==3:txt("ENTRA EN EL PALACIO",cx,88,16,CYAN)
	elif objective().y>pos.y+2:txt("CAMPANA ALTA   ·   SUBE POR LAS RAMPAS",cx,86,14,GOLD)
	if net:txt("COOP   %d/4"%sim.players.size(),72,86 if touch else 25,15,CYAN)

func arena_map(w,y):
	var sc=minf(w/88.,(y-68)/76.)
	var base=Vector2(w/2-40*sc,y/2-38*sc)
	bar(0,0,w,y,Color(.03,.02,.065,.94))
	if district:
		sc=minf((w-50)/district.BOUNDS.size.x,(y-70)/district.BOUNDS.size.y)
		base=Vector2(w,y)*.5-district.BOUNDS.get_center()*sc
		var transform=Transform2D(0.,base).scaled_local(Vector2.ONE*sc)
		for j in district.rings.size():
			var outline=transform*district.rings[j]
			hud.draw_colored_polygon(outline,Color("946c55") if j==0 else Color("1d1924"))
			outline.append(outline[0])
			hud.draw_polyline(outline,Color("f1c798"),1.4)
		for cut in district.cuts:hud.draw_line(transform*cut[0],transform*cut[1],RED,4.)
		for tree in district.trees:hud.draw_circle(transform*district.xy(tree[0]),sc*1.35,Color("678957"))
		for entry in [[544,621,"Ollerías"],[600,566,"Caldereros"],[477,553,"Constitución"],[578,524,"Hoyo"],[576,488,"Valenciana"],[570,442,"Truco"],[460,510,"Correos"],[469,421,"Pza. de España"],[507,449,"San Miguel"]]:
			if mapa!="plaza":continue
			var anchor=transform*district.pt(entry[0],entry[1])
			txt(entry[2],anchor.x,anchor.y,12 if sc<2.3 else 14)
	else:
		hud.draw_rect(Rect2(base,Vector2(80,76)*sc),Color("483638"))
		for b in sim.level.BOXES:hud.draw_rect(Rect2(base+Vector2(b[0],b[1])*sc,Vector2(b[2],b[3])*sc),Color("171422"))
		for r in sim.level.RAMPS+[sim.level.BRIDGE]:
			hud.draw_rect(Rect2(base+r.position*sc,r.size*sc),Color("ac7857"))
	for item in sim.items+sim.drops:
		if not tour and item.wait<=0:
			var point=base+Vector2(item.p.x,item.p.z)*sc
			if item.kind==Arms.HEAD_PICKUP:
				diamond(point,5,INK)
				diamond(point,4,HEAD_GREEN)
			else:hud.draw_circle(point,2.8,[RED,GOLD,CYAN][item.kind])
	for i in 4:
		if crystals[i].visible:
			var p=crystals[i].global_position
			diamond(base+Vector2(p.x,p.z)*sc,8,Color(COLORS[i]) if i<3 else CYAN)
	if beacon:
		for i in 5:
			if bell_mask&(1<<i):continue
			var point=base+district.xy(sim.rescue.civilians[i])*sc
			diamond(point,9,Color(COLORS[i%3]))
			txt(Mission.REWARDS[i],point.x,point.y+22,13)
		var upstairs=sim.rescue.held>=Mission.HOLD
		var exit_pos=base+district.xy(objective() if sim.rescue.chapter or upstairs else Mission.ZONE)*sc
		hud.draw_arc(exit_pos,Mission.RADIUS*sc,0,TAU,32,CYAN,2.)
		var label="AZOTEA" if upstairs else "DEFENSA"
		if sim.rescue.peak:label="SERPIENTE"
		if sim.rescue.chapter:label="SALIDA" if pos.y<0 else ("ANDAMIO" if sobre_suelo_calle() else "REFUGIO")
		txt(label,exit_pos.x,exit_pos.y-15,13,CYAN)
	for id in sim.players:
		var p=sim.players[id].p
		var pt=base+Vector2(p.x,p.z)*sc
		hud.draw_circle(pt,5,IVORY if id==me else CYAN)
		hud.draw_line(pt,pt+Vector2.UP.rotated(sim.players[id].dir.x)*17,IVORY,3)
	if beacon:txt("ÚLTIMO VUELO  ·  %d RESCATADOS"%stage,w*.5,23,16)
	else:txt(Mapas.ficha(mapa).nombre if arcade_mode else "CENTRO DE ANDÚJAR" if tour or sim.empty_city else "LAS TRES CAMPANAS    ·    %d / 3"%stage,w*.5,23,16)
	if beacon and sim.rescue.chapter:txt("GALERÍA DEL REFUGIO",w*.5,y-25,13,CYAN)
	elif beacon:txt("5 CIVILES · 4 BENGALAS · RESISTE 3 MIN",w*.5,y-25,13,CYAN)
	elif not tour and not district:txt("◆ RECAMBIO",w*.5,y-25,13,HEAD_GREEN)
	txt("CORTES EN ROJO   ·   NORTE ARRIBA" if district else "RAMPAS EN COBRE   ·   CAMPANAS EN ROMBOS",w*.5,y-9,13,GOLD)

func review():
	if district:
		state="play"
		for row in [["constitucion",512,531,-2.49,.08],["correos",497,513,-2.56,.19],["paso",487,498,-2.90,.06],["espana",482,474,-2.98,.14],["miguel",471,454,1.63,.40],["ollerias",563,579,-.74,.17],["ermita",517,632,-1.03,.39],["hoyo",541,535,2.29,.17],["valenciana",562,510,-2.6,.09],["truco",541,469,-1.24,.15],["fuente",510,522,2.1,-.04],["banco",492,525,3.0,-.09],["jardines",513,476,-2.53,-.01],["farola",500,530,.73,.11],["plano",512,531,-2.49,0.]]:
			pos=district.place([row[1],row[2]])
			yaw=row[3]
			pitch=row[4]
			map=row[0]=="plano"
			print(row[0]," · libre ",not district.blocked(pos))
			update_view()
			await snap("centro_"+row[0])
		get_tree().quit()
		return
	state="title"
	await snap("portada")
	state="play"
	for row in [["mercao",40,67,0.,.03,0],["puente",39,51,0.,.17,1],["fleming",71,49,.55,.0,0],["parque",6,54,0.,0.,1],["correos",40,34,0.,.04,0],["palacio",40,16.9,0.,.12,0],["estandartes",40,11.4,0.,.08,0],["guardia",71,45,.53,.0,1],["mapa",40,66,0.,0.,1]]:
		pos=Vector3(row[1],0,row[2])
		yaw=row[3]
		pitch=row[4]
		gun=row[5]
		map=row[0]=="mapa"
		update_view()
		await snap(row[0])
	map=false
	pos=Vector3(40,0,57.7)
	pitch=0.
	yaw=0.
	gun=1
	update_view()
	await snap("caballo")
	var player=sim.players[1]
	player.p=pos
	sim.shoot(player,Vector3.FORWARD,Vector3.RIGHT)
	update_view()
	for i in 12:carnage.advance(.016,self)
	await snap("impacto")
	carnage.reset()
	pos=Vector3(40,0,13)
	pitch=0.
	gun=0
	update_view()
	for k in 2:
		var b=Clan.launch(1 if k==0 else 10,pos+Vector3((k-.5)*1.6,0,-3.3),Vector3.BACK*3.3)
		Clan.animate(orbs[k],b,camera,0.)
	await snap("ofrendas")
	get_tree().quit()

func _exit_tree():
	if qa_local:qa_local.cerrar()
