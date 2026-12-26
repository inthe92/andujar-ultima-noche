extends RefCounted
## El Fogonero, jefe del final de La Subida: lleva un horno en la barriga. Cuando lo abre
## para tirar brasas, ahí duele. Va por el armazón de leyendas.gd; aquí sólo está lo que
## no hace ningún otro: el gancho que te arrastra, la llamarada, la carrera y el rugido.
## Todo su estado vive en e.ley, así que se borra con él.
const Cuadrilla=preload("res://noche/arcade/cuadrilla.gd")
const UP=Vector3.UP
const TIPOS=["gancho","aliento","carrera"]
const HORNO=["ABRE","BOLAS","BOLA"] # con estas poses está abierto
const ABIERTO=1.7
const FIJA=.32 # de aquí en adelante ya no corrige
const GANCHO=17.
const IDA=21.
const VUELTA=15.
const TIRON=12.5
const SUELTA=3.6 # te deja aquí, no pegado a él
const CORTE=.035 # vida que hay que quitarle para que suelte
const CARRERA=10.5
const PASA=4.
const GIRA=.50 # radianes por segundo que barre la llamarada
const RUGE=.95
const PASO_HUELLA=1.05

static func rugir(sim,d,e):
 if e.brutal!="fogonero":return
 e.ley.ruge=RUGE;e.brutal_velocidad*=1.14
 d.resaca.graficos.crear(e.p+UP*float(e.brutal_altura)*.95,d.resaca.graficos.HUMO,3.4);d.cuadrilla.sonidos.append(["descarga",-3.,.42])
# Verdadero mientras ruge al cambiar de fase.
static func rugiendo(sim,e,dt:float)->bool:
 if float(e.ley.get("ruge",0.))<=0.:return false
 e.ley.ruge-=dt;e.pose_ley="RUGE" if e.ley.ruge>0. else "";sim.move_enemy(e,Vector3.ZERO,dt);return true
static func despejado(sim,e,p)->bool:
 var v:Vector3=(p.p-e.p)*Vector3(1,0,1);var r:float=v.length()
 return r>.5 and absf(p.p.y-e.p.y)<2.5 and Cuadrilla.despejado(sim,e,v/r,r)
static func iniciar(d,e,a:String):
 if a=="horno" and not d.leyendas.leccion:d.leyendas.leccion=true;d.anuncio="¡SE ABRE EL HORNO!  DISPÁRALE DENTRO";d.aviso=2.4
static func mover(ley,sim,d,e,p,row:Dictionary,dt:float):
 var l:Dictionary=e.ley;l.t-=dt
 match int(l.paso):
  0:
   e.charge=maxf(.01,l.t)
   if l.t>FIJA:
    var v:Vector3=(p.p-e.p)*Vector3(1,0,1)
    if v.length()>.5:l.rumbo=v.normalized()
    l.queda=GANCHO if row.tipo=="gancho" else v.length()+PASA
   e.brutal_rumbo=l.rumbo;sim.move_enemy(e,Vector3.ZERO,dt)
   if l.t>0.:return
   l.paso=1;l.t=float(row.dura);l.total=l.t;l.tic=0.;l.s=1.;l.vuelve=false;l.preso=0;l.dados=[];e.charge=0.;e.release=1.;e.pose_ley=row.poses[1]
   d.cuadrilla.sonidos.append(["descarga",-6.,.55] if row.tipo!="aliento" else ["siseo",-3.,.45])
  1:
   e.release=1.
   match str(row.tipo):
    "gancho":gancho(ley,sim,d,e,p,row,dt)
    "aliento":aliento(ley,sim,d,e,p,row,dt)
    "carrera":carrera(ley,sim,d,e,p,row,dt)
  2: # se ha estampado: abierto a todo
   e.release=0.;sim.move_enemy(e,Vector3.ZERO,dt)
   if l.t<=0.:ley.terminar(sim,d,e,p,row)
static func mano(e)->Vector3:return e.p+UP*float(e.brutal_altura)*.50+e.ley.rumbo*.9
static func punta(sim,e)->Vector3:
 var l=e.ley
 if int(l.get("preso",0))!=0 and sim.players.has(l.preso):return sim.players[l.preso].p+UP*.95
 var m:Vector3=mano(e);var q:Vector3=e.p+l.rumbo*(.9+float(l.s));q.y=lerpf(m.y,sim.level.surface(q.x,q.z,e.p.y+.6)+1.,clampf(l.s/6.,0.,1.));return q
