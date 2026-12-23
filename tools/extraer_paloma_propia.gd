extends SceneTree
# Extrae la paloma infernal de las dos hojas originales entregadas por
# Sebastián. Ancla a la base anatómica de las patas, no al extremo del ala.
const ROOT="res://noche/arcade/recursos_propios/"
const FUENTE=ROOT+"fuentes/paloma-marcha.jpg"
const ACCIONES=ROOT+"fuentes/paloma-acciones.jpg"
const REF=140.
const PADDING=2
const MARCHA_ESCALA=1.0
const ACCION_ESCALA=.725
const LIMITES=[165,381,575,770,993]
# Ejes del torso medidos en coordenadas de la hoja de vuelo por cada vista.
const EJES=[
 [287.,482.,673.,867.],
 [287.,480.,673.,867.],
 [295.,489.,680.,875.],
 [284.,478.,673.,868.],
 [286.,479.,674.,869.],
 [288.,480.,675.,870.],
 [282.,476.,674.,869.],
 [286.,479.,674.,869.]
]
const BASES=[162.,166.,171.,176.,171.,178.,168.,174.]
var files={}
var frames={}
var previews={}
func _initialize():run.call_deferred()

func mask(cell:Image)->Image:
 cell.convert(Image.FORMAT_RGBA8)
 var w=cell.get_width();var h=cell.get_height()
 var libre=PackedByteArray();libre.resize(w*h);libre.fill(0)
 # JPEG: solo el blanco casi neutro (incluidos huecos entre las piernas).
 # Las llamas amarillas, rojas y naranjas, y los brillos internos no son fondo.
 for y in h:
  for x in w:
   var c=cell.get_pixel(x,y)
   if minf(c.r,minf(c.g,c.b))>.925 and maxf(c.r,maxf(c.g,c.b))-minf(c.r,minf(c.g,c.b))<.085:
    libre[y*w+x]=1
 for y in h:
  for x in w:
   var c=cell.get_pixel(x,y)
   if libre[y*w+x]:
    cell.set_pixel(x,y,Color.TRANSPARENT);continue
   # Descontamina los bordes contra el blanco solo al lado de huecos.
   var borde=false
   for dy in [-1,0,1]:
    for dx in [-1,0,1]:
     if x+dx>=0 and x+dx<w and y+dy>=0 and y+dy<h and libre[(y+dy)*w+x+dx]!=0:borde=true
   if borde:
    var minimo=minf(c.r,minf(c.g,c.b))
    var a=clampf((1.-minimo)/.62,0.,1.)
    if a<.16:
     cell.set_pixel(x,y,Color.TRANSPARENT)
    elif a<.995:
     c=Color(clampf((c.r-(1.-a))/a,0.,1.),clampf((c.g-(1.-a))/a,0.,1.),clampf((c.b-(1.-a))/a,0.,1.),a)
     cell.set_pixel(x,y,c)
 return cell

func clean_resize(img:Image,w:int,h:int)->Image:
 # Interpolación con alfa premultiplicada: sin halo de fondo blanco.
 img.premultiply_alpha()
 img.resize(w,h,Image.INTERPOLATE_LANCZOS)
 for y in h:
  for x in w:
   var c=img.get_pixel(x,y)
   if c.a<.1:img.set_pixel(x,y,Color.TRANSPARENT)
   elif c.a<.999:img.set_pixel(x,y,Color(clampf(c.r/c.a,0.,1.),clampf(c.g/c.a,0.,1.),clampf(c.b/c.a,0.,1.),c.a))
 return img

func registrar(name:String,img:Image,ox:float,oy:float):
 var path="paloma/"+name+".png"
 var err=img.save_png(ROOT+path)
 if err!=OK:
  push_error("No se pudo guardar "+path)
  quit(err);return
 files[name]={"file":path,"w":img.get_width(),"h":img.get_height(),"ox":roundi(ox),"oy":roundi(oy)}
 previews[name]=img

