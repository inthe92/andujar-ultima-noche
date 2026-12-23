extends SceneTree
# Escultura de equinos caídos, malla real, a escala métrica. Genera dos
# variantes de pelaje y arreos a partir de secciones anatómicas no esferas.
var st:SurfaceTool
var pelaje:Color
var crin:Color
var hocico:Color
var manta:Color
var cuero:Color
var dorado:=Color("#ae8542")
var oscuro:=Color("#25232a")
var tabla=[
 [-.86,.34,-.035,.13,.14],
 [-.76,.36,-.015,.27,.25],
 [-.58,.40,0.,.34,.36],
 [-.34,.42,0.,.39,.45],
 [-.06,.40,.015,.37,.45],
 [.22,.42,.005,.35,.42],
 [.47,.43,-.01,.36,.41],
 [.70,.39,-.02,.30,.31],
 [.83,.32,-.02,.12,.15]
]
func _initialize():run.call_deferred()
func tri(a:Vector3,b:Vector3,c:Vector3,ua:Vector2,ub:Vector2,uc:Vector2,col:Color,clase:float):
 for dato in [[a,ua],[b,ub],[c,uc]]:
  st.set_uv(dato[1]);st.set_uv2(Vector2(clase,0.));st.set_color(col);st.add_vertex(dato[0]+Vector3(.126,.036,-.263))

func quad(a:Vector3,b:Vector3,c:Vector3,d:Vector3,ua:Vector2,ub:Vector2,uc:Vector2,ud:Vector2,col:Color,clase:float):
 tri(a,b,c,ua,ub,uc,col,clase);tri(a,c,d,ua,uc,ud,col,clase)

# Sección elíptica por eje local: [centro, radio vertical, radio lateral].
func loft(filas:Array,col:Color,clase:float,sides:int=10):
 var vertices=[]
 for i in filas.size():
  var centro:Vector3=filas[i][0]
  var eje:Vector3=filas[mini(filas.size()-1,i+1)][0]-filas[maxi(0,i-1)][0]
  eje=eje.normalized()
  var lado=eje.cross(Vector3.UP).normalized()
  if lado.length_squared()<.001:lado=eje.cross(Vector3.RIGHT).normalized()
  var arriba=lado.cross(eje).normalized()
  var ring=[]
  for j in sides:
   var a=TAU*float(j)/sides
   var variacion=1.+.035*sin(j*2.7+i*.8)
   ring.append(centro+arriba*cos(a)*float(filas[i][1])*variacion+lado*sin(a)*float(filas[i][2])*variacion)
  vertices.append(ring)
 for i in range(filas.size()-1):
  for j in sides:
   var k=(j+1)%sides
   var color=col.lerp(col.lightened(.11),.5+.5*sin(j*.91+i*.3))
   quad(vertices[i][j],vertices[i+1][j],vertices[i+1][k],vertices[i][k],Vector2(float(j)/sides,float(i)),Vector2(float(j)/sides,float(i+1)),Vector2(float(j+1)/sides,float(i+1)),Vector2(float(j+1)/sides,float(i)),color,clase)
 for i in [0,filas.size()-1]:
  for j in sides:
   var k=(j+1)%sides
   tri(filas[i][0],vertices[i][j] if i>0 else vertices[i][k],vertices[i][k] if i>0 else vertices[i][j],Vector2(.5,.5),Vector2(j,0),Vector2(k,0),col,clase)

func oval(c:Vector3,s:Vector3,col:Color,clase:float=0.,n:int=9):
 var rings=[]
 for i in range(7):
  var a=PI*float(i)/6.
  rings.append([c+Vector3(-cos(a)*s.x*.5,0,0),maxf(.001,s.y*.5*sin(a)),maxf(.001,s.z*.5*sin(a))])
 loft(rings,col,clase,n)

func cordon(puntos:Array,r:float,col:Color,clase:float=2.,n:int=5):
 var f=[]
 for p in puntos:f.append([p,r,r])
 loft(f,col,clase,n)

