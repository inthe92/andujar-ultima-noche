extends SceneTree
# Reconstrucción métrica aproximada del plano de San Miguel aportado:
# 25 m ~ 354 px. X transversal, Z desde cabecera a entrada.
const UP=Vector3.UP
const PX=14.16
const ZENT=19.45
const ZCAP=-19.42
const ZARC=-13.84
const P=-4.95
const Q=4.95
const L=-11.10
const R=10.60
const H=7.65
const RISE=5.75
const SIDE=3.25
const A=[19.3,12.72,4.52,-3.46,-13.84,-19.42]
const CAL=Color("#c8b9a2")
const STONE=Color("#b28d62")
const DARK=Color("#906f51")
const WOOD=Color("#634227")
const GOLD=Color("#bc9142")
const PAV=Color("#9a8b76")
const RED=Color("#6f2528")
const WHITE=Color("#e7e0cc")
var scene:Node3D
var part:Node3D
var st={}
var mats={}
var collision:StaticBody3D
var props=0
func group(nombre:String):
 part=Node3D.new();part.name=nombre;scene.add_child(part);part.owner=scene
 collision=StaticBody3D.new();collision.name="Colisiones";part.add_child(collision);collision.owner=scene
 st.clear()
func mesh_tool(k:int)->SurfaceTool:
 if not st.has(k):
  var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES);st[k]=surface
 return st[k]
func tri(k:int,a:Vector3,b:Vector3,c:Vector3,tint:Color):
 if (b-a).cross(c-a).length_squared()<.00000001:return
 var t=mesh_tool(k)
 for p in [a,b,c]:
  t.set_color(tint.srgb_to_linear());t.add_vertex(p)
func quad(k:int,a:Vector3,b:Vector3,c:Vector3,d:Vector3,tint:Color):
 tri(k,a,b,c,tint);tri(k,a,c,d,tint)
func box(k:int,p:Vector3,size:Vector3,tint:Color,solid=false):
 var x=Vector3(size.x*.5,0,0);var y=UP*size.y*.5;var z=Vector3(0,0,size.z*.5)
 var a=p-x-y-z;var b=p+x-y-z;var c=p+x-y+z;var d=p-x-y+z
 var h=y*2.
 quad(k,a,b,b+h,a+h,tint);quad(k,b,c,c+h,b+h,tint)
 quad(k,c,d,d+h,c+h,tint);quad(k,d,a,a+h,d+h,tint)
 quad(k,a+h,b+h,c+h,d+h,tint);quad(k,d,c,b,a,tint)
 if solid:collide(p,size)
func collide(p:Vector3,size:Vector3):
 var c=CollisionShape3D.new()
 var shape=BoxShape3D.new();shape.size=size;c.shape=shape;c.position=p
 collision.add_child(c);c.owner=scene
func cyl(k:int,p:Vector3,r0:float,r1:float,h:float,col:Color,seg:int=10):
 for j in seg:
  var a=TAU*float(j)/seg;var b=TAU*float(j+1)/seg
  var x=Vector3(cos(a),0,sin(a));var y=Vector3(cos(b),0,sin(b))
  quad(k,p+x*r0,p+y*r0,p+y*r1+UP*h,p+x*r1+UP*h,col)
  tri(k,p,p+y*r0,p+x*r0,col);tri(k,p+UP*h,p+x*r1+UP*h,p+y*r1+UP*h,col)
func tube(k:int,points:Array,r:float,col:Color,seg:int=6):
 var rings:Array=[]
 for i in points.size():
  var p:Vector3=points[i]
  var dir:Vector3=(points[mini(i+1,points.size()-1)]-points[maxi(i-1,0)]).normalized()
  var x=dir.cross(Vector3.UP).normalized()
  if x.length_squared()<.01:x=dir.cross(Vector3.RIGHT).normalized()
  var z=dir.cross(x).normalized()
  var ring:Array=[]
  for j in seg:
   var a=TAU*float(j)/seg+.3
   ring.append(p+r*(x*cos(a)+z*sin(a)))
  rings.append(ring)
 for i in range(rings.size()-1):
  for j in seg:
   var p=(j+1)%seg
   quad(k,rings[i][j],rings[i][p],rings[i+1][p],rings[i+1][j],col)
func flush():
 for k in st:
  var t:SurfaceTool=st[k];t.generate_normals();t.index()
  var m=MeshInstance3D.new();m.name=["Cal","Piedra","Madera","Oro","Pavimento","Textil","Cera"][k]
  m.mesh=t.commit();m.material_override=mats[k];part.add_child(m);m.owner=scene
 if collision.get_child_count()==0:collision.free()
 st.clear()