func principal(img:Image,box:Rect2i,eje:float,base:float,escala:float,nombre:String):
 var w=maxi(1,roundi(box.size.x*escala));var h=maxi(1,roundi(box.size.y*escala))
 var small=clean_resize(img.get_region(box),w,h)
 var ax=(eje-box.position.x)*escala
 var ay=(base-box.position.y)*escala
 # La base anatómica sigue fija cuando el ala baja por debajo. Si una
 # pose recoge las patas y queda por encima, añade espacio transparente
 # en vez de desplazar el cuerpo a la altura de ese recorte.
 var left=PADDING+maxi(0,ceili(-ax));var top=PADDING+maxi(0,ceili(-ay))
 var right=PADDING+maxi(0,ceili(ax-w));var bottom=PADDING+maxi(0,ceili(ay-h))
 var padded=Image.create(w+left+right,h+top+bottom,false,Image.FORMAT_RGBA8)
 padded.fill(Color.TRANSPARENT);padded.blit_rect(small,Rect2i(Vector2i.ZERO,small.get_size()),Vector2i(left,top))
 registrar(nombre,padded,ax+left,ay+top)

func humo_limpio(img:Image):
 # Casi blanco neutro en zonas de humo corresponde al fondo de la hoja.
 # No convertir en tarjeta opaca la pluma gris ni la brasa cálida.
 for y in img.get_height():
  for x in img.get_width():
   var c=img.get_pixel(x,y)
   if c.a<.1:continue
   var mn=minf(c.r,minf(c.g,c.b));var mx=maxf(c.r,maxf(c.g,c.b))
   if mn>.62 and mx-mn<.22:
    img.set_pixel(x,y,Color(.40,.39,.37,c.a*clampf((1.-mn)/.68,0.,1.)))
   elif c.r>.83 and mn>.45 and mx-mn<.42 and c.r>c.g*1.04:
    var a=c.a*clampf((1.-mn)/.50,.25,1.)
    img.set_pixel(x,y,Color(c.r,lerpf(c.g,.51,.30),lerpf(c.b,.17,.48),a))

func extraer_fila(cell:Image,cantidad:int)->Array:
 cell=mask(cell)
 var w=cell.get_width();var h=cell.get_height()
 var ids=PackedInt32Array();ids.resize(w*h);ids.fill(-1)
 var datos:Array=[]
 for y in h:
  for x in w:
   var idx=y*w+x
   if ids[idx]>=0 or cell.get_pixel(x,y).a<=.10:continue
   var id=datos.size()
   var stack=PackedInt32Array([idx]);ids[idx]=id
   var izq=x;var der=x;var arriba=y;var abajo=y;var cuenta=0
   while not stack.is_empty():
    var u=stack[stack.size()-1];stack.resize(stack.size()-1)
    var ux=u%w;var uy=u/w
    izq=mini(izq,ux);der=maxi(der,ux);arriba=mini(arriba,uy);abajo=maxi(abajo,uy);cuenta+=1
    for dy in [-1,0,1]:
     for dx in [-1,0,1]:
      var vx=ux+dx;var vy=uy+dy;var v=vy*w+vx
      if vx>=0 and vx<w and vy>=0 and vy<h and ids[v]<0 and cell.get_pixel(vx,vy).a>.10:
       ids[v]=id;stack.append(v)
   datos.append({"id":id,"area":cuenta,"box":Rect2i(izq,arriba,der-izq+1,abajo-arriba+1)})
 var candidatos=datos.duplicate()
 candidatos.sort_custom(func(a,b):return a.area>b.area)
 var principales=candidatos.slice(0,cantidad)
 if principales.size()!=cantidad or principales[-1].area<1500:
  push_error("Siluetas principales incompletas: "+str(principales));return []
 principales.sort_custom(func(a,b):return a.box.position.x<b.box.position.x)
 var asignar=PackedInt32Array();asignar.resize(datos.size());asignar.fill(-1)
 var cajas=[]
 for i in principales.size():
  asignar[principales[i].id]=i;cajas.append(principales[i].box)
 for c in datos:
  if asignar[c.id]>=0 or c.area<2:continue
  var centro=Vector2(c.box.get_center())
  var elegido=-1;var mejor=INF
  for i in principales.size():
   var rect=Rect2(principales[i].box)
   var prox=centro.clamp(rect.position,rect.end)
   var distancia=centro.distance_squared_to(prox)+.003*centro.distance_squared_to(rect.get_center())
   if distancia<mejor:mejor=distancia;elegido=i
  # Conservar humo, sombrero separado, ceniza y partículas de la pose.
  if elegido>=0 and mejor<38.*38.:
   asignar[c.id]=elegido;cajas[elegido]=cajas[elegido].merge(c.box)
 var imagenes=[]
 for bbox in cajas:
  var img=Image.create(bbox.size.x,bbox.size.y,false,Image.FORMAT_RGBA8);img.fill(Color.TRANSPARENT);imagenes.append(img)
 for y in h:
  for x in w:
   var id=ids[y*w+x]
   if id<0 or asignar[id]<0:continue
   var i=asignar[id]
   var offset=Vector2i(x,y)-cajas[i].position
   imagenes[i].set_pixelv(offset,cell.get_pixel(x,y))
 var result=[]
 for i in imagenes.size():
  result.append({"img":imagenes[i],"main":principales[i].box,"box":cajas[i]})
 return result