func cuerpo():
 var rings=[]
 for t in tabla:rings.append([Vector3(t[0],t[1],t[2]),t[3],t[4]])
 loft(rings,pelaje,0.,16)
 # Pecho, cuello curvo, garganta y cabeza claramente equinos.
 loft([
  [Vector3(-.57,.43,-.08),.29,.29],
  [Vector3(-.70,.40,-.14),.27,.26],
  [Vector3(-.86,.34,-.20),.235,.22],
  [Vector3(-1.03,.26,-.26),.17,.155],
  [Vector3(-1.19,.20,-.26),.115,.115]
 ],pelaje,0.,12)
 loft([
  [Vector3(-1.085,.235,-.27),.105,.12],
  [Vector3(-1.22,.22,-.265),.196,.165],
  [Vector3(-1.34,.205,-.24),.16,.135],
  [Vector3(-1.46,.17,-.205),.13,.098],
  [Vector3(-1.59,.138,-.18),.103,.116],
  [Vector3(-1.682,.128,-.18),.075,.098]
 ],pelaje,0.,12)
 oval(Vector3(-1.595,.137,-.18),Vector3(.19,.188,.225),hocico,0.)
 # Orejas con volumen angular y un interior oscuro, recostadas.
 for lado in [-1,1]:
  var base=Vector3(-1.145,.345,-.26+lado*.102)
  var punta=base+Vector3(.11,.145,lado*.08)
  loft([[base,.045,.055],[base.lerp(punta,.50),.044,.039],[punta,.004,.005]],pelaje,0.,7)
  tri(base+Vector3(-.015,.04,0),base.lerp(punta,.51)+Vector3(-.028,.026,0),punta+Vector3(-.006,0,0),Vector2.ZERO,Vector2(.5,0),Vector2(1,1),hocico,0.)
 # Ojos cerrados y hocico, sin detalle gráfico de lesiones.
 oval(Vector3(-1.275,.407,-.283),Vector3(.076,.022,.046),oscuro,2.,8)
 cordon([Vector3(-1.31,.413,-.286),Vector3(-1.278,.417,-.279),Vector3(-1.244,.409,-.274)],.006,pelaje.darkened(.41))
 oval(Vector3(-1.621,.227,-.251),Vector3(.063,.014,.038),oscuro,2.,8)
 oval(Vector3(-1.625,.226,-.117),Vector3(.061,.014,.035),oscuro,2.,8)
 # Línea de la boca, fina y siguiendo el hocico.
 cordon([Vector3(-1.64,.115,-.25),Vector3(-1.626,.111,-.184),Vector3(-1.638,.115,-.11)],.005,oscuro)

func pierna(puntos:Array,radios:Array):
 var f=[]
 for i in puntos.size():f.append([puntos[i],radios[i][0],radios[i][1]])
 loft(f,pelaje,0.,10)
 # Corona y casco separados pero unidos a la cuartilla.
 var fin:Vector3=puntos.back()
 var eje:Vector3=(fin-puntos[puntos.size()-2]).normalized()
 var base=fin-eje*.035
 loft([[base,.077,.077],[fin+eje*.06,.086,.084],[fin+eje*.095,.079,.081]],oscuro,2.,9)

func extremidades(variante:int):
 var v=.035 if variante==1 else 0.
 # Volumen muscular superior, articulación estrecha y caña, sin patas cilíndricas.
 pierna([Vector3(-.49,.18,.16),Vector3(-.52,.16,.39),Vector3(-.31,.13,.57),Vector3(-.15,.095,.73),Vector3(-.10,.09,.84)],
 [[.14,.135],[.12,.10],[.075,.072],[.043,.05],[.049,.057]])
 pierna([Vector3(-.57,.59,.12),Vector3(-.43,.41,.42),Vector3(-.65,.23,.64),Vector3(-.86+v,.11,.84),Vector3(-.99+v,.09,.94)],
 [[.17,.17],[.13,.115],[.081,.075],[.052,.05],[.05,.057]])
 pierna([Vector3(.61,.20,.13),Vector3(.48,.16,.38),Vector3(.83,.105,.55),Vector3(1.13,.085,.65),Vector3(1.19,.09,.69)],
 [[.18,.16],[.14,.12],[.077,.072],[.048,.052],[.051,.055]])
 pierna([Vector3(.60,.54,.11),Vector3(.34,.38,.39),Vector3(.69,.22,.71),Vector3(.99-v,.115,.85),Vector3(1.09-v,.095,.91)],
 [[.21,.19],[.15,.13],[.078,.075],[.052,.051],[.051,.057]])

func pelo():
 # Banda de pelo continua y mechones con volumen sobre el borde dorsal.
 loft([[Vector3(-.57,.60,-.275),.052,.065],[Vector3(-.74,.56,-.30),.055,.052],[Vector3(-.90,.50,-.34),.043,.044],[Vector3(-1.06,.43,-.34),.039,.039],[Vector3(-1.16,.39,-.32),.014,.016]],crin,1.,9)
 for i in range(9):
  var x=-.60-float(i)*.068
  var y=.59-float(i)*.022
  var z=-.255-float(i)*.010
  var d=Vector3(.095+sin(i*2.2)*.035,-.065,-.075)
  loft([[Vector3(x,y,z),.046,.043],[Vector3(x,y,z)+d*.55,.035,.026],[Vector3(x,y,z)+d,.008,.009]],crin,1.,6)
 loft([[Vector3(.78,.32,-.17),.065,.070],[Vector3(.99,.23,-.27),.075,.083],[Vector3(1.19,.095,-.37),.061,.077],[Vector3(1.40,.058,-.40),.030,.047]],crin,1.,8)
 for i in range(6):
  var off=(i-2.5)*.029
  loft([[Vector3(.76,.38,-.16+off),.047,.042],[Vector3(.98,.26,-.28+off),.050,.047],[Vector3(1.24,.115,-.35+off*.9),.053,.042],[Vector3(1.48+sin(i*1.6)*.08,.055,-.42+off),.009,.008]],crin,1.,7)
 # Flequillo del caballo, pasando entre las orejas.
 for i in range(4):
  cordon([Vector3(-1.15,.32,-.31+i*.023),Vector3(-1.26,.36,-.32+i*.021),Vector3(-1.31,.34,-.30+i*.021)],.014,crin,1.,5)

