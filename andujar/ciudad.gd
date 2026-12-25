@tool
extends Node3D
# Ground positions in metres, +X east, -Z north. Sprite sheets are read-only.
const ROOT="res://andujar/"
const M=12.0
const UP=Vector3.UP
var cam=Camera3D.new()
var route
var margin=preload("res://andujar/margen.gd").new()
var shops=[]
var fires=[]
var heat
var pavimento_centro := false
var atlas={}
var material={}
var batches={}
var origin=Vector2.ZERO
var billboard_count=0
var portal_start=INF
var portal_exit=INF

func xyz(p,h=0.0):
 return Vector3(p.x/M,h,p.y/M)

func setup(game):
 route=game.route
 pavimento_centro=game.has_node("Centro") or game.has_method("preview")
 if not game.has_method("draw_arena"):
  margin.build(route)
  build_heat()
 if not (game.has_node("Atmosfera") or game.has_node("../Atmosfera")):
  var env=Environment.new()
  env.background_mode=Environment.BG_SKY
  env.sky=Sky.new()
  var sky_material=ShaderMaterial.new()
  sky_material.shader=preload("res://andujar/cielo.gdshader")
  env.sky.sky_material=sky_material
  env.fog_enabled=true
  env.fog_mode=Environment.FOG_MODE_DEPTH
  env.fog_depth_begin=8
  env.fog_depth_end=74
  env.fog_density=0.97
  env.fog_light_color=Color("301f35")
  env.fog_sky_affect=0
  cam.environment=env
 cam.near=0.1
 cam.far=129
 add_child(cam)
 cam.current=true
 # El centro tiene su propio arbolado, vehículos y atrezzo en la escena.
 var sheets=["palacio","san_miguel","capilla","asfalto","marmol","adoquin","baldosa","cesped","granito","correos"]
 if not game.has_node("Centro"):
  sheets.append_array(["fleming","hortelano","jamuga","tiendas","parque","arboles","hitos","casas","coches","publico"])
  atlas["ofrenda"]=load("res://noche/ofrenda_real.png")
 sheets.append("ventana_iglesia")
 for n in sheets:
  if ResourceLoader.exists(ROOT+"atlas/"+n+".png"):atlas[n]=load(ROOT+"atlas/"+n+".png")
 if game.has_method("draw_arena"):game.draw_arena(self)
 else:build_course(game)
 for key in batches:
  var group=batches[key]
  var mesh=MeshInstance3D.new()
  mesh.mesh=group.commit()
  mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  mesh.visibility_range_end=112 if key.begins_with("bill_") else 125
  if key.begins_with("bill_"):mesh.extra_cull_margin=8.0
  add_child(mesh)
 print("Spr. 3D ",billboard_count," · lotes totales ",batches.size())
 batches.clear()
 if not "--geometry-test" in OS.get_cmdline_user_args():
  margin.cells.clear()
  margin.sprites.clear()
  margin.walls.clear()

func region(n):
 return Rect2(0.5*(int(n)%2)+.002,.5*int(n/2)+.002,.496,.496)

# Compensa el azul de la luna para que la piedra de los monumentos siga siendo piedra.
const GANANCIA={"palacio":Vector3(1.50,1.32,1.10),"capilla":Vector3(1.55,1.38,1.20),"correos":Vector3(1.18,1.10,1.),"san_miguel":Vector3(1.70,1.48,1.25)}
# Piezas de cada lámina de suelo: columnas, filas, desfase entre filas y damero.
# Con eso el shader reparte piezas distintas y el dibujo no se repite.
const SUELOS={"asfalto":Vector4.ZERO,"cesped":Vector4.ZERO,"marmol":Vector4(4,4,0,1),"baldosa":Vector4(6,6,0,0),"adoquin":Vector4(8,12,.5,0),"granito":Vector4(2,4,.5,0)}
const FACADES=["centro","fleming","casas","tiendas","palacio","capilla","correos","san_miguel","ventana_iglesia"]
const SURFACES="res://andujar/materiales/"
const MASONRY=["ladrillo","sillar","caliza"]

func facade_material(tex):
 var mat=ShaderMaterial.new()
 mat.shader=preload("res://noche/fachada.gdshader")
 mat.set_shader_parameter("residencial",tex=="centro")
 mat.set_shader_parameter("surfaces",preload("res://andujar/materiales/superficies.png"))
 mat.set_shader_parameter("heat",heat)
 mat.set_shader_parameter("noche_cine",1. if pavimento_centro else 0.)
 if tex in MASONRY:
  mat.set_shader_parameter("surface_kind",2 if tex=="caliza" else 1)
  mat.set_shader_parameter("limestone",0.0 if tex=="ladrillo" else 1.0)
  if tex!="ladrillo":
   mat.set_shader_parameter("sheet",load(SURFACES+tex+".png"))
   mat.set_shader_parameter("obra",2.5 if tex=="sillar" else 1.7)
   mat.set_shader_parameter("ganancia",Vector3(1.40,1.22,1.02))
 elif tex=="ventana_iglesia":
  mat.set_shader_parameter("sheet",atlas[tex])
  mat.set_shader_parameter("relief",load(SURFACES+"plano.png"))
  mat.set_shader_parameter("limestone",.45)
  mat.set_shader_parameter("ganancia",Vector3(1.45,1.27,1.08))
 else:
  mat.set_shader_parameter("sheet",atlas[tex])
  mat.set_shader_parameter("relief",load(SURFACES+tex+"_relieve.png"))
  if pavimento_centro and tex in ["centro","correos","capilla"]:
   mat.set_shader_parameter("tiene_cristales",true)
   mat.set_shader_parameter("mascara_cristales",load(SURFACES+tex+"_cristales.png"))
  if pavimento_centro and tex in ["centro","correos","palacio","capilla","san_miguel"]:
   mat.set_shader_parameter("tiene_huecos",true)
   mat.set_shader_parameter("mapa_huecos",load(SURFACES+tex+"_huecos.png"))
   mat.set_shader_parameter("datos_huecos",load(SURFACES+tex+"_huecos_datos.png"))
  mat.set_shader_parameter("limestone",0.45 if tex in GANANCIA else 0.0)
  mat.set_shader_parameter("ganancia",GANANCIA.get(tex,Vector3.ONE))
 return mat

