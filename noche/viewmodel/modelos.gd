extends RefCounted
## Modelos visuales ficticios de primera persona. Escala artística; no representan
## componentes funcionales ni la ingeniería de armas reales. Frente local = -Z.
const LAYER=1<<18
static var _mats:Dictionary={}

static func _mat(key:String,col:Color,metal:float=0.,rough:float=.93)->StandardMaterial3D:
 if _mats.has(key):return _mats[key]
 var mat:=StandardMaterial3D.new()
 var img:=Image.create_empty(32,32,false,Image.FORMAT_RGBA8)
 var rand:=RandomNumberGenerator.new()
 rand.seed=abs(key.hash())
 var grain:=.038 if key.begins_with("piel") else (.035 if metal>0. else .07)
 for y in range(32):
  for x in range(32):
   var d:=rand.randf_range(-grain,grain)
   if key=="madera":
    d+=.065*sin(float(x)*.82+sin(float(y)*.12)*1.5)
   elif key.begins_with("tela"):
    d+=.032*float((x+y)%2)
   elif metal>0.:
    d+=.018*sin(float(y)*1.4)
   img.set_pixel(x,y,Color(clampf(col.r+d,0.,1.),clampf(col.g+d,0.,1.),clampf(col.b+d,0.,1.),1.))
 mat.albedo_texture=ImageTexture.create_from_image(img)
 mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
 mat.roughness=rough
 mat.metallic=metal
 mat.cull_mode=BaseMaterial3D.CULL_BACK
 # La noche usa adaptación y luces muy apagadas. Un rebote mínimo, del propio
 # tono del material, conserva piel/madera/metal sin convertir la malla en un
 # sprite brillante. El volumen sigue sombreado por el motor.
 if key.begins_with("piel") or key=="madera" or metal>0.:
  mat.emission_enabled=true
  mat.emission=col
  mat.emission_energy_multiplier=.12 if key.begins_with("piel") else (.17 if key=="madera" else .11)
 _mats[key]=mat
 return mat

static func _m(key:String)->StandardMaterial3D:
 match key:
  "acero":return _mat(key,Color(.30,.32,.31),.30,.62)
  "metal":return _mat(key,Color(.23,.25,.23),.24,.72)
  "borde":return _mat(key,Color(.35,.36,.33),.25,.78)
  "oscuro":return _mat(key,Color(.105,.115,.109),.08,.94)
  "negro":return _mat(key,Color(.035,.044,.040),0.,.99)
  "madera":return _mat(key,Color(.36,.225,.126),.02,.84)
  "piel":return _mat(key,Color(.61,.43,.33),0.,.86)
  "piel_oscura":return _mat(key,Color(.54,.36,.25),0.,.90)
  "piel_uña":return _mat(key,Color(.62,.44,.38),0.,.88)
  "tela":return _mat(key,Color(.25,.275,.25),0.,.98)
  "tela_borde":return _mat(key,Color(.16,.18,.17),0.,.98)
  "tela_costura":return _mat(key,Color(.33,.34,.30),0.,.94)
  "naranja":return _mat(key,Color(.45,.24,.10),0.,.91)
  "verde":return _mat(key,Color(.27,.34,.26),0.,.91)
  "laton":return _mat(key,Color(.46,.36,.17),.25,.86)
  _:return _mat(key,Color(.22,.23,.22))

static func _attach(par:Node3D,mesh:Mesh,mat:Material,at:Vector3=Vector3.ZERO,name_:String="Malla")->MeshInstance3D:
 var piece:=MeshInstance3D.new()
 piece.name=name_
 piece.mesh=mesh
 piece.material_override=mat
 piece.position=at
 piece.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 piece.layers=LAYER
 par.add_child(piece)
 return piece

# Prismas de bordes quebrados/facetados, sin siluetas de cubos perfectos.
static func _chamfer(par:Node3D,at:Vector3,size_:Vector3,key:String,bevel:float=.006,name_:String="Malla")->MeshInstance3D:
 var sx:=size_.x*.5;var sy:=size_.y*.5
 var k:=minf(bevel,minf(sx*.45,sy*.45))
 var verts:Array[Vector3]=[]
 for z in [-size_.z*.5,size_.z*.5]:
  for xy in [Vector2(-sx+k,-sy),Vector2(sx-k,-sy),Vector2(sx,-sy+k),Vector2(sx,sy-k),Vector2(sx-k,sy),Vector2(-sx+k,sy),Vector2(-sx,sy-k),Vector2(-sx,-sy+k)]:
   verts.append(Vector3(xy.x,xy.y,z))
 var st:=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for i in range(8):
  var j:=(i+1)%8
  _quad(st,verts[i],verts[i+8],verts[j+8],verts[j])
 for i in range(1,7):
  _tri(st,verts[0],verts[i+1],verts[i],Vector2.ZERO,Vector2(1,1),Vector2(1,0))
  _tri(st,verts[8],verts[i+8],verts[i+9],Vector2.ZERO,Vector2(1,0),Vector2(1,1))
 st.generate_normals()
 return _attach(par,st.commit(),_m(key),at,name_)