func wallx(x:float,z0:float,z1:float,height:float=11.2):
 if z1-z0<.01:return
 box(0,Vector3(x,height*.5,(z0+z1)*.5),Vector3(.32,height,z1-z0),CAL,true)
 box(1,Vector3(x,.46,(z0+z1)*.5),Vector3(.40,.92,z1-z0),STONE)
func wallz(z:float,x0:float,x1:float,height:float=11.2):
 if x1-x0<.01:return
 box(0,Vector3((x0+x1)*.5,height*.5,z),Vector3(x1-x0,height,.32),CAL,true)
 box(1,Vector3((x0+x1)*.5,.46,z),Vector3(x1-x0,.92,.4),STONE)
func floor_rect(x0:float,x1:float,z0:float,z1:float):
 box(4,Vector3((x0+x1)*.5,-.105,(z0+z1)*.5),Vector3(x1-x0,.20,z1-z0),PAV,true)
func arch(t:float,half:float,rise:float)->float:
 var radius=(rise*rise+half*half)/(2.*half)
 var offset=radius-half
 return sqrt(maxf(0.,radius*radius-pow(abs(t)*half+offset,2.)))
func altura(x:float,z:float,x0:float,x1:float,z0:float,z1:float,rise:float,base:float)->float:
 var hx=(x1-x0)*.5;var hz=(z1-z0)*.5
 var u=(x-(x0+x1)*.5)/hx;var v=(z-(z0+z1)*.5)/hz
 return base+maxf(arch(u,hx,rise),arch(v,hz,rise))
func rib(xz0:Vector2,xz1:Vector2,x0:float,x1:float,z0:float,z1:float,rise:float,base:float,r=.13):
 var points=[]
 for i in 17:
  var at=xz0.lerp(xz1,float(i)/16.)
  points.append(Vector3(at.x,altura(at.x,at.y,x0,x1,z0,z1,rise,base)-.11,at.y))
 tube(1,points,r,STONE,8)
func vault(x0:float,x1:float,z0:float,z1:float,rise:float,base:float,star=false):
 var grids=12
 for i in grids:
  for j in grids:
   var xa=lerpf(x0,x1,float(i)/grids);var xb=lerpf(x0,x1,float(i+1)/grids)
   var za=lerpf(z0,z1,float(j)/grids);var zb=lerpf(z0,z1,float(j+1)/grids)
   var p=Vector3(xa,altura(xa,za,x0,x1,z0,z1,rise,base),za)
   var q=Vector3(xb,altura(xb,za,x0,x1,z0,z1,rise,base),za)
   var t=Vector3(xb,altura(xb,zb,x0,x1,z0,z1,rise,base),zb)
   var v=Vector3(xa,altura(xa,zb,x0,x1,z0,z1,rise,base),zb)
   quad(0,p,q,t,v,CAL.lightened(.07))
 var corners=[Vector2(x0,z0),Vector2(x1,z0),Vector2(x1,z1),Vector2(x0,z1)]
 for i in 4:rib(corners[i],corners[(i+1)%4],x0,x1,z0,z1,rise,base,.20 if star else .15)
 rib(corners[0],corners[2],x0,x1,z0,z1,rise,base,.14)
 rib(corners[1],corners[3],x0,x1,z0,z1,rise,base,.14)
 if star:
  var center=Vector2((x0+x1)*.5,(z0+z1)*.5)
  var dx=(x1-x0)*.22;var dz=(z1-z0)*.22
  var tips=[center+Vector2(0,-dz),center+Vector2(dx,0),center+Vector2(0,dz),center+Vector2(-dx,0)]
  for i in 4:
   rib(corners[i],tips[i],x0,x1,z0,z1,rise,base,.095)
   rib(corners[i],tips[(i+3)%4],x0,x1,z0,z1,rise,base,.095)
   rib(tips[i],center,x0,x1,z0,z1,rise,base,.095)
  cyl(1,Vector3(center.x,base+rise-.30,center.y),.24,.32,.28,DARK,10)
func pillar(x:float,z:float):
 var p=Vector3(x,0,z)
 box(1,p+UP*.12,Vector3(1.48,.24,1.48),DARK,true)
 cyl(1,p+UP*.24,.80,.71,.22,STONE,10)
 cyl(1,p+UP*.46,.64,.59,6.65,STONE,12)
 for d in [Vector3.RIGHT,Vector3.LEFT,Vector3.BACK,Vector3.FORWARD]:
  cyl(1,p+d*.49+UP*.46,.225,.205,6.67,STONE.lightened(.045),8)
 cyl(1,p+UP*7.11,.72,.84,.21,DARK,12)
 cyl(1,p+UP*7.32,.86,.71,.28,STONE,12)
 box(1,p+UP*7.62,Vector3(1.43,.14,1.43),STONE)
 collide(p+UP*3.85,Vector3(1.36,7.2,1.36))
