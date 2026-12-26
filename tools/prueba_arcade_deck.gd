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
func tocar(g,en:Vector2):
 var e=InputEventScreenTouch.new();e.index=0;e.pressed=true;e.position=en;g._input(e)
 e=InputEventScreenTouch.new();e.index=0;e.pressed=false;e.position=en;g._input(e)
# El dedo sirve para menús, rueda y bomba, y nunca saca los mandos de móvil.
func tactil(g):
 var rueda=g.rueda_deck;var p=g.sim.players[1]
 rueda.size=g.hud.size;g.next_gun=Arms.SIDEARM
 tocar(g,g.arcade_hud.rect_arma(g).get_center())
 check(rueda.fija and rueda.bloqueada(),"Tocar el panel del arma deja la rueda abierta")
 rueda.actualizar(rueda.inicio+260,Vector2.ZERO)
 check(rueda.abierta and is_equal_approx(Engine.time_scale,.2),"La rueda abierta con el dedo también frena el mundo")
 tocar(g,rueda.centro()+Rueda.direccion(Rueda.ORDEN.find(Arms.DOBLE))*rueda.radio()*.72)
 check(rueda.abierta and g.next_gun==Arms.SIDEARM,"Un arma que no tienes no se equipa ni cierra la rueda")
 tocar(g,rueda.centro()+Rueda.direccion(Rueda.ORDEN.find(Arms.SHOTGUN))*rueda.radio()*.72)
 check(not rueda.bloqueada() and g.next_gun==Arms.SHOTGUN and is_equal_approx(Engine.time_scale,1.),"Tocar un arma la equipa y sigue la acción")
 rueda.fijar(Time.get_ticks_msec());rueda.actualizar(rueda.inicio+260,Vector2.ZERO);tocar(g,Vector2(4.,g.hud.size.y*.5))
 check(not rueda.bloqueada() and g.next_gun==Arms.SHOTGUN,"Tocar fuera cierra sin cambiar de arma")
 g.acciones_pulsadas.clear();p.arcade_bomba=1;g.weapon=p
 tocar(g,g.arcade_hud.rect_bomba_deck(g).get_center())
 check(g.acciones_pulsadas.get("bomba",false),"La bomba infernal se suelta tocándola")
 p.arcade_bomba=0;g.acciones_pulsadas.clear()
 tocar(g,g.hud.size*.5)
 check(g.state=="play" and not g.firing and g.acciones_pulsadas.is_empty() and not g.touch,"Un roce en mitad de la pantalla no hace nada")
 g.stop("pause")
 tocar(g,g.menu_arcade.rectangulo(g,0).get_center())
 check(g.state=="play","Los botones del menú se tocan")

