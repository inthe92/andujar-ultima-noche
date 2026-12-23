extends SceneTree
var errores:=0
func _initialize():run.call_deferred()
func check(ok,msg):
 if not ok:
  errores+=1
  push_error(msg)
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g)
 g.set_process(false);g.set_physics_process(false)
 g.automatic=true;g.muted=true;g.state="play";g.hud.hide()
 for i in 8:await process_frame
 var catalog=JSON.parse_string(FileAccess.get_file_as_string("res://docs/memoria/catalogo-huecos-centro.json"))
 var total=0
 var counts={}
 for a in catalog:
  var tex=a.atlas
  var mat=g.city.material[tex]
  check(mat.get_shader_parameter("tiene_huecos"),"Catálogo aplicado "+tex)
  var mask=mat.get_shader_parameter("mapa_huecos").get_image()
  var tabla=mat.get_shader_parameter("datos_huecos").get_image()
  check(mask.get_size()==Vector2i(a.tam[0],a.tam[1]),"Dimensiones "+tex)
  var usados={}
  for y in range(mask.get_height()):
   for x in range(mask.get_width()):
    var id=roundi(mask.get_pixel(x,y).r*255.)
    if id>0:usados[id]=true
  for h in a.huecos:
   var id=int(h.id)
   check(usados.has(id),"Hueco sin máscara "+tex+str(id))
   var p=tabla.get_pixel(id,0)*255.
   var q=tabla.get_pixel(id,1)*255.
   var r=tabla.get_pixel(id,2)*255.
   var rect=[roundi(p.r)*256+roundi(p.g),roundi(q.g)*256+roundi(q.b),roundi(p.b)*256+roundi(q.r),roundi(r.r)*256+roundi(r.g)]
   check(rect==h.rect.map(func(v):return int(v)) and roundi(r.b)==int(h.clase),"Tabla exacta "+tex+str(id))
   counts[h.tipo]=counts.get(h.tipo,0)+1
  total+=a.huecos.size()
 check(g.city.material["mirador_3d"].get_shader_parameter("tiene_huecos"),"Miradores con profundidad")
 var fx=g.get_node("Atmosfera")
 fx.interiores_cristales=0.;fx.proximas.reflejos(g.city.cam)
 for tex in ["centro","palacio","correos","capilla","san_miguel","mirador_3d"]:
  check(is_zero_approx(float(g.city.material[tex].get_shader_parameter("interiores"))),"Interruptor común "+tex)
 fx.interiores_cristales=.88;fx.proximas.reflejos(g.city.cam)
 print("CATÁLOGO ",total," · ",counts," · ",errores," fallos")
 if DisplayServer.get_name()=="headless":quit(errores);return
 var filas=[["ollerias",538,606,2.38,.26],["valenciana",562,510,-2.6,.24],["constitucion",512,531,-2.49,.32],["correos",497,513,-2.56,.19],["espana",482,474,-2.84,.22],["miguel",471,454,1.63,.40]]
 for row in filas:
  g.pos=g.district.place([row[1],row[2]])
  g.yaw=row[3];g.pitch=row[4];g.update_view()
  for fuerza in [0.,.88]:
   fx.interiores_cristales=fuerza;fx.proximas.reflejos(g.city.cam)
   for i in 5:await RenderingServer.frame_post_draw
   check(root.get_texture().get_image().save_png("/tmp/huecos-"+row[0]+("-on" if fuerza>0. else "-off")+".png")==OK,"Captura "+row[0])
 # Inspección cercana de los huecos a partir de las mallas reales.
 var instancias={}
 var candidatos={}
 for m in g.city.find_children("*","MeshInstance3D",true,false):
  if not m.mesh or not m.mesh.get_surface_count():continue
  var mat=m.mesh.surface_get_material(0)
  var tex=""
  for a in catalog:
   if mat==g.city.material[a.atlas]:tex=a.atlas;break
  if tex=="" and mat==g.city.material["mirador_3d"]:tex="centro"
  if tex=="":continue
  var a=catalog.filter(func(x):return x.atlas==tex)[0]
  var arr=m.mesh.surface_get_arrays(0)
  var verts=arr[Mesh.ARRAY_VERTEX];var uv=arr[Mesh.ARRAY_TEX_UV]
  if verts.size()%6!=0:continue
  for i in range(0,verts.size(),6):
   var u0:Vector2=uv[i];var u1:Vector2=uv[i+2]
   var region=Rect2(u0,u1-u0).abs()
   if region.size.x<.0001 or region.size.y<.0001:continue
   var p0:Vector3=m.to_global(verts[i]);var p1:Vector3=m.to_global(verts[i+1]);var p2:Vector3=m.to_global(verts[i+2])
   if (p1-p0).length()<.02 or (p2-p1).length()<.02:continue
   var normal=(p1-p0).cross(p2-p1).normalized()
   if abs(normal.y)>.15:continue
   for h in a.huecos:
    var r=h.rect
    var bounds=Rect2(Vector2(r[0]/a.tam[0],r[1]/a.tam[1]),Vector2((r[2]-r[0])/a.tam[0],(r[3]-r[1])/a.tam[1]))
    var visible=region.intersection(bounds)
    if not visible.has_area() or visible.get_area()<bounds.get_area()*.35:continue
    instancias[h.tipo]=instancias.get(h.tipo,0)+1
    if h.tipo not in ["vivienda","oficina","comercio","cafeteria"] or candidatos.has(h.tipo):continue
    var uu=(visible.get_center()-u0)/(u1-u0)
    var centro=p0+(p1-p0)*uu.x+(p2-p1)*uu.y
    if centro.y>6.8 or centro.y<.6 or (h.tipo=="vivienda" and centro.y<3.):continue
    var n=normal
    var pie=Vector3(centro.x,0.,centro.z)+n*3.4
    if not g.district.inside(Vector2(pie.x,pie.z)):n=-n;pie=Vector3(centro.x,0.,centro.z)+n*3.4
    if not g.district.inside(Vector2(pie.x,pie.z)) or g.district.blocked(pie,.22):continue
    candidatos[h.tipo]=[centro,n,(p1-p0).normalized()]
 print("HUECOS EN PAÑOS DE MALLA ",instancias)
 for tipo in candidatos:
  var centro:Vector3=candidatos[tipo][0];var n:Vector3=candidatos[tipo][1];var u:Vector3=candidatos[tipo][2]
  for lado in [-1.,1.]:
   # Cámara de inspección cercana, a altura de la ventana.
   g.city.cam.global_position=centro+n*2.7+u*lado*.90+Vector3.UP*.13
   g.city.cam.look_at(centro,Vector3.UP)
   fx.proximas.reflejos(g.city.cam)
   for i in 6:await RenderingServer.frame_post_draw
   root.get_texture().get_image().save_png("/tmp/hueco-detalle-"+tipo+("-a" if lado<0. else "-b")+".png")
 # Regresión: cámara pegada a los escaparates, frontal y oblicua.
 # Con UV normalizadas el determinante de los píxeles cercanos queda
 # por debajo del antiguo suelo 1e-8, falseando las medidas del local.
 for tipo in ["comercio","cafeteria"]:
  check(candidatos.has(tipo),"Escaparate cercano "+tipo)
  if not candidatos.has(tipo):continue
  var centro:Vector3=candidatos[tipo][0];var n:Vector3=candidatos[tipo][1];var u:Vector3=candidatos[tipo][2]
  for distancia in [2.7,1.0,.38]:
   for lado in [0.,.65]:
    g.city.cam.global_position=centro+n*distancia+u*lado+Vector3.UP*.15
    g.city.cam.look_at(centro,Vector3.UP)
    fx.proximas.reflejos(g.city.cam)
    for i in 6:await RenderingServer.frame_post_draw
    check(root.get_texture().get_image().save_png("/tmp/hueco-cerca-"+tipo+"-"+str(distancia)+"-"+str(lado)+".png")==OK,"Captura cercana "+tipo)
 print("PROFUNDIDAD · ",errores," fallos")
 quit(errores)
