extends SceneTree
## Modelos originales de arbolado urbano. Genera dos variantes por especie,
## hojas recortadas en mallas fijas y corteza con ramificación real. Sin Blender.
const DEST="res://noche/atrezzo/Arboles3D_Hojas/"
var rng:=RandomNumberGenerator.new()
var tronco:SurfaceTool
var hojas:SurfaceTool

func _initialize():run.call_deferred()

func punto(img:Image,x:int,y:int,c:Color):
 if x>=0 and y>=0 and x<img.get_width() and y<img.get_height():img.set_pixel(x,y,c)

func elipse(img:Image,centro:Vector2,radio:Vector2,giro:float,color:Color):
 var r=ceili(maxf(radio.x,radio.y))+1
 for dy in range(-r,r+1):
  for dx in range(-r,r+1):
   var q=Vector2(dx,dy).rotated(-giro)
   var f=Vector2(q.x/radio.x,q.y/radio.y).length_squared()
   if f>1.:continue
   var luz=.86+.18*(1.-absf(q.y/radio.y))+.09*(q.x/radio.x)+rng.randf_range(-.035,.035)
   var c=Color(color.r*luz,color.g*luz,color.b*luz,1.)
   punto(img,roundi(centro.x)+dx,roundi(centro.y)+dy,c)

func atlas_follaje(jacaranda:bool,semilla:int):
 rng.seed=semilla
 var img=Image.create_empty(256,256,false,Image.FORMAT_RGBA8)
 img.fill(Color(0.13,.19,.085,0.))
 # Cada tile es una rama de follaje irregular: hojas pequeñas y bordes
 # transparentes, con sombras bajo las hojas y variación de verdes/púrpuras.
 for tile in range(4):
  var offset=Vector2((tile%2)*128,(tile/2)*128)
  for n in range(180 if jacaranda else 145):
   var ang=rng.randf()*TAU
   var rr=sqrt(rng.randf())
   var shape=.82+.17*sin(ang*5.+tile)+.12*cos(ang*7.-tile*1.3)
   var pos=offset+Vector2(64,64)+Vector2(cos(ang)*51.,sin(ang)*45.)*rr*shape
   if pos.x<offset.x+8 or pos.x>offset.x+120 or pos.y<offset.y+8 or pos.y>offset.y+120:continue
   var c=Color("344326").lerp(Color("82925a"),rng.randf_range(.15,.80)) if not jacaranda else Color("344628").lerp(Color("799753"),rng.randf_range(.12,.75))
   var a=rng.randf()*TAU
   var tam=rng.randf_range(3.,6.1) if not jacaranda else rng.randf_range(2.4,4.6)
   elipse(img,pos,Vector2(tam,tam*rng.randf_range(.41,.70)),a,c)
  if jacaranda:
   # Inflorescencias pequeñas irregulares (lavanda, malva gris, lila apagado),
   # no grandes círculos de colores completamente sólidos.
   for cluster in range(15+tile*2):
    var ang=rng.randf()*TAU;var rr=sqrt(rng.randf())*.87
    var p=offset+Vector2(64,64)+Vector2(cos(ang)*48.,sin(ang)*43.)*rr
    for n in range(rng.randi_range(5,11)):
     var c=Color("695278").lerp(Color("b5a0ca"),rng.randf_range(.16,.88))
     elipse(img,p+Vector2(rng.randf_range(-6.,6.),rng.randf_range(-5.,5.)),Vector2(rng.randf_range(2.,3.8),rng.randf_range(1.2,2.4)),rng.randf()*TAU,c)
 return ImageTexture.create_from_image(img)

func corteza(jacaranda:bool):
 var img=Image.create_empty(64,128,false,Image.FORMAT_RGBA8)
 for y in range(img.get_height()):
  for x in range(img.get_width()):
   var canal=sin(x*.55+sin(y*.04)*2.+sin(y*.18)*.5)
   var fisura=pow(absf(sin(x*.35+sin(y*.063)*2.1)),12.)
   var d=.065*canal-.10*fisura+rng.randf_range(-.045,.045)
   var c=Color("72645a") if jacaranda else Color("77736a")
   img.set_pixel(x,y,Color(c.r+d,c.g+d,c.b+d,1.))
 return ImageTexture.create_from_image(img)

