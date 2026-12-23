extends RefCounted
# Historia: pequeños grupos derivados del laboratorio. La autoridad conserva
# posiciones y restricciones; la presentación solo construye la piel.
const N:=9
const L:=.044
const R:=.020
const DT:=1./30.
const MAX_GRUPOS:=3
const CELDA:=.065
const POR_GRUPO:=6
const VIDA:=18.
var grupos:Array=[]
var emitidos:Dictionary={}
var secuencia:=0
var saldo:=0.
var revisiones:=0
var tiempo_us:=0
var liberaciones:=0

func limpiar():
 grupos.clear()
 saldo=0.

func suelo(level,p:Vector3)->Vector3:
 p.y=level.surface(p.x,p.z,p.y)+R
 return p

func paso(level,origen:Vector3,destino:Vector3)->Vector3:
 var q=suelo(level,destino)
 if not level.blocked(q,R+.014) and level.visible(origen,q):return q
 # Desliza una partícula pequeña, sin usar el radio de 34 cm del jugador.
 for v in [Vector3(destino.x,0.,origen.z),Vector3(origen.x,0.,destino.z)]:
  var alt=suelo(level,v)
  if not level.blocked(alt,R+.014) and level.visible(origen,alt):return alt
 return origen

func liberar(sim,e):
 if not sim.es_historia() or not e.get("parasitos",false) or not e.has("mordisco") or e.get("puesto",-1)==sim.rescue.PUESTO_CADAVER:return
 if emitidos.has(e.id):return
 emitidos[e.id]=true
 if grupos.size()>=MAX_GRUPOS:return
 if not sim.players.has(1) or sim.players[1].p.distance_to(e.p)>22. or e.p.y<0.:return
 var centro:Vector3=e.p
 if e.mordisco.estado==e.mordisco.DERRIBADO:centro+=e.mordisco.desplazamiento_caido()
 else:centro+=e.mordisco.rumbo*.37
 centro=suelo(sim.level,centro)
 if sim.level.blocked(centro,R+.014):centro=suelo(sim.level,e.p)
 if sim.level.blocked(centro,R+.014):return
 var datos=[]
 var r=RandomNumberGenerator.new()
 r.seed=163*a_hash(e.id, e.p)
 for w in POR_GRUPO:
  var theta=TAU*float(w)/POR_GRUPO+r.randf_range(-.24,.24)
  var d=Vector3(cos(theta),0.,sin(theta))
  var puntos:=PackedVector3Array()
  for j in N:
   var p=paso(sim.level,centro,centro+d*(.12-float(j)*.015)+Vector3(-d.z,0.,d.x)*.018*sin(j*.8))
   puntos.append(p)
  datos.append({"puntos":puntos,"dir":d,"fase":r.randf_range(0.,TAU),"vel":r.randf_range(1.05,1.52),"radio":r.randf_range(.017,.024),"lado":1. if w%2==0 else -1.,"carril":Vector3(cos(theta),0.,sin(theta))*.19})
 grupos.append({"id":secuencia,"origen":centro,"edad":0.,"gusanos":datos,"mordida":false,"salida":false})
 secuencia+=1;liberaciones+=1

func a_hash(id:int,p:Vector3)->int:
 return absi(hash([id,p]))+1

func tick(sim,dt:float):
 if grupos.is_empty():return
 if not sim.es_historia() or not sim.players.has(1) or sim.rescue.step_id>=sim.rescue.SENAL:
  limpiar();return
 var p=sim.players[1]
 if p.hp<=0 or p.p.y<0.:
  limpiar();return
 saldo+=dt
 while saldo>=DT:
  saldo-=DT
  var inicio=Time.get_ticks_usec()
  for g in grupos.duplicate():
   g.edad+=DT
   if g.edad>VIDA or g.origen.distance_to(p.p)>25.:
    grupos.erase(g);continue
   if g.mordida and g.edad>g.final:
    grupos.erase(g);continue
   for w in g.gusanos:
    var puntos:PackedVector3Array=w.puntos
    var cabeza=puntos[0]
    var delta:Vector3=p.p+w.carril-cabeza;delta.y=0.
    var directo=delta.normalized()
    if g.edad<.50:
     directo=w.dir
    elif g.mordida:
     directo=-directo
    var giro=sin(g.edad*9.+w.fase)*.29
    var d=directo.rotated(Vector3.UP,giro)
    var magnitud=w.vel*DT*smoothstep(.04,.37,g.edad)
    if sim.rescue.closed() and sim.rescue.separados(cabeza,p.p):
     d=w.dir
    var next=paso(sim.level,cabeza,cabeza+d*magnitud)
    # Si hay una pared delante, buscar el borde siguiendo el mismo lado.
    if cabeza.distance_squared_to(next)<magnitud*magnitud*.16:
     for a in [.7,1.35,2.1,2.8]:
      var alternativa=d.rotated(Vector3.UP,a*w.lado)
      next=paso(sim.level,cabeza,cabeza+alternativa*magnitud)
      if cabeza.distance_squared_to(next)>magnitud*magnitud*.16:break
    w.dir=(next-cabeza).normalized() if next.distance_squared_to(cabeza)>.00001 else w.dir
    puntos[0]=next
    # Dos iteraciones: tensión del cuerpo y apoyo en el pavimento real.
    for iter in 2:
     for i in range(1,N):
      var rel=puntos[i]-puntos[i-1]
      rel.y=0.
      if rel.length_squared()<.00001:rel=-w.dir*.01
      var meta=puntos[i-1]+rel.normalized()*L
      puntos[i]=paso(sim.level,puntos[i],puntos[i].lerp(meta,.82))
    w.puntos=puntos
    if not g.mordida and g.edad>.60 and p.safe<=0. and p.hurt<=.14 and absf(p.p.y-next.y)<.38 and next.distance_to(p.p)<.38 and sim.level.visible(next,p.p+Vector3.UP*.1):
     var hp=p.hp
     sim.wound(p,7,(p.p-next).normalized())
     if hp>p.hp:
      g.mordida=true;g.final=g.edad+1.5
   # Rejilla local por grupo: los cuerpos tampoco se solapan unos con otros.
   var celdas={}
   for i in g.gusanos.size():
    var puntos:PackedVector3Array=g.gusanos[i].puntos
    for n in N:
     var q=puntos[n]
     var key=Vector2i(floori(q.x/CELDA),floori(q.z/CELDA))
     if not celdas.has(key):celdas[key]=[]
     celdas[key].append(Vector2i(i,n))
   for i in g.gusanos.size():
    var a=g.gusanos[i]
    var pp:PackedVector3Array=a.puntos
    for n in N:
     var k=Vector2i(floori(pp[n].x/CELDA),floori(pp[n].z/CELDA))
     for dx in [-1,0,1]:
      for dz in [-1,0,1]:
       for pair in celdas.get(k+Vector2i(dx,dz),[]):
        if pair.x<=i:continue
        var b=g.gusanos[pair.x]
        var qq:PackedVector3Array=b.puntos
        var rel=qq[pair.y]-pp[n];rel.y=0.
        var limite=float(a.radio+b.radio)*.94
        if rel.length_squared()>.000001 and rel.length()<limite:
         var emp=rel.normalized()*(limite-rel.length())*.42
         pp[n]=paso(sim.level,pp[n],pp[n]-emp)
         qq[pair.y]=paso(sim.level,qq[pair.y],qq[pair.y]+emp)
         b.puntos=qq
    a.puntos=pp
  revisiones+=1;tiempo_us+=Time.get_ticks_usec()-inicio