func lote(tex,centre):
 var key=tex+"_%d_%d"%[floori(centre.x/30),floori(centre.z/30)]
 if not batches.has(key):
  var st=SurfaceTool.new()
  st.begin(Mesh.PRIMITIVE_TRIANGLES)
  if not material.has(tex):
   if tex in FACADES or tex in MASONRY:
    material[tex]=facade_material(tex)
   elif pavimento_centro and tex in SUELOS:
    var mat=ShaderMaterial.new()
    mat.shader=preload("res://noche/pavimento_humedo.gdshader")
    mat.set_shader_parameter("sheet",atlas[tex])
    mat.set_shader_parameter("piezas",SUELOS[tex])
    mat.set_shader_parameter("encharca",0. if tex=="cesped" else 1.)
    mat.set_shader_parameter("heat",heat)
    mat.set_shader_parameter("noche_cine",1.)
    mat.set_shader_parameter("grano",preload("res://andujar/materiales/superficies.png"))
    material[tex]=mat
   else:
    var mat=ShaderMaterial.new()
    mat.shader=preload("res://noche/piedra.gdshader")
    mat.set_shader_parameter("plain",tex in ["","farol"])
    mat.set_shader_parameter("altar",tex in ["ofrenda","farol"])
    mat.set_shader_parameter("blade",tex=="banderola")
    mat.set_shader_parameter("street",tex in SUELOS or tex.contains("suelo"))
    if tex not in ["","farol"]:mat.set_shader_parameter("sheet",atlas["fleming" if tex=="banderola" else tex])
    mat.set_shader_parameter("heat",heat)
    mat.set_shader_parameter("noche_cine",1. if pavimento_centro else 0.)
    material[tex]=mat
  st.set_material(material[tex])
  batches[key]=st
 return batches[key]

func triangulo_pavimento(tex,ps:PackedVector3Array,uvs:PackedVector2Array,col:Color):
 var tile=lote(tex,(ps[0]+ps[1]+ps[2])/3.)
 var normal=(ps[1]-ps[0]).cross(ps[2]-ps[0]).normalized()
 if normal.y<0.:normal=-normal
 for i in 3:
  tile.set_color(col)
  tile.set_uv(uvs[i])
  tile.set_normal(normal)
  tile.add_vertex(ps[i])

func quad(tex,a,b,c,d,uv,col=Color.WHITE):
 var tile=lote(tex,(a+c)*.5)
 var positions=[a,b,c,d]
 var coords=[uv.position,Vector2(uv.end.x,uv.position.y),uv.end,Vector2(uv.position.x,uv.end.y)]
 for i in [0,1,2,0,2,3]:
  tile.set_color(col)
  tile.set_uv(coords[i])
  if pavimento_centro and tex in SUELOS:tile.set_normal(Vector3.UP)
  tile.add_vertex(positions[i])

func billboard(tex,p,h,uv,col):
 # Quad dimensions derive from the sampled area. No horizontal stretching.
 var w=h*absf(uv.size.x/uv.size.y)*atlas[tex].get_width()/atlas[tex].get_height()
 # Reserve the disc swept out by the complete rotating rectangle, even on bends.
 var gap=margin.gap(p)
 if gap<w*.5+.2:
  var centre=xyz(route.path.get_closest_point(Vector2(p.x,p.z)*M))
  var outward=centre.direction_to(Vector3(p.x,0,p.z))
  var push=minf(w*.5+.24-gap,2.4 if tex!="publico" else .62)
  p+=outward*push
  gap=margin.gap(p)
  if gap<w*.5+.2:
   var scale_factor=(gap-.2)*2/w
   if scale_factor<.53:
    margin.skipped+=1
    return null
   h*=scale_factor
   w*=scale_factor
  margin.moved+=1
 margin.sprites.append([p,w*.5,tex])
 var name_key="bill_"+tex
 var key=name_key+"_%d_%d"%[floori(p.x/30),floori(p.z/30)]
 if not batches.has(key):
  var st=SurfaceTool.new()
  st.begin(Mesh.PRIMITIVE_TRIANGLES)
  if not material.has(name_key):
   var mat=ShaderMaterial.new()
   mat.shader=preload("res://andujar/cartel.gdshader")
   mat.set_shader_parameter("sheet",atlas[tex])
   mat.set_shader_parameter("heat",heat)
   material[name_key]=mat
  st.set_material(material[name_key])
  batches[key]=st
 var builder=batches[key]
 var corners=[Vector2(0,0),Vector2(1,0),Vector2(1,1),Vector2(0,1)]
 for i in [0,1,2,0,2,3]:
  var corner=corners[i]
  var dx=(corner.x-.5)*w
  builder.set_color(col)
  builder.set_uv(uv.position+uv.size*corner)
  builder.set_uv2(Vector2(dx,0))
  builder.add_vertex(p+Vector3(dx,h*(1.0-corner.y),0))
 billboard_count+=1
 return p