func mandos(g):
 var m=g.deck.mandos;var Tabla=Deck.Mandos
 m.esquema=0;g.acciones_pulsadas.clear()
 evento(g,JOY_BUTTON_RIGHT_STICK,true);check(g.acciones_pulsadas.get("kick",false),"R3 patea y remata, como en DOOM")
 evento(g,JOY_BUTTON_LEFT_SHOULDER,true);check(g.acciones_pulsadas.get("grenade",false),"L1 lanza el petardo")
 evento(g,JOY_BUTTON_B,true);check(g.acciones_pulsadas.get("roll",0)!=0 and g.acciones_pulsadas.esquive==Vector2.UP,"B esquiva; sin palanca, hacia delante")
 check(Tabla.esquive(Vector2(-.9,.1)).x<-.98 and Tabla.esquive(Vector2(.1,.1))==Vector2.UP,"El esquive sigue a la palanca y no a su temblor")
 g.acciones_pulsadas.clear();g.jump=false
 for par in [[JOY_BUTTON_PADDLE1,"saltar"],[JOY_BUTTON_PADDLE2,"esquivar"],[JOY_BUTTON_PADDLE3,"rematar"],[JOY_BUTTON_PADDLE4,"motosierra"]]:check(m.accion(par[0])==par[1],"Botón de atrás "+m.ROTULOS[par[0]]+": "+par[1])
 evento(g,JOY_BUTTON_PADDLE1,true);check(g.jump,"R4 salta sin soltar la palanca");g.jump=false
 for i in 2:
  var usadas=Tabla.TABLAS[i].values()
  check(["saltar","recargar","usar","rematar","petardo","bomba","luz","agacharse","anterior"].all(func(a):return usadas.count(a)==1),"Botones %s: cada acción en un solo sitio"%Tabla.ESQUEMAS[i])
  check(usadas.all(func(a):return Tabla.NOMBRES.has(a)) and Tabla.TABLAS[i].keys().all(func(b):return Tabla.ROTULOS.has(b)),"Botones %s: todos salen en la lámina"%Tabla.ESQUEMAS[i])
 m.esquema=1;g.acciones_pulsadas.clear();evento(g,JOY_BUTTON_B,true)
 check(g.acciones_pulsadas.get("kick",false) and m.rotulo("rematar")=="B","Los botones clásicos siguen disponibles y el aviso cambia con ellos")
 m.esquema=0;check(m.rotulo("rematar")=="R3","El aviso de remate dice el botón de verdad")
 # Motosierra de ida y vuelta.
 var p=g.sim.players[1];p.owned|=1<<Arms.BRUSH;p.ammo=8;g.reflect();g.gun=Arms.SHOTGUN;g.next_gun=Arms.SHOTGUN
 evento(g,JOY_BUTTON_DPAD_LEFT,true);check(g.next_gun==Arms.BRUSH,"La cruceta saca la motosierra")
 g.gun=Arms.BRUSH;evento(g,JOY_BUTTON_DPAD_LEFT,true);check(g.next_gun==Arms.SHOTGUN,"Y otra vez devuelve el arma que llevabas")
 # El esquive mueve de verdad hacia donde se pide.
 g.acciones_pulsadas.clear()
 var acc=g.sim.arcade.acciones;var frente=Vector3.FORWARD;var derecha=Vector3.RIGHT
 for caso in [[Vector2.UP,frente],[Vector2.LEFT,-derecha],[Vector2.DOWN,-frente]]:
  p.arcade_roll=0.;p.arcade_roll_cd=0.;p.impulso_aire=false
  acc.entrada(g.sim,g.sim.arcade,p,{"axes":Vector2.ZERO,"roll":1,"esquive":caso[0]},1./60.,true,frente,derecha)
  check(p.arcade_roll>0. and p.v.normalized().is_equal_approx(caso[1]),"Esquive hacia "+str(caso[0]))
 p.arcade_roll=0.;p.arcade_roll_cd=0.
 acc.entrada(g.sim,g.sim.arcade,p,{"axes":Vector2.ZERO,"roll":-1},1./60.,true,frente,derecha)
 check(p.v.normalized().is_equal_approx(-derecha),"El esquive lateral de siempre no cambia")
 p.arcade_roll=0.;p.v=Vector3.ZERO

func vibracion(g):
 var v=g.deck.vibracion;var p=g.sim.players[1]
 v.callar();v.fuerza=3;v.observar(g);v.ahora=10.
 v.golpes.clear()
 v.golpe(.2,1.,.4);var fuerte=v.nivel();v.ahora=10.2;var luego=v.nivel();v.ahora=10.5
 check(is_equal_approx(fuerte.y,1.) and luego.y>.05 and luego.y<.6 and v.nivel()==Vector2.ZERO,"Un golpe empieza fuerte, cae y se apaga solo")
 v.golpes.clear();v.golpe(1.,1.,1.,0.,false)
 v.fuerza=1;var suave=v.nivel();v.fuerza=0;check(suave.x>0. and suave.x<.5 and v.nivel()==Vector2.ZERO,"La intensidad se elige y NO la apaga del todo")
 v.fuerza=2;v.golpes.clear()
 for i in 40:v.golpe(.5,.5,2.)
 check(v.golpes.size()<=v.CAP,"Las vibraciones no se acumulan sin fin")
 g.state="play";v.callar();v.observar(g)
 p.hp=100;p.gun=Arms.BRUSH;p.shot=.1;v.observar(g);check(v.fondo.x>.3,"La motosierra ruge mientras corta")
 p.shot=0.;v.observar(g);check(v.fondo==Vector2.ZERO,"Y calla al soltar el gatillo")
 v.golpes.clear();p.hp=12;v.latido=0.;v.ahora=20.;v.observar(g);check(v.golpes.size()==2,"Con poca vida se nota el corazón");p.hp=100
 v.golpes.clear();g.sim.arcade.resaca.graficos.crear(g.pos+Vector3(3.,0.,0.),1,2.);v.observar(g);var una=v.golpes.size();v.observar(g)
 check(una==1 and v.golpes.size()==1,"Cada explosión cercana se nota una sola vez")
 v.golpes.clear();g.haptica_arcade.emitir(Haptica.DISPARO,Arms.DOBLE,1.);check(v.golpes.size()==1 and v.golpes[0][1]>=.045,"Los disparos pasan por el mezclador de la Deck")
 g.haptica_arcade.cancelar();check(v.golpes.is_empty() and v.fondo==Vector2.ZERO,"Pausar corta la vibración")
 p.gun=Arms.SIDEARM