func pier(x:float,z:float):
 var p=Vector3(x,0,z)
 cyl(1,p,.52,.52,.28,DARK,8)
 cyl(1,p+UP*.28,.46,.40,7.1,STONE,8)
 cyl(1,p+UP*7.38,.49,.59,.27,STONE,8)
func pew(x:float,z:float):
 var w=3.45
 box(2,Vector3(x,.46,z),Vector3(w,.11,.44),WOOD.lightened(.08))
 box(2,Vector3(x,.82,z+.235),Vector3(w,.38,.09),WOOD)
 box(2,Vector3(x,1.025,z+.235),Vector3(w,.055,.13),WOOD.lightened(.15))
 for side in [-1,1]:
  var xx=x+float(side)*(w*.5-.07)
  box(2,Vector3(xx,.475,z),Vector3(.14,.95,.50),WOOD.darkened(.13))
  box(2,Vector3(xx,.98,z+.19),Vector3(.18,.11,.24),WOOD)
  box(2,Vector3(xx,.66,z+.10),Vector3(.155,.28,.32),WOOD.lightened(.035))
 box(2,Vector3(x,.13,z+.52),Vector3(w,.075,.22),WOOD.darkened(.17))
 collide(Vector3(x,.46,z),Vector3(w,.92,.58))
func window_side(x:float,z:float,y:float=8.1):
 var dir=1. if x<0 else -1.
 var p=Vector3(x+dir*.20,y,z)
 var mat=StandardMaterial3D.new();mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 mat.albedo_color=Color("#2b3447");mat.emission_enabled=true;mat.emission=Color("#3a4d68");mat.emission_energy_multiplier=.19
 var surface=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 var width=.95;var lower=1.45;var height=2.28
 var points=[Vector3(0,-lower,-width*.5),Vector3(0,.0,-width*.5),Vector3(0,.46,-.36),Vector3(0,.78,-.19),Vector3(0,.94,0),Vector3(0,.78,.19),Vector3(0,.46,.36),Vector3(0,0,width*.5),Vector3(0,-lower,width*.5)]
 for i in points.size():
  for v in [Vector3(0,-.55,0),points[i],points[(i+1)%points.size()]]:surface.add_vertex(v)
 mat.cull_mode=BaseMaterial3D.CULL_DISABLED
 var mesh=MeshInstance3D.new();mesh.name="VanoAlto";mesh.mesh=surface.commit();mesh.material_override=mat;mesh.position=p
 part.add_child(mesh,true);mesh.owner=scene
 var borde=[]
 for v in points:borde.append(p+v)
 borde.append(p+points[0]);tube(1,borde,.095,STONE,6)
 tube(1,[p+Vector3(0,-lower,0),p+Vector3(0,.83,0)],.045,DARK,6)
 for zed in [-.23,.23]:tube(1,[p+Vector3(0,-lower,zed),p+Vector3(0,.55,zed)],.027,DARK,6)
func light_at(p:Vector3,col:Color,power:float,range_:float):
 var l=OmniLight3D.new();l.name="LuzCalida";l.position=p;l.light_color=col;l.light_energy=power;l.omni_range=range_;l.shadow_enabled=false
 part.add_child(l,true);l.owner=scene
func candle(p:Vector3,h:float=.32):
 cyl(5,p,.045,.045,h,WHITE,8)
 var m=MeshInstance3D.new();m.name="Llama";var sphere=SphereMesh.new();sphere.radius=.032;sphere.height=.10;sphere.radial_segments=7;sphere.rings=4
 var mat=StandardMaterial3D.new();mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED;mat.albedo_color=Color("#ffcf77");mat.emission_enabled=true;mat.emission=Color("#ffb13b");mat.emission_energy_multiplier=1.7;sphere.material=mat
 m.mesh=sphere;m.position=p+UP*(h+.055);part.add_child(m,true);m.owner=scene
