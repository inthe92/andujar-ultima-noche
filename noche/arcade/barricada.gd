extends RefCounted
## Carretas de la romería cruzadas en la carretera y ardiendo. Es la puerta de cada
## tramo: cierra el paso (subida.gd, `barrera`) y salta por los aires al abrirse.
const UP=Vector3.UP
const DURA=1.5 # lo que tarda en deshacerse
const LARGA=2.75 # metros que tapa cada una
const MAX=9
var c # la cuesta
var s:=INF
var luego:=INF
var roto:=-1.
var cajas:MultiMeshInstance3D
var ruedas:Array=[]
var fuegos:MultiMeshInstance3D
var radios:Array=[]
var puesta:=-1.
var bases:Array=[]
func reiniciar():s=INF;luego=INF;roto=-1.;puesta=-1.
func poner(donde:float):s=donde;roto=-1.;puesta=-1.
func reventar(siguiente:float):roto=0.;luego=siguiente
func actualizar(dt:float):
 if roto<0.:return
 roto+=dt
 if roto>=DURA:poner(luego)
func montar(raiz:Node3D,rivales):
 ruedas.clear();radios.clear();puesta=-1.
 var mat:ShaderMaterial=rivales.madera.duplicate();mat.set_shader_parameter("fuerza",1.1);mat.set_shader_parameter("quema",.45)
 var lote=func(malla:Mesh,material:Material,n:int)->MultiMeshInstance3D:
  var mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.mesh=malla;mm.instance_count=n;mm.visible_instance_count=0
  var m=MultiMeshInstance3D.new();m.multimesh=mm;m.material_override=material;m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;m.extra_cull_margin=60.;raiz.add_child(m);return m
 cajas=lote.call(rivales.caja,mat,MAX)
 for d in rivales.discos:ruedas.append(lote.call(d[0],mat,MAX*2));radios.append(d[1])
 var llama=QuadMesh.new();llama.size=Vector2(1.7,2.9);llama.center_offset=Vector3(0,1.45,0)
 fuegos=lote.call(llama,rivales.fuego,MAX*2)
func colocar():
 bases.clear();puesta=s
 if s==INF:return
 var a:float=c.l.ancho(s);var n=mini(MAX,ceili(a*2./LARGA))
 for i in n:
  var d=-a+(i+.5)*a*2./n;var donde=s+.55*sin(i*2.7)
  # De través, cada una mirando a un lado y alguna medio volcada.
  bases.append([c.rivales.postura(donde,d,PI*.5+(PI if i%2 else 0.)+.22*sin(i*4.1),[0.,.10,-.06,.0,-.13][i%5],0.),i])
func render(g,luces:Array):
 if not is_instance_valid(cajas):return
 if puesta!=s:colocar()
 var u=clampf(roto/DURA,0.,1.) if roto>=0. else 0.;var n=bases.size() if s<INF else 0
 cajas.material_override.set_shader_parameter("quema",lerpf(.45,1.,minf(1.,u*1.15)));cajas.material_override.set_shader_parameter("golpe",maxf(0.,1.-u*5.) if roto>=0. else 0.)
 for k in n:
  var t:Transform3D=bases[k][0];var i:int=bases[k][1]
  if roto>=0.:
   # Cada una sale por su lado: hacia arriba, dando tumbos y cuesta abajo no, que ahí estás tú.
   var lado=-1. if k<n*.5 else 1.;var v=UP*(6.5+2.*sin(i*3.3))+t.basis.x*2.*sin(i*1.9)+c.l.normal(t.origin.x,t.origin.z)*.5
   var arriba:Vector3=c.l.en(c.l.sitio(minf(s+3.,c.l.largo),0.))-c.l.en(c.l.sitio(s,0.));v+=arriba.normalized()*3.+arriba.normalized().cross(UP)*lado*2.6
   t.origin+=v*roto-UP*7.*roto*roto;t.basis=Basis(t.basis.z.normalized(),lado*u*3.4)*t.basis
  cajas.multimesh.set_instance_transform(k,t)
  for j in 2:
   for z in 2:
    var B_:float=c.rivales.B_+.17;ruedas[j].multimesh.set_instance_transform(k*2+z,t*Transform3D(Basis.IDENTITY,Vector3(c.rivales.px(c.rivales.RUEDAS[j][0].x),radios[j],B_ if z else -B_)))
  for z in 2:
   var alto:float=(1.+.25*sin(i*2.1+z*1.7))*(1.-u);var at=t*Vector3(-.8+1.5*z,.75,0.)
   fuegos.multimesh.set_instance_transform(k*2+z,Transform3D(Basis.from_scale(Vector3(1.,maxf(.01,alto),1.)),at))
 cajas.multimesh.visible_instance_count=n;fuegos.multimesh.visible_instance_count=n*2
 for r in ruedas:r.multimesh.visible_instance_count=n*2
 if n>0 and g.camera.global_position.distance_to(bases[n/2][0].origin)<45.:
  for d in [-4.5,4.5]:luces.append([c.l.en(c.l.sitio(s-1.2,d))+UP*1.9,(1.5+.2*sin(g.clock*9.+d))*(1.-u)+3.*maxf(0.,.3-absf(u-.1)) if roto>=0. else 1.5+.2*sin(g.clock*9.+d)])
