@tool
extends RefCounted
# Cota absoluta no negativa: las reglas del refugio distinguen Y<0.
# El asfalto queda a 0,042 m y la acera 13 cm más alta.
const ASFALTO=["HOYO","TRUCO","VALENCIANA"]
const CALZADA=.042
const ACERA=.172
const R=2.35
const FIN=4.05
const UP=Vector3.UP
const FULL=Rect2(0,0,1,1)
var carriles:Array=[]
var cruces:Array=[]
var triangulos:Array=[]
var celdas={}
# Calzadas que tocan cada celda de 4 m. Se llena al consultar alturas.
var carriles_celda={}
var caras:Array=[]
var tramos:Array=[]
var estadisticas={"calles":0,"tramos":0,"rampas":0,"triangulos":0,"caras_bordillo":0}
func xy(p:Vector3)->Vector2:return Vector2(p.x,p.z)
func v(p:Vector2,h:float=0.)->Vector3:return Vector3(p.x,h,p.y)
func rect(t:Dictionary,x0:float,x1:float,y0:float,y1:float)->PackedVector2Array:
 return PackedVector2Array([t.a+t.u*x0+t.n*y0,t.a+t.u*x1+t.n*y0,t.a+t.u*x1+t.n*y1,t.a+t.u*x0+t.n*y1])
func allana(t:Dictionary,x:float,y:float)->float:
 var lado=absf(y)
 var final=clampf(minf(x+.35,t.d+.35-x)/1.35,0.,1.)
 var rampa=0.
 if t.cruce>=0.:
  rampa=1.-clampf((absf(x-t.cruce)-1.0)/.72,0.,1.)
 var fondo=clampf((lado-R)/1.02,0.,1.)
 var perfil=lerpf(1.,fondo,rampa)
 var h=CALZADA+(ACERA-CALZADA)*perfil*final
 # Talud exterior corto: continuidad con el adoquinado y las plazas.
 return lerpf(h,0.,clampf((lado-3.72)/(FIN-3.72),0.,1.))
func calzadas_en(celda:Vector2i)->Array:
 var lista:Array=[]
 var zona=Rect2(Vector2(celda)*4.,Vector2(4.,4.)).grow(.01)
 for poligono in carriles:
  var caja=Rect2(poligono[0],Vector2.ZERO)
  for q in poligono:caja=caja.expand(q)
  if caja.grow(.01).intersects(zona,true):lista.append(poligono)
 carriles_celda[celda]=lista
 return lista
func en_carril(p:Vector2,excepto:int=-1)->bool:
 for i in carriles.size():
  if i==excepto:continue
  if Geometry2D.is_point_in_polygon(p,carriles[i]):return true
 return false
func preparar(l):
 carriles.clear();carriles_celda.clear();cruces.clear();triangulos.clear();celdas.clear();caras.clear();tramos.clear()
 for line in l.road:
  if line[0] not in ASFALTO:continue
  var a:Vector2=line[1];var b:Vector2=line[2]
  var u=a.direction_to(b);var n=Vector2(-u.y,u.x)
  # Vector3 u.cross(UP) corresponde a (-uz, ux).
  var t={"nombre":line[0],"a":a,"u":u,"n":n,"d":a.distance_to(b),"cruce":-1.}
  tramos.append(t)
  carriles.append(rect(t,-.35,t.d+.35,-R,R))
 carriles_celda.clear()
 for i in tramos.size():
  var t=tramos[i]
  if cruces.any(func(row):return row.nombre==t.nombre):continue
  var opciones:Array=[.16,.79,.38,.60,.27,.68,.49]
  for j in range(5,floori(t.d)-4):opciones.append(float(j)/t.d)
  for f in opciones:
   var x=clampf(t.d*f,2.1,t.d-2.1)
   var p=t.a+t.u*x
   var libre=true
   for lado in [-1.,1.]:
    for k in [-.72,.0,.72]:
     for d in [1.4,2.40,3.38]:
      if l.blocked(v(p+t.u*k+t.n*d*lado),.24) or en_carril(p+t.u*k+t.n*d*lado,i):libre=false
   for fire in l.fires:
    if xy(fire[0]).distance_to(p)<3.6:libre=false
   for fuente in l.fountains:
    if xy(fuente).distance_to(p)<3.6:libre=false
   if libre:
    t.cruce=x
    cruces.append({"nombre":t.nombre,"p":v(p),"u":v(t.u),"n":v(t.n),"tramo":i})
    break
 var ocupados:Array=[]
 for i in tramos.size():
  var t=tramos[i]
  var cortes:Array=[-.35,1.,t.d-1.,t.d+.35]
  for j in range(1,ceili(t.d/2.0)):cortes.append(float(j)*2.)
  if t.cruce>=0.:
   for q in [-1.72,-1.,1.,1.72]:cortes.append(clampf(t.cruce+q,-.35,t.d+.35))
  cortes.sort()
  for lado in [-1.,1.]:
   # Secciones por material: piedra del bordillo, acera, talud exterior.
   var ycuts=[R,R+.16,R+1.02,3.72,FIN]
   for j in range(cortes.size()-1):
    var x0:float=cortes[j];var x1:float=cortes[j+1]
    if x1-x0<.0001:continue
    for k in range(ycuts.size()-1):
     var y0:float=ycuts[k]*lado;var y1:float=ycuts[k+1]*lado
     var area=rect(t,x0,x1,y0,y1)
     var partes:Array=[area]
     # Evita aceras que crucen una calzada en las intersecciones.
     for obstacle in carriles+ocupados:
      var nuevas=[]
      for parte in partes:
       if not bounds(parte).intersects(bounds(obstacle)):nuevas.append(parte)
       else:nuevas.append_array(Geometry2D.clip_polygons(parte,obstacle))
      partes=nuevas
      if partes.is_empty():break
     for parte in partes:
      var idx=Geometry2D.triangulate_polygon(parte)
      for j2 in range(0,idx.size(),3):
       var ps:PackedVector3Array=[]
       for k2 in 3:
        var q:Vector2=parte[idx[j2+k2]]
        var loc=q-t.a
        ps.append(v(q,allana(t,loc.dot(t.u),loc.dot(t.n))))
       registrar(ps,"acera_bordillo" if k==0 else "baldosa",t)
    # Arista vertical de piedra, reducida al nivel del asfalto en los vados.
    var p0=t.a+t.u*x0+t.n*R*lado
    var p1=t.a+t.u*x1+t.n*R*lado
    if not en_carril((p0+p1)*.5+t.n*.01*lado,i):
     var h0=allana(t,x0,R*lado);var h1=allana(t,x1,R*lado)
     if maxf(h0,h1)>CALZADA+.001:
      caras.append({"p":[v(p0,CALZADA-.006),v(p1,CALZADA-.006),v(p1,h1),v(p0,h0)],"uv":Rect2(x0/.68,0.,(x1-x0)/.68,1.)})
   ocupados.append(rect(t,-.35,t.d+.35,R*lado,FIN*lado))
 estadisticas={"calles":ASFALTO.size(),"tramos":tramos.size(),"rampas":cruces.size()*2,"triangulos":triangulos.size(),"caras_bordillo":caras.size()}
