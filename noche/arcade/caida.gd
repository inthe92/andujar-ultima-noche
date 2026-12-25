extends RefCounted
# Todo lo que muere o se suelta en el aire acaba en el suelo, a mano del
# jugador. La posición lógica es el suelo desde el primer paso; "cae" sólo
# guarda la altura que le queda al dibujo.
const GRAVEDAD=16.
const SALTITO=2.2 # impulso hacia arriba al soltarse
const ALZA=.35
const ESCALON=.5 # un bordillo o un peldaño sí es suelo
const RADIO=.2
static func sitio(nivel,at:Vector3)->Vector3:
 var alto:float=nivel.surface(at.x,at.z,at.y)
 var arriba=Vector3(at.x,alto,at.z)
 var calle:float=nivel.surface(at.x,at.z,minf(at.y,0.))
 # Azoteas y peldaños se respetan. Un coche, un banco o un bolardo, no.
 if alto-calle<=ESCALON or alto-calle>3.:return arriba
 for metros in [.5,1.,1.5,2.]:
  for i in 8:
   var a:float=i*TAU/8.
   var q=at+Vector3(cos(a),0,sin(a))*metros
   q.y=nivel.surface(q.x,q.z,0.)
   if not nivel.blocked(q,RADIO) and nivel.visible(at+Vector3.UP*.3,q+Vector3.UP*1.5):return q
 return arriba
static func segundos(altura:float)->float:return sqrt(2.*maxf(0.,altura)/GRAVEDAD)
static func avanzar(nivel,o:Dictionary,dt:float):
 if o.has("suelto"):
  var q=sitio(nivel,o.p)
  o.cae=maxf(0.,o.p.y-q.y)+ALZA;o.vcae=SALTITO;o.p=q;o.erase("suelto")
 if not o.has("cae"):return
 o.vcae-=GRAVEDAD*dt;o.cae+=o.vcae*dt
 if o.cae>0.:return
 o.cae=0.
 if o.vcae<-3.:o.vcae*=-.3 # un bote y se queda
 else:o.erase("cae");o.erase("vcae")