func material(tex:Texture2D,es_hoja:bool):
 var m=StandardMaterial3D.new()
 m.albedo_texture=tex
 m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
 m.roughness=.97
 if es_hoja:
  m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
  m.alpha_scissor_threshold=.43
  m.cull_mode=BaseMaterial3D.CULL_DISABLED
 return m

func tri(st:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,ua:Vector2,ub:Vector2,uc:Vector2):
 st.set_uv(ua);st.add_vertex(a);st.set_uv(ub);st.add_vertex(b);st.set_uv(uc);st.add_vertex(c)

func quad(st:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,d:Vector3,u:Vector2,v:Vector2):
 tri(st,a,b,c,Vector2(u.x,v.y),Vector2(v.x,v.y),Vector2(v.x,u.y))
 tri(st,a,c,d,Vector2(u.x,v.y),Vector2(v.x,u.y),Vector2(u.x,u.y))

func tubo(a:Vector3,b:Vector3,ra:float,rb:float,lados:int=8):
 var eje=(b-a).normalized()
 var x=eje.cross(Vector3.FORWARD).normalized() if absf(eje.dot(Vector3.FORWARD))<.94 else eje.cross(Vector3.UP).normalized()
 var z=eje.cross(x).normalized()
 var v=maxf(.5,(a-b).length()*.7)
 for j in range(lados):
  var t0=float(j)/lados;var t1=float(j+1)/lados
  var dir0=x*cos(t0*TAU)+z*sin(t0*TAU);var dir1=x*cos(t1*TAU)+z*sin(t1*TAU)
  quad(tronco,a+dir0*ra,a+dir1*ra,b+dir1*rb,b+dir0*rb,Vector2(t0,0),Vector2(t1,v))

func hoja_tarjeta(p:Vector3,ancho:float,alto:float,giro:float, inclinacion:float,cabeceo:float,tile:int):
 # Ejes fijos en espacio local, nunca referenciados a la cámara.
 var base=Basis.from_euler(Vector3(inclinacion,giro,cabeceo))
 var u=base.x*ancho*.5;var v=base.y*alto*.5
 var off=Vector2((tile%2)*.5,(tile/2)*.5)+Vector2(.004,.004)
 quad(hojas,p-u-v,p+u-v,p+u+v,p-u+v,off,off+Vector2(.492,.492))

func follaje(p:Vector3,ancho:float,alto:float,n:int):
 var a=rng.randf()*TAU
 for j in range(n):
  var pos=p+Vector3(rng.randf_range(-.19,.19),rng.randf_range(-.18,.18),rng.randf_range(-.19,.19))
  hoja_tarjeta(pos,ancho*rng.randf_range(.85,1.12),alto*rng.randf_range(.82,1.13),a+j*PI/float(n),rng.randf_range(-.36,.42),rng.randf_range(-.22,.22),rng.randi_range(0,3))