# Va recto por donde avisó. Si te engancha te arrastra, pero puedes seguir disparando.
static func gancho(ley,sim,d,e,p,row:Dictionary,dt:float):
 var l=e.ley;sim.move_enemy(e,Vector3.ZERO,dt)
 if int(l.preso)!=0:
  if not sim.players.has(l.preso):l.preso=0;return
  var q=sim.players[l.preso];var v:Vector3=(e.p-q.p)*Vector3(1,0,1);var suelta:bool=l.vida-e.life>e.jefe_vida*CORTE
  if q.hp<=0 or v.length()<SUELTA or l.t<=0. or suelta or q.get("arcade_roll",0.)>0.:
   l.s=v.length();l.preso=0
   if suelta:d.anuncio="¡TE SUELTA!";d.aviso=1.1
   return
  l.rumbo=-v.normalized();e.brutal_rumbo=l.rumbo;q.p=sim.level.slide(q.p,v.normalized()*TIRON*dt);return
 if l.vuelve:
  l.s-=VUELTA*1.6*dt
  if l.s<=.6:ley.terminar(sim,d,e,p,row);e.delay=maxf(e.delay,.75)
  return
 l.s+=IDA*dt;var at:Vector3=punta(sim,e)
 for id in sim.players:
  var q=sim.players[id];var v:Vector3=q.p+UP*.95-at
  if q.hp<=0 or q.get("arcade_roll",0.)>0. or Vector2(v.x,v.z).length()>.85 or absf(v.y)>1.25:continue
  sim.wound(q,ceili(e.brutal_dmg*.5),e.p-q.p);l.preso=id;l.vuelve=true;l.t=1.5;l.vida=e.life;e.pose_ley="ARRASTRA"
  d.anuncio="¡TE TIENE!  DISPÁRALE O RUEDA";d.aviso=1.3;d.cuadrilla.sonidos.append(["cerrojo",-2.,.5]);return
 if l.s>=GANCHO or not sim.level.visible(mano(e),at):l.vuelve=true
# Una manguera de fuego que gira más despacio que tú.
static func aliento(ley,sim,d,e,p,row:Dictionary,dt:float):
 var l=e.ley;var v:Vector3=(p.p-e.p)*Vector3(1,0,1);sim.move_enemy(e,Vector3.ZERO,dt)
 if v.length()>.5:
  var giro:float=l.rumbo.signed_angle_to(v.normalized(),UP);l.rumbo=l.rumbo.rotated(UP,clampf(giro,-GIRA*dt,GIRA*dt))
 e.brutal_rumbo=l.rumbo;e.pose_ley="LLAMA" if fmod(l.t,.30)<.15 else "ALIENTO";l.tic-=dt
 if l.tic<=0. and l.t>.15:
  l.tic+=.10;var boca:Vector3=e.p+UP*float(e.brutal_altura)*.72+l.rumbo*.9;var meta:Vector3=e.p+l.rumbo*maxf(4.,v.length());meta.y=p.p.y+.9
  var b=ley.disparar(sim,e,{"p":meta-UP*1.08},row,1,d.rng.randf_range(-.05,.05))
  if not b.is_empty():b.p=boca;b.v=(meta-boca).normalized().rotated(UP,d.rng.randf_range(-.05,.05))*row.vel;b.life=.95;b.dmg=maxi(3,roundi(e.brutal_dmg*.28))
 if l.t<=0.:ley.terminar(sim,d,e,p,row)
# Toma carrera. Contra un muro se queda de rodillas.
static func carrera(ley,sim,d,e,p,row:Dictionary,dt:float):
 var l=e.ley;var antes:Vector3=e.p;sim.move_enemy(e,l.rumbo,dt,CARRERA);e.brutal_rumbo=l.rumbo;l.queda-=CARRERA*dt;e.pose_ley="CORRE" if fmod(l.queda,2.2)<1.1 else "CARGA"
 for id in sim.players:
  var q=sim.players[id];var u:Vector3=q.p-e.p
  if q.hp<=0 or l.dados.has(id) or Vector2(u.x,u.z).length()>1.55 or u.y>1.6 or u.y<-1.:continue
  l.dados.append(id);var vida:int=q.hp+q.armour;sim.wound(q,e.brutal_dmg,e.p-q.p);var x:Vector3=l.rumbo.cross(UP)
  if q.hp+q.armour<vida:q.v=l.rumbo*6.+x*(5. if x.dot(u)>0. else -5.)
 if ((e.p-antes)*Vector3(1,0,1)).dot(l.rumbo)<CARRERA*dt*.5:
  l.paso=2;l.t=1.7;e.pose_ley="RODILLA";d.resaca.graficos.crear(e.p+l.rumbo+UP*1.2,d.resaca.graficos.HUMO,3.2);d.cuadrilla.sonidos.append(["descarga",-2.,.38])
 elif l.queda<=0.:ley.terminar(sim,d,e,p,row)