func wall(tex,p,dir,w,h,uv,col=Color.WHITE,overhead=false):
 if tex in ["parque","arboles","publico"] or (tex=="hitos" and uv.position.y>.48):
  billboard(tex,p,h,uv,col)
  return
 var r=dir*w*0.5
 if tex!="correos" and not overhead:
  if not margin.fits(p-r,p+r,.08):
   margin.skipped+=1
   return false
  margin.walls.append([p-r,p+r,tex])
 quad(tex,p-r+UP*h,p+r+UP*h,p+r,p-r,uv,col)

func horizontal(tex,p,w,h,ang,uv,col=Color.WHITE):
 var r=Vector3.RIGHT.rotated(UP,-ang)*w*.5
 var v=Vector3.BACK.rotated(UP,-ang)*h*.5
 quad(tex,p-r-v,p+r-v,p+r+v,p-r+v,uv,col)

func scenery(o):
 var tex=o[0]
 var n=int(o[1])
 var pt=origin+Vector2(o[2],o[3])
 var p=xyz(pt)
 var s=route.progress(pt)
 var dist=route.center(s).distance_to(pt)/M
 if dist>56 or (route.join_points.size()>1 and s*route.longitudinal+route.start>route.join_points[0]-35):return
 var angle=deg_to_rad(o[6])
 var right=Vector3.RIGHT.rotated(UP,-route.direction(s))
 var w=o[4]/M
 var h=o[5]/M
 var uv=region(n)
 if o[9]:
  uv.position.x+=uv.size.x
  uv.size.x*=-1
 match tex:
  "casas":
   # 3D elevations come from measured block edges, never from overhead footprints.
   return
  "coches":
   if not atlas.has("publico"):return
   if dist<5.3 or margin.gap(p)<1.3:return
   var idx=0 if n in [0,3] else 1
   var road=route.direction(s)
   var arrow=Vector3.FORWARD.rotated(UP,-road)
   horizontal("",p+UP*.025,1.65,1.25,road,Rect2(),Color("473e50"))
   var tint=Color.WHITE if n!=2 else Color("89b5d8")
   wall("publico",p+arrow*.03,right,2.51,1.56,Rect2(.5*idx,0.095,.5,.317),tint)
  "hitos":
   if n==0:
    horizontal(tex,p+UP*.04,w,h,angle,uv)
    for i in range(4):
     var pos=p+Vector3((i%2-.5)*8,0,(int(i/2)-.5)*8)
     ramp(pos,angle+i*PI*.5)
   elif n==1:wall(tex,p,Vector3.RIGHT.rotated(UP,-angle*.60),8,5.6,Rect2(.501,.056,.495,.357))
   else:wall(tex,p,right,w,h,uv)
  "arboles":
   if w>4:
    var tree=1 if n==1 else 0
    wall("parque",p,right,w*.94,h*1.14,region(tree),Color("eaefff") if n==2 else Color.WHITE)
    if n==3:wall(tex,p+UP*h*.28+Vector3.BACK*.13,right,w*.94,h*.76,uv)
   else:wall(tex,p,right,w,h*.79,uv)
  "parque":
   if dist<4.2:return
   if n==0 and posmod(int(o[2]),3)==1:
    wall("arboles",p+UP*1.45,right,w*.88,h*.79,region(2))
    wall("",p,right,.36,2.6,Rect2(),Color("67412e"))
   else:wall(tex,p,right,w,minf(h,3.35) if n==3 else h,uv)

func ramp(p,angle):
 var u=Vector3.RIGHT.rotated(UP,-angle)
 var v=Vector3.BACK.rotated(UP,-angle)
 var a=p-v*1.7+UP*1.15
 var b=p+v*1.7+UP*.06
 quad("",a-u*1.8,a+u*1.8,b+u*1.8,b-u*1.8,Rect2(),Color("e5c7ac"))
 wall("",p-v*1.7,u,3.6,1.16,Rect2(),Color("948695"))
 for i in [-1,1]:
  quad("",a+i*u*1.8,b+i*u*1.8,b+i*u*1.8-UP*.05,a+i*u*1.8-UP*1.15,Rect2(),Color("978687"))
  wall("",a+i*u*1.6,u,.07,.87,Rect2(),Color.WHITE)
 wall("",a+UP*.82,u,3.4,.07,Rect2(),Color.WHITE)