func construir(nombre:String,jacaranda:bool,semilla:int,bur:StandardMaterial3D,foll:StandardMaterial3D):
 rng.seed=semilla
 tronco=SurfaceTool.new();tronco.begin(Mesh.PRIMITIVE_TRIANGLES);tronco.set_smooth_group(-1);tronco.set_material(bur)
 hojas=SurfaceTool.new();hojas.begin(Mesh.PRIMITIVE_TRIANGLES);hojas.set_smooth_group(-1);hojas.set_material(foll)
 # Tronco irregular, raíces bajas, bifurcación y ramas tridimensionales.
 var p0=Vector3.ZERO
 var p1=Vector3(rng.randf_range(-.08,.08),.65,rng.randf_range(-.06,.06))
 var p2=Vector3(rng.randf_range(-.13,.13),1.70,rng.randf_range(-.10,.10))
 var p3=Vector3(rng.randf_range(-.24,.24),2.6 if jacaranda else 3.2,rng.randf_range(-.24,.24))
 var p4=Vector3(rng.randf_range(-.25,.25),3.7 if jacaranda else 4.7,rng.randf_range(-.25,.25))
 tubo(p0,p1,.27,.19);tubo(p1,p2,.19,.15);tubo(p2,p3,.15,.11);tubo(p3,p4,.11,.047)
 for i in range(5):
  var a=TAU*i/5.+rng.randf_range(-.4,.4)
  var root=Vector3(cos(a)*.37,.015,sin(a)*.37)
  tubo(p0+Vector3.UP*.29,root,.105,.018,6)
 var count=7 if jacaranda else 8
 for i in range(count):
  var a=TAU*i/count+rng.randf_range(-.32,.32)
  var dir=Vector3(cos(a),0,sin(a))
  var ancho=rng.randf_range(1.50,2.15) if jacaranda else rng.randf_range(1.25,1.92)
  var base=p2.lerp(p3,rng.randf_range(.12,.84))
  var medio=base+dir*ancho*.52+Vector3.UP*rng.randf_range(.42,.85)
  var fin=base+dir*ancho+Vector3.UP*rng.randf_range(1.0,1.9)
  tubo(base,medio,.082,.054,7);tubo(medio,fin,.054,.021,7)
  for j in range(3):
   var b=a+rng.randf_range(-.9,.9)
   var vr=Vector3(cos(b),0,sin(b))
   var q=medio.lerp(fin,rng.randf_range(.4,.87))+vr*rng.randf_range(.43,.71)+Vector3.UP*rng.randf_range(.24,.57)
   tubo(medio.lerp(fin,.36+j*.15),q,.031,.009,5)
   follaje(q+Vector3.UP*.21,rng.randf_range(1.45,1.9),rng.randf_range(1.18,1.65),3)
  follaje(fin+Vector3.UP*.35,2.02 if jacaranda else 1.94,1.55,3)
 # Corona superior, discontinua para permitir ver ramas y cielo entre hojas.
 for i in range(5):
  var a=TAU*i/5.+rng.randf_range(-.35,.35)
  var p=p4+Vector3(cos(a)*rng.randf_range(.46,.79),rng.randf_range(.25,.68),sin(a)*rng.randf_range(.46,.79))
  tubo(p3.lerp(p4,.62),p,.035,.01,6)
  follaje(p,1.7 if jacaranda else 1.92,1.6,3)
 tronco.generate_normals();var m=tronco.commit();hojas.generate_normals();hojas.commit(m)
 var ruta=DEST+nombre+".res"
 var err=ResourceSaver.save(m,ruta,ResourceSaver.FLAG_COMPRESS)
 if err!=OK:push_error("No se pudo guardar "+ruta);return
 var escena="[gd_scene load_steps=2 format=3]\n\n[ext_resource type=\"ArrayMesh\" path=\"%s\" id=\"1\"]\n\n[node name=\"%s\" type=\"MeshInstance3D\"]\nmesh = ExtResource(\"1\")\ncast_shadow = 0\n"%[ruta,nombre]
 var f=FileAccess.open(DEST+nombre+".tscn",FileAccess.WRITE);f.store_string(escena);f.close()
 print(nombre," AABB ",m.get_aabb()," · triángulos ",m.surface_get_array_len(0)/3+m.surface_get_array_len(1)/3)

func run():
 for especie in [false,true]:
  rng.seed=1209 if especie else 6745
  var nombre="Jacaranda" if especie else "Almez"
  var bur=material(corteza(especie),false)
  var fol=material(atlas_follaje(especie,4210 if especie else 7820),true)
  ResourceSaver.save(bur,DEST+nombre+"Corteza.res",ResourceSaver.FLAG_COMPRESS|ResourceSaver.FLAG_CHANGE_PATH)
  ResourceSaver.save(fol,DEST+nombre+"Follaje.res",ResourceSaver.FLAG_COMPRESS|ResourceSaver.FLAG_CHANGE_PATH)
  for i in range(2):construir(nombre+str(i+1),especie,9626+i*250+int(especie)*1003,bur,fol)
 quit()
