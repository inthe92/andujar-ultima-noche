extends RefCounted
# La noche en cuatro actos de cinco oleadas: cuánta gente, en cuánto tiempo y cuánto
# aguanta. No mira tus mejoras: lo que rompes, roto se queda. Pensada para 30-50 minutos.
const DEMONIOS=[14,18,22,26,36, 36,42,48,54,68, 64,72,80,88,104, 100,108,116,124,140]
const VENTANAS=[45.,48.,51.,54.,60., 60.,63.,66.,69.,76., 76.,79.,82.,85.,94., 92.,95.,98.,101.,104.]
# Oleada y factor; entre medias, en línea recta. Después de la 20 no para de subir.
const VIDA=[[1,1.],[5,1.15],[10,1.8],[15,4.3],[20,10.]]
const JEFES=[[1,.8],[4,.8],[5,.7],[6,.8],[8,.9],[10,1.2],[15,3.5],[20,9.]]
const GOLPE=[[1,.75],[5,.88],[10,1.05],[15,1.5],[20,2.05]]
const GOLPE_JEFE=[[1,.6],[5,.72],[10,.95],[15,1.5],[20,2.2]]
const TRAS=.10 # lo que sube cada oleada del modo infinito
const MAPAS={"plaza":1.,"puente":1.15,"subida":1.25,"santuario":1.4}
# Si limpias antes de tiempo, la calle se vuelve a llenar en vez de acabarse la oleada.
const REFUERZO=.75 # parte del ritmo normal con que vienen
const REFUERZO_TOPE=.60 # y de la oleada, como mucho
static func curva(tabla:Array,n:int)->float:
 if n<=tabla[0][0]:return tabla[0][1]
 for i in range(1,tabla.size()):
  if n<=tabla[i][0]:return lerpf(tabla[i-1][1],tabla[i][1],float(n-tabla[i-1][0])/(tabla[i][0]-tabla[i-1][0]))
 return tabla.back()[1]*(1.+TRAS*(n-tabla.back()[0]))
static func demonios(n:int)->int:return DEMONIOS[clampi(n,1,DEMONIOS.size())-1]
static func ventana(n:int)->float:return VENTANAS[clampi(n,1,VENTANAS.size())-1]
static func grupo(n:int)->int:return clampi(3+int(n*.45),3,12)
static func mapa(id:String)->float:return MAPAS.get(id,1.)
static func vida(n:int,id:String)->float:return curva(VIDA,n)*mapa(id)
static func jefe(n:int,id:String)->float:return curva(JEFES,n)*mapa(id)
# El golpe sube menos que la vida: morir tiene que ser culpa tuya.
static func golpe(n:int,id:String)->float:return curva(GOLPE,n)*sqrt(mapa(id))
static func golpe_jefe(n:int,id:String)->float:return curva(GOLPE_JEFE,n)*sqrt(mapa(id))
