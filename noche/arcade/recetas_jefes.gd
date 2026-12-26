extends RefCounted
# Qué lluvia trae cada jefe. Por jefe: tres fases; por fase: figuras que se van
# turnando; por figura: capas que suenan a la vez. Sólo datos.
const NARANJA=0
const MORADA=1
const AZUL=2
const ROJA=3
static func anillo(n:int,vel:float,veces:=1,cada:=.6,mas:={})->Dictionary:
 return junta({"forma":"anillo","n":n+6,"vel":vel,"veces":veces+1,"cada":cada},mas)
static func onda(veces:=1,cada:=1.2,mas:={})->Dictionary:
 # Tupida y baja: no hay hueco, se salta o se cruza rodando.
 return junta({"forma":"anillo","n":34,"vel":6.2,"veces":veces,"cada":cada,"tipo":ROJA,"cruza":false},mas)
static func flor(n:int,petalos:int,vel:float,veces:=1,cada:=.9,mas:={})->Dictionary:
 return junta({"forma":"anillo","n":n+8,"petalos":petalos,"abre":.34,"vel":vel,"veces":veces,"cada":cada},mas)
static func espiral(brazos:int,vel:float,dura:=2.4,gira:=1.5,mas:={})->Dictionary:
 return junta({"forma":"espiral","brazos":brazos,"vel":vel,"veces":int(dura/.12),"cada":.12,"gira":gira},mas)
static func abanico(n:int,abre:float,vel:float,veces:=1,cada:=.55,mas:={})->Dictionary:
 return junta({"forma":"abanico","n":n+(2 if n>3 else 1),"abre":abre,"vel":vel,"veces":veces,"cada":cada},mas)
static func chorro(vel:float,dura:=2.2,vaiven:=.6,ritmo:=3.,mas:={})->Dictionary:
 return junta({"forma":"chorro","vel":vel,"veces":int(dura/.09),"cada":.09,"vaiven":vaiven,"ritmo":ritmo},mas)
static func muro(n:int,vel:float,veces:=1,cada:=1.25,mas:={})->Dictionary:
 return junta({"forma":"muro","n":n,"paso":.92,"vel":vel,"veces":veces,"cada":cada},mas)
static func cerco(n:int,radio:float,vel:float,veces:=1,cada:=1.9,mas:={})->Dictionary:
 return junta({"forma":"cerco","n":n,"radio":radio,"vel":vel,"veces":veces,"cada":cada},mas)
static func junta(a:Dictionary,b:Dictionary)->Dictionary:a.merge(b,true);return a

