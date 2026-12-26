extends RefCounted
# Sangre que mancha. Cada herida lanza salpicaduras en la dirección del golpe:
# si hay una fachada detrás, ahí se queda, y parte de ella chorrea despacio.
# El suelo guarda charcos y gotas. Todo sale de dos piscinas fijas, cada una en
# un solo lote: la mancha más vieja deja sitio a la nueva.
const ATLAS="res://noche/arcade/recursos_propios/sangre.png"
const Arte=preload("res://noche/arcade/recursos_propios/atlas_sprite.gd")
const LADO=4
const PARED=[0,1,2,3]
const CHORREO=[4,5,6,7]
const CHARCO=[8,9]
const ARRASTRE=10
const GOTEO=11
const AIRE=[12,13,14,15]
const MANCHAS=240
const MANCHAS_MOVIL=110
const GOTAS=84
const GOTAS_MOVIL=36
const RAYOS=6 # paredes consultadas por fotograma, pase lo que pase
const COLA=48
const ALCANCE=5.2
const PRISA=13. # metros por segundo hasta la pared
const ESCURRE=5.5 # segundos que tarda un chorreón en bajar
const SEPARA=.11 # entre dos salpicaduras del mismo enemigo
var movil:=false
var raiz:Node3D
var lote:MultiMeshInstance3D
var aire:MultiMeshInstance3D
var manchas:Array=[]
var siguiente:=0
var gotas:Array=[]
var gota:=0
var cola:Array=[]
var heridos:Dictionary={}
var azar:=RandomNumberGenerator.new()
var puestas:=0
var en_pared:=0
func montar(parent:Node3D):
 raiz=Node3D.new();raiz.name="SangreArcade";parent.add_child(raiz);azar.seed=4127
 lote=crear(MANCHAS,true);aire=crear(GOTAS,false);limpiar()
func crear(maximo:int,pegada:bool)->MultiMeshInstance3D:
 var tex=Arte.textura(ATLAS)
 if tex==null:return null
 var q=QuadMesh.new();q.size=Vector2.ONE
 if pegada:q.subdivide_depth=1 # la fila central separa la mancha de su chorreón
 var material=ShaderMaterial.new();material.shader=preload("res://noche/arcade/sangre.gdshader")
 material.set_shader_parameter("atlas",tex);material.set_shader_parameter("paleta_arcade",1.);q.material=material
 var mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.use_custom_data=true;mm.mesh=q
 mm.instance_count=maximo;mm.visible_instance_count=0
 var n=MultiMeshInstance3D.new();n.multimesh=mm;n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 n.custom_aabb=AABB(Vector3.ONE*-400.,Vector3.ONE*800.);raiz.add_child(n);return n
func iluminar(calor):
 for n in [lote,aire]:
  if n!=null:n.multimesh.mesh.material.set_shader_parameter("heat",calor)
func limpiar():
 manchas.clear();gotas.clear();cola.clear();heridos.clear();siguiente=0;gota=0;puestas=0;en_pared=0
 for n in [lote,aire]:
  if n!=null:n.multimesh.visible_instance_count=0
func tope()->int:return MANCHAS_MOVIL if movil else MANCHAS
func una(lista:Array)->int:return lista[azar.randi_range(0,lista.size()-1)]
# --- Lo que pide el juego -------------------------------------------------
func herida(g,e,at:Vector3,fuerte:bool):
 # El fuego quema, no sangra.
 if float(e.get("llamas",0.))>0.:return
 var ahora:float=g.clock
 if absf(ahora-float(heridos.get(e.id,-9.)))<SEPARA:return
 if heridos.size()>160:heridos.clear()
 heridos[e.id]=ahora
 var dir=rumbo(g,at)
 rociar(at,dir,.30,2 if fuerte else 1,Vector2(.75,1.25) if fuerte else Vector2(.42,.85),.45)
 salpicar(at,dir*2.6,(3 if movil else 6) if fuerte else (2 if movil else 4),Vector2(.07,.17))
func muerte(g,p:Vector3,alto:float,fuerte:bool):
 var at=p+Vector3.UP*alto*.58;var dir=rumbo(g,at)
 rociar(at,dir,.55 if fuerte else .38,(3 if movil else 5) if fuerte else (2 if movil else 3),Vector2(1.2,2.1) if fuerte else Vector2(.8,1.5),.60)
 salpicar(at,dir*(4. if fuerte else 2.6),(7 if movil else 14) if fuerte else (4 if movil else 8),Vector2(.09,.26))
 suelo(g,p,azar.randf_range(1.7,2.4) if fuerte else azar.randf_range(1.2,1.8),una(CHARCO))
 if fuerte:suelo(g,p+dir*azar.randf_range(.9,1.6),azar.randf_range(.9,1.4),una([ARRASTRE,GOTEO]),atan2(dir.x,dir.z)+PI)