static func _tri(st:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,ua:Vector2,ub:Vector2,uc:Vector2)->void:
 st.set_uv(ua);st.add_vertex(a)
 st.set_uv(ub);st.add_vertex(b)
 st.set_uv(uc);st.add_vertex(c)
static func _quad(st:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,d:Vector3)->void:
 _tri(st,a,b,c,Vector2(0,0),Vector2(0,1),Vector2(1,1))
 _tri(st,a,c,d,Vector2(0,0),Vector2(1,1),Vector2(1,0))

static func _box(par:Node3D,at:Vector3,size_:Vector3,key:String,name_:String="Detalle")->MeshInstance3D:
 var m:=BoxMesh.new();m.size=size_
 return _attach(par,m,_m(key),at,name_)

static func _oval(par:Node3D,at:Vector3,size_:Vector3,key:String,name_:String="Malla anatómica")->MeshInstance3D:
 var m:=SphereMesh.new();m.radius=.5;m.height=1.;m.radial_segments=11;m.rings=6
 var p:=_attach(par,m,_m(key),at,name_)
 p.scale=size_
 return p

static func _tube(par:Node3D,a:Vector3,b:Vector3,r1:float,r2:float,key:String,n:int=9,name_:String="Tramo")->MeshInstance3D:
 var v:=b-a
 var m:=CylinderMesh.new()
 m.bottom_radius=r1;m.top_radius=r2;m.height=v.length();m.radial_segments=n;m.rings=0
 var p:=_attach(par,m,_m(key),(a+b)*.5,name_)
 var up:=v.normalized()
 var axis:=Vector3.RIGHT
 if absf(up.dot(axis))>.96:axis=Vector3.FORWARD
 var side:=axis.cross(up).normalized()
 var x:=up.cross(side).normalized()
 p.basis=Basis(x,up,side)
 return p

# Una mano con palma, pulgar y cuatro dedos modelados. Las curvaturas
# y nudillos se dibujan como volúmenes pequeños, deliberadamente facetados.
static func _dedo(par:Node3D,pts:Array[Vector3],r:float,key:String)->void:
 for i in range(pts.size()-1):
  var a:=pts[i];var b:=pts[i+1]
  var seg:=_oval(par,(a+b)*.5,Vector3.ONE,key,"Falange")
  var eje:=(b-a).normalized()
  var lateral:=Vector3.RIGHT if absf(eje.dot(Vector3.RIGHT))<.96 else Vector3.FORWARD
  var lado:=lateral.cross(eje).normalized()
  var ancho:=r*(1.9-i*.20)
  seg.basis=Basis(eje.cross(lado).normalized()*ancho,eje*((b-a).length()+r*1.35),lado*ancho)
  _oval(par,pts[i+1],Vector3.ONE*r*(1.9-i*.22),key,"Nudillo")


static func pulso(par:Node3D,a:Vector3,b:Vector3,ancho:float=.055)->void:
 # Manga larga de gabardina, muñeca de piel visible, puño con costura opaca.
 _tube(par,a,a.lerp(b,.78),ancho*1.45,ancho,"tela",8,"Manga")
 _tube(par,a.lerp(b,.73),a.lerp(b,.83),ancho*1.08,ancho*1.08,"tela_borde",8,"Puño")
 _tube(par,a.lerp(b,.825),a.lerp(b,.845),ancho*1.03,ancho*.96,"tela_costura",8,"Costura")
 _tube(par,a.lerp(b,.83),b,ancho*.80,ancho*.65,"piel",8,"Muñeca")
 # Costura longitudinal sutil para que la manga no parezca un cilindro liso.
 var lateral:=Vector3(ancho*.73,ancho*.32,0)
 _tube(par,a.lerp(b,.12)+lateral,a.lerp(b,.72)+lateral*.8,.0023,.0017,"tela_costura",5,"Costura manga")