func candelabro(x:float,z:float):
 cyl(3,Vector3(x,0,z),.33,.23,.14,GOLD)
 cyl(3,Vector3(x,.14,z),.075,.055,1.52,GOLD)
 for k in 5:
  var d=Vector3(cos(k*TAU/5.),0,sin(k*TAU/5.))
  var p=Vector3(x,1.45,z)
  tube(3,[p,p+d*.28-UP*.10,p+d*.45+UP*.1,p+d*.48+UP*.28],.036,GOLD,8)
  cyl(3,p+d*.48+UP*.27,.10,.076,.045,GOLD,8)
  candle(p+d*.48+UP*.315,.26)
 light_at(Vector3(x,2.23,z),Color("#ffb870"),.90,5.5)
func apse():
 # El presbiterio poligonal del plano.
 var pp=[Vector3(-4.95,0,ZCAP),Vector3(-4.95,0,-20.4),Vector3(-2.2,0,-22.94),Vector3(2.2,0,-22.94),Vector3(4.95,0,-20.4),Vector3(4.95,0,ZCAP)]
 var centre=Vector3(0,-.01,-20.42)
 for i in pp.size():
  tri(4,centre,pp[i]-UP*.01,pp[(i+1)%pp.size()]-UP*.01,PAV)
 for i in range(pp.size()-1):
  var a=pp[i];var b=pp[i+1]
  quad(0,a,b,b+UP*H,a+UP*H,CAL)
  quad(1,a,b,b+UP*.92,a+UP*.92,STONE)
  var d=b-a;var mid=(a+b)*.5
  # Poligonal: barrera conservadora por cuerpo orientado.
  var c=CollisionShape3D.new();var sh=BoxShape3D.new();sh.size=Vector3(d.length(),H,.30);c.shape=sh;c.position=mid+UP*H*.5;c.rotation.y=atan2(-d.z,d.x);collision.add_child(c);c.owner=scene
  var top=Vector3(0,H+RISE,-20.05)
  for j in 10:
   var t0=float(j)/10.;var t1=float(j+1)/10.
   var a0=a+UP*H;var b0=b+UP*H
   var x0=a0.lerp(top,t0)+UP*sin(t0*PI)*1.0;var y0=b0.lerp(top,t0)+UP*sin(t0*PI)*1.0
   var x1=a0.lerp(top,t1)+UP*sin(t1*PI)*1.0;var y1=b0.lerp(top,t1)+UP*sin(t1*PI)*1.0
   quad(0,x0,y0,y1,x1,CAL.lightened(.05))
  var rib_points=[]
  for j in 13:
   var t=float(j)/12.
   rib_points.append((a+UP*H).lerp(top,t)+UP*sin(t*PI)*1.0)
  tube(1,rib_points,.17,STONE,8)
 # Pendiente curva entre el arco de entrada de la capilla y la bóveda radial:
 # se cierra el pequeño hueco superior que quedaba en la primera malla.
 var summit=Vector3(0,H+RISE,-20.05)
 for i in 24:
  var x0=lerpf(P,Q,float(i)/24.);var x1=lerpf(P,Q,float(i+1)/24.)
  var a=Vector3(x0,H+arch(x0/Q,Q,RISE),ZCAP)
  var b=Vector3(x1,H+arch(x1/Q,Q,RISE),ZCAP)
  tri(0,a,b,summit,CAL.lightened(.05))
 collide(Vector3(0,-.12,-20.35),Vector3(9.80,.22,3.8))
