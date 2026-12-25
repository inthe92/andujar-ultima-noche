extends RefCounted
# Marcos ilustrados de pantalla: sangre al recibir daño, fuego con el lanzallamas,
# venas con Berserk y oro con la invulnerabilidad. Sólo los bordes; el centro queda libre.
const RUTA="res://noche/arcade/recursos_propios/marcos/%s.webp"
const SANGRE="sangre";const FUEGO="fuego";const BERSERK="berserk";const ORO="oro"
const ORDEN=[ORO,BERSERK,FUEGO,SANGRE] # la sangre, siempre encima
const APURO=25
const AVISO=3. # segundos finales en los que el marco parpadea
var golpe:=0.
var fuerza:={ORO:0.,BERSERK:0.,FUEGO:0.,SANGRE:0.}
var antes:=-1.
var texturas:={}
func limpiar():
 golpe=0.;antes=-1.
 for k in fuerza:fuerza[k]=0.
func textura(k:String)->Texture2D:
 if not texturas.has(k):texturas[k]=load(RUTA%k) if ResourceLoader.exists(RUTA%k) else null
 return texturas[k]
# Un poder entra rápido, respira despacio y avisa cuando se acaba.
static func poder(queda:float,reloj:float,tope:float)->float:
 if queda<=0.:return 0.
 if queda<AVISO:return tope*(.35+.65*absf(sin(reloj*TAU*1.1)))
 return tope*(.88+.12*sin(reloj*TAU*.7))
func avanzar(p,dano,vida:int,reloj:float):
 var dt=clampf(reloj-antes,0.,.1) if antes>=0. else 0.;antes=reloj
 golpe=maxf(0.,golpe-dt*1.25)
 if dano.age<.08 and not dano.electric:golpe=maxf(golpe,lerpf(.45,1.,dano.strength)*(1.-.6*dano.absorbed))
 var herida=0.
 if vida>0 and vida<=APURO:herida=(.42+.16*sin(reloj*TAU*.86))*lerpf(1.,.7,vida/float(APURO))
 var chorro:bool=float(p.get("arcade_chorro",0.))>0.
 var meta={SANGRE:maxf(minf(1.,golpe),herida),
  FUEGO:poder(p.get("arcade_llamas",0.),reloj,1. if chorro else .55),
  BERSERK:poder(p.get("arcade_berserk",0.),reloj,1.),
  ORO:poder(p.get("arcade_invul",0.),reloj,.85)}
 for k in fuerza:
  # El golpe entra de inmediato; lo demás sube y baja en un cuarto de segundo.
  fuerza[k]=meta[k] if k==SANGRE else move_toward(fuerza[k],meta[k],dt*4.)
func dibujar(g,marco:Rect2):
 if g.sim==null or g.weapon.is_empty():return
 avanzar(g.weapon,g.screen_damage,g.hp,g.clock)
 for k in ORDEN:
  if fuerza[k]<=.01:continue
  var tex=textura(k)
  if tex:orla(g.hud,tex,marco,fuerza[k]*(.72 if k==FUEGO and marco.size.y>marco.size.x else 1.))
# Cuatro esquinas a la misma escala, sin deformar el dibujo. Si la pantalla tiene
# otra proporción se recorta hacia dentro o queda un hueco a media altura; el corte se funde.
static func orla(canvas:CanvasItem,tex:Texture2D,marco:Rect2,alfa:float):
 var w=marco.size.x;var h=marco.size.y
 var tam=Vector2(tex.get_size());var s=sqrt((w/tam.x)*(h/tam.y))
 var mitad=Vector2(minf(w*.5/s,tam.x*.5),minf(h*.5/s,tam.y*.5))
 var corte=Vector2(1. if mitad.x<tam.x*.5-1. or mitad.x*s<w*.5-1. else 0.,1. if mitad.y<tam.y*.5-1. or mitad.y*s<h*.5-1. else 0.)
 for x in 2:
  for y in 2:
   var esquina=marco.position+Vector2(x*w,y*h);var hacia=Vector2(1-2*x,1-2*y);var origen=Vector2(x,y)*tam
   for a in 2:
    for b in 2:
     var pts=PackedVector2Array();var uv=PackedVector2Array();var col=PackedColorArray()
     for v in [Vector2(a,b),Vector2(a+1,b),Vector2(a+1,b+1),Vector2(a,b+1)]:
      # Tramo opaco hasta el 60 % y fundido hasta el corte.
      var t=Vector2([0.,.6,1.][int(v.x)],[0.,.6,1.][int(v.y)])
      pts.append(esquina+hacia*t*mitad*s);uv.append((origen+hacia*t*mitad)/tam)
      col.append(Color(1,1,1,alfa*(0. if (corte.x>0. and t.x==1.) or (corte.y>0. and t.y==1.) else 1.)))
     canvas.draw_polygon(pts,col,uv,tex)
