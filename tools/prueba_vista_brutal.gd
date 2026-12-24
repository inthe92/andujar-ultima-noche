extends SceneTree
const Brutal=preload("res://noche/arcade/vista_brutal.gd")
const Arms=preload("res://noche/armas.gd")
var errores:=0
var vista=Brutal.new()
class PanelBrutal extends Node2D:
 var vista
 var p:Dictionary
 var kind:int
 var drawn:=false
 func _draw():
  draw_rect(Rect2(0,0,960,540),Color("241e22"))
  for i in 12:draw_line(Vector2(0,i*45),Vector2(960,i*45),Color("3b3339"),1.)
  drawn=vista.dibujar(self,p,kind,get_viewport_rect().size.x,get_viewport_rect().size.y,get_viewport_rect().size.y-52,1.,1.,0.)
  draw_rect(Rect2(0,get_viewport_rect().size.y-52,get_viewport_rect().size.x,52),Color("181317"))
func _initialize():run.call_deferred()
func check(ok:bool,txt:String)->void:
 print("OK " if ok else "FALLO ",txt)
 if not ok:errores+=1
func captura(panel:PanelBrutal,kind:int,estado:Dictionary,tag:String)->void:
 panel.kind=kind;panel.p=estado;panel.queue_redraw()
 await process_frame
 if DisplayServer.get_name()!="headless":
  await RenderingServer.frame_post_draw
  var ruta="/tmp/arcade-"+("freedoom-" if vista.ruta_recursos==Brutal.ROOT_LIBRE else "brutal-")+tag+".png"
  check(root.get_texture().get_image().save_png(ruta)==OK,ruta)
 check(panel.drawn,"Dibujo real "+tag)
func run()->void:
 var ausente=Brutal.new();ausente.ruta_recursos="res://noche/arcade/recursos_brutal_NO_EXISTE/"
 check(not ausente.cargar() and not ausente.disponible(0),"Fallback desde directorio inexistente")
 if "--freedoom" in OS.get_cmdline_user_args():
  check(vista.cargar() and vista.ruta_recursos==Brutal.ROOT_LIBRE,"Arsenal público BSD seleccionado")
 var panel=PanelBrutal.new();panel.vista=vista;panel.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST;root.add_child(panel)
 root.size=Vector2i(960,540)
 if not vista.cargar():
  check(not vista.disponible(0),"Fallback sin recursos locales")
  print("VISTA BRUTAL · ",errores," fallos")
  quit(errores);return
 if FileAccess.file_exists(Brutal.ROOT_PROPIO+"armas_propias.json"):
  var propias=JSON.parse_string(FileAccess.get_file_as_string(Brutal.ROOT_PROPIO+"armas_propias.json"))
  for alias in propias.sets:
   check(vista.raiz_grupo(alias)==Brutal.ROOT_PROPIO,"Arte propio prioritario: "+alias)
   for nombre in propias.sets[alias].frames:
    check(vista._textura(alias,nombre)!=null,"Fotograma propio importado: "+alias+"/"+nombre)
 for k in Arms.ARCADE_COUNT:
  check(vista.disponible(k),"Recursos de arma "+str(k))
  var p={"arcade":true,"gun":k,"swap_time":0.,"swap_from":k,"stage_r":0,"progress":0.,"cool":0.,"shot":0.,"shots":0}
  var idle=vista.fotograma(p,k,1.)
  await captura(panel,k,p,"reposo-"+str(k))
  p.shot=.29 if k==Arms.SHAKER else .1;p.shots=1;p.cool=Arms.cadencia(p,k);p.arcade_ciclo=p.cool
  check(vista.fotograma(p,k,1.)!=idle,"Fotograma ataque "+str(k))
  await captura(panel,k,p,"ataque-"+str(k))
  if k in [0,1,4,5,6,7,8,9]:
   p.stage_r=Arms.INSERT if k==1 else Arms.MAG;p.progress=.15;p.shot=0.;p.cool=0.
   check(vista.fotograma(p,k,1.)!=idle,"Fotograma recarga "+str(k))
   await captura(panel,k,p,"recarga-"+str(k))
 for nombre in ["pistola","escopeta","fusil","cerrojo","cartucho","cargador","sierra_loop","sierra_idle","hacha","revolver","doble","minigun","plasma","bfg"]:
  check(vista.sonido(nombre)!=null,"Carga audio "+nombre)
 if DisplayServer.get_name()!="headless":
  root.size=Vector2i(486,864)
  await captura(panel,0,{"gun":0,"swap_time":0.,"swap_from":0,"stage_r":0,"progress":0.,"cool":0.,"shot":0.,"shots":0},"vertical")
 print("VISTA BRUTAL · ",errores," fallos")
 quit(errores)