static func mano_derecha(par:Node3D,root:Vector3)->Node3D:
 var h:=Node3D.new();h.name="ManoDerecha";h.position=root;par.add_child(h)
 # Palma orientada verticalmente hacia el cuerpo del arma; nudillos por delante.
 _oval(h,Vector3(.025,-.044,.015),Vector3(.058,.080,.055),"piel","Palma")
 for i in range(4):
  var y:=-.022-i*.018
  _dedo(h,[Vector3(.040,y,.016),Vector3(.046,y,-.022),Vector3(.021,y,-.047),Vector3(-.005,y,-.048)],.0118 if i<2 else .0104,"piel")
 # Pulgar largo apoyado en el lateral, no dedo flotante.
 _dedo(h,[Vector3(.034,-.004,.036),Vector3(.012,.009,.012),Vector3(-.021,.001,-.020)],.013,"piel")
 _oval(h,Vector3(.033,-.038,.036),Vector3(.035,.052,.022),"piel","Base pulgar")
 return h

static func mano_izquierda(par:Node3D,root:Vector3)->Node3D:
 var h:=Node3D.new();h.name="ManoIzquierda";h.position=root;par.add_child(h)
 _oval(h,Vector3(-.018,-.033,.009),Vector3(.068,.056,.092),"piel","Palma soporte")
 for i in range(4):
  var z:=.043-i*.023
  _dedo(h,[Vector3(-.031,-.040,z),Vector3(.003,-.051,z),Vector3(.034,-.037,z),Vector3(.042,-.010,z)],.011,"piel")
 _dedo(h,[Vector3(-.031,-.018,.043),Vector3(-.045,.004,.013),Vector3(-.028,.002,-.027)],.013,"piel")
 return h

# Recursos artísticos de terceros aprobados por el usuario. Las mallas son
# solamente decoración visual, sin relación con las reglas de combate.
static func _arma_externa(root:Node3D,kind:int)->bool:
 var escena:PackedScene
 var tex:Texture2D
 var escala:float
 var giro:=Vector3.ZERO
 var offset:=Vector3.ZERO
 if kind==1:
  escena=preload("res://noche/viewmodel/externos/dexter/Shotgun_PSX_V2.0.fbx")
  tex=preload("res://noche/viewmodel/externos/dexter/ShotgunBakeV2.0_256px.png")
  escala=.095;offset=Vector3(-.006,-.035,-.065)
 elif kind==0:
  escena=preload("res://noche/viewmodel/externos/syntaxes/b92-style.fbx")
  tex=preload("res://noche/viewmodel/externos/syntaxes/b92.jpg")
  escala=1.15;giro.y=PI/2.;offset=Vector3(0,.018,.024)
 else:return false
 var modelo:=escena.instantiate() as Node3D
 modelo.name="RecursoArtista"
 root.add_child(modelo)
 modelo.scale=Vector3.ONE*escala
 modelo.rotation=giro
 modelo.position=offset
 for node in modelo.find_children("*","MeshInstance3D",true,false):
  var m:=node as MeshInstance3D
  var material:=StandardMaterial3D.new()
  material.albedo_texture=tex
  material.albedo_color=Color(.55,.55,.55) if kind==0 else Color(.77,.74,.71)
  material.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
  material.roughness=.89
  material.metallic=.08
  m.material_override=material
  m.layers=LAYER
  m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 return true