func retablo():
 # Tres cuerpos del retablo, paneles de la referencia sobre hornacinas en 3D.
 var z=-21.85
 box(2,Vector3(0,3.35,z),Vector3(6.6,6.65,.55),Color("#634b2e"))
 for x in [-2.22,0.,2.22]:
  var height=6.75 if x==0. else 5.85
  box(3,Vector3(x,.70,z+.36),Vector3(2.10,.55,.42),GOLD)
  for side in [-1.,1.]:
   var xx=x+side*.96
   cyl(3,Vector3(xx,1.02,z+.43),.16,.145,4.65,GOLD,12)
   for k in 9:cyl(3,Vector3(xx,1.22+k*.48,z+.43),.183,.183,.035,GOLD.darkened(.09),12)
   cyl(3,Vector3(xx,5.73,z+.43),.23,.19,.28,GOLD,8)
  box(3,Vector3(x,height-.24,z+.32),Vector3(2.14,.36,.48),GOLD)
  box(2,Vector3(x,4.02,z+.30),Vector3(1.54,2.70,.20),Color("#6d4e2c"))
  var arc=[]
  for i in 17:
   var a=float(i)*PI/16.
   arc.append(Vector3(x+cos(a)*.82,5.25+sin(a)*.82,z+.56))
  tube(3,arc,.11,GOLD,8)
  box(3,Vector3(x,2.26,z+.43),Vector3(1.75,.13,.29),GOLD)
  box(3,Vector3(x,1.46,z+.43),Vector3(1.74,.14,.29),GOLD)
 # Detalles pictóricos obtenidos de la referencia de baja resolución.
 var img:Image=load("res://noche/iglesia/ReferenciaRetablo.jpg").get_image()
 var backing=StandardMaterial3D.new()
 backing.albedo_texture=ImageTexture.create_from_image(img.get_region(Rect2i(145,114,72,83)))
 backing.roughness=.91
 backing.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
 backing.cull_mode=BaseMaterial3D.CULL_DISABLED
 var plaque=MeshInstance3D.new();plaque.name="DetalleOriginalRetablo"
 var board=QuadMesh.new();board.size=Vector2(6.48,6.20);board.material=backing;plaque.mesh=board;plaque.position=Vector3(0,3.41,z+.292)
 part.add_child(plaque);plaque.owner=scene
 var rects=[Rect2i(149,136,18,40),Rect2i(172,130,22,47),Rect2i(198,137,17,40)]
 for i in 3:
  var crop=img.get_region(rects[i])
  var material=StandardMaterial3D.new();material.albedo_texture=ImageTexture.create_from_image(crop);material.roughness=.91
  material.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
  material.cull_mode=BaseMaterial3D.CULL_DISABLED
  var panel=MeshInstance3D.new();panel.name="PinturaRetablo%d"%i;var q=QuadMesh.new();q.size=Vector2(1.43,2.55);q.material=material;panel.mesh=q;panel.position=Vector3((i-1)*2.22,4.02,z+.47)
  part.add_child(panel);panel.owner=scene
 # Relieves y capiteles dorados tallados en cada marco.
 for x in [-2.22,0.,2.22]:
  for side in [-1.,1.]:
   var xx=x+side*.78
   for i in 7:
    cyl(3,Vector3(xx,1.56+i*.095,z+.52),.060,.032,.066,GOLD.lightened(.06),6)
   for i in 10:
    var yy=2.40+i*.258
    cyl(3,Vector3(xx,yy,z+.59),.045,.027,.063,GOLD,6)
  for y in [1.50,5.77]:
   for i in 11:
    var xx=x-.85+i*.17
    box(3,Vector3(xx,y,z+.59),Vector3(.065,.075,.09),GOLD)
  for side in [-1.,1.]:
   var cx=x+side*.64
   var curl=[]
   for i in 18:
    var t=float(i)/17.*TAU*1.17
    var r=lerpf(.28,.055,float(i)/17.)
    curl.append(Vector3(cx+r*cos(t),6.02+r*sin(t),z+.49))
   tube(3,curl,.058,GOLD,7)
 # Frontón dorado, cornisa y altar de piedra con mantel.
 for i in 3:
  box(3,Vector3(0,6.46+i*.23,z+.34),Vector3(3.35-i*.57,.21,.53),GOLD)
 cyl(3,Vector3(0,7.12,z+.31),.43,.08,.56,GOLD,10)
 box(3,Vector3(0,7.89,z+.25),Vector3(.10,.52,.11),GOLD)
 box(3,Vector3(0,7.92,z+.25),Vector3(.41,.085,.11),GOLD)
 for i in 3:box(1,Vector3(0,.075+i*.15,-17.35-i*.46),Vector3(8.7,.15+i*.30,.50),STONE,false)
 box(1,Vector3(0,.44,-19.7),Vector3(8.6,.88,4.25),STONE,true)
 var ramp=CollisionShape3D.new();var ramp_shape=BoxShape3D.new()
 ramp_shape.size=Vector3(8.60,.14,1.86);ramp.shape=ramp_shape
 ramp.position=Vector3(0,.40,-17.10);ramp.rotation.x=.493
 collision.add_child(ramp);ramp.owner=scene
 box(1,Vector3(0,1.12,-18.95),Vector3(2.40,1.0,1.02),DARK,true)
 box(5,Vector3(0,1.66,-18.95),Vector3(2.60,.07,1.18),WHITE)
 box(5,Vector3(0,1.42,-18.34),Vector3(2.6,.50,.045),WHITE)
 box(5,Vector3(0,.018,-14.5),Vector3(1.65,.018,4.95),RED)
 for side in [-1.,1.]:
  for i in 2:
   var p=Vector3(side*(.76+i*.32),1.71,-18.91)
   cyl(3,p,.058,.055,.055,GOLD,8);candle(p+UP*.055,.28)
 light_at(Vector3(0,3.40,-18.85),Color("#ffbc78"),2.25,11.)
