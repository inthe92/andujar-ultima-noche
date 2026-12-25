extends SceneTree
# Misma escena y HUD que Arcade en el móvil; no necesita recursos de fuente.
const Arms=preload("res://noche/armas.gd")
var errores=0
var g
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func toque(at:Vector2,pressed:bool):
 var ev=InputEventScreenTouch.new()
 ev.position=at;ev.index=12;ev.pressed=pressed
 g._input(ev)
func foto(label:String):
 g.reflect();g.update_view();g.hud.queue_redraw()
 if DisplayServer.get_name()=="headless":return
 for i in 4:await RenderingServer.frame_post_draw
 var suf=OS.get_environment("SIERRA_CAPTURA")
 if suf.is_empty():suf="despues"
 root.get_texture().get_image().save_png("/tmp/arcade-sierra-"+suf+"-"+label+".png")
func run():
 root.size=Vector2i(1280,590)
 g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.set_process_input(false);g.muted=true
 await process_frame;g.fit_window();g.pad_input.layout(g.hud.size);g.begin()
 var d=g.sim.arcade;var p=g.sim.players[1]
 p.safe=999.;d.pausa=500.;d.ronda=0
 d.pickups.ganar_arma(p,Arms.BRUSH);g.reflect();g.next_gun=Arms.SIDEARM
 var celda:Vector2=g.pad_input.buttons.weapon.get_center()
 toque(celda,true);toque(celda,false)
 check(g.next_gun==Arms.BRUSH,"Entrada táctil elige la motosierra desde la pistola")
 for i in 28:g._physics_process(1./60.)
 check(p.gun==Arms.BRUSH and g.vista_brutal.grupos_propios.has("sierra"),"Motosierra propia equipada")
 var vistos={}
 var ciclo=float(Arms.RATE[Arms.BRUSH])+.025
 for orientacion in ["horizontal","vertical"]:
  if orientacion=="vertical":
   root.size=Vector2i(486,864)
   await process_frame;g.fit_window()
   await process_frame;g.pad_input.layout(g.hud.size)
  check((g.hud.size.y>g.hud.size.x)==(orientacion=="vertical"),"Orientación "+orientacion)
  p.shot=0.;p.cool=0.;p.swap_time=0.
  await foto(orientacion+"-reposo")
  toque(g.pad_input.centers.fire,true)
  for i in 3:g._physics_process(1./60.)
  toque(g.pad_input.centers.fire,false)
  check(p.shots>0,"FUEGO usa la motosierra en "+orientacion)
  p.shot=ciclo*.5
  await foto(orientacion+"-ataque")
  # Todas las poses se comprueban además contra el nuevo encuadre y los
  # límites del HUD, con la posición de bob/ADS más alta posible.
  if g.vista_brutal.has_method("contorno_sierra"):
   var s=g.vista_brutal.manifest.sets.sierra
   var w:float=g.hud.size.x;var h:float=g.hud.size.y
   var bottom:float=h-g.pad_input.limite_hud
   var scale=minf(minf(w,h)*.00365,w/320.)
   if h>w:scale*=.86
   for nombre in s.frames:
    var tex=g.vista_brutal._textura("sierra",nombre)
    var f=s.frames[nombre]
    var anchor=Vector2(w*.5-160.*scale-5.,bottom-168.*scale-minf(w,h)*.015)
    var pol=g.vista_brutal.contorno_sierra(f,tex.get_size(),anchor,scale,Rect2(0,0,w,bottom+1.))
    check(pol.size()>=3 and pol.all(func(v):return v.p.x>=-.01 and v.p.x<=w+.01 and v.p.y>=-.01 and v.p.y<=bottom+1.01 and v.uv.x>=-.001 and v.uv.x<=1.001 and v.uv.y>=-.001 and v.uv.y<=1.001),"Recorte HUD y UV: "+orientacion+" / "+nombre)
    var density:float=f.get("density",1.)
    check(density==2. and tex.get_width()>200 and tex.get_height()>240,"Detalle de la hoja original: "+nombre)
    var img=tex.get_image()
    var oculta=true
    # El borde de la mano del lado derecho de la pantalla corresponde al
    # borde inferior original, que por el giro ascendía y volvía a verse.
    for xx in img.get_width():
     for yy in range(img.get_height()-2,img.get_height()):
      if img.get_pixel(xx,yy).a<.10:continue
      var at=g.vista_brutal.aplicar_encuadre_sierra(Vector2(f.x+float(xx)/density,f.y+float(yy)/density),anchor,scale)
      if at.y<bottom+1.:oculta=false
    var corte=g.vista_brutal.aplicar_encuadre_sierra(Vector2(109,120),anchor,scale)
    check(oculta and corte.y>=bottom+1.,"Ambos bordes de guante fuera del HUD: "+orientacion+" / "+nombre)
  for i in 6:
   p.shot=ciclo*.5;p.was_down=true;p.arcade_anim_sierra=.32*(i+.5)/6.
   vistos[g.vista_brutal.fotograma(p,Arms.BRUSH,0.)]=true
 check(vistos.size()>=6,"Se conservan las seis fases de ataque")
 g.queue_free();await process_frame
 print("ARCADE SIERRA ENCUADRE · ",errores," fallos");quit(errores)
