extends RefCounted
# Grietas de lava: cada oleada raja el suelo donde peleas. Primero se marca, luego
# se abre y quema a quien la pisa; se salta, se rueda o se rodea. Al limpiar la
# oleada se enfrían. Los demonios salen de ahí: a ellos no les hace nada.
const UP=Vector3.UP
const TOPE=8
const AVISO=1.7 # desde que se marca hasta que quema
const ABRE=.35
const CIERRA=1.3
const PASO=.8
const MEDIO=.44 # media anchura que quema, en el centro
const TIC=.5
const LEJOS=36.
var lista:Array=[] # {"id","pts","nace","muere"}: reloj propio, no viaja a cada paso
var reloj:=0.
var siguiente:=0
var espera:=0.
var ronda:=0
var quema:Dictionary={}
var sonidos:Array=[]
var azar:=RandomNumberGenerator.new() # aparte: no cambia el sorteo de la horda
var raiz:Node3D
var mallas:Dictionary={}
static var visto:=false

func limpiar():
 lista.clear();quema.clear();sonidos.clear();espera=0.;ronda=0
func cuantas(n:int)->int:return mini(TOPE,2+int(n/3))
func empieza_ola(d):
 ronda=d.ronda;azar.seed=hash([d.rng.seed,ronda]);espera=.9
 for c in lista:c.muere=minf(c.muere,reloj)
func cerrar():
 for c in lista:c.muere=minf(c.muere,reloj)
 ronda=0
# De 0 a 1: cuánto está abierta. Con menos de .5 no quema.
static func boca(c:Dictionary,t:float)->float:
 var a:float=t-c.nace
 if t>c.muere:return clampf(1.-(t-c.muere)/CIERRA,0.,1.)
 return smoothstep(0.,1.,clampf((a-AVISO)/ABRE,0.,1.))
static func distancia(c:Dictionary,q:Vector3)->float:
 var mejor:=INF;var a=Vector2(q.x,q.z)
 for i in c.pts.size()-1:
  mejor=minf(mejor,a.distance_to(Geometry2D.get_closest_point_to_segment(a,Vector2(c.pts[i].x,c.pts[i].z),Vector2(c.pts[i+1].x,c.pts[i+1].z))))
 return mejor

func actualizar(sim,d,p,dt:float):
 reloj+=dt
 for i in range(lista.size()-1,-1,-1):
  if reloj>lista[i].muere+CIERRA:lista.remove_at(i)
 if ronda>0 and (d.iglesia or d.jefe_derrotado and d.restantes(sim)==0):cerrar()
 if d.toma():return
 for c in lista:
  if not c.rota and reloj>=c.nace+AVISO:
   c.rota=true
   if distancia(c,p.p)<18.:sonidos.append(["descarga",-7.,.48]);sonidos.append(["siseo",-10.,.6])
  elif reloj<c.muere and not sim.players.values().any(func(q):return c.pts[c.pts.size()/2].distance_to(q.p)<LEJOS):c.muere=reloj
 if ronda>0:
  espera-=dt
  if espera<=0.:
   var abiertas=lista.filter(func(c):return reloj<c.muere).size()
   espera=.55 if abiertas<cuantas(ronda) and rajar(sim,d,d.Coop.cerca(sim,p.p,p)) else 1.4
 for id in sim.players:pisar(sim,d,id,sim.players[id])
func pisar(sim,d,id:int,p):
 if p.hp<=0 or p.safe>0. or float(p.get("arcade_roll",0.))>0. or p.vy>0.:return
 if reloj<float(quema.get(id,-9.)):return
 for c in lista:
  var b=boca(c,reloj)
  if b<.5 or absf(p.p.y-c.pts[0].y)>.14 or distancia(c,p.p)>MEDIO*b:continue
  quema[id]=reloj+TIC
  var medio:Vector3=c.pts[c.pts.size()/2]-p.p
  sim.wound(p,mini(14,7+int(d.ronda/3)),medio if medio.length_squared()>.01 else UP)
  sonidos.append(["siseo",-6.,.9])
  if not visto:visto=true;d.anuncio="LAVA · SALTA LAS GRIETAS";d.aviso=2.4
  return

