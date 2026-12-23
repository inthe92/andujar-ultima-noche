extends SceneTree
# Arranca por la escena principal del proyecto (portada/selector) antes de
# comprobar los reproductores reales, sin modificar ni crear partidas.
var errores=0
func _initialize():run.call_deferred()
func check(ok,msg):
 if not ok:
  errores+=1
  push_error(msg)
func key(g,code):
 var e=InputEventKey.new()
 e.pressed=true
 e.keycode=code
 g._input(e)
func run():
 var entrada="res://noche/noche.tscn" if "--prueba-travesia" in OS.get_cmdline_user_args() else str(ProjectSettings.get_setting("application/run/main_scene"))
 check(change_scene_to_file(entrada)==OK,"Entrada oficial")
 var g
 for i in 1200:
  await process_frame
  if current_scene and current_scene.get("music")!=null:
   g=current_scene
   break
 check(g!=null,"Se ha abierto el juego desde portada")
 if g==null:quit(1);return
 g.set_process(false);g.set_physics_process(false)
 check(not preload("res://noche/ambiente/config_audio.gd").MUSICA,"Dirección sin música")
 var muted=AudioServer.is_bus_mute(0)
 AudioServer.set_bus_mute(0,false)
 g.muted=false
 check(not g.music.playing,"No se inicia la banda sonora al abrir el juego")
 check(g.music.stream!=null and g.music.stream.get_length()>100.,"Recurso original conservado")
 var portada=g.get("portada")
 var story=g.get("story_view")
 if portada:
  check(portada.sounds.size()==3 and portada.sounds[0].stream.resource_path.ends_with("aire.wav") and portada.sounds[1].stream.resource_path.ends_with("campana.wav"),"Menú conserva viento, campana y paso")
  portada.tick(.016)
  check(not g.music.playing and not story.music.playing,"Portada sin música")
  # Simula la transición de pantalla sin invocar guardado de nueva partida.
  portada.hide()
  story.show()
  g.camera.environment=null
 g.begin()
 g.music.play()
 check(g.music.playing,"Preparación de regresión: reproducción iniciada manualmente")
 g.update_music(.1)
 check(not g.music.playing,"La banda sonora se detiene durante el juego")
 if story:
  check(story.music.stream.resource_path.ends_with("romeria.ogg"),"Tema de la fiesta conservado")
  check(story.noise.stream.resource_path.ends_with("lejano.ogg") and story.rotor.stream.resource_path.ends_with("rotor.ogg"),"Fuentes de retumbo y rotor conservadas")
  check(g.sim.rescue.fiesta_activa(),"La lógica de la celebración se conserva")
  var m=g.sim.rescue
  var inicio_act=m.act
  var inicio_elapsed=m.elapsed
  var inicio_elapsed_act=m.elapsed_act
  check(preload("res://noche/ambiente/config_audio.gd").ROMERIA,"La fiesta tiene su canción diegética")
  # Headless no publica audio de relato al dispositivo; se ejercita el
  # controlador real con autorización audible explícita para verificarlo.
  story.actualizar_romeria(g,m,true)
  check(story.music.playing and not story.music.stream_paused,"Altavoz de la fiesta activo")
  var db_inicial=story.music.volume_db
  g.update_music(.1,true)
  check(not g.music.playing,"La fiesta no reintroduce música de fondo")
  m.act=2;m.elapsed=50.;m.elapsed_act=0.
  story.actualizar_romeria(g,m,true)
  m.elapsed=62.;m.elapsed_act=12.
  story.actualizar_romeria(g,m,true)
  var db_medio=story.music.volume_db
  check(story.music.playing and db_medio<db_inicial,"Aún suena a los 12 s y baja la potencia")
  var playback=story.music.get_stream_playback()
  story.actualizar_romeria(g,m,false)
  # El backend dummy headless no refleja siempre stream_paused. Sí
  # podemos comprobar que conserva la instancia, sin reiniciar la pista.
  check(story.music.has_stream_playback() and story.music.get_stream_playback()==playback,"Pausa conserva la reproducción")
  if DisplayServer.get_name()!="headless":check(story.music.stream_paused,"Pausa de audio efectiva")
  story.actualizar_romeria(g,m,true)
  check(story.music.get_stream_playback()==playback and is_equal_approx(story.music.volume_db,db_medio),"Reanuda en el mismo fundido")
  m.act=3;m.elapsed_act=0.;m.elapsed=69.
  story.actualizar_romeria(g,m,true)
  check(story.music.playing and story.music.volume_db<db_medio,"El cambio de acto no corta la canción")
  m.elapsed=74.
  story.actualizar_romeria(g,m,true)
  check(not story.music.playing,"Silencio a los 24 s")
  m.elapsed=90.
  story.actualizar_romeria(g,m,true)
  check(not story.music.playing,"No se reinicia después del apagado")
  story.inicio_romeria=-1.
  m.act=3;m.elapsed=80.;m.elapsed_act=1.
  story.actualizar_romeria(g,m,true)
  check(not story.music.playing,"Carga de una fase tardía no arranca canción")
  m.act=2;m.elapsed_act=27.
  story.actualizar_romeria(g,m,true)
  check(not story.music.playing,"Cargar tras el apagado no arranca canción")
  m.act=inicio_act;m.elapsed=inicio_elapsed;m.elapsed_act=inicio_elapsed_act
  story.music.stop()
 if g.get("siege"):
  check(g.siege.sources[0].stream.resource_path.ends_with("fuego.ogg"),"Fuente ambiental de incendio intacta")
 g.audio("paso")
 check(g.fx.any(func(s):return s.playing and s.stream==g.voices["paso"]),"Se mantienen los efectos sonoros de juego")
 check(not AudioServer.is_bus_mute(0),"No se ha silenciado Master para quitar música")
 # El volumen/mute general sigue funcionando sin reactivar canciones.
 if not portada:
  key(g,KEY_N)
  g.update_music(.1)
  check(AudioServer.is_bus_mute(0) and not g.music.playing,"N activa el silencio global")
  key(g,KEY_N)
  g.update_music(.1)
  check(not AudioServer.is_bus_mute(0) and not g.music.playing,"N restaura el ambiente sin música")
 g.stop("pause")
 g.update_music(.1)
 check(not g.music.playing,"Pausa sin música")
 AudioServer.set_bus_mute(0,muted)
 print("AUDIO AMBIENTAL · ",g.scene_file_path," · ",errores," fallos")
 for i in g.fx:i.stop()
 g.music.stop()
 g.queue_free()
 await process_frame
 quit(int(errores>0))
