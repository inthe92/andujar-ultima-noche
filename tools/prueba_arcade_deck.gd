extends SceneTree
const Arms=preload("res://noche/armas.gd")
const Deck=preload("res://noche/arcade/perfil_deck.gd")
const Rueda=preload("res://noche/arcade/rueda_deck.gd")
const Haptica=preload("res://noche/arcade/haptica.gd")
var errores=0
func _initialize():run.call_deferred()
func check(ok:bool,msg:String):
 print("OK " if ok else "FALLO ",msg)
 if not ok:errores+=1
func evento(g,boton:int,pulsado:bool):
 var e=InputEventJoypadButton.new();e.button_index=boton;e.pressed=pulsado;e.device=0
 g._input(e)
func run():
 check(Deck.disponible(PackedStringArray(["--deck"]),true,false) and Deck.disponible(PackedStringArray(),true,true) and not Deck.disponible(PackedStringArray(["--deck"]),false,false),"Perfil nativo explícito o SteamDeck; excluye web y móvil")
 check(Deck.limite(PackedStringArray())==90 and Deck.limite(PackedStringArray(["--deck-120"]))==120,"90 Hz portátil y 120 Hz externo")
 check(Deck.stick(Vector2(.05,.01))==Vector2.ZERO and is_equal_approx(Deck.stick(Vector2.RIGHT).length(),1.),"Zona muerta radial y recorrido completo")
 check(Deck.stick(Vector2(.6,0),.12,1.65).length()<Deck.stick(Vector2(.6,0),.12).length(),"Curva progresiva de puntería")
 check(Deck.delta_gyro(Vector3(.01,-.01,0),.016)==Vector2.ZERO and Deck.delta_gyro(Vector3(.5,-.4,0),.016).x>0.,"Gyro sin deriva y giro proporcional; Steam Input usa ratón")
 var per=Deck.new()
 for i in 12:per.ajuste(45)
 check(is_equal_approx(per.escala,.60),"Escala adaptativa acotada; interfaz independiente")
 for i in 100:per.ajuste(90)
 check(is_equal_approx(per.escala,1.),"La nitidez se recupera con margen de rendimiento")
 root.size=Vector2i(1280,800)
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.muted=true
 await process_frame;g.begin()
 check(g.perfil_deck and not g.touch and Engine.max_fps==90,"Arranque Deck sin modo móvil por pantalla táctil")
 var rueda=g.rueda_deck
 check(rueda!=null and not rueda.visible and is_equal_approx(Engine.time_scale,1.),"Rueda oculta sin coste en combate")
 for i in Rueda.ORDEN.size():check(Rueda.indice(Rueda.direccion(i))==i,"Sector real de ocho direcciones "+str(i))
 check(Rueda.indice(Vector2(.1,.05))==-1,"Zona muerta evita selección accidental")
 var p=g.sim.players[1]
 g.sim.arcade.pickups.ganar_arma(p,Arms.SHOTGUN)
 g.reflect();g.next_gun=Arms.SIDEARM
 var tiro_antes=p.shots
 evento(g,JOY_BUTTON_RIGHT_SHOULDER,true)
 check(rueda.bloqueada() and not rueda.abierta,"Pulsación inicia espera sin congelar")
 rueda.actualizar(rueda.inicio+100,Vector2.UP)
 check(not rueda.abierta,"Un toque corto no abre la rueda")
 evento(g,JOY_BUTTON_RIGHT_SHOULDER,false)
 check(g.next_gun==Arms.SHOTGUN and not rueda.bloqueada(),"Toque RB cambia al arma siguiente")
 g.next_gun=Arms.SIDEARM
 evento(g,JOY_BUTTON_RIGHT_SHOULDER,true)
 rueda.actualizar(rueda.inicio+220,Rueda.direccion(Rueda.ORDEN.find(Arms.DOBLE)))
 check(rueda.abierta and rueda.visible and is_equal_approx(Engine.time_scale,.2),"Mantener abre selector y activa tiempo bala")
 check(rueda.seleccionado==-1,"Arma no poseída no seleccionable")
 rueda.actualizar(rueda.inicio+250,Rueda.direccion(Rueda.ORDEN.find(Arms.SHOTGUN)))
 check(rueda.seleccionado==Arms.SHOTGUN and g.next_gun==Arms.SIDEARM,"Stick conserva candidato hasta liberar RB")
 check(rueda.municion(Arms.SIDEARM).ends_with("∞") and "/" in rueda.municion(Arms.SHOTGUN),"Munición del arma seleccionada sin cambiar su estado")
 check(not rueda.fuego_permitido(true),"Disparo bloqueado mientras abierta")
 g.firing=true
 var anterior=g.sim.timer
 for i in 3:g._physics_process(.2/60.)
 check(p.shots==tiro_antes and g.sim.timer>anterior,"Acción sigue lentamente sin disparar")
 evento(g,JOY_BUTTON_RIGHT_SHOULDER,false)
 check(g.next_gun==Arms.SHOTGUN and not rueda.visible and is_equal_approx(Engine.time_scale,1.),"Soltar equipa y restaura el reloj")
 check(not rueda.fuego_permitido(true),"Tras cerrar exige soltar gatillo")
 check(not rueda.fuego_permitido(false) and rueda.fuego_permitido(true),"Puede disparar otra vez tras liberar el gatillo")
 evento(g,JOY_BUTTON_RIGHT_SHOULDER,true)
 rueda.actualizar(rueda.inicio+300,Vector2.UP)
 evento(g,JOY_BUTTON_START,true)
 check(g.state=="pause" and not rueda.bloqueada() and is_equal_approx(Engine.time_scale,1.),"Pausa cancela y restaura tiempo")
 evento(g,JOY_BUTTON_A,true)
 check(g.state=="play","A reanuda")
 evento(g,JOY_BUTTON_RIGHT_SHOULDER,true);rueda.actualizar(rueda.inicio+300,Vector2.UP)
 g.lost_focus()
 check(g.state=="pause" and not rueda.bloqueada() and is_equal_approx(Engine.time_scale,1.),"Pérdida de foco cancela tiempo bala")
 g.begin()
 evento(g,JOY_BUTTON_RIGHT_SHOULDER,true);rueda.actualizar(rueda.inicio+300,Vector2.UP)
 g._deck_mando_conexion(0,false)
 check(not rueda.bloqueada() and is_equal_approx(Engine.time_scale,1.),"Desconexión de mando cierra rueda")
 var toque=InputEventScreenTouch.new();toque.index=1;toque.pressed=true
 g._input(toque)
 check(not g.touch,"Toque de pantalla Deck no reemplaza los mandos")
 check(g.voces_arcade.fuentes.size()==7 and g.voces_arcade.fuentes.all(func(v):return v.panning_strength==1.),"Voces direccionales estéreo con siete emisores")
 check(g.musica_arcade.canciones.size()==3 and g.musica_arcade.canciones.all(func(v):return v is AudioStreamOggVorbis),"Tres pistas OGG originales de Arcade")
 check(Haptica.perfil(Haptica.DISPARO,Arms.DOBLE)!=Haptica.perfil(Haptica.DISPARO,Arms.SIDEARM) and Haptica.perfil(Haptica.SELECTOR,Arms.SIDEARM).z<.03,"Respuesta háptica diferenciada y selector discreto")
 # Verificar geometría del selector y restauración en el cierre de escena.
 evento(g,JOY_BUTTON_RIGHT_SHOULDER,true);rueda.actualizar(rueda.inicio+300,Vector2.UP)
 if DisplayServer.get_name()!="headless":
  # Sólo captura QA, todas las ilustraciones de la rueda.
  p.owned=Arms.ARCADE_MASCARA;g.reflect();g.arcade_hud.mostrar_fps=false
  rueda.actualizar(rueda.inicio+320,Rueda.direccion(Rueda.ORDEN.find(Arms.DOBLE)))
  g.hud.queue_redraw()
  for i in 6:await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("/tmp/arcade-deck-rueda.png")
 g.queue_free();await process_frame
 check(is_equal_approx(Engine.time_scale,1.),"Salir de escena restaura tiempo normal")
 print("ARCADE STEAM DECK · ",errores," fallos");quit(errores)