func remate(g,p:Vector3,alto:float,dir:Vector3):
 var at=p+Vector3.UP*alto*.55
 rociar(at,dir,.75,6 if movil else 9,Vector2(1.4,2.7),.65)
 salpicar(at,dir*3.6,12 if movil else 26,Vector2(.10,.34))
 suelo(g,p,2.9,una(CHARCO))
 for i in 3:
  var a=azar.randf_range(-PI,PI);suelo(g,p+Vector3(cos(a),0,sin(a))*azar.randf_range(.9,1.8),azar.randf_range(.8,1.5),una([GOTEO,9]))
# Quien dispara está detrás de la bala: la sangre sale hacia el otro lado.
func rumbo(g,at:Vector3)->Vector3:
 var d:Vector3=at-g.pos;d.y=0.
 return d.normalized() if d.length_squared()>.01 else Vector3(sin(g.yaw),0,-cos(g.yaw))
# --- Salpicaduras que buscan pared -----------------------------------------
func rociar(at:Vector3,dir:Vector3,abre:float,n:int,tam:Vector2,chorrea:float):
 for i in n:
  if cola.size()>=COLA:return
  var giro=azar.randfn(0.,abre) if i>0 else azar.randf_range(-.12,.12)
  var d=dir.rotated(Vector3.UP,clampf(giro,-1.5,1.5));d.y=azar.randf_range(-.26,.55)
  cola.append({"a":at,"d":d.normalized(),"tam":azar.randf_range(tam.x,tam.y),"chorrea":azar.randf()<chorrea,"t":0.,"fin":-1.})
func atender(g,dt:float):
 var rayos=0
 for i in range(cola.size()-1,-1,-1):
  var q=cola[i]
  if q.fin<0.:
   if rayos>=RAYOS:continue
   rayos+=1
   var golpe=pared(g.sim.level,q.a,q.a+q.d*ALCANCE)
   if golpe.is_empty():cola.remove_at(i);continue
   q.golpe=golpe;q.fin=q.a.distance_to(golpe.p)/PRISA
  q.t+=dt
  if q.t<q.fin:continue
  cola.remove_at(i);pegar(g,q)
# Primera fachada entre dos puntos. Un coche, un árbol o un pilar paran la sangre
# sin mancharse: su dibujo no coincide con su caja.
func pared(nivel,a:Vector3,b:Vector3)->Dictionary:
 if nivel==null or not "cells" in nivel:return {}
 var s=Vector2(a.x,a.z);var e=Vector2(b.x,b.z);var mejor=INF;var linea=null;var largo=s.distance_to(e)
 if largo<.05:return {}
 var lo=Vector2i((s.min(e)/8.).floor());var hi=Vector2i((s.max(e)/8.).floor())
 for x in range(lo.x,hi.x+1):
  for z in range(lo.y,hi.y+1):
   for l:Array in nivel.cells.get(Vector2i(x,z),[]):
    var en=INF
    if l[4]!=null:
     var c=l[4].box.intersects_segment(l[4].to_local*a,l[4].to_local*b)
     if c!=null:
      c=l[4].to_world*c;en=s.distance_to(Vector2(c.x,c.z))
    elif l[2]>0.:
     var cerca=Geometry2D.get_closest_point_to_segment(l[0],s,e)
     if cerca.distance_squared_to(l[0])<l[2]*l[2]:en=s.distance_to(cerca)
    else:
     var c=Geometry2D.segment_intersects_segment(s,e,l[0],l[1])
     if c!=null:
      en=s.distance_to(c);var y=lerpf(a.y,b.y,en/largo)
      if y>=l[3] or y<l[5]:en=INF
    if en<mejor:mejor=en;linea=l
 if linea==null or linea[4]!=null or linea[2]>0.:return {}
 var p=a.lerp(b,mejor/largo);var u:Vector2=(linea[1]-linea[0]).normalized();var n=Vector2(-u.y,u.x)
 if n.dot(s-Vector2(p.x,p.z))<0.:n=-n
 return {"p":p,"n":Vector3(n.x,0,n.y),"linea":linea}
func pegar(g,q:Dictionary):
 var l:Array=q.golpe.linea;var p:Vector3=q.golpe.p;var n:Vector3=q.golpe.n
 var a:Vector2=l[0];var b:Vector2=l[1];var largo=a.distance_to(b)
 var tam:float=minf(q.tam,largo/.8)
 if tam<.22:return
 # Ni asoma por la esquina, ni por encima del muro, ni se mete en el suelo.
 var u=(b-a)/largo;var t=(Vector2(p.x,p.z)-a).dot(u);var medio=minf(tam*.42,largo*.5)
 t=clampf(t,medio,largo-medio);var centro=a+u*t
 var suelo_y:float=g.sim.level.surface(centro.x+n.x*.3,centro.y+n.z*.3,p.y)
 var baja=tam*.5 if q.chorrea else tam*.42
 var techo:float=l[3]-tam*.42;var piso:float=maxf(suelo_y,l[5])+baja*.7
 if piso>techo:return
 var y=clampf(p.y,piso,techo)
 var derecha=Vector3.UP.cross(n)
 var chorro=clampf((y-suelo_y)/tam-.55,0.,azar.randf_range(.35,1.3)) if q.chorrea else 0.
 var base=Basis(derecha*tam*(1. if azar.randf()<.5 else -1.),Vector3.UP*tam,n)
 if not q.chorrea:base=base*Basis(Vector3.BACK,azar.randf_range(-PI,PI))
 poner(base,Vector3(centro.x,y,centro.y)+n*.030,n,una(CHORREO if q.chorrea else PARED),chorro,q.chorrea);en_pared+=1