func annex(name_:String,x0:float,x1:float,z0:float,z1:float,open_side:int,door0:float,door1:float):
 group(name_)
 floor_rect(x0,x1,z0,z1)
 if open_side==0:
  wallx(x0,z0,z1,6.6);wallx(x1,z0,door0,6.6);wallx(x1,door1,z1,6.6)
  wallz(z0,x0,x1,6.6);wallz(z1,x0,x1,6.6)
 elif open_side==1:
  wallx(x1,z0,z1,6.6);wallx(x0,z0,door0,6.6);wallx(x0,door1,z1,6.6)
  wallz(z0,x0,x1,6.6);wallz(z1,x0,x1,6.6)
 else:
  wallx(x0,z0,z1,6.6);wallx(x1,z0,z1,6.6)
  wallz(z0,x0,x1,6.6);wallz(z1,x0,door0,6.6);wallz(z1,door1,x1,6.6)
 vault(x0,x1,z0,z1,1.4,5.3,false)
 light_at(Vector3((x0+x1)*.5,3.3,(z0+z1)*.5),Color("#aebeca"),.75,8.)
 flush()
func velas_pasillo():
 group("VelasDelPasillo")
 var llama_material=ShaderMaterial.new()
 llama_material.shader=load("res://noche/iglesia/llama_vela.gdshader")
 # Geometría consolidada de las 42 llamas, no sprites ni MultiMesh sin
 # transforms serializados por el backend headless.
 var fire=SurfaceTool.new()
 fire.begin(Mesh.PRIMITIVE_TRIANGLES)
 var index=0
 for i in 21:
  for sign_ in [-1,1]:
   var p=Vector3(float(sign_)*.92,.025,16.5-i*1.6)
   var h=.155+.055*(.5+.5*sin(float(i)*2.61+float(sign_)))
   cyl(3,p,.064,.064,.023,Color("#6b5032"),10)
   cyl(6,p+UP*.025,.055,.052,h,Color("#e4c995"),10)
   cyl(6,p+UP*(h+.025),.051,.045,.009,Color("#ba9d75"),10)
   var base=p+UP*(h+.036)
   var fphase=fmod(float(index)*.6180339,1.)
   var rings=[Vector2(.009,0.),Vector2(.027,.025),Vector2(.020,.059),Vector2(.004,.102)]
   for row in 3:
    for seg in 8:
     var a=float(seg)*TAU/8.
     var b=float(seg+1)*TAU/8.
     var low:Vector2=rings[row]
     var high:Vector2=rings[row+1]
     var va=base+Vector3(cos(a)*low.x,low.y,sin(a)*low.x)
     var vb=base+Vector3(cos(b)*low.x,low.y,sin(b)*low.x)
     var vc=base+Vector3(cos(b)*high.x,high.y,sin(b)*high.x)
     var vd=base+Vector3(cos(a)*high.x,high.y,sin(a)*high.x)
     for pair in [[va,low.y],[vb,low.y],[vc,high.y],[va,low.y],[vc,high.y],[vd,high.y]]:
      fire.set_color(Color(fphase,0.,0.,1.))
      fire.set_uv(Vector2(0.,float(pair[1])/.102))
      fire.add_vertex(pair[0])
   index+=1
 var llamas=MeshInstance3D.new();llamas.name="Llamas42";llamas.mesh=fire.commit();llamas.material_override=llama_material;llamas.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 part.add_child(llamas);llamas.owner=scene
 # Sólo un puñado de luces nativas para el mobiliario y la piedra cercana;
 # el suelo recibe además los 42 reflejos del material de solería.
 for i in [1,5,9,13,17,20]:
  for sign_ in [-1,1]:
   light_at(Vector3(float(sign_)*.92,.30,16.5-i*1.6),Color("#ffaf45"),.85,3.8)
 flush()
 group("IluminacionDePilares")
 for z in [12.72,4.52,-3.46,-13.84]:
  for sign_ in [-1,1]:
   var x=float(sign_)*4.95
   var l=SpotLight3D.new();l.name="BanoDePiedra";l.position=Vector3(x-float(sign_)*.99,.24,z+.20)
   l.basis=Basis.looking_at(Vector3(float(sign_)*.23,.96,-.08).normalized(),Vector3.BACK)
   l.light_color=Color("#ff9d4b");l.light_energy=5.1;l.spot_range=9.6;l.spot_angle=29.;l.spot_attenuation=1.15;l.spot_angle_attenuation=1.2;l.shadow_enabled=false
   part.add_child(l,true);l.owner=scene
 flush()