static var libro:Dictionary={}
static func escribir():
 var m={"tipo":MORADA};var z={"tipo":AZUL}
 libro={
 # Leche agria en corro, flores de encaje y los niños cerrando el cerco.
 "nodriza":[[[anillo(16,4.6,2)],[abanico(5,.24,5.4,3)]],[[flor(30,5,4.4,2)],[cerco(14,6.5,3.6,1,1.9,z)]],[[flor(30,5,4.6,2),abanico(2,.5,4.6,2,1.,m)],[cerco(14,6.5,3.8,2,1.9,z)],[anillo(18,4.8,3)]]],
 # Culebrea: un hilo que barre y espirales que se enroscan.
 "serpiente":[[[chorro(7.2,2.2,.65,3.2)],[anillo(14,4.8,2,.6,{"curva":.5})]],[[espiral(2,4.8,2.6,1.7,{"curva":.35})],[chorro(7.6,2.6,.8,3.6)]],[[espiral(3,5.,2.6,1.5,{"curva":.4})],[chorro(7.8,2.4,.8,3.8),anillo(14,4.4,2,1.1)],[onda(2)]]],
 # Todo cambia de sitio: abanico, burla y flor torcida.
 "comediante":[[[abanico(6,.26,5.4,3,.5)],[flor(24,3,4.4)]],[[flor(28,4,4.6,2,.9,{"curva":.45})],[abanico(3,.45,4.6,2,.8,m)]],[[espiral(3,4.8,2.2,-1.6),abanico(2,.6,4.6,2,1.,m)],[flor(30,6,4.6,3,.8,{"curva":.45})],[abanico(7,.24,5.8,4,.45)]]],
 # Dos gigantes: pisan y tiembla el suelo; empujan un muro.
 "atlante":[[[onda()],[muro(9,4.6)]],[[onda(2)],[muro(11,4.8,2)]],[[onda(3,1.15)],[muro(11,5.,2),abanico(3,.3,6.,2,1.2)],[anillo(18,4.8,3)]]],
 "decapitado":[[[abanico(5,.22,6.,3,.5)],[anillo(14,4.8,2)]],[[espiral(2,5.2,2.4,1.8)],[abanico(6,.22,6.2,4,.45)]],[[espiral(4,5.,2.2,1.1)],[abanico(7,.22,6.4,4,.45),onda(1,1.,{"tras":.6})]]],
 "egilona":[[[abanico(2,.6,4.2,2,.9,m)],[flor(24,4,4.2)]],[[flor(28,6,4.4,2)],[abanico(3,.5,4.4,2,.9,m)]],[[flor(30,6,4.6,3,.8)],[abanico(3,.5,4.6,3,.8,m),anillo(12,4.2,2,1.)]]],
 # Hechizos que buscan y círculos de conjuro.
 "bruja":[[[abanico(3,.5,4.6,2,.9,m)],[anillo(16,4.6,2)]],[[cerco(14,6.5,3.8)],[espiral(3,4.6,2.4,1.4)]],[[espiral(3,4.8,2.6,1.4),abanico(2,.7,4.6,2,1.1,m)],[cerco(16,6.5,4.,2)],[anillo(18,4.8,3,.6,{"curva":.5})]]],
 # Vareo: aceitunas en racha, muro de ramas y raíces que ondulan el suelo.
 # Abre el horno y tose brasas; después, corros y ondas que se saltan.
 "fogonero":[[[abanico(5,.24,5.2,3)],[onda()]],[[anillo(18,4.8,2)],[abanico(7,.18,5.6,2,.8),onda(1)]],[[espiral(3,4.8,2.2,1.3)],[onda(2,1.2),abanico(5,.24,5.4,2,1.1)],[anillo(18,5.,3)]]],
 "olivo":[[[abanico(7,.18,6.,2,.7)],[onda()]],[[muro(11,4.8,2)],[anillo(18,4.6,3)]],[[muro(11,5.,3,1.1)],[onda(2,1.2),abanico(5,.24,5.4,2,1.1)],[espiral(4,4.8,2.2,1.)]]],
 # Procesión: velas en fila y ánimas que rodean.
 "compania":[[[muro(9,4.4)],[cerco(12,6.5,3.4,1,1.9,z)]],[[muro(11,4.6,2)],[cerco(14,6.5,3.8)]],[[cerco(14,6.5,4.,2),abanico(3,.5,5.,2,1.4)],[muro(11,4.8,3,1.15)],[espiral(4,4.6,2.4,-1.)]]],
 # Grandes jefes de las olas 5, 10, 15 y 20.
 "nazareno_fuego":[[[anillo(14,4.6,2)],[abanico(5,.24,5.4,2)]],[[espiral(2,4.8,2.2,1.6)],[anillo(16,4.8,3)]],[[espiral(3,5.,2.4,1.5)],[onda(2)],[anillo(18,4.8,3)]]],
 "portador_trono":[[[onda()],[muro(9,4.6,2)]],[[onda(2)],[anillo(18,4.8,3)]],[[onda(3,1.1)],[muro(11,5.,2),anillo(12,4.4,2,1.2)],[espiral(4,4.8,2.2,1.)]]],
 "mayordomo_caos":[[[flor(26,5,4.6)],[espiral(2,5.,2.2,1.8)]],[[flor(30,3,4.8,2),abanico(2,.6,4.6,1,1.,m)],[cerco(14,6.5,4.,1,1.9,z)]],[[espiral(3,5.,2.2,1.6),espiral(2,4.2,2.2,-1.2,{"tipo":AZUL})],[flor(32,5,5.,3,.8)],[onda(2),abanico(3,.3,5.6,2,1.2)]]],
 # La última misa: rosetón, coronas que se cruzan y el corro final.
 "virgen_noche":[
  [[flor(32,8,4.6,2)],[espiral(3,4.8,2.6,1.3)],[abanico(3,.5,4.8,2,.9,m)]],
  [[anillo(20,4.8,3,.65,{"curva":.5})],[cerco(16,6.5,4.,2)],[espiral(2,4.8,2.6,1.5),espiral(2,4.8,2.6,-1.5,{"tipo":AZUL})]],
  [[flor(34,8,5.,3,.85),abanico(2,.7,4.8,2,1.2,m)],[espiral(4,5.,3.,1.1),onda(1,1.,{"tras":1.2})],[cerco(16,6.5,4.2,2),anillo(14,4.6,2,1.4,z)],[anillo(20,5.,4,.6,{"curva":.55})]]],
 }
 # Los ALFA de las olas corrientes: una idea sencilla que se complica.
 for a in ["romero","cofrade","puntero_cruz","borracha_infernal"]:libro[a]=[[[abanico(4,.28,5.2,2)],[anillo(12,4.4)]],[[abanico(5,.25,5.4,3)],[anillo(14,4.6,2)]],[[anillo(16,4.8,3)],[espiral(2,4.8,2.2,1.6)]]]
 for a in ["romera","paloma","cantora_saetas","demonio_alada","anima"]:libro[a]=[[[flor(22,5,4.4)],[abanico(4,.3,5.,2)]],[[espiral(2,4.6,2.2,1.6)],[flor(26,5,4.6,2)]],[[flor(28,5,4.8,3,.8)],[abanico(3,.5,4.6,2,.9,m)]]]
 for a in ["caballo","tamborilero_animas","herrero_yunque","cofrade_maza"]:libro[a]=[[[onda()],[anillo(12,4.6,2)]],[[onda(2)],[anillo(14,4.6,3)]],[[onda(3,1.15)],[anillo(16,4.8,3)]]]