func registrar_accion(name:String,celda:Dictionary,eje:float,base:float,humo=false):
 var img:Image=celda.img
 if humo:humo_limpio(img)
 principal(img,Rect2i(Vector2i.ZERO,img.get_size()),eje-celda.box.position.x,base-celda.box.position.y,ACCION_ESCALA,name)

func acciones_originales()->bool:
 var fuente=Image.load_from_file(ProjectSettings.globalize_path(ACCIONES))
 if fuente==null or fuente.is_empty() or fuente.get_size()!=Vector2i(1152,1536):
  push_error("Se espera la hoja de acciones de 1152×1536");return false
 var filas=[]
 var cantidades=[5,5,4,6]
 for row in 4:
  var celdas=extraer_fila(fuente.get_region(Rect2i(0,row*384,1152,384)),cantidades[row])
  if celdas.size()!=cantidades[row]:return false
  filas.append(celdas)
  print("PALOMA · fila acciones ",row,": ",celdas.map(func(c):return c.box))
 # Fase de descarga corresponde a A3 en tiempo de juego. A2 usa el
 # gesto de preparación de la primera línea; A3 el fuego del pico de la
 # segunda; A4 la reacción/onda; A5 la recuperación de la segunda.
 var tomas=[[1,0,136.,322.],[0,1,345.,312.],[1,1,345.,322.],[1,2,565.,322.],[1,4,1014.,322.]]
 for i in 5:
  var name="A%d"%(i+1);var t=tomas[i]
  registrar_accion(name,filas[t[0]][t[1]],t[2],t[3],true)
  var derecha={"name":name,"flip":false}
  var izquierda={"name":name,"flip":true}
  var f=1+posmod(i,4)
  # Las únicas poses de ataque son tres cuartos. La vista frontal y las
  # posteriores usan las respectivas vistas reales de vuelo, nunca un
  # dibujo lateral etiquetado falsamente como retrato frontal.
  frames[name]={"1":{"name":"W%d_1"%f,"flip":false},"2":derecha,"3":derecha,"4":{"name":"W%d_4"%f,"flip":false},"5":{"name":"W%d_5"%f,"flip":false},"6":{"name":"W%d_6"%f,"flip":false},"7":izquierda,"8":izquierda}
 # Las tres poses de dolor son frontal, tres cuartos derecha y trasera.
 # El atlas contiene cada reacción real y usa el ángulo más aproximado.
 var ejes_dolor=[210.,440.,698.]
 for i in 3:
  var name="P%d"%(i+1)
  registrar_accion(name,filas[2][i],ejes_dolor[i],318.,false)
 var dolor_f={"name":"P1","flip":false}
 var dolor_l={"name":"P2","flip":false}
 var dolor_i={"name":"P2","flip":true}
 var dolor_b={"name":"P3","flip":false}
 var dolor_bi={"name":"P3","flip":true}
 for i in 3:
  frames["P%d"%(i+1)]={"1":dolor_f,"2":dolor_l,"3":dolor_l,"4":dolor_b,"5":dolor_b,"6":dolor_bi,"7":dolor_i,"8":dolor_i}
 # La cuarta pose de dolor es una pose de vuelo recuperado en tres cuartos.
 registrar_accion("I1",filas[2][3],938.,318.,true)
 var idle_r={"name":"I1","flip":false};var idle_l={"name":"I1","flip":true}
 frames["I1"]={"1":{"name":"W1_1","flip":false},"2":idle_r,"3":idle_r,"4":{"name":"W1_4","flip":false},"5":{"name":"W1_5","flip":false},"6":{"name":"W1_6","flip":false},"7":idle_l,"8":idle_l}
 # La penúltima viñeta de muerte dibuja por error una figura humanoide:
 # se omite. Se conservan las cinco imágenes inequívocas de ave, desde
 # caída al suelo hasta la brasa y ceniza final.
 var muertes=[0,1,2,3,5]
 for i in muertes.size():
  var name="D%d"%(i+1);var celda=filas[3][muertes[i]]
  var eje=float(celda.box.get_center().x)
  var base=float(celda.box.end.y)-2.
  registrar_accion(name,celda,eje,base,true)
  frames[name]={"0":{"name":name,"flip":false}}
 return true