func landmarks(d):
 for pair in [[Vector2(539,791),Vector2(541,841)],[Vector2(484,858),Vector2(541,841)]]:
  var a=xyz(pair[0]*route.units)
  var b=xyz(pair[1]*route.units)
  for i in range(3):wall("",(a+b)/2+UP*(i*.38+.21),a.direction_to(b),a.distance_to(b),.055,Rect2(),Color.WHITE)
  for i in range(13):wall("",a.lerp(b,i/12.0),a.direction_to(b),.065,1.04,Rect2(),Color.WHITE)
 for row in d.features.bins:
  for j in range(3):
   var base=xyz(route.vec(row)+Vector2(12*j,24*j))
   var rr=Vector3.RIGHT.rotated(UP,-route.direction(route.progress(route.vec(row))))
   var paint=[Color("367252"),Color("c69d39"),Color("265885")][j]
   wall("",base,rr,1.08,1.24,Rect2(),paint)
   wall("",base+UP*1.19,rr,1.17,.16,Rect2(),Color("23433e"))
   wall("",base+UP*.72+Vector3.BACK*.015,rr,.65,.25,Rect2(),Color("202b2f"))
 # Secondary skyline beyond the drivable boundary. Tree line of Las Vistillas.
 for i in range(16):
  var loc=Vector3(10+i*3,0,47+(i%3)*1.45)
  wall("parque",loc,Vector3.RIGHT,7+(i%4),8+i%6,region(i%2))

func paving(tex,p,dir,width,length,h,color=Color.WHITE):
 var side=dir.cross(UP)*width*.5
 var end=dir*length*.5
 var pt=p+UP*h
 quad(tex,pt-side-end,pt+side-end,pt+side+end,pt-side+end,Rect2(0,0,width/4,length/4),color)

