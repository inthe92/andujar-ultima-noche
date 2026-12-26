extends RefCounted
## «La Subida», a pie: una barricada de carretas ardiendo corta la carretera en cada
## parada y revienta al limpiar la oleada. La lava sube siempre: despacio mientras se
## pelea, y detrás de ti en cuanto se abre el paso.
const UP=Vector3.UP
const SALIDA=9.
const SITIO=20. # metros de cuesta que la lava nunca quita en plena oleada
const LAVA_CALMA=.32 # m/s peleando
const LAVA_PRISA=2.3 # m/s con el paso abierto
const VENTAJA=2.5 # segundos para recoger antes de que arranque
const CERCA=14. # a esta distancia avisa
const LEJOS_LAVA=-24.
var l
var s:=0. # por dónde vas
var etapa:=-1
var barrera:=INF # metro de la barricada
var lava_s:=LEJOS_LAVA
var espera:=0.
var alcance:=0.
var avisada:=false
var podado:=LEJOS_LAVA
var sonidos:Array=[]
var luces:Array=[] # [dónde, cuánto]
var rivales=preload("res://noche/arcade/carretas_rivales.gd").new()
var rodantes=preload("res://noche/arcade/rodantes.gd").new()
var barricada=preload("res://noche/arcade/barricada.gd").new()

func preparar(d,nivel):
 d.pickups.vale=func(at:Vector3)->bool:return l.de(at).x<barrera and at.y>l.mar
 l=nivel;l.mar=l.LAVA;s=l.de(l.arranque).x;etapa=-1;lava_s=LEJOS_LAVA;espera=0.;alcance=LEJOS_LAVA;avisada=false;podado=LEJOS_LAVA;sonidos.clear();luces.clear()
 barrera=INF;l.barrera=INF;rivales.c=self;rivales.reiniciar();rodantes.c=self;rodantes.reiniciar();barricada.c=self;barricada.reiniciar();d.caldera.trepador.reiniciar(d);d.cuadrilla.reiniciar(d)
func meta()->float:return l.largo-13.
# Dónde está la barricada de cada oleada; la última no tiene: arriba se acaba.
func parada(ola:int)->float:return lerpf(SALIDA,meta(),clampf(float(ola)/l.OLAS,0.,1.))
func techo()->float:return minf(barrera,l.largo-1.)
# El trozo de carretera donde se pelea ahora.
func tramo()->Vector2:return Vector2(maxf(2.,lava_s+5.),techo()-2.6)

func actualizar(sim,d,p,dt:float):
 s=l.de(p.p).x
 if d.superadas!=etapa:abrir(sim,d)
 lava(d,dt)
 rivales.actualizar(sim,d,p,dt)
 rodantes.actualizar(sim,d,p,dt)
 barricada.actualizar(dt)
 # Por donde ya hay lava no sale nadie.
 if lava_s>podado+2.:podado=lava_s;d.caldera.rio=d.caldera.rio.filter(func(q):return l.de(q.a).x>lava_s+3.)
func abrir(sim,d):
 var antes=barrera;var primera:bool=etapa<0
 etapa=d.superadas;barrera=parada(etapa+1) if etapa+1<l.OLAS else INF;l.barrera=barrera
 if primera:barricada.poner(barrera)
 else:
  espera=VENTAJA;avisada=false
  if antes<INF:
   barricada.reventar(barrera)
   for z in [-5.,0.,5.]:d.resaca.graficos.crear(l.en(l.sitio(antes,z))+UP,d.resaca.graficos.EXPLOSION,3.4)
   sonidos.append(["descarga",-2.,.45])
   d.anuncio="¡PASO ABIERTO!  SUBE, QUE VIENE LA LAVA";d.aviso=3.2
 saltos(sim,d)
func lava(d,dt:float):
 espera=maxf(0.,espera-dt)
 # Con la oleada en marcha llega hasta dejarte sitio; en la tregua, hasta la barricada rota.
 var peleando:bool=d.ronda>etapa
 var quiere:float=(techo()-SITIO if peleando else parada(etapa)-5.) if etapa>0 or peleando else LEJOS_LAVA
 alcance=maxf(alcance,quiere)
 # El primer trecho está por debajo de la carretera: que no se haga esperar.
 var v:float=0. if espera>0. else (LAVA_PRISA if not peleando or lava_s<parada(etapa)-5. else LAVA_CALMA)
 lava_s=move_toward(lava_s,maxf(lava_s,alcance),v*dt)
 l.mar=maxf(l.LAVA,l.rasante(lava_s)-.5) if lava_s>0. else l.LAVA
 if not avisada and lava_s>0. and s-lava_s<CERCA:avisada=true;sonidos.append(["siseo",-5.,.6])