func rejilla():
 var cw=242;var ch=214
 var out=Image.create(cw*4,ch*8,false,Image.FORMAT_RGBA8);out.fill(Color("#161c24"))
 for angle in range(1,9):
  for frame in range(1,5):
   var nombre="W%d_%d"%[frame,angle]
   var img=previews[nombre];var data=files[nombre]
   var pos=Vector2i(roundi(float(cw*(frame-1)+cw*.5)-data.ox),ch*angle-data.oy-13)
   out.blend_rect(img,Rect2i(Vector2i.ZERO,img.get_size()),pos)
 out.save_png("/tmp/paloma-propia-preview.png")
 var acciones=Image.create(cw*5,ch*3,false,Image.FORMAT_RGBA8);acciones.fill(Color("#161c24"))
 for row in 3:
  var count=[5,4,5][row]
  for i in count:
   var name="A%d"%(i+1) if row==0 else ("I1" if i==3 else "P%d"%(i+1)) if row==1 else "D%d"%(i+1)
   var img=previews[name];var data=files[name]
   var pos=Vector2i(roundi(float(cw*i+cw*.5)-data.ox),ch*(row+1)-data.oy-13)
   acciones.blend_rect(img,Rect2i(Vector2i.ZERO,img.get_size()),pos)
 acciones.save_png("/tmp/paloma-propia-acciones-preview.png")

func run():
 var source=Image.load_from_file(ProjectSettings.globalize_path(FUENTE))
 if source==null or source.is_empty() or source.get_size()!=Vector2i(1152,1536):
  push_error("Se espera la hoja de marcha de 1152×1536");quit(1);return
 DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(ROOT+"paloma"))
 var walk=[]
 for phase in range(1,5):
  var frame="W%d"%phase;walk.append(frame);var vistas={}
  for angle in range(1,9):
   var x0=LIMITES[phase-1];var x1=LIMITES[phase]
   var rect=Rect2i(x0,(angle-1)*192,x1-x0,192)
   var cell=mask(source.get_region(rect))
   humo_limpio(cell)
   var bbox=cell.get_used_rect()
   if bbox.size.y<65 or bbox.size.x<75:
    push_error("Recorte incompleto "+str([phase,angle,bbox]));quit(1);return
   var name="%s_%d"%[frame,angle]
   principal(cell,bbox,EJES[angle-1][phase-1]-x0,BASES[angle-1],MARCHA_ESCALA,name)
   vistas[str(angle)]={"name":name,"flip":false}
  frames[frame]=vistas
 if not acciones_originales():quit(1);return
 var result={"files":files,"frames":frames,"states":{"walk":walk,"attack":["A1","A2","A3","A4","A5"],"pain":["P1","P2","P3"],"idle":["I1"],"death":["D1","D2","D3","D4","D5"]},"ref":REF,"fuente":"fuentes/paloma-marcha.jpg","fuente_acciones":"fuentes/paloma-acciones.jpg","nota":"32 vuelos en ocho direcciones; ataque tres cuartos real y especular, frontal y posteriores reutilizan vuelo correcto. Dolor frontal, lateral y trasero; último dibujo de recuperación. Muerte omite viñeta humanoide ajena y conserva cinco poses de ave hasta cenizas."}
 var f=FileAccess.open(ROOT+"paloma.json",FileAccess.WRITE)
 f.store_string(JSON.stringify(result))
 f.close()
 rejilla()
 print("PALOMA PROPIA · ",files.size()," PNG · 32 vuelos, 5 ataque, 3 impactos, 1 recuperación y 5 muertes originales")
 quit()