func urban(d):
 for row in d.get("perimeter",[]):
  var a=xyz(route.vec(row[0]))
  var b=xyz(route.vec(row[1]))
  var n=ceili(a.distance_to(b)/12)
  for i in n:
   var p=a.lerp(b,(i+.5)/n)
   var width=a.distance_to(b)/n
   if d.id=="mercao":
    var edge=a.direction_to(b)
    var uv=region([0,2,3][i%3])
    uv.position+=Vector2(.065,.236)
    uv.size-=Vector2(.13,.261)
    wall("casas",p-UP*.08,edge,width,7.6,uv)
    wall("",p+UP*7.52,edge,width,.43,Rect2(),Color("b34e28"))
    wall("",p+UP*7.95,edge,width,.16,Rect2(),Color("f5c27b"))
   else:
    for floor_id in int(row[2]):
     wall("fleming",p+UP*floor_id*3.1,a.direction_to(b),width,3.1,cell((i+floor_id)%6 if floor_id else 14),Color("d4b8aa"))
 var road=d.style in ["calzada","rotonda","castillo"]
 var plaza=d.style in ["plaza","meta","jamuga","castillo"]
 var tiles="asfalto" if road else ("marmol" if plaza else "adoquin")
 var half=d.half_width/4.0
 var from=route.path.get_closest_offset(route.vec(d["in"]))
 var to=route.path.get_closest_offset(route.vec(d["out"]))
 # The same cross-section at adjoining endpoints avoids gaps at a turn.
 var steps=ceili((to-from)/12.0)
 var prev
 for j in range(steps+1):
  var offset=lerpf(from,to,float(j)/steps)
  var s=(offset-route.start)/route.longitudinal
  var p=xyz(route.center(s))
  var right=Vector3.RIGHT.rotated(UP,-route.direction(s))
  var hw=route.limits(s).y*.025
  if j>0:
   var old=prev[3]
   var a=prev[0]
   var b=prev[1]
   var uv=Rect2(0,(prev[2]/48.0),half*.5,(offset-prev[2])/48.0)
   var up=UP*.016
   quad(tiles,a-b*old+up,a+b*old+up,p+right*hw+up,p-right*hw+up,uv)
   for side in [-1,1]:
    var n=b*side
    var v=right*side
    quad("",a+n*old+up,a+n*(old+.17)+up,p+v*(hw+.17)+up,p+v*hw+up,Rect2(),Color("f9ddaf") if road else Color("865455"))
    if road and d.style!="rotonda" and fmod(offset,96)<43:
     quad("",a-b*.065+UP*.028,a+b*.065+UP*.028,p+right*.065+UP*.028,p-right*.065+UP*.028,Rect2(),Color("fff0d3"))
  if j%6==0 or j==steps:
   var along=Vector3.FORWARD.rotated(UP,-route.direction(s))
   paving("marmol" if plaza else "baldosa",p,along,52 if plaza else 24,12,-.015-j*.00003)
   paving("baldosa",p,along,95,24,-.11-j*.00008,Color("d4bdab"))
  prev=[p,right,offset,hw]
 if d.id=="fleming":
  paving("asfalto",Vector3(206,0,-1),Vector3.RIGHT,17,54,.005,Color("bab1ae"))
  for i in range(13):
   paving("",Vector3(181+i*4,0,3.5-i*.11),Vector3.FORWARD,.10,5,.018,Color("ffeccc"))
 for row in d.get("fronts",[]):block_front(row)
 for st in d.streets:
  var a=xyz(route.vec(st[0]))
  var b=xyz(route.vec(st[1]))
  var f=a.direction_to(b)
  paving("asfalto" if road else "adoquin",(a+b)*.5,f,5.5,a.distance_to(b),.006)
  if st[3]==1153596799:
   paving("baldosa",a+f*5.25,f,5.6,2.4,.012)
   continue
  if st[3]==219090714:
   var entry=a+f*7.6
   wall("fleming",entry+UP*3.35,f.cross(UP),4.6,1.36,cell(23))
   for j in [-1,1]:wall("",entry+f.cross(UP)*2.22*j,f.cross(UP),.11,3.36,Rect2(),Color("244758"))
  # Side streets continue behind the temporary closure.
  for side in [-1,1]:
   for step in ([19,29] if d.has("fronts") else [12,22,32]):
    var center=a+f*step+f.cross(UP)*side*5.25
    if away(center-f*5,f,10,5.3):
     wall("casas",center,f,12.6,10.6,region(posmod(step+side,4)),Color("e9decd"))
     if step==22:billboard("parque",center-f.cross(UP)*side,8,region(0),Color.WHITE)
  if away(a+f*35-f.cross(UP)*10,f.cross(UP),20,6.0):
   wall("casas",a+f*35,f.cross(UP),23,12,region(2))
  var stop=a+f*(11.2 if d.id=="jamuga" else half+2.8)
  for j in range(9):wall("",stop+f.cross(UP)*(j-4)*.53+UP*.65,f.cross(UP),.535,.23,Rect2(),Color("f5e5c6") if j%2 else Color("d94c37"))
  for side in [-1,1]:wall("",stop+f.cross(UP)*side*1.9,f.cross(UP),.11,.84,Rect2(),Color("474054"))
 if d.id in ["agosto","fleming","minon"]:
  var s=(from+144-route.start)/route.longitudinal
  for i in range(-5,6):
   horizontal("",xyz(route.world(i*24,s),.034),.38,2.4,route.direction(s),Rect2(),Color("f5ebd7"))
 for row in d.facades:
  var a=xyz(route.vec(row[0]))
  var b=xyz(route.vec(row[1]))
  var face=a.direction_to(b)
  var side=face.cross(UP)*row[4]
  var mid=(a+b)*.5
  var w=a.distance_to(b)
  var height=row[3]
  var uv=region(row[2])
  uv.position.x+=.057
  uv.size.x-=.114
  uv.size.y-=.023
  var tone=Color("fff7ec") if row[4]==1 else Color("e2d6d3")
  wall("casas",mid+side*.07-UP*.12,face,w+.11,height,uv,tone)
  wall("",mid+side*.26-UP*.15,face,w+.05,height*.78,Rect2(),Color("e9c199"))
  for pt in [a,b]:
   if away(pt,side,8.5,half+.15):
    wall("casas",pt+side*4.25-UP*.12,side,8.35,height,uv,Color("c4b8bd"))
  if away(mid,side,23,7):
   wall("casas",mid+side*17,face,19,height+3.6,region((int(row[2])+1)%4),Color("dacbc1"))
   wall("parque",mid+side*13,face,7,9,region(0))
  if d.style in ["comercio","cruce","jamuga"]:
   var shade=[Color("a3322b"),Color("326961"),Color("b67c39"),Color("284568")][int(row[2])]
   wall("tiendas",mid-side*.08,face,w*.97,2.77,Rect2(.001,.5*(int(row[2])%2)+.002,.998,.496))
   if not margin.fits(a-side*.97,b-side*.97):continue
   for k in range(15):
    var u=mid+face*(k-7.5)*w*.064+UP*3.23
    var v=u+face*w*.064
    var drop=side*.97+UP*.51
    var tint=shade if k%2==0 else Color("ffe6bc")
    quad("",u,v,v-drop,u-drop,Rect2(),tint)
    wall("",(u+v)*.5-drop-UP*.22,face,w*.065,.23,Rect2(),tint.darkened(.16))
 for item in d.decor:
  var p=xyz(route.vec(item[1]))
  var k=int(item[2])
  var s=route.progress(route.vec(item[1]))
  var rot=route.direction(s)
  var seated=null
  match item[0]:
   "tree":seated=billboard("parque",p,5.4+k*.72,region(1 if k==1 and plaza else 0),Color.WHITE if k%2 else Color("e2efc6"))
   "lamp":seated=billboard("hitos",p,4.7,region(3),Color.WHITE)
   "car":seated=billboard("publico",p,1.43,Rect2(.5*(k%2),.095,.5,.317),Color.WHITE if k!=3 else Color("93b4ec"))
   "fans":continue
   "pot":seated=billboard("arboles",p,1.43,region(2),Color.WHITE)
  if seated!=null and item[0]=="car":
   seated.y=.028
   horizontal("",seated,1.8,.89,rot,Rect2(),Color("494153"))
  elif seated!=null:
   seated.y=.028
   horizontal("",seated,minf(1.45,margin.gap(seated)*1.5),.34,rot,Rect2(),Color("75615b"))
 for monument in d.get("landmarks",[]):
  var a=xyz(route.vec(monument[1]))
  var b=xyz(route.vec(monument[2]))
  var dir=a.direction_to(b)
  var span=a.distance_to(b)
  var front=(a+b)*.5
  wall(monument[0],front,dir,span,monument[3],Rect2(0,0,1,1))
  var side=dir.cross(UP)
  var nearest=xyz(route.path.get_closest_point(Vector2(front.x,front.z)*M))
  if side.dot(nearest-front)>0:side=-side
  if monument[0]=="palacio":ofrenda(front-side*.16,dir)
  var h=monument[3]*(.37 if monument[0]=="san_miguel" else .62)
  wall("baldosa",front+side*7,dir,span,h,Rect2(0,0,span/4,h/4),Color("aa7f69"))
  for pt in [a,b]:
   wall("baldosa",pt+side*3.51,side,7,h,Rect2(0,0,2,h/4),Color("a5826f"))
  if monument[0]=="capilla":
   wall("casas",front+side*15,dir,25,11,region(3))
 if d.has("statue"):statue(d)
 if d.get("awnings",false):
  for j in range(7,roundi((to-from)/12)-8,11):
   if d.id=="ollerias_sur" and j>15 and j<56:continue
   var s=(from+j*12-route.start)/route.longitudinal
   var center=xyz(route.center(s))
   var right=Vector3.RIGHT.rotated(UP,-route.direction(s))
   var f=Vector3.FORWARD.rotated(UP,-route.direction(s))
   for k in range(-5,5):
    var a=center+UP*(6.4+.064*k*k)+right*k*.87
    var b=center+UP*(6.4+.064*(k+1)*(k+1))+right*(k+1)*.87
    quad("",a-f*3.6,b-f*3.6,b+f*3.6,a+f*3.6,Rect2(),Color("fff1d2") if k%2 else Color("f5e1bc"))
    quad("",a-f*3.6,b-f*3.6,b-f*3.6-UP*.09,a-f*3.6-UP*.09,Rect2(),Color("b19074"))
   for side in [-1,1]:
    if d.id=="ollerias_sur" and j<48:continue
    var trunk=center+right*side*4.68
    wall("",trunk,right,.6,.7,Rect2(),Color("59423c"))
    billboard("parque",trunk+UP*.3,3.12,region(0),Color("b1cf99"))
 if d.id=="francisco":
  for i in range(2):
   var pos=lerpf(from,to,.26+i*.38)
   var s=(pos-route.start)/route.longitudinal
   var p=xyz(route.center(s))
   var right=Vector3.RIGHT.rotated(UP,-route.direction(s))
   var w=5.1 if d.id!="espana" else 15.0
   for k in range(-14,14):
    var a=p+right*(k*w/14.0)+UP*(5.8+k*k*.005)
    var b=p+right*((k+1)*w/14.0)+UP*(5.8+(k+1)*(k+1)*.005)
    var v=(a+b)*.5-UP*.45
    wall("",(a+b)*.5,right,w/14.0+.03,.037,Rect2(),Color("473038"),true)
    quad("",a,b,v,v,Rect2(),[Color("cf3027"),Color("faad27"),Color("fdf2d1"),Color("2b8b7b")][posmod(k+i,4)])
 if d.style=="arco":post_office()
 if d.style=="meta":
  # Complete the blocks behind the plaza without blocking the two entrances.
  for row in [[449,489,454,437],[457,496,480,511],[504,488,505,463],[517,499,545,474],[446,431,518,423]]:
   var start=Vector3(row[0]+20,0,650-row[1])
   var end=Vector3(row[2]+20,0,650-row[3])
   var pieces=ceili(start.distance_to(end)/10.0)
   for i in pieces:
    var pt=start.lerp(end,(i+.5)/pieces)
    wall("casas",pt,start.direction_to(end),14,10+i%3,region((i+row[0])%4))
  wall("casas",Vector3(477,0,158),Vector3.RIGHT,21,12,region(1))
  for xy in [[463,482],[461,467],[460,446],[498,469],[493,440]]:
   var at=Vector3(xy[0]+20,0,650-xy[1])
   billboard("parque",at,5.0,region(0),Color.WHITE)
  var s=route.finish
  var p=xyz(route.center(s))
  var right=Vector3.RIGHT.rotated(UP,-route.direction(s))
  var dir=Vector3.FORWARD.rotated(UP,-route.direction(s))
  for i in range(-2,3):wall("casas",p+dir*15+right*i*10,right,12,12,region(posmod(i,4)))