# En el suelo, por dónde va.
static func pintar(pon:Callable,sim,l,reloj:float):
 for e in sim.enemies:
  if e.life<=0 or e.get("brutal","")!="fogonero" or not e.has("ley") or e.ley.ataque=="":continue
  var g=e.ley;var tipo:String=sim.arcade.leyendas.ATAQUES.fogonero[g.ataque].tipo
  if tipo not in ["gancho","carrera"]:continue
  if int(g.paso)==0:
   var f:Vector3=g.rumbo;var x:Vector3=f.cross(UP);var fijo:bool=g.t<=FIJA;var paso:float=.55 if tipo=="gancho" else PASO_HUELLA
   var n:int=clampi(int(float(g.get("queda",0.))/paso),3,31);var frente:float=clampf((1.-g.t)*1.35+.15,0.,1.)*n
   for i in n:
    if i>frente:break
    var k:float=(1.3+.3*sin(reloj*30.-i*.8) if fijo else .8+.1*sin(reloj*14.-i*.9)+maxf(0.,1.-(frente-i)*.35)*.9)*(1.-.2*i/n);var c:Vector3=e.p+f*(1.+paso*i)
    if tipo=="gancho":
     # Eslabones: uno tumbado, uno de canto.
     if i%2==0:
      for s in [-1.,1.]:Cuadrilla.marca(pon,l,c,f,x,[[s*.09,-.24],[s*.13,-.20],[s*.09,.24],[s*.13,.20]],k)
      for s in [-1.,1.]:Cuadrilla.marca(pon,l,c,f,x,[[-.09,s*.20],[.09,s*.20],[-.09,s*.24],[.09,s*.24]],k)
     else:Cuadrilla.marca(pon,l,c,f,x,[[-.025,-.36],[.025,-.36],[-.025,.36],[.025,.36]],k)
    else:
     # Suela y tacón de sus botas.
     c+=x*(.34 if i%2==0 else -.34)
     Cuadrilla.marca(pon,l,c,f,x,[[-.15,-.10],[.15,-.10],[-.11,.32],[.11,.32]],k);Cuadrilla.marca(pon,l,c,f,x,[[-.12,-.34],[.12,-.34],[-.13,-.17],[.13,-.17]],k)

# La cadena y el garfio, sacados de su propia lámina.
const ESLABONES=40
static func montar(vista:Node3D,tex:Texture2D,celda:int):
 for i in ESLABONES+1:
  var s=Sprite3D.new();s.name="Cadena%d"%i;s.texture=tex;s.region_enabled=true;s.region_rect=Rect2((11 if i==0 else 12)*celda,0,celda,celda)
  s.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST;s.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD;s.pixel_size=(1.25 if i==0 else .46)/celda;s.set_meta("cadena",true);vista.add_child(s);s.hide()
static func render(ley,sim):
 if not ley.vista.has_node("Cadena0"):return
 var dueno=null;var cam:Camera3D=ley.vista.get_viewport().get_camera_3d()
 for e in ley.jefes:
  if e.life>0 and e.brutal=="fogonero" and e.ley.ataque=="gancho" and int(e.ley.paso)==1:dueno=e
 var n:=-1;var a:=Vector3.ZERO;var v:=Vector3.ZERO
 if dueno!=null and cam!=null:a=mano(dueno);v=punta(sim,dueno)-a;n=clampi(int(v.length()/.40),1,ESLABONES)
 for i in ESLABONES+1:
  var s:Sprite3D=ley.vista.get_node("Cadena%d"%i);s.visible=i<=n
  if not s.visible:continue
  var k:float=1. if i==0 else (i-.5)/n;var tira:bool=int(dueno.ley.preso)!=0
  # Comba cuando va suelta; tensa cuando tira de ti.
  var at:Vector3=a+v*k-UP*(.05 if tira else .5)*sin(PI*k);var b:Basis=cam.global_basis.orthonormalized();var d:Vector2=Vector2(v.dot(b.x),v.dot(b.y)-(0. if tira else .5*PI*cos(PI*k)))
  var ang:float=d.angle() if d.length()>.05 else PI*.5
  s.global_transform=Transform3D(b*Basis(Vector3.BACK,ang),at)