# Por dónde entran los demonios de un brinco: por encima de la barricada, de la lava del
# barranco y trepando por el murete.
func saltos(_sim,d):
 var rio:Array=[]
 if barrera<INF:
  for z in [-6.,-4.,-2.,0.,2.,4.,6.]:
   for m in [4.6,6.4]:
    var a=l.en(l.sitio(barrera-m,z));var de=l.en(l.sitio(barrera+2.6,z))
    if not l.blocked(a,.6):rio.append({"de":de+UP*.8,"a":a,"mas":2.2,"seco":true})
 var t:float=parada(etapa)+2.
 while t<minf(parada(etapa+1),l.largo-4.):
  var a=l.en(l.sitio(t,l.ancho(t)-2.7));var de=l.en(l.sitio(t,l.ancho(t)+3.4))
  if not l.blocked(a,.6):rio.append({"de":de,"a":a,"lava":true})
  t+=2.4
 rio.append_array(d.caldera.trepador.sitios(l,parada(etapa)+2.,minf(parada(etapa+1),l.largo)-5.))
 d.caldera.rio=rio
func montar(parent:Node3D,calor,quien):
 var viejo=parent.get_node_or_null("Cuesta")
 if viejo:viejo.free()
 var raiz=Node3D.new();raiz.name="Cuesta";parent.add_child(raiz)
 rivales.montar(raiz,calor,quien);barricada.montar(raiz,rivales);rodantes.montar(raiz,rivales);nivel_visto=-99.
var nivel_visto:=-99.
func render(g):
 luces.clear();rivales.render(g,preload("res://noche/arcade/suavizado.gd").tramo,luces);rodantes.render(preload("res://noche/arcade/suavizado.gd").tramo,luces);barricada.render(g,luces)
 if absf(nivel_visto-l.mar)<.004:return
 nivel_visto=l.mar;var ciudad=g.city;var mar=ciudad.get_node_or_null("MarLava")
 if mar:
  mar.get_child(0).position.y=l.mar;mar.get_child(0).material_override.set_shader_parameter("nivel",l.mar)
  if mar.has_node("Hervor"):mar.get_node("Hervor").visible=false
 var obra=ciudad.get_node_or_null("Subida")
 if obra:
  for n in ["Relieve","Obra"]:obra.get_node(n).material_override.set_shader_parameter("lava",l.mar)
# La cuesta entera: por dónde vas, dónde cortan el paso y hasta dónde llega la lava.
func marcador(g,decor,w:float,y:float,ancho:float):
 var r=Rect2((w-ancho)*.5,y,ancho,10.);var h=g.hud
 var en=func(m:float)->float:return r.position.x+ancho*clampf(m/l.largo,0.,1.)
 h.draw_rect(r.grow(2.),Color("#0b0706d0"));h.draw_rect(Rect2(r.position,Vector2(maxf(0.,en.call(maxf(0.,lava_s))-r.position.x),r.size.y)),Color("#e0441c"))
 for k in range(etapa+1,l.OLAS):h.draw_rect(Rect2(en.call(parada(k))-1.,r.position.y,2.,r.size.y),Color("#ffb060") if k==etapa+1 else Color("#8d8378"))
 for e in rivales.vivas(g.sim):h.draw_rect(Rect2(en.call(e.carro.s)-3.,y-1.,6.,12.),Color("#ff5a2e"))
 var x:float=en.call(s);h.draw_rect(Rect2(x-6.,y-3.,12.,16.),Color("#0b0706"));h.draw_rect(Rect2(x-4.,y-1.,8.,12.),Color("#ffd98a"))
 if lava_s>0. and s-lava_s<CERCA:decor.texto_fino(g,"LAVA A %d m"%maxi(0,roundi(s-lava_s)),w*.5,y+29.,ancho*1.4,15,Color("#ff7a3a"))
func limpiar():sonidos.clear()