func post_office():
 # Footway 1060365687 maps the passage itself. The facade is modelled on PGOU E-10.
 var a=xyz(route.vec([2038.8,588.4]))
 var b=xyz(route.vec([2026,615.6]))
 var f=a.direction_to(b)
 var right=f.cross(UP)
 for pt in [a,b]:
  wall("correos",pt,right,40,13.75,Rect2(0,0,1,1))
 for side in [-1,1]:
  wall("baldosa",(a+b)*.5+right*3.31*side,f,a.distance_to(b),3.0,Rect2(0,0,2,1),Color("8a6253"))
 for j in range(20):
  var u=right*3.32*cos(j*PI/20)+UP*(2.8+3.32*sin(j*PI/20))
  var v=right*3.32*cos((j+1)*PI/20)+UP*(2.8+3.32*sin((j+1)*PI/20))
  quad("",a+u,a+v,b+v,b+u,Rect2(),Color("855345") if j%2 else Color("956555"))
 paving("adoquin",(a+b)*.5,f,6.6,a.distance_to(b),.031,Color("927e86"))

func away(pt,dir,length,safety):
 for i in range(ceili(length)+1):
  var loc=pt+dir*minf(i,length)
  var uv=Vector2(loc.x,loc.z)*M
  if route.path.get_closest_point(uv).distance_to(uv)<safety*M:return false
 return true

func stone_ring(base,radius,height,cap,stone,steps=28):
 for j in steps:
  var a=Vector3.RIGHT.rotated(UP,j*TAU/steps)*radius
  var b=Vector3.RIGHT.rotated(UP,(j+1)*TAU/steps)*radius
  var face=stone.darkened(.13+.12*cos(j*TAU/steps-.3))
  var ceiling=base+UP*height
  quad("",ceiling,ceiling+a,ceiling+b,ceiling,Rect2(),cap)
  quad("",base+a,base+b,ceiling+b,ceiling+a,Rect2(),face)