func suelo(g,p:Vector3,tam:float,celda:int,giro:=INF):
 var nivel=g.sim.level
 if nivel.blocked(p,.05):return
 var y:float=nivel.surface(p.x,p.z,p.y+.1)
 if absf(y-p.y)>1.2:return
 var b=Basis(Vector3.UP,giro if giro<INF else azar.randf_range(-PI,PI))*Basis(Vector3.RIGHT,-PI*.5)
 # En un faldón la mancha se acuesta sobre la teja.
 var n:Vector3=nivel.tejados.normal_en(p) if (y>7. or nivel.get("ladera")==true) and nivel.get("tejados")!=null else Vector3.UP
 if n.y<.999:b=Basis(Quaternion(Vector3.UP,n))*b
 poner(b.scaled_local(Vector3(tam,tam,1.)),Vector3(p.x,y,p.z)+n*.040,n,celda,0.,false)
func poner(b:Basis,p:Vector3,n:Vector3,celda:int,chorro:float,vivo:bool):
 if lote==null:return
 var maximo=tope();var i=siguiente%maximo;siguiente=(i+1)%maximo;puestas+=1
 var m={"celda":celda,"chorro":chorro,"t":0.,"vivo":vivo,"suelo":n.y>.5,"p":p}
 if i<manchas.size():manchas[i]=m
 else:manchas.append(m)
 # Milímetros distintos para que dos manchas juntas no parpadeen.
 lote.multimesh.set_instance_transform(i,Transform3D(b,p+n*float(i%40)*.0006))
 lote.multimesh.set_instance_custom_data(i,Color(celda/255.,.12 if vivo or m.suelo else 1.,chorro/4.,1. if vivo else 0.))
 lote.multimesh.visible_instance_count=manchas.size()
# --- Gotas por el aire ------------------------------------------------------
func salpicar(at:Vector3,v:Vector3,n:int,tam:Vector2):
 var maximo=GOTAS_MOVIL if movil else GOTAS
 for i in n:
  var q={"p":at+Vector3(azar.randf_range(-.18,.18),azar.randf_range(-.2,.2),azar.randf_range(-.18,.18)),"v":v*azar.randf_range(.3,1.3)+Vector3(azar.randf_range(-1.9,1.9),azar.randf_range(.8,4.2),azar.randf_range(-1.9,1.9)),
   "tam":azar.randf_range(tam.x,tam.y),"celda":una(AIRE),"t":0.,"suelo":INF}
  if gotas.size()<maximo:gotas.append(q)
  else:gota=(gota+1)%maximo;gotas[gota]=q
func avanzar(g,dt:float):
 if lote==null or g.sim==null or g.sim.level==null:return
 atender(g,dt)
 for i in manchas.size():
  var m=manchas[i]
  if not m.vivo and not (m.suelo and m.t<1.):continue
  m.t+=dt
  var crece:float
  if m.suelo:crece=lerpf(.35,1.,1.-pow(1.-clampf(m.t/.9,0.,1.),3.))
  else:
   crece=lerpf(.12,1.,1.-pow(1.-clampf(m.t/ESCURRE,0.,1.),2.2));m.vivo=m.t<ESCURRE
  lote.multimesh.set_instance_custom_data(i,Color(m.celda/255.,crece,m.chorro/4.,0. if m.suelo else 1.))
 var nivel=g.sim.level;var cam:Basis=g.camera.global_basis;var n=0
 for i in range(gotas.size()-1,-1,-1):
  var q=gotas[i];q.t+=dt
  if q.suelo==INF:q.suelo=nivel.surface(q.p.x,q.p.z,q.p.y)
  q.v.y-=12.*dt;q.p+=q.v*dt
  if q.p.y<=q.suelo+.03 or q.t>2.2:
   if q.t<=2.2 and azar.randf()<(.30 if movil else .45):suelo(g,Vector3(q.p.x,q.suelo,q.p.z),q.tam*azar.randf_range(1.6,3.2),una([GOTEO,11,9,2]))
   gotas.remove_at(i)
 for q in gotas:
  # La gota se estira en la dirección en la que cae sobre la pantalla.
  var plano=Vector2(q.v.dot(cam.x),q.v.dot(cam.y));var largo=1.+minf(plano.length()*.10,.9)
  var b=cam*Basis(Vector3.BACK,plano.angle()-PI*.5)
  aire.multimesh.set_instance_transform(n,Transform3D(b.scaled_local(Vector3(q.tam,q.tam*largo,1.)),q.p))
  aire.multimesh.set_instance_custom_data(n,Color(q.celda/255.,1.,0.,0.));n+=1
 aire.multimesh.visible_instance_count=n