# Una raya quebrada por suelo llano y libre, cerca pero nunca bajo los pies.
func rajar(sim,d,p)->bool:
 if d.en_tejado(sim,p) or (p.p.y>3. and not d.al_aire):return false
 d.preparar_vecindad(sim,p)
 var cerca=d.vecinos_aparicion.filter(func(v):var q:Vector3=v.p;var r:float=q.distance_to(p.p);return r>4. and r<19.)
 if cerca.is_empty():return false
 for intento in 8:
  var medio:Vector3=cerca[azar.randi()%cerca.size()].p
  if lista.any(func(c):return distancia(c,medio)<5.):continue
  var y:float=sim.level.surface(medio.x,medio.z,medio.y);medio.y=y
  # También el centro: un nodo puede quedar pegado a un bordillo o a una pared.
  if absf(sim.level.surface(medio.x,medio.z,y+.3)-y)>.02 or sim.level.blocked(medio,.45):continue
  var a:float=azar.randf()*PI
  var una=brazo(sim,medio,a,y);var otra=brazo(sim,medio,a+PI,y)
  una.reverse()
  var pts=PackedVector3Array(una);pts.append(medio);pts.append_array(PackedVector3Array(otra))
  if pts.size()<6:continue
  var c={"id":siguiente,"pts":pts,"nace":reloj,"muere":reloj+azar.randf_range(20.,32.),"rota":false}
  if distancia(c,p.p)<2.4 or estorba(sim,d,c):continue
  siguiente+=1;lista.append(c);return true
 return false
func brazo(sim,desde:Vector3,rumbo:float,y:float)->Array:
 var r=[];var q=desde;var largo:int=azar.randi_range(3,6)
 for i in largo:
  rumbo+=azar.randf_range(-.55,.55)
  q+=Vector3(cos(rumbo),0.,sin(rumbo))*PASO*azar.randf_range(.8,1.25)
  # Un bordillo, una pared o un coche la cortan.
  if absf(sim.level.surface(q.x,q.z,y+.3)-y)>.02 or sim.level.blocked(q,.45):break
  r.append(q)
 return r
func estorba(sim,d,c:Dictionary)->bool:
 var medio:Vector3=c.pts[c.pts.size()/2]
 for fila in [d.pickups.objetos,d.acciones.barriles,d.cofres.lista,sim.impulsos.pads,d.tejados.subidas]:
  for o in fila:
   if o.p.distance_squared_to(medio)<81. and distancia(c,o.p)<1.7:return true
 return not d.bomba.objeto.is_empty() and distancia(c,d.bomba.objeto.p)<2.

# --- Dibujo ---------------------------------------------------------------------
func montar(parent:Node3D):
 if parent.has_node("Grietas"):parent.get_node("Grietas").free()
 mallas.clear();raiz=Node3D.new();raiz.name="Grietas";parent.add_child(raiz)
func render():
 if not is_instance_valid(raiz):return
 var hay={}
 for c in lista:
  hay[c.id]=true
  if not mallas.has(c.id):mallas[c.id]=malla(c)
  var m:ShaderMaterial=mallas[c.id].material_override
  m.set_shader_parameter("boca",boca(c,reloj));m.set_shader_parameter("marca",clampf((reloj-c.nace)/AVISO,0.,1.));m.set_shader_parameter("fria",clampf((reloj-c.muere)/CIERRA,0.,1.))
 for id in mallas.keys():
  if not hay.has(id):mallas[id].queue_free();mallas.erase(id)
func malla(c:Dictionary)->MeshInstance3D:
 const ANCHO=1.15
 var v=PackedVector3Array();var uv=PackedVector2Array();var tg=PackedFloat32Array();var nn=PackedVector3Array();var ix=PackedInt32Array()
 var s=0.;var n:int=c.pts.size()
 for i in n:
  if i>0:s+=c.pts[i].distance_to(c.pts[i-1])
  var va:Vector3=(c.pts[mini(n-1,i+1)]-c.pts[maxi(0,i-1)]).normalized();var lado:Vector3=va.cross(UP)
  for k in 2:
   var z=ANCHO*(k*2.-1.)
   v.append(c.pts[i]+lado*z+UP*.03);uv.append(Vector2(s,z));nn.append(UP);tg.append_array(PackedFloat32Array([lado.x,lado.y,lado.z,1.]))
  if i>0:
   var j=i*2
   ix.append_array(PackedInt32Array([j-2,j,j-1,j-1,j,j+1]))
 var a=[];a.resize(Mesh.ARRAY_MAX);a[Mesh.ARRAY_VERTEX]=v;a[Mesh.ARRAY_TEX_UV]=uv;a[Mesh.ARRAY_NORMAL]=nn;a[Mesh.ARRAY_TANGENT]=tg;a[Mesh.ARRAY_INDEX]=ix
 var malla_=ArrayMesh.new();malla_.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
 var mat=ShaderMaterial.new();mat.shader=preload("res://noche/arcade/grietas.gdshader");mat.set_shader_parameter("largo",s);mat.set_shader_parameter("semilla",float(c.id%97)*3.7)
 var m=MeshInstance3D.new();m.mesh=malla_;m.material_override=mat;m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 raiz.add_child(m);return m