func statue(d):
 # The figure is one camera-facing sprite. Only the supporting masonry is solid scenery.
 var base=xyz(route.vec(d.statue))
 var top=base+UP*d.plinth_m
 if d.id=="hortelano":
  stone_ring(base,2.42,.14,Color("65903e"),Color("e5cca1"))
  stone_ring(base+UP*.14,1.08,.12,Color("d8b27b"),Color("997753"))
  stone_ring(base+UP*.26,.97,d.plinth_m-.32,Color("debc85"),Color("fff1cb"))
  stone_ring(top-UP*.06,1.02,.06,Color("5a3830"),Color("693d34"))
  for k in range(2):
   stone_ring(base+UP*(.56+.35*k),.974,.012,Color("b19c71"),Color("d4be91"))
  for k in range(26):
   var stem=Vector3.RIGHT.rotated(UP,k*TAU/26)
   var point=base+stem*(2.03+.16*sin(k*2.7))
   horizontal("",point+UP*.145,.29+.12*cos(k),.20,k*.4,Rect2(),Color("547838") if k%3 else Color("8ba640"))
  # Low bronze plaque, facing the approach from Real de la Feria.
  var side=Vector3(.41,0,.912)
  wall("",base+side*.977+UP*.40,Vector3(.912,0,-.41),.43,.30,Rect2(),Color("513429"))
  for i in 3:
   wall("",base+side*.99+UP*(.48+i*.05),Vector3(.912,0,-.41),.24+.025*i,.016,Rect2(),Color("dcb36e"))
 else:
  stone_ring(base,2.14,d.plinth_m-.035,Color("bb7c5c"),Color("a87661"))
  stone_ring(top-UP*.035,2.16,.035,Color("daac81"),Color("ffdba7"))
 # Contact shadow stays on the plinth while the flat artwork faces the player.
 var radius=.56 if d.id=="hortelano" else 1.28
 for j in 3:
  var tint=Color("462b29") if d.id=="hortelano" else Color("cc9c73").darkened(j*.08)
  var center=top+UP*(.002+j*.002)
  for k in 24:
   var a=Vector3.RIGHT.rotated(UP,k*TAU/24)
   var b=Vector3.RIGHT.rotated(UP,(k+1)*TAU/24)
   var scale_=Vector3(.77,0,.91)*radius*(1-.18*j)
   quad("",center,center+a*scale_,center+b*scale_,center,Rect2(),tint)
 billboard(d.id,top-UP*.018,d.height_m,Rect2(0,0,1,1),Color.WHITE)

func cell(i):
 return Rect2((i%4*512+2)/2048.0,(int(i/4)*192+2)/1152.0,508/2048.0,188/1152.0)

func block_front(row):
 var a=xyz(route.vec(row[0]))
 var b=xyz(route.vec(row[1]))
 var floors=int(row[2])
 var style=int(row[3])
 var side=int(row[4])
 var title=row[5]
 var index=["Millenium","PC Componentes","Memphis","INSS","Ambulatorio","Pasaje Bar Mesón"].find(title)
 var passage=index==5
 var u=a.direction_to(b)
 var face=u*(-side)
 var back=u.cross(UP)*side
 var length=a.distance_to(b)
 var center=(a+b)*.5
 var bays=maxi(1,roundi(length/11))
 var step=length/bays
 var count=1 if index>=0 else bays
 var base=3.85
 var height=3.02
 var tint=Color("f4e3dc") if side==1 else Color.WHITE
 var full=base+(floors-1)*height
 if not margin.fits(a,b):
  push_error("Revisar frente "+title+str(a))
  return
 for k in range(bays):
  var loc=a+u*(k+.5)*step
  for level in range(floors-1):
   var variant=style if style>=6 else (style+level*2+k)%6
   wall("fleming",loc+UP*(base+height*level),face,step,height,cell(variant),tint)
  wall("caliza",loc+UP*full,face,step,.42,Rect2(0,0,1,1),Color("d3a081"))
  wall("caliza",loc+UP*(full+.42),face,step,.18,Rect2(0,0,1,1),Color("fff1cd"))
 for pt in [a,b]:
  var foot=pt+pt.direction_to(center)*.025
  var depth=10.0
  while depth>0 and not margin.fits(foot,foot+back*depth):depth-=.5
  if depth<.5:continue
  for level in range(1 if passage else 0,floors):
   var y=base+(level-1)*height if level else 0.0
   var uv=cell(7 if style%2==0 else 6)
   uv.size.x*=depth*.1
   wall("fleming",foot+back*depth*.5+UP*y,back,depth,height if level else base,uv,Color("b49890"))
 if passage:
  # Open mouth, actual return walls and soffit. Bar is recessed inside.
  for pt in [a,b]:
   wall("fleming",pt+back*6,back,12,base,cell(14),Color("9d827b"))
  var end=center+back*12
  quad("",a+UP*base,b+UP*base,b+back*12+UP*base,a+back*12+UP*base,Rect2(),Color("694c45"))
  paving("marmol",(center+end)*.5,back,length,12,.023,Color("947774"))
  wall("fleming",end,face,length,base,cell(13),Color("c39785"))
  wall("fleming",center-back*.055+UP*3.13,face,length,1.14,cell(21))
  for j in [2,6,9]:
   paving("",center+back*j,back,1.6,.38,base-.035,Color("fff8ad"))
 else:
  var lower=8+index if index>=0 else (7 if style>=6 else 14)
  for k in count:
   var loc=a+u*(k+.5)*length/count
   if lower==14 and (floori(loc.x)+k)%3==0:
    wall("tiendas",loc,face,length/count,base,Rect2(.001,.5*(k%2)+.002,.998,.496),tint)
   else:wall("fleming",loc,face,length/count,base,cell(lower),tint)
 if index<0:return
 # Oblique blades are fixed architecture. Their inner ends stop before the kerb.
 var anchor=a+u*.44-back*.07
 var blade=(back*(-.67)+u*.74).normalized()
 var span=minf(2.8,(margin.gap(anchor)-.36)/.72)
 var start=anchor+UP*3.94
 while span>.6 and not margin.fits(start,start+span*blade):span-=.1
 if span<=.6:
  push_error("Rótulo sin margen "+title)
  return
 var place=start+blade*span*.5
 wall("banderola",place,-blade*side,span,span*.42,cell(16+index))
 for y in [-.065,span*.42]:
  wall("",place+UP*y,blade,span+.04,.065,Rect2(),Color("322639"))
 shops.append(title)
 print(title," · ",snappedf(span,.01)," m · s ",roundi(route.progress(Vector2(a.x,a.z)*M)))