static func arma(kind:int)->Node3D:
 var root:=Node3D.new()
 root.name="ArmaVisual"
 var action:=Node3D.new();action.name="ParteMovil";root.add_child(action)
 if _arma_externa(root,kind):return root
 match kind:
  0:
   # Silueta de pistola de servicio ficticia, masa oscura con pequeños cantos.
   _chamfer(root,Vector3(0,.015,-.075),Vector3(.070,.045,.255),"oscuro",.007,"Cuerpo")
   _chamfer(action,Vector3(0,.049,-.081),Vector3(.066,.056,.258),"acero",.009,"Bloque superior")
   var g:=_chamfer(root,Vector3(0,-.055,.006),Vector3(.055,.117,.086),"oscuro",.010,"Empuñadura visual")
   g.rotation.x=-.19
   _chamfer(root,Vector3(0,-.118,.014),Vector3(.061,.012,.084),"negro",.004,"Base")
   _chamfer(action,Vector3(0,.049,-.214),Vector3(.052,.038,.009),"metal",.006,"Frente")
   _chamfer(action,Vector3(0,.083,-.183),Vector3(.012,.015,.022),"negro",.002,"Mira visual")
   for s in [-1,1]:
    _box(action,Vector3(float(s)*.023,.083,.032),Vector3(.015,.014,.025),"oscuro","Mira posterior")
    for j in range(5):_box(action,Vector3(float(s)*.033,.049,.004+j*.009),Vector3(.002,.026,.004),"oscuro","Textura de relieve")
   # Forma curvada decorativa y sombreada debajo del cuerpo; no mecánica funcional.
   _tube(root,Vector3(0,-.008,-.020),Vector3(0,-.054,-.074),.011,.010,"oscuro",7,"Arco visual")
   _tube(root,Vector3(0,-.054,-.074),Vector3(0,-.054,-.015),.010,.010,"oscuro",7,"Arco visual")
  1,4:
   # Arma larga ficticia de masas leíbles: madera oscurecida y acero pavonado.
   var largo:=.64 if kind==1 else .83
   _chamfer(root,Vector3(0,.032,-.10),Vector3(.093,.082,.30),"metal",.012,"Cuerpo superior")
   _chamfer(root,Vector3(0,-.012,-.075),Vector3(.086,.048,.29),"madera",.010,"Caja madera")
   _chamfer(root,Vector3(0,-.055,.102),Vector3(.076,.112,.175),"madera",.013,"Empuñadura madera")
   var culata:=_chamfer(root,Vector3(0,-.042,.22),Vector3(.084,.102,.22),"madera",.015,"Culata")
   culata.rotation.x=-.15
   _chamfer(root,Vector3(0,-.018,.327),Vector3(.08,.121,.023),"oscuro",.007,"Cantonera")
   _tube(root,Vector3(0,.055,-.23),Vector3(0,.055,-largo),.027,.023,"acero",10,"Perfil largo")
   _tube(root,Vector3(0,.014,-.23),Vector3(0,.014,-largo*.87),.024,.020,"metal",9,"Perfil inferior")
   _chamfer(action,Vector3(0,-.006,-.40),Vector3(.096,.069,.205),"madera",.012,"Guardamanos visual")
   for j in range(6):
    for s in [-1,1]:_box(action,Vector3(float(s)*.048,-.006,-.48+j*.028),Vector3(.004,.033,.007),"oscuro","Entalladura")
   _box(root,Vector3(0,.095,-.17),Vector3(.02,.016,.024),"oscuro","Mira visual")
   _box(root,Vector3(0,.087,-largo+.033),Vector3(.010,.012,.017),"oscuro","Mira lejana")
  2,3:
   # Herramientas de campo, formas visuales simplificadas; conservan el modo.
   _tube(root,Vector3(0,0,.12),Vector3(0,.068,-.79),.027,.024,"acero",8,"Pértiga")
   _chamfer(root,Vector3(0,-.017,.09),Vector3(.112,.118,.185),"oscuro",.015,"Motor")
   _chamfer(root,Vector3(0,.030,.11),Vector3(.129,.085,.134),"naranja" if kind==2 else "verde",.012,"Carcasa")
   _chamfer(root,Vector3(0,-.065,-.095),Vector3(.11,.055,.095),"oscuro",.010,"Agarre")
   if kind==2:
    var d:=CylinderMesh.new();d.top_radius=.102;d.bottom_radius=.112;d.height=.021;d.radial_segments=12
    _attach(action,d,_m("metal"),Vector3(0,.057,-.81),"Disco visual")
   else:
    for s in [-1,1]:
     for j in range(6):
      _tube(action,Vector3(float(s)*.018,.07,-.77),Vector3(float(s)*(.08+j*.012),.08,-.85-j*.018),.009,.006,"oscuro",5,"Dedos flexibles visuales")
  _:
   # Mechero en el sótano: carcasa metálica abierta, llama modelada aparte.
   _chamfer(root,Vector3(0,-.02,0),Vector3(.07,.097,.043),"acero",.009,"Mechero")
   _chamfer(root,Vector3(0,.046,0),Vector3(.058,.034,.037),"borde",.006,"Boca")
   var tapa:=_chamfer(root,Vector3(.045,.048,.005),Vector3(.042,.065,.044),"metal",.004,"Tapa")
   tapa.rotation.z=-.52
   _box(root,Vector3(0,.065,0),Vector3(.015,.018,.014),"negro","Centro")
 return root

static func destello(par:Node3D,at:Vector3,size_:float=.05)->Node3D:
 var n:=Node3D.new();n.name="Destello";n.position=at;par.add_child(n)
 var mat:=StandardMaterial3D.new()
 mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 mat.albedo_color=Color(1.,.62,.26)
 mat.emission_enabled=true;mat.emission=Color(1.,.48,.13);mat.emission_energy_multiplier=1.25
 var core:=SphereMesh.new();core.radius=size_*.31;core.height=size_*.68;core.radial_segments=7;core.rings=4
 _attach(n,core,mat,Vector3.ZERO,"Núcleo")
 for j in range(4):
  var c:=CylinderMesh.new();c.bottom_radius=size_*.19;c.top_radius=0.;c.height=size_;c.radial_segments=5;c.rings=0
  var p:=_attach(n,c,mat,Vector3.ZERO,"Lengua")
  p.rotation.z=float(j)*TAU/4.
 n.hide()
 return n