func contorno(x:float,ang:float,extra:float)->Vector3:
 var a=tabla[0];var b=tabla[1]
 for i in range(tabla.size()-1):
  if x>=tabla[i][0] and x<=tabla[i+1][0]:
   a=tabla[i];b=tabla[i+1];break
 var t=clampf((x-float(a[0]))/(float(b[0])-float(a[0])),0.,1.)
 var y=lerpf(a[1],b[1],t)
 var z=lerpf(a[2],b[2],t)
 var ry=lerpf(a[3],b[3],t)
 var rz=lerpf(a[4],b[4],t)
 return Vector3(x,y+cos(ang)*(ry+extra),z+sin(ang)*(rz+extra))
func arneses(variante:int):
 # Manta bordada: curvada siguiendo las secciones del animal. UV mantiene
 # ribetes, rombos, bordado y flecos incluso al mirarla de cerca.
 var nx=10;var na=13
 for i in nx:
  var x0=lerpf(-.45,.43,float(i)/nx);var x1=lerpf(-.45,.43,float(i+1)/nx)
  for j in na:
   var a0=lerpf(-2.58,.62,float(j)/na);var a1=lerpf(-2.58,.62,float(j+1)/na)
   quad(contorno(x0,a0,.025),contorno(x1,a0,.025),contorno(x1,a1,.025),contorno(x0,a1,.025),Vector2(float(i)/nx,float(j)/na),Vector2(float(i+1)/nx,float(j)/na),Vector2(float(i+1)/nx,float(j+1)/na),Vector2(float(i)/nx,float(j+1)/na),manta,3.)
 # Ribete real y borlas de metal mate, cuero y tela.
 for x in [-.45,.43]:
  var borde=[]
  for i in range(14):borde.append(contorno(x,lerpf(-2.58,.62,float(i)/13.),.035))
  cordon(borde,.012,dorado,2.,5)
 for j in range(13):
  var p=contorno(lerpf(-.43,.41,float(j)/12.),.62,.038)
  cordon([p,p+Vector3(0.,-.014,.045),p+Vector3(.006,-.025,.075)],.007,dorado,2.,5)
 # Cincha de cuero alrededor del cuerpo.
 var cincha=[]
 for j in range(17):cincha.append(contorno(-.31,TAU*float(j)/16.,.045))
 cordon(cincha,.017,cuero,2.,5)
 # Brida y cabezada, no una textura plana.
 cordon([Vector3(-1.59,.195,-.27),Vector3(-1.56,.228,-.18),Vector3(-1.52,.205,-.09),Vector3(-1.52,.12,-.085)],.013,cuero)
 cordon([Vector3(-1.22,.31,-.34),Vector3(-1.38,.29,-.34),Vector3(-1.56,.212,-.25)],.012,cuero)
 cordon([Vector3(-1.185,.25,-.36),Vector3(-1.218,.348,-.257),Vector3(-1.24,.249,-.121)],.012,cuero)
 oval(Vector3(-1.43,.25,-.235),Vector3(.041,.032,.035),dorado,2.,7)
 cordon([Vector3(-1.52,.13,-.11),Vector3(-1.25,.075,.08),Vector3(-.96,.065,.37),Vector3(-.73,.046,.33),Vector3(-.94,.04,.16)],.009,cuero,2.,5)
 if variante==0:
  for i in range(6):
   var at=Vector3(-.67-i*.087,.365-i*.024,-.15+sin(i*.7)*.045)
   oval(at,Vector3(.075,.067,.073),Color("#8f302e") if i%2==0 else Color("#c1b399"),2.,7)

func guardar(vari:int,nombre:String):
 pelaje=Color("#603b29") if vari==0 else Color("#a6a4a1")
 crin=Color("#282227") if vari==0 else Color("#aaa396")
 hocico=Color("#573730") if vari==0 else Color("#68656a")
 manta=Color("#6b272c") if vari==0 else Color("#263b64")
 cuero=Color("#6e3a23") if vari==0 else Color("#733b35")
 st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
 cuerpo();extremidades(vari);pelo();arneses(vari)
 st.generate_normals()
 var mesh=st.commit()
 var arr=mesh.surface_get_arrays(0)
 print(nombre," ",arr[0].size()/3," tris ",mesh.get_aabb())
 var path="res://noche/atrezzo/Restos/"+nombre+"3D.res"
 if ResourceSaver.save(mesh,path)!=OK:push_error("No guardado "+path);quit(1)
func run():
 guardar(0,"CaballoCastano")
 guardar(1,"CaballoTordo")
 quit()