static func de(alias:String,fase:int,ronda:int)->Array:
 if libro.is_empty():escribir()
 var fases:Array=libro.get(alias,libro.romero)
 # Las dos primeras olas sólo enseñan la figura fácil.
 if ronda<=2:return fases[0]
 var f:int=clampi(fase,0,2);var clave="%s %d"%[alias if libro.has(alias) else "romero",f]
 if ronda<PUNTERIA_DESDE and f==0:return fases[f]
 if not apretadas.has(clave):apretadas[clave]=fases[f].map(func(x):return x+[punteria(x,f)])
 return apretadas[clave]
# Sobre la figura, tiros rectos a donde estás: quedarse en un hueco deja de valer.
const PUNTERIA_DESDE=5
static var apretadas:Dictionary={}
static func punteria(capas:Array,fase:int)->Dictionary:
 var dura=0.
 for c in capas:dura=maxf(dura,float(c.get("tras",0.))+c.veces*c.cada)
 var cada:float=[.95,.80,.65][fase]
 return {"forma":"abanico","n":[1,2,3][fase],"abre":.20,"vel":7.4,"veces":maxi(2,int(maxf(1.6,dura)/cada)),"cada":cada,"tras":.35,"fijo":true}
# Lo que canta un demonio corriente: una idea corta, que va a más.
static func tropa(i:int,ronda:int)->Array:
 var mas:int=int(ronda/6)
 match i%4:
  0:return [{"forma":"abanico","n":3+mas,"abre":.24,"vel":5.4,"veces":1+mini(2,mas),"cada":.55}]
  1:return [{"forma":"anillo","n":10+2*mas,"vel":4.6,"veces":1+mini(1,mas),"cada":.7}]
  2:return [{"forma":"chorro","vel":6.6,"veces":8+3*mas,"cada":.10,"vaiven":.45,"ritmo":3.4}]
 return [{"forma":"abanico","n":1+mini(2,mas),"abre":.5,"vel":4.4,"veces":2,"cada":.7,"tipo":MORADA}]
