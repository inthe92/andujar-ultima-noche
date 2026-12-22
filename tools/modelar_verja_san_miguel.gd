extends SceneTree
# Módulos de 1.96 m: murete de ladrillo, albardilla de piedra, verja y pilares.
# Los largos se ajustan conservando los transform originales de cada tramo.
const DIR="res://noche/atrezzo/Calle/"
var st:SurfaceTool
var unit:=BoxMesh.new()
var rng:=RandomNumberGenerator.new()
func caja(p:Vector3,s:Vector3,c:Color):
 var ar=unit.get_mesh_arrays()
 var vs=ar[Mesh.ARRAY_VERTEX]
 var ns=ar[Mesh.ARRAY_NORMAL]
 for i in ar[Mesh.ARRAY_INDEX]:
  st.set_color(c)
  st.set_normal(ns[i])
  st.add_vertex(p+vs[i]*s)
func piedra(p:Vector3,s:Vector3,r:float=0.):
 caja(p,s,Color(.64+r,.39+r,.29+r,.33))
func pilar(x:float):
 piedra(Vector3(x,.065,0),Vector3(.43,.13,.43),-.04)
 piedra(Vector3(x,.23,0),Vector3(.38,.20,.38),-.015)
 piedra(Vector3(x,.68,0),Vector3(.34,.70,.34),.025)
 piedra(Vector3(x,1.055,0),Vector3(.40,.08,.42),-.015)
 piedra(Vector3(x,1.113,0),Vector3(.44,.037,.46),.015)
 # Albardilla de cuatro aguas poco pronunciada.
 var a=Vector3(x-.22,1.13,-.23);var b=Vector3(x+.22,1.13,-.23)
 var c=Vector3(x+.22,1.13,.23);var d=Vector3(x-.22,1.13,.23)
 var e=Vector3(x,1.17,0)
 for t in [[a,b,e],[b,c,e],[c,d,e],[d,a,e]]:
  var normal:Vector3=(t[2]-t[0]).cross(t[1]-t[0]).normalized()
  for v in t:st.set_color(Color(.65,.41,.30,.33));st.set_normal(normal);st.add_vertex(v)
func construir(izq:bool,der:bool)->ArrayMesh:
 st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES);rng.seed=7123
 # Zócalo de piedra rojiza, juntas de mortero y cinco hiladas irregulares.
 piedra(Vector3(0,.068,0),Vector3(1.982,.136,.324),-.045)
 caja(Vector3(0,.354,0),Vector3(1.98,.436,.272),Color(.20,.20,.16,.0))
 for row in 5:
  var left=-.99
  var y=.175+row*.085
  while left<.988:
   var ancho=minf(.99-left,rng.randf_range(.19,.32) if left>-.98 or row%2==0 else .13)
   if ancho<.045:break
   var tono=rng.randf_range(-.10,.115)
   var ladrillo=Color(.70+tono,.59+tono,.43+tono,.0)
   var esp=rng.randf_range(.292,.318)
   caja(Vector3(left+ancho*.5,y+rng.randf_range(-.004,.003),0.),Vector3(ancho-.011,.071+rng.randf_range(-.006,.005),esp),ladrillo)
   left+=ancho
 piedra(Vector3(0,.591,0),Vector3(1.986,.064,.368),-.02)
 piedra(Vector3(0,.636,0),Vector3(1.99,.026,.356),.025)
 var hierro=Color(.105,.115,.105,.67)
 # Barrotes sencillos, cuadrados; sin puntas ornamentales inexistentes en la foto.
 caja(Vector3(0,1.032,0),Vector3(1.98,.035,.038),hierro)
 caja(Vector3(0,.664,0),Vector3(1.98,.027,.033),hierro.darkened(.07))
 for i in 12:
  var x=-.90+float(i)*1.8/11.
  if (izq and x<-.74) or (der and x>.74):continue
  caja(Vector3(x,.85,0),Vector3(.022,.37,.025),hierro.lightened(rng.randf_range(0.,.09)))
 if izq:pilar(-.98)
 if der:pilar(.98)
 st.index()
 return st.commit()
func _initialize():
 for info in [["Tramo",false,false],["Izquierda",true,false],["Derecha",false,true],["DosPilares",true,true]]:
  var mesh=construir(info[1],info[2])
  var err=ResourceSaver.save(mesh,DIR+"VerjaSanMiguel"+info[0]+".res",ResourceSaver.FLAG_COMPRESS)
  if err!=OK:quit(err);return
  print(info[0]," ",mesh.get_aabb()," tris=",mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX].size()/3)
 quit()
