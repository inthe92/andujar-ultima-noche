@tool
extends RefCounted
# Toldos de lona tridimensionales, generados con la misma orientación de la fachada.
# Las superficies se agrupan por el sistema de lotes de Ciudad, no un nodo por pliegue.
const UP=Vector3.UP
const FULL=Rect2(0,0,1,1)
var ciudad
var huellas:Array=[]
func preparar(c):
 ciudad=c
 huellas.clear()
 var mat=ShaderMaterial.new()
 mat.shader=preload("res://noche/toldos.gdshader")
 mat.set_shader_parameter("lona",ciudad.atlas["centro"])
 mat.set_shader_parameter("heat",ciudad.heat)
 mat.set_shader_parameter("noche_cine",1.)
 mat.set_shader_parameter("viento",1.)
 ciudad.material["toldos"]=mat

func panel(p:Vector3,u:Vector3,n:Vector3,span:float,h:float,skin:int,tint:Color,indice:int=0,total:int=1,aroma:bool=false):
 if skin==2:
  for y in [16.,130.,244.]:
   # Los tres paños verdes de los balcones, con borde independiente.
   for x in [36.,143.,252.]:
    lona(p,u,n,span,h,skin,Rect2(x,y,95.,25.),.80,tint)
 elif skin==3:
  lona(p,u,n,span,h,skin,Rect2(17.,369.,350.,48.),1.82,tint)
 elif skin==7:
  lona(p,u,n,span,h,skin,Rect2(17.,335.,355.,61.),1.82,Color("f7e9dc"),indice>0,indice<total-1,aroma)

func uv(panel_id:int,r:Rect2)->Rect2:
 return Rect2((Vector2((panel_id%4)*384.,(panel_id/4)*512.)+r.position)/Vector2(1536.,1024.),r.size/Vector2(1536.,1024.))

