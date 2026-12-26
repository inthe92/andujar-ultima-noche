extends RefCounted
# El arma en primera persona recoge la luz del sitio: la pira de al lado, la lava, el
# farol, el fogonazo, un rayo. Sólo tiñe el dibujo; sirve en la web y en nativo.
const Luces=preload("res://noche/arcade/luces_nativas.gd")
const Cielo=preload("res://noche/arcade/cielo_capas.gd")
const Arms=preload("res://noche/armas.gd")
const NOCHE=Color(.74,.655,.67) # la que siempre hay: el arma no se pierde nunca
const ARCOS=Color(.56,.51,.56)
const IGLESIA=Color(.90,.78,.66)
const LAVA=Color(1.,.36,.09)
const RAYO=Color(1.,.46,.32)
const CERCA=17.
var focos=Luces.new() # se aprovecha su censo de focos; no monta nada
var mapa
var reloj:=0.
var repaso:=0.
var proximas:Array=[] # {"f","v"}: foco y si se ve
var lava:=Vector4.ZERO # de dónde viene y cuánto
var base:=NOCHE
var lado:=Color.BLACK
var de:=Vector2(0.,-1.)
var tiros:=-1
var destello:=0.
func _init():
 focos.luz.resize(Luces.CAP);focos.tono.resize(Luces.CAP);focos.foco.resize(Luces.CAP)
func repasar(g,ojo:Vector3):
 var l=g.sim.level;var a=[]
 for f in focos.fijas:
  var d:float=f.p.distance_to(ojo)
  if d<minf(CERCA,f.r*1.25):a.append([d,f])
 a.sort_custom(func(x,y):return x[0]<y[0]);proximas.clear()
 for i in mini(6,a.size()):
  # Se apunta corto: el poste o la leña del propio foco no lo tapan.
  var p:Vector3=a[i][1].p
  if a[i][0]<2.5 or l.visible(ojo,p.move_toward(ojo,1.7)):proximas.append(a[i][1])
 lava=Vector4.ZERO;var campo=g.sim.arcade.campo
 if campo==null or not campo.doble:return
 var suma=Vector3.ZERO;var peso=0.
 for r in [2.5,6.,10.5]:
  for i in 8:
   var q=ojo+Vector3(cos(i*TAU/8.),0.,sin(i*TAU/8.))*r
   if campo.cota(q.x,q.z)>=campo.LAVA:continue
   # Desde lo alto del puente llega menos.
   var k=(1.-r/13.)*clampf(1.-(ojo.y-campo.LAVA-2.)/13.,.12,1.)
   suma+=(Vector3(q.x,campo.LAVA,q.z)-ojo)*k;peso+=k
 if peso>0.:suma=suma.normalized();lava=Vector4(suma.x,suma.y,suma.z,minf(1.,peso/2.4))
func avanzar(g,dt:float):
 var cam:Camera3D=g.camera
 if cam==null or g.sim==null or not g.vista_suave:return
 reloj+=dt;focos.reloj=reloj
 if g.district!=mapa:mapa=g.district;focos.recoger(g);repaso=0.
 var d=g.sim.arcade;var p=g.sim.players[g.me];var ojo=cam.global_position;var giro=cam.global_basis.inverse()
 repaso-=dt
 if repaso<=0.:repaso=.16;repasar(g,ojo)
 var techo:bool=d.bajo_techo()
 var disparos=int(p.get("shots",0))
 if tiros>=0 and disparos>tiros and Arms.firearm(p.gun):destello=1.
 tiros=disparos;destello=maxf(0.,destello-dt/.085)
 focos.n=0;focos.destello=0.;focos.vivas(g,cam,p,true)
 if not techo:
  for f in proximas:focos.poner_luz(f.p,f.r*1.25,f.c,f.k*(1.-f.tiembla*(.16+.13*sin(reloj*11.3+f.s)+.09*sin(reloj*23.7+f.s*2.3))),0.)
 var b=IGLESIA if techo else NOCHE
 if d.campo and d.campo.doble and d.campo.tablero(ojo.x,ojo.z)>ojo.y:b=ARCOS
 var l=Color.BLACK;var rumbo=Vector2.ZERO
 for i in focos.n:
  var q=Vector3(focos.luz[i].x,focos.luz[i].y,focos.luz[i].z)-ojo;var u=clampf(1.-q.length()/focos.luz[i].w,0.,1.)
  if u<=0.:continue
  var c=focos.tono[i];var k=u*u*.56;var tono=Color(c.x,c.y,c.z)*k;l+=tono;rumbo+=hacia(giro*q)*tono.r
 if lava.w>0.:
  var k=lava.w*(.50+.05*sin(reloj*2.3)+.04*sin(reloj*5.1));l+=LAVA*k;rumbo+=hacia(giro*Vector3(lava.x,lava.y,lava.z))*k
 # Tope: por mucho que arda alrededor, el dibujo no se quema.
 var tope=maxf(l.r,maxf(l.g,l.b));if tope>1.1:l*=1.1/tope
 var f_=1.-exp(-dt*10.);base=base.lerp(b,f_);lado=lado.lerp(l,f_)
 if rumbo.length_squared()>.0001:de=de.lerp(rumbo.normalized(),f_)
 # Lo instantáneo no se suaviza.
 var suma=lado;var hac=de*maxf(.05,lado.r)
 if destello>0.:suma+=Luces.FOGONAZO*.75*destello;hac+=Vector2(0.,-1.)*.75*destello
 var r=0. if techo else Cielo.relampago
 if r>0.:suma+=RAYO*.55*r;hac+=hacia(giro*Cielo.rayo_de)*.55*r
 var m=g.vista_suave.material as ShaderMaterial
 m.set_shader_parameter("luz_base",Vector3(base.r,base.g,base.b)+Vector3(suma.r,suma.g,suma.b)*.34)
 m.set_shader_parameter("luz_lado",Vector3(suma.r,suma.g,suma.b));m.set_shader_parameter("luz_de",hac.normalized() if hac.length_squared()>.0001 else Vector2(0.,-1.))
# De un rumbo visto desde la cámara al plano de la pantalla (y hacia abajo).
static func hacia(q:Vector3)->Vector2:
 var v=q.normalized();return Vector2(v.x,-v.y-.12)