func ajustes(g):
 var m=g.menu_arcade;var filas=[]
 g.stop("pause");m.vista="ajustes"
 filas=m.opciones(g).map(func(f):return f.id)
 check(["efectos","vibracion","mandos","gyro"].all(func(k):return k in filas),"Ajustes de Deck: efectos, vibración, mandos y giroscopio")
 var rects=range(filas.size()).map(func(i):return m.rectangulo(g,i));var pantalla=Rect2(Vector2.ZERO,g.hud.size);var bien=true
 for i in rects.size():
  bien=bien and pantalla.encloses(rects[i]) and rects[i].size.y>=48.
  for j in i:bien=bien and not rects[i].intersects(rects[j])
 check(bien,"Las filas caben, no se pisan y se aciertan con el pulgar")
 m.activar(g,filas.find("efectos"),-1);check(g.deck.efectos==2,"Los efectos se pueden limitar");m.activar(g,filas.find("efectos"),1)
 m.activar(g,filas.find("mandos"));check(m.vista=="mandos","La lámina de mandos se abre desde Ajustes")
 m.retroceder(g);g.clear_input();g.begin()
 # Los efectos sólo existen con Vulkan: sin él no se montan ni cuestan.
 check(g.deck.luces.sirve()==(RenderingServer.get_current_rendering_method()=="forward_plus"),"Luces y acabado sólo con Vulkan")
 var otro=Deck.new();otro.efectos=1
 for i in 60:otro.ajuste(45)
 check(otro.peldano==Deck.ESCALERA.size()-1 and Deck.ESCALERA[-1][1]==0,"Si no llega a los FPS acaba soltando los efectos")
 otro=Deck.new();for i in 10:otro.ajuste(45,3.)
 check(otro.peldano==0,"Con la gráfica sobrada no se quita nitidez por culpa del procesador")
 var pc=Deck.new();pc.efectos=5;pc.escalera=Deck.ESCALERA_PC;pc.pc=true
 check(pc.escalera[0].slice(0,2)==[1.,5] and Deck.ESCALERA[0][1]<5 and pc.escalera[-1][1]==0,"ULTRA es de PC; la Deck empieza un escalón por debajo y los dos pueden bajar del todo")
 var baja=true
 for t in [Deck.ESCALERA,Deck.ESCALERA_PC]:
  for i in range(1,t.size()):baja=baja and t[i][1]<=t[i-1][1]
 check(baja,"Cada peldaño pide menos efectos que el anterior")
 check(Deck.ESCALADOS.slice(0,2)==["FSR 1","FSR 2"] and g.deck.escalado==0 and g.deck.luces.rayos==null and g.deck.luces.volumen==null,"FSR 1 en la Deck; FSR 2 se elige en Ajustes")
 check(Deck.real(90,60.)==60 and Deck.real(90,89.9)==90,"Una Deck LCD apunta a 60 y una OLED a 90")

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
 tactil(g)
 mandos(g)
 vibracion(g)
 ajustes(g)
 check(g.voces_arcade.fuentes.size()==7 and g.voces_arcade.fuentes.all(func(v):return v.panning_strength==1.),"Voces direccionales estéreo con siete emisores")
 check(g.musica_arcade.canciones.size()==4 and g.musica_arcade.canciones.all(func(v):return v is AudioStreamOggVorbis),"Tres pistas OGG de Arcade y el himno")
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