func lona(p,u,n,span,h,id,r:Rect2,depth,tint,une_izquierda=false,une_derecha=false,aroma=false):
 # En una fachada corrida los paños se tocan, pero en sus extremos
 # mantenemos el margen de piedra y los laterales del toldo.
 var left=-span*.5 if une_izquierda else (r.position.x/384.-.5)*span
 var right=span*.5 if une_derecha else (r.end.x/384.-.5)*span
 var width=right-left
 var top=h*(1.-r.position.y/512.)
 var low=h*(1.-r.end.y/512.)
 # El friso sobre las cristaleras lleva el cartel; la lona queda arriba.
 if aroma:low=maxf(low,top-1.18)
 var hem=.30 if aroma else clampf((top-low)*.16,.11,.24)
 var front=low+hem
 if depth>1.:huellas.append({"a":p+u*left,"b":p+u*right,"u":u,"n":n,"profundidad":depth,"alto":top,"bajo":low})
 var color=tint*Color(.98,.98,.98)
 var muestra=r
 if aroma:muestra=Rect2(r.position+Vector2(14.,2.),r.size-Vector2(28.,4.))
 var sections=maxi(4,ceili(width/.40))
 # Dos tramos en la sección; ligera comba en el centro y un labio inferior ondulado.
 for i in sections:
  var s0=float(i)/sections
  var s1=float(i+1)/sections
  var x0=left+s0*width
  var x1=left+s1*width
  var dz0=.028*sin(s0*TAU*sections*.5)
  var dz1=.028*sin(s1*TAU*sections*.5)
  var a=p+u*x0+UP*top+n*.045
  var b=p+u*x1+UP*top+n*.045
  var f0=p+u*x0+UP*front+n*(depth+dz0)
  var f1=p+u*x1+UP*front+n*(depth+dz1)
  var comba0=(.115+.022*sin(s0*TAU*sections*.5)) if aroma else (.055 if depth>1. else .03)
  var comba1=(.115+.022*sin(s1*TAU*sections*.5)) if aroma else (.055 if depth>1. else .03)
  var m0=a.lerp(f0,.52)-UP*comba0
  var m1=b.lerp(f1,.52)-UP*comba1
  var stripe=Rect2(muestra.position.x+s0*muestra.size.x,muestra.position.y,(s1-s0)*muestra.size.x,muestra.size.y*.79)
  var texture=uv(id,stripe)
  var peso0=0. if i==0 and not une_izquierda else .36
  var peso1=0. if i==sections-1 and not une_derecha else .36
  cuadro_viento(a,b,m1,m0,Rect2(texture.position,Vector2(texture.size.x,texture.size.y*.52)),color,[0.,0.,peso1,peso0])
  cuadro_viento(m0,m1,f1,f0,Rect2(texture.position+Vector2(0.,texture.size.y*.52),Vector2(texture.size.x,texture.size.y*.48)),color,[peso0,peso1,0.,0.])
  var v0=f0-UP*(hem*(.80+.20*sin(s0*TAU*sections*.5)))
  var v1=f1-UP*(hem*(.80+.20*sin(s1*TAU*sections*.5)))
  var borde=uv(id,Rect2(stripe.position.x,muestra.position.y+muestra.size.y*.79,stripe.size.x,muestra.size.y*.21))
  cuadro_viento(f0,f1,v1,v0,borde,color,[0.,0.,1.,1.])
 # Laterales triangulares de tela: hacen legible el volumen de perfil.
 if depth>1.:
  var lados=[]
  if not une_izquierda:lados.append(left)
  if not une_derecha:lados.append(left+width)
  for x in lados:
   var muro=p+u*x+n*.045
   var a=muro+UP*top
   var b=muro+UP*front+n*(depth-.045)
   var z=muro+UP*front
   var lateral=uv(id,Rect2(r.position.x+10.,r.position.y+7.,10.,r.size.y*.56))
   cuadro_viento(a,b,z,z,lateral,color*Color(.81,.81,.81),[0.,0.,0.,0.])
 # Bastidor: tubo delantero, guía en muro y brazos inclinados.
 var x2=left+width
 var lado0=p+u*left
 var lado1=p+u*x2
 var metal=Color("4b4542")
 barra(lado0+UP*(front-.016)+n*depth,lado1+UP*(front-.016)+n*depth,.048,metal)
 barra(lado0+UP*top+n*.045,lado1+UP*top+n*.045,.045,metal)
 var soportes=[0.06,0.94]
 # Mover los brazos próximos a la unión hacia la mitad de cada paño:
 # el rótulo de la fachada puede quedar debajo sin atravesar el bastidor.
 if une_izquierda:soportes[0]=.46
 if une_derecha:soportes[1]=.54
 for f in soportes:
  var q=p+u*(left+width*f)
  barra(q+UP*(front-.33)+n*.06,q+UP*(front-.02)+n*(depth-.015),.040,metal)
  barra(q+UP*top+n*.045,q+UP*(front-.02)+n*depth,.024,metal)
  # Anclajes de metal a la fachada, no postes en la acera.
  barra(q+UP*(front-.42)+n*.072,q+UP*(front-.22)+n*.072,.095,metal)

# Alfa de vértice = movilidad, no transparencia. Guías y aristas fijas;
# pliegues bajos del faldón libres. Las juntas comparten fase mundial.
func cuadro_viento(a,b,c,d,uv:Rect2,col:Color,pesos:Array):
 var tile=ciudad.lote("toldos",(a+c)*.5)
 var ps=[a,b,c,d]
 var coords=[uv.position,Vector2(uv.end.x,uv.position.y),uv.end,Vector2(uv.position.x,uv.end.y)]
 for i in [0,1,2,0,2,3]:
  tile.set_color(Color(col.r,col.g,col.b,pesos[i]))
  tile.set_uv(coords[i])
  tile.add_vertex(ps[i])

func barra(a:Vector3,b:Vector3,width:float,tint:Color):
 var d=a.direction_to(b)
 if d.length_squared()<.001:return
 var s=d.cross(UP).normalized()
 if s.length_squared()<.01:s=Vector3.RIGHT
 var t=d.cross(s).normalized()
 s*=width*.5
 t*=width*.5
 var corners=[s+t,s-t,-s-t,-s+t]
 for i in 4:
  var j=(i+1)%4
  ciudad.quad("",a+corners[i],a+corners[j],b+corners[j],b+corners[i],FULL,tint)
 ciudad.quad("",a+corners[3],a+corners[2],a+corners[1],a+corners[0],FULL,tint)
 ciudad.quad("",b+corners[0],b+corners[1],b+corners[2],b+corners[3],FULL,tint)
