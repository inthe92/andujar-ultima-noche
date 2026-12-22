extends SceneTree
var errores:=0
func _initialize():run.call_deferred()
func check(ok,msg):
 if not ok:errores+=1;push_error(msg)
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g)
 g.set_process(false);g.set_physics_process(false)
 g.automatic=true;g.muted=true;g.state="play";g.hud.hide()
 var level=g.district
 var canales=level.canalones.filter(func(v):return v.tipo=="canal")
 var bajantes=level.canalones.filter(func(v):return v.tipo=="bajante")
 var servicios=level.canalones.filter(func(v):return v.tipo=="servicio")
 check(canales.size()>45,"Canalones en fachadas ordinarias")
 check(bajantes.size()>65,"Bajantes reales distribuidas")
 check(servicios.size()>10,"Conducciones adicionales")
 for b in bajantes:
  var pp=b.puntos
  check(pp[0].y>b.h-.50 and pp[-1].y<.25,"Bajante completa del tejado a la calle")
  check((pp[0]-b.base).dot(b.n)>.08 and (pp[-1]-b.base).dot(b.n)<.65,"Bajante próxima al muro")
  for i in range(1,pp.size()):
   check(pp[i].y<pp[i-1].y+.0001,"Conducción descendente")
 check(bajantes.filter(func(v):return v.pilar).size()==4,"Cuatro bajantes de los pilares, no en los huecos")
 var lotes=g.city.get_children().filter(func(node):return node is MeshInstance3D and node.mesh and node.mesh.surface_get_material(0)==g.city.material["canalon"])
 var tris=0
 for mesh in lotes:
  var arrays=mesh.mesh.surface_get_arrays(0);tris+=arrays[Mesh.ARRAY_VERTEX].size()/3
 check(lotes.size()>0 and lotes.size()<50 and tris>5000,"Mallas realmente agrupadas")
 print("DRENAJES · ",canales.size()," canalones · ",bajantes.size()," bajantes · ",servicios.size()," servicios · ",lotes.size()," lotes · ",tris," triángulos · ",errores," fallos")
 if DisplayServer.get_name()=="headless" or errores>0:quit(errores);return
 var candidates=[]
 # Prueba en Ollerías: fachada de comercio, fachada residencial y soportal.
 for t in [[1,10.], [0,10.],[7,10.],[2,15.]]:
  var best=null
  var dist=INF
  for b in bajantes:
   if b.pilar or b.panel!=t[0]:continue
   var eye:Vector3=b.base+b.n*4.5+b.n.cross(Vector3.UP)*1.25
   if level.blocked(eye,.30):continue
   var d=b.base.distance_to(Vector3(29,0,-55))+abs(b.h-t[1])*1.75
   if d<dist:dist=d;best=b
  if best!=null:candidates.append(best)
 var s=level.soportales[0]
 var pb=bajantes.filter(func(v):return v.pilar)[1]
 candidates.append(pb)
 for i in candidates.size():
  var b=candidates[i]
  var eye:Vector3=b.base+b.n*4.3+b.n.cross(Vector3.UP)*1.45
  if level.blocked(eye,.30):eye=b.base+b.n*2.7
  var target:Vector3=b.base+Vector3.UP*minf(4.5,b.h*.45)+b.n*.11
  eye.y=0.
  var d=target-eye-Vector3.UP*1.65
  g.pos=eye;g.yaw=atan2(d.x,-d.z);g.pitch=atan2(d.y,Vector2(d.x,d.z).length())
  g.update_view();g.camera.position.y=1.65
  for j in 12:await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("/tmp/canalones-"+str(i)+".png")
  if i==1:
   eye=b.base+b.n*7.0+b.n.cross(Vector3.UP)*1.7
   target=b.base+Vector3.UP*(b.h-.8)
   d=target-eye-Vector3.UP*1.65
   g.pos=eye;g.yaw=atan2(d.x,-d.z);g.pitch=atan2(d.y,Vector2(d.x,d.z).length())
   g.update_view();g.camera.position.y=1.65
   for j in 12:await RenderingServer.frame_post_draw
   root.get_texture().get_image().save_png("/tmp/canalones-tejado.png")
 quit(errores)