func _initialize():
 scene=Node3D.new();scene.name="SanMiguel"
 scene.set_script(load("res://noche/iglesia/visita_san_miguel.gd"))
 for i in 7:
  var mat=ShaderMaterial.new();mat.shader=load("res://noche/iglesia/material_iglesia.gdshader");mat.set_shader_parameter("clase",i);mat.set_shader_parameter("grano",load("res://andujar/materiales/superficies.png"));mat.set_shader_parameter("atlas",load("res://andujar/atlas/centro.png"));mats[i]=mat
 # Geometry and collisions are baked into an editable scene (separate semantic groups).
 group("PlantaNaves")
 floor_rect(L,R,ZCAP,ZENT)
 wallz(ZENT,L,-1.75,11.3);wallz(ZENT,1.75,R,11.3)
 box(0,Vector3(0,8.65,ZENT),Vector3(3.50,5.3,.32),CAL,true)
 # Exterior door from within. It is an exit cue, not transparent scenery.
 box(2,Vector3(0,2.1,ZENT+.04),Vector3(3.36,4.2,.24),WOOD,true)
 for i in 7:box(3,Vector3(-1.43+i*.48,2.31,ZENT-.095),Vector3(.025,3.4,.03),DARK)
 wallz(ZCAP,L,P,11.15);wallz(ZCAP,Q,6.25,11.15);wallz(ZCAP,8.05,R,11.15)
 box(0,Vector3(7.15,7.3,ZCAP),Vector3(1.8,7.7,.32),CAL,true)
 # Left aisle openings align with the chapels in the supplied blueprint.
 for zz in [[ZCAP,-17.9],[-14.8,-8.55],[-6.1,4.6],[7.8,12.05],[13.62,ZENT]]:wallx(L,zz[0],zz[1])
 for opening in [[-17.9,-14.8],[-8.55,-6.1],[4.6,7.8],[12.05,13.62]]:
  box(0,Vector3(L,8.2,(opening[0]+opening[1])*.5),Vector3(.32,5.9,opening[1]-opening[0]),CAL,true)
 wallx(R,ZCAP,ZENT)
 for z in A:
  pier(L+.15,z);pier(R-.15,z)
 for z in [15.,8.7,.6,-8.4,-16.2]:
  window_side(L,z);window_side(R,z)
 flush()
 for i in range(A.size()-1):
  var z0:float=A[i+1];var z1:float=A[i]
  group("Tramo_%02d_BovedaEstrellada"%(i+1))
  vault(P,Q,z0,z1,RISE,H,true)
  vault(L,P,z0,z1,SIDE,H,false);vault(Q,R,z0,z1,SIDE,H,false)
  # Spandrels between the taller centre nave and side vaults.
  for xx in [P,Q]:
   for j in 16:
    var za=lerpf(z0,z1,float(j)/16.);var zb=lerpf(z0,z1,float(j+1)/16.)
    var half=(z1-z0)*.5
    var ya=H+arch(2.*(za-z0)/(z1-z0)-1.,half,SIDE)
    var yb=H+arch(2.*(zb-z0)/(z1-z0)-1.,half,SIDE)
    var yta=H+arch(2.*(za-z0)/(z1-z0)-1.,half,RISE)
    var ytb=H+arch(2.*(zb-z0)/(z1-z0)-1.,half,RISE)
    quad(0,Vector3(xx,ya,za),Vector3(xx,yb,zb),Vector3(xx,ytb,zb),Vector3(xx,yta,za),CAL)
  flush()
 group("PilaresCompuestos")
 for z in [19.10,12.72,4.52,-3.46,-13.84]:
  for x in [P,Q]:pillar(x,z)
 flush()
 group("PresbiterioYRetablo")
 apse();retablo()
 for x in [-3.6,3.6]:candelabro(x,-16.2)
 flush()
 group("BancosDeLaNave")
 for i in 14:
  var z=15.75-i*1.85
  for x in [-2.79,2.79]:pew(x,z)
 flush()
 group("AltaresLaterales")
 for x in [-10.65,10.15]:
  for z in [8.6,-7.2]:
   var left=x<0
   var p=Vector3(x,0,z)
   box(1,p+UP*.38,Vector3(.88,.76,1.40),DARK)
   box(2,p+UP*.79,Vector3(.95,.11,1.48),WOOD)
   var dx=.65 if left else -.65
   var frame=p+Vector3(dx,2.1,0)
   tube(2,[frame+Vector3(0,-.62,-.52),frame+Vector3(0,.62,-.52),frame+Vector3(0,.80,0),frame+Vector3(0,.62,.52),frame+Vector3(0,-.62,.52),frame+Vector3(0,-.62,-.52)],.070,WOOD,8)
   quad(2,frame+Vector3(0,-.59,-.48),frame+Vector3(0,.59,-.48),frame+Vector3(0,.59,.48),frame+Vector3(0,-.59,.48),Color("#372e27"))
   for zz in [-.48,.48]:candle(p+Vector3(dx,.86,zz),.20)
 flush()
 group("CandelabrosDeForja")
 for z in [4.52,-3.46]:
  for x in [-3.94,3.94]:candelabro(x,z)
 flush()
 # Plano: anexos occidentales; capillas laterales comunicadas.
 annex("CapillaLateralNorte", -17.25,L+.12,-18.55,-9.6,0,-17.9,-14.8)
 annex("CapillaLateralPequena",-16.3,L+.12,-8.7,-4.6,0,-8.55,-6.1)
 annex("CapillaBautismal",-20.0,L+.12,3.9,10.55,0,4.6,7.8)
 annex("BaseDelCampanario",-20.0,L+.12,12.05,19.40,0,12.05,13.62)
 group("PilaBautismal")
 cyl(1,Vector3(-15.8,0,7.2),.55,.40,.65,STONE,12)
 cyl(1,Vector3(-15.8,.65,7.2),.68,.78,.36,STONE,14)
 cyl(4,Vector3(-15.8,1.02,7.2),.62,.62,.03,Color("#5a696c"),14)
 collide(Vector3(-15.8,.52,7.2),Vector3(1.5,1.1,1.5));flush()
 # Sacristía: sala y distribuidor del extremo norte del plano.
 group("SacristiaDistribuidor")
 floor_rect(5.5,10.60,-28.7,ZCAP)
 wallx(5.5,-28.7,ZCAP,5.6);wallx(10.60,-28.7,ZCAP,5.6)
 wallz(-28.7,5.5,6.3,5.6);wallz(-28.7,8.0,10.6,5.6)
 vault(5.5,10.6,-28.7,ZCAP,1.0,4.8,false)
 flush()
 annex("Sacristia",1.8,10.6,-38.7,-28.7,2,6.3,8.0)
 velas_pasillo()
 # Entradas y recorrido en primera persona.
 var env=WorldEnvironment.new();env.name="AmbienteInterior"
 var e=Environment.new();e.background_mode=Environment.BG_COLOR;e.background_color=Color("#121d2b")
 e.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;e.ambient_light_color=Color("#adbacf");e.ambient_light_energy=.046
 e.tonemap_mode=Environment.TONE_MAPPER_FILMIC
 e.glow_enabled=true;e.glow_intensity=.68;e.glow_hdr_threshold=.86
 e.fog_enabled=true;e.fog_light_color=Color("#332a2b");e.fog_density=.006;e.fog_light_energy=.13
 env.environment=e;scene.add_child(env);env.owner=scene
 var fill=SpotLight3D.new();fill.name="ClaridadDelAltar";fill.position=Vector3(0,11.65,-17.7);fill.basis=Basis.looking_at(Vector3(0,-.93,-.35).normalized(),UP)
 fill.light_color=Color("#ffd5a1");fill.light_energy=2.8;fill.spot_range=23.;fill.spot_angle=49.;fill.shadow_enabled=true
 scene.add_child(fill);fill.owner=scene
 var nave=OmniLight3D.new();nave.name="LuzAmbienteNave";nave.position=Vector3(0,7.,7.);nave.light_color=Color("#afa3a3");nave.light_energy=.33;nave.omni_range=28.;nave.shadow_enabled=false
 scene.add_child(nave);nave.owner=scene
 var player=CharacterBody3D.new();player.name="Visitante";player.position=Vector3(0,.08,17.3)
 scene.add_child(player);player.owner=scene
 var sh=CollisionShape3D.new();sh.name="Capsula";var cap=CapsuleShape3D.new();cap.radius=.30;cap.height=1.70;sh.shape=cap;sh.position.y=.85;player.add_child(sh);sh.owner=scene
 var cam=Camera3D.new();cam.name="Camara";cam.position.y=1.65;cam.fov=75.;cam.current=true;player.add_child(cam);cam.owner=scene
 var packed=PackedScene.new();var err=packed.pack(scene)
 if err==OK:err=ResourceSaver.save(packed,"res://noche/iglesia/SanMiguel.tscn")
 print("Iglesia San Miguel · ",scene.get_child_count()," grupos · resultado ",err)
 scene.free()
 quit(err)