func bounds(poly:PackedVector2Array)->Rect2:
 var r=Rect2(poly[0],Vector2.ZERO)
 for p in poly:r=r.expand(p)
 return r.grow(.0001)
func registrar(ps:PackedVector3Array,tex:String,t:Dictionary):
 if (ps[1]-ps[0]).cross(ps[2]-ps[0]).length_squared()<.000000001:return
 var idx=triangulos.size()
 var uvs=PackedVector2Array()
 for p in ps:
  var q=xy(p)-t.a
  uvs.append(Vector2(q.dot(t.u)/.68,(absf(q.dot(t.n))-R)/.16) if tex=="acera_bordillo" else xy(p)/1.45)
 triangulos.append({"p":ps,"tex":tex,"uv":uvs})
 var b=bounds(PackedVector2Array([xy(ps[0]),xy(ps[1]),xy(ps[2])]))
 var lo=Vector2i((b.position/4.).floor());var hi=Vector2i((b.end/4.).floor())
 for x in range(lo.x,hi.x+1):
  for y in range(lo.y,hi.y+1):
   var key=Vector2i(x,y)
   if not celdas.has(key):celdas[key]=[]
   celdas[key].append(idx)
func altura(p:Vector3)->float:
 var q=xy(p)
 var celda=Vector2i((q/4.).floor())
 var calzadas=carriles_celda.get(celda)
 if calzadas==null:calzadas=calzadas_en(celda)
 for poligono in calzadas:
  if Geometry2D.is_point_in_polygon(q,poligono):return CALZADA
 var h=0.
 for idx in celdas.get(celda,[]):
  var ps:PackedVector3Array=triangulos[idx].p
  var a=xy(ps[0]);var b=xy(ps[1]);var c=xy(ps[2])
  var ab=b-a;var ac=c-a;var q0=q-a
  var det=ab.cross(ac)
  if absf(det)<.000001:continue
  var u=q0.cross(ac)/det;var t=ab.cross(q0)/det
  if u>=-.0001 and t>=-.0001 and u+t<=1.0001:
   h=maxf(h,ps[0].y*(1.-u-t)+ps[1].y*u+ps[2].y*t)
 return h
func construir(c):
 var mat=ShaderMaterial.new()
 mat.shader=preload("res://noche/bordillo_real.gdshader")
 mat.set_shader_parameter("grano",preload("res://andujar/materiales/superficies.png"))
 mat.set_shader_parameter("heat",c.heat)
 mat.set_shader_parameter("noche_cine",1.)
 c.material["acera_bordillo"]=mat
 for part in triangulos:
  var ps:PackedVector3Array=part.p
  c.triangulo_pavimento(part.tex,ps,part.uv,Color("c4b8aa") if part.tex=="baldosa" else Color("a99f91"))
 for face in caras:
  var p=face.p
  c.quad("acera_bordillo",p[0],p[1],p[2],p[3],face.uv,Color("a99f91"))
 print("ACERAS · ",estadisticas)
