extends SceneTree
# Godot --headless --script tools/prueba_voces.gd -- --centro --solo --historia
var errores=0
func comprobar(ok,label):
 if not ok:
  errores+=1
  push_error(label)

func _initialize():run.call_deferred()

func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_physics_process(false)
 g.begin()
 g.muted=false
 var s=g.sim
 var p=s.players[1]
 var m=s.rescue
 var v=g.story_view.voces
 var c=v.canales[0]
 var registro=AudioEffectCapture.new()
 AudioServer.add_bus()
 registro.buffer_length=12.
 var idx=AudioServer.bus_count-1
 AudioServer.set_bus_name(idx,"PruebaVoces")
 AudioServer.add_bus_effect(idx,registro)
 for canal in v.canales:canal.voz.bus="PruebaVoces"
 v.avanzar(g,.05)
 comprobar(c.actor==null,"Prólogo")
 p.p=m.targets[0]
 m.advance(s,.1)
 m.elapsed_act=8.
 g.get_node("Centro/Enemigos/Prologo/PrimerAgenteOllerias").habilitado=true # fixture aislada para probar infectados
 p.p=m.pistola
 m.use(s)
 s.enemies.clear()
 m.primer_encuentro(s) # fixture de batalla, no reanimación en esta prueba
 m.advance(s,.1)
 var e=s.enemies[0]
 p.p=e.p+e.p.direction_to(m.pistola)*12.
 g.reflect()
 g.update_view()
 v.avanzar(g,.05)
 comprobar(c.actor==null,"Silencio antes de detectar")
 s.monsters(.03)
 v.avanzar(g,.05)
 comprobar(c.actor!=null and c.voz.stream in v.ALERTA,"Detección")
 comprobar(c.voz.global_position.distance_to(e.p)<2. and c.voz.volume_db==-3.,"Emisor y línea de visión")
 var muestra="--muestra" in OS.get_cmdline_user_args()
 if muestra:
  await create_timer(2.4).timeout
  var foco=e.p
  for i in 12:
   e.p=foco.lerp(p.p,i/12.)+Vector3.RIGHT*sin(i*.27)*1.5
   v.avanzar(g,.05)
   await create_timer(.05).timeout
 else:await create_timer(.3).timeout
 var pico=0.
 var mezcla=registro.get_buffer(registro.get_frames_available())
 for f in mezcla:pico=maxf(pico,f.length())
 print("Pico de mezcla en detección a 12 m ",pico)
 comprobar(pico>.0001,"Sin señal en el bus")
 e.mordisco.cambiar(v.A.AVISO)
 v.avanzar(g,.03)
 comprobar(c.voz.stream in v.ATAQUE,"Aviso")
 if muestra:await create_timer(.75).timeout
 e.mordisco.cambiar(v.A.MORDISCO)
 v.avanzar(g,.03)
 comprobar(c.voz.stream in v.MORDIDA,"Mordisco")
 if muestra:await create_timer(1.2).timeout
 e.life=0
 v.avanzar(g,.03)
 comprobar(c.voz.stream==v.FINAL,"Muerte")
 if muestra:
  await create_timer(2.1).timeout
  mezcla.append_array(registro.get_buffer(registro.get_frames_available()))
  var pcm=PackedByteArray()
  pcm.resize(mezcla.size()*4)
  for i in mezcla.size():
   for j in 2:pcm.encode_s16(i*4+j*2,clampi(roundi(32767.*mezcla[i][j]),-32768,32767))
  var clip=AudioStreamWAV.new()
  clip.format=AudioStreamWAV.FORMAT_16_BITS
  clip.mix_rate=AudioServer.get_mix_rate()
  clip.stereo=true
  clip.data=pcm
  DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://revision"))
  comprobar(clip.save_to_wav("res://revision/voces-ollerias.wav")==OK,"Mezcla WAV")
 g.state="pause"
 v.avanzar(g,.03)
 comprobar(not c.voz.playing,"Pausa")
 g.state="play"
 v.avanzar(g,.03)
 comprobar(c.actor==null,"Cadáver silencioso")
 var esquina=false
 for i in 16:
  e.p=g.pos+Vector3.RIGHT.rotated(Vector3.UP,i*TAU/16.)*16.
  if not g.district.visible(g.camera.global_position,e.p+Vector3.UP*.44):
   esquina=true
   break
 v.sonar(g,e,v.DOLOR,-9.,1)
 comprobar(esquina and c.voz.volume_db==-21. and c.voz.attenuation_filter_cutoff_hz<1500.,"Voz tras el muro")
 for id in range(1000,1004):
  var copia=e.duplicate()
  copia.id=id
  v.sonar(g,copia,v.ATAQUE[0],-10.,3)
 comprobar(v.canales.size()==3 and v.canales.all(func(k):return k.voz.playing),"Tres emisores")
 g.muted=true
 v.avanzar(g,.03)
 comprobar(c.actor==null,"Silencio general")
 g.muted=false
 m.text="Prueba"
 v.sonar(g,e,v.DOLOR,-9.,1)
 v.avanzar(g,.03)
 comprobar(c.actor==null,"Silencio en diálogo")
 v.reiniciar()
 comprobar(v.memoria.is_empty(),"Reinicio")
 print("Voces · fallos ",errores)
 await create_timer(.2).timeout
 g.queue_free()
 await process_frame
 await process_frame
 AudioServer.remove_bus(idx)
 quit(errores)
