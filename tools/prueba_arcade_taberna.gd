extends SceneTree
# La Taberna: créditos fuera de la partida, compras con tope y muerte que cierra la partida.
const Taberna=preload("res://noche/arcade/taberna.gd")
const RUTA="user://prueba-taberna.json"
var errores:=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func tecla(g,k):
 var t=InputEventKey.new();t.keycode=k;t.pressed=true;g._input(t)
func escribir(s:String):
 var f=FileAccess.open(RUTA,FileAccess.WRITE);f.store_string(s);f.close()
func run():
 if FileAccess.file_exists(RUTA):DirAccess.remove_absolute(RUTA)
 var t=Taberna.new(RUTA)
 check(t.cobrar(5000)==5000 and t.cobrar(5000)==0 and t.cobrar(6200)==1200 and t.cr==6200,"Cada crédito se cobra una vez")
 check(not t.comprar("angel") and not t.comprar("nada") and t.comprar("chaleco") and t.cr==3200,"Sólo se compra lo que llega")
 var u=Taberna.new(RUTA);check(u.cr==3200 and u.nivel("chaleco")==1 and u.cobrado==6200,"Se conserva al cerrar")
 u.devolver();check(u.cr==6200 and u.niveles.is_empty(),"Devolver todo no pierde nada")
 u.cr=Taberna.TOPE
 for a in Taberna.ARTICULOS:
  for i in 9:u.comprar(a.id)
 check(Taberna.ARTICULOS.all(func(a):return u.completo(a.id)) and u.siguiente()=="TABERNA COMPLETA","Todo tiene tope")
 var total=u.gastado();print("MEDIDA taberna completa: ",total," CR")
 escribir("{roto");check(Taberna.new(RUTA).cr==0,"Archivo roto: empieza de cero sin caerse")
 escribir('{"cr":-5,"cobrado":"x","niveles":{"brazo":99,"trampa":3}}');u=Taberna.new(RUTA)
 check(u.cr==0 and u.nivel("brazo")==5 and not u.niveles.has("trampa"),"Valores imposibles se recortan")
 DirAccess.remove_absolute(RUTA)
 var g=load("res://noche/centro.tscn").instantiate();root.add_child(g);g.set_process(false);g.set_physics_process(false);g.muted=true
 await process_frame;g.menu_arcade.persistir=false
 check(g.taberna.ruta.is_empty(),"Las pruebas no tocan la cartera de nadie")
 g.taberna.cr=60000;g.state="title";var m=g.menu_arcade;m.reiniciar(g)
 for tam in [Vector2(960,540),Vector2(486,1053),Vector2(1053,486),Vector2(960,600)]:
  g.hud.size=tam
  for v in ["principal","taberna"]:
   m.vista=v;var filas=m.opciones(g);var ok=true
   for i in filas.size():
    var a:Rect2=m.rectangulo(g,i);ok=ok and Rect2(Vector2.ZERO,tam).encloses(a) and a.size.y>=34.
    for j in i:ok=ok and not a.intersects(m.rectangulo(g,j))
   check(ok,"%s cabe sin solaparse en %s"%[v,tam])
 g.hud.size=Vector2(960,540);m.reiniciar(g)
 m.activar(g,m.opciones(g).find_custom(func(o):return o.id=="taberna"));check(m.vista=="taberna","La portada lleva a la taberna")
 var i=Taberna.ARTICULOS.find_custom(func(a):return a.id=="chaleco");var en=m.rectangulo(g,i).get_center()
 m.puntero(g,en);check(g.taberna.nivel("chaleco")==0 and m.seleccionado==i,"El primer toque explica")
 m.puntero(g,en);check(g.taberna.nivel("chaleco")==1,"El segundo compra")
 for paso in [KEY_DOWN,KEY_DOWN,KEY_DOWN,KEY_DOWN,KEY_DOWN,KEY_UP,KEY_LEFT,KEY_RIGHT]:
  tecla(g,paso);if m.seleccionado<0 or m.seleccionado>=m.opciones(g).size():check(false,"Cursor fuera")
 g.taberna.comprar("mochila");g.taberna.comprar("salida")
 tecla(g,KEY_ESCAPE);check(m.vista=="principal","Escape vuelve")
 g.iniciar_arcade(false);var p=g.sim.players[1];var b=g.sim.arcade.bendiciones
 check(p.arcade_granadas==4 and p.armour>=15 and b.oferta.size()==3 and g.taberna.cobrado==0,"Las compras se notan al empezar")
 # Muerte: cobra, borra el punto de control y ofrece otra.
 g.checkpoint_arcade=preload("res://noche/arcade/checkpoint.gd").new("user://prueba-taberna-cp.dat")
 b.oferta=[];g.sim.arcade.ronda=1;g.sim.arcade.superadas=1;g.sim.arcade.pendientes=0;g.sim.arcade.jefe_derrotado=true;g.sim.enemies.clear()
 check(g.checkpoint_arcade.guardar(g.sim) and g.checkpoint_disponible(),"Hay punto de control")
 var habia=g.taberna.cr;g.sim.arcade.zonas.creditos=2500;p.hp=0;g.reflect();g._physics_process(1./60.)
 check(g.state=="dead" and g.taberna.cr==habia+2500,"Morir ingresa los créditos")
 check(not g.checkpoint_disponible(),"Morir acaba la partida")
 tecla(g,KEY_T);check(g.state=="title" and m.vista=="taberna","T abre la taberna desde el final")
 g.checkpoint_arcade=null
 g.iniciar_arcade(false);g.state="dead";tecla(g,KEY_ENTER);check(g.state=="play" and g.sim.arcade.ronda<=1,"Intro empieza otra")
 print("ARCADE TABERNA · ",errores," fallos")
 g.free();quit(errores)