func build_heat():
 var rng=RandomNumberGenerator.new()
 rng.seed=627
 var map=Image.create(768,768,false,Image.FORMAT_RG8)
 var m=6.0
 var sign_=-1
 while m<route.metres(route.finish):
  var s=m*12/route.longitudinal
  sign_*=-1
  if route.segment(s)!=13:
   var edge=route.limits(s).y*.025
   var loc=xyz(route.world((edge+.48)*sign_*40,s))
   var strength=rng.randf_range(2.1,5.4)
   fires.append([loc,strength])
   if route.segment(s) in [2,3,4,5,7,9,11] and rng.randf()<.7:
    for k in range(2):
     fires.append([loc+Vector3.UP*(4.1+3.1*k)+Vector3.FORWARD.rotated(UP,-route.direction(s))*rng.randf_range(-1,1),strength*.86])
   var uv=Vector2i(roundi(loc.x+60),roundi(loc.z+256))
   for x in range(-13,14):
    for y in range(-13,14):
     var pos=uv+Vector2i(x,y)
     var r=Vector2(x,y).length()
     var c=map.get_pixelv(pos)
     var bright=exp(-r*r/(strength*strength*2.7))
     if c.r<bright:map.set_pixelv(pos,Color(bright,rng.randf_range(.15,.55),0))
  m+=rng.randf_range(8,19)
 heat=ImageTexture.create_from_image(map)

func build_course(game):
 # A continuous base below all local pavements prevents exposed mesh borders.
 var ground=xyz(route.extent.get_center(),-.35)
 horizontal("",ground,route.extent.size.x/M+320,route.extent.size.y/M+320,0,Rect2(),Color("d6b69b"))
 for d in game.data:
  if d.has("style"):
   if d.style=="arco":
    portal_start=route.progress(route.vec(d["in"]))
    portal_exit=route.progress(route.vec(d["out"]))
   urban(d)
   continue
  origin=route.vec(d.bounds)
  var folder=d.id+"/"
  for i in ceili(d.bounds[2]*route.units/1024):
   for j in ceili(d.bounds[3]*route.units/1024):
    var k=folder+"suelo_%d_%d.png"%[i,j]
    atlas[k]=load(ROOT+k)
    var q=xyz(origin+Vector2(i+0.5,j+0.5)*1024)
    var size=Vector2(minf(1024,d.bounds[2]*route.units-i*1024),minf(1024,d.bounds[3]*route.units-j*1024))
    q=xyz(origin+Vector2(i,j)*1024+size*.5)
    horizontal(k,q,size.x/M,size.y/M,0,Rect2(Vector2.ZERO,size/1024))
  for obj in game.read(folder+"art.json"):scenery(obj)
  for row in d.get("blocks",[]):
   if row[6]!="nave":
    var first=xyz(route.vec(row))
    var last=xyz(route.vec([row[2],row[3]]))
    if margin.fits(first,last) and (last.x>95 or last.z>60) and first.z>32:
     block_front([[row[0],row[1]],[row[2],row[3]],row[5],int(row[0])%6,1,""])
    continue
   var a=xyz(route.vec(row))
   var b=xyz(route.vec([row[2],row[3]]))
   var normal=(b-a).normalized().cross(UP)
   var front=(a+b)*0.5
   var w=a.distance_to(b)
   wall("",front,a.direction_to(b),w,5.5,Rect2(),Color("d9b393"))
   wall("",front-normal*.035+UP*4.9,a.direction_to(b),w,0.65,Rect2(),Color("965942"))
   wall("",front-normal*.035+UP*0.1,a.direction_to(b),w,1.0,Rect2(),Color("b27358"))
   for i in int(w/3):
    wall("",a+a.direction_to(b)*(i*3+1.6)+UP*2.7-normal*.04,a.direction_to(b),2.3,1.6,Rect2(),Color("696679"))
  if d.has("features"):landmarks(d)


func ofrenda(p,dir):
 var w=15.8
 var h=w*atlas["ofrenda"].get_height()/atlas["ofrenda"].get_width()
 wall("ofrenda",p,dir,w,h,Rect2(0,0,1,1),Color.WHITE,true)
