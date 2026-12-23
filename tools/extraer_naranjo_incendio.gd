extends SceneTree
# Hoja original de 6 fases, extracción de atlas único alpha-cut con mayor detalle original.
const ROOT="res://noche/arcade/recursos_propios/"
const FUENTES=[ROOT+"fuentes/naranjo-incendio.jpg",ROOT+"fuentes/platano-incendio.jpg"]
const TAM=Vector2i(192,336)
const ANCLA=Vector2i(96,321)
const ESCALAS=[.45,.465]
const BASES=[760.,1034.]
# La segunda hoja tiene rótulos impresos debajo del suelo: nunca llegan al atlas.
const CORTE_Y=[1152,1054]
# Las siluetas de la hoja son rectangulares, pero no exactamente equidistantes.
const LIMITES=[[0,363,704,1048,1392,1708,2048],[0,357,690,1020,1374,1690,2048]]
const CENTROS=[[193.,533.,873.,1220.,1553.,1869.],[180.,525.,857.,1183.,1520.,1846.]]

func _initialize():run.call_deferred()

func extraer(img:Image,etapa:int,especie:int)->Image:
 var out=Image.create(TAM.x,TAM.y,false,Image.FORMAT_RGBA8);out.fill(Color.TRANSPARENT)
 for y in TAM.y:
  for x in TAM.x:
   # Tomar muestra con alfa pre-multiplicada 2x2 para el contorno.
   var original=Vector2(CENTROS[especie][etapa]+(x-ANCLA.x)/ESCALAS[especie],BASES[especie]+(y-ANCLA.y)/ESCALAS[especie])
   var accum=Vector4.ZERO
   for dx in [-.8,.8]:
    for dy in [-.8,.8]:
     var q=Vector2i(roundi(original.x+dx),roundi(original.y+dy))
     if q.x<LIMITES[especie][etapa] or q.x>=LIMITES[especie][etapa+1] or q.y<0 or q.y>=CORTE_Y[especie]:continue
     var c=img.get_pixelv(q)
     var mn=minf(c.r,minf(c.g,c.b));var mx=maxf(c.r,maxf(c.g,c.b))
     # Quitar blanco y humo gris claro con su propia opacidad; la llama
     # cromática conserva amarillos y naranjas, incluso los núcleos brillantes.
     var alpha=clampf((1.-mn)/.76,0.,1.)
     if mn>.91 and mx-mn<.11:alpha=0.
     if alpha<.10:continue
     if alpha<.999:
      c=Color(clampf((c.r-(1.-alpha))/alpha,0.,1.),clampf((c.g-(1.-alpha))/alpha,0.,1.),clampf((c.b-(1.-alpha))/alpha,0.,1.),1.)
     if etapa in [1,2,3,4,5] and mx-mn<.12 and mn>.55:
      c=Color(.39,.36,.33,1.);alpha*=.80
     accum+=Vector4(c.r*alpha,c.g*alpha,c.b*alpha,alpha)*.25
   if accum.w>.09:
    out.set_pixel(x,y,Color(accum.x/accum.w,accum.y/accum.w,accum.z/accum.w,accum.w))
 return out

func run():
 var atlas=Image.create(TAM.x*3,TAM.y*2*FUENTES.size(),false,Image.FORMAT_RGBA8);atlas.fill(Color.TRANSPARENT)
 var qa=Image.create(TAM.x*6,TAM.y*FUENTES.size(),false,Image.FORMAT_RGBA8);qa.fill(Color("#161c24"))
 for especie in FUENTES.size():
  var fuente=Image.load_from_file(ProjectSettings.globalize_path(FUENTES[especie]))
  if fuente==null or fuente.is_empty() or fuente.get_size()!=Vector2i(2048,1152):
   push_error("Hoja de arbolado debe medir 2048 × 1152: "+FUENTES[especie]);quit(1);return
  for i in 6:
   var img=extraer(fuente,i,especie)
   if img.get_used_rect().size.x<10:
    push_error("Fase vacía "+str(especie)+" / "+str(i));quit(1);return
   atlas.blit_rect(img,Rect2i(Vector2i.ZERO,TAM),Vector2i((i%3)*TAM.x,(especie*2+i/3)*TAM.y))
   qa.blend_rect(img,Rect2i(Vector2i.ZERO,TAM),Vector2i(TAM.x*i,TAM.y*especie))
 var err=atlas.save_png(ROOT+"NaranjoIncendio.png")
 if err!=OK:push_error("No se pudo escribir atlas");quit(err);return
 qa.save_png("/tmp/arbolado-incendio-preview.png")
 print("ARBOLADO · atlas RGBA ",atlas.get_size()," · ",FUENTES.size()," especies x 6 fases")
 quit()
