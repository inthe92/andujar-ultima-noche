extends SceneTree
# Extrae el personaje original aportado por el usuario sin dependencias externas.
# Godot --headless --path . --script res://tools/extraer_romero_propio.gd
# La hoja contiene marcha: 4 fases x 8 filas de distintas vistas.
# Las vistas 2 y 8 son parecidas a la frontal; no se fabrican nuevos dibujos.
const ROOT="res://noche/arcade/recursos_propios/"
const FUENTE=ROOT+"fuentes/romero-marcha.jpg"
const ACCIONES=ROOT+"fuentes/romero-acciones.jpg"
const REF=202.
const PADDING=2
var files={}
var frames={}
var hojas=[]
var boxes=[]
var anchors=[]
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

func common_axis(cell:Image,box:Rect2i)->float:
 # El sombrero define el eje vertical del cuerpo, no el arma ni el báculo.
 # Mide el centro de píxeles oscuros alrededor de la cabeza, eliminando
 # el desplazamiento artificial causado por los objetos de las manos.
 var xs:Array[float]=[]
 var lo=box.position.y+roundi(box.size.y*.05)
 var hi=box.position.y+roundi(box.size.y*.20)
 var centro=cell.get_width()*.5
 for y in range(lo,hi):
  for x in range(maxi(box.position.x,roundi(centro-72)),mini(box.end.x,roundi(centro+72))):
   var c=cell.get_pixel(x,y)
   if c.a>.7 and (c.r+c.g+c.b)/3.<.42:xs.append(float(x))
 if xs.is_empty():return centro
 xs.sort()
 return xs[xs.size()/2]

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
 var path="romero/"+name+".png"
 var err=img.save_png(ROOT+path)
 if err!=OK:
  push_error("No se pudo guardar "+path)
  quit(err);return
 files[name]={"file":path,"w":img.get_width(),"h":img.get_height(),"ox":roundi(ox),"oy":roundi(oy)}
 previews[name]=img

func principal(img:Image,box:Rect2i,eje:float,escala:float,nombre:String):
 var w=maxi(1,roundi(box.size.x*escala));var h=maxi(1,roundi(box.size.y*escala))
 var small=clean_resize(img.get_region(box),w,h)
 var padded=Image.create(w+2*PADDING,h+2*PADDING,false,Image.FORMAT_RGBA8)
 padded.fill(Color.TRANSPARENT);padded.blit_rect(small,Rect2i(Vector2i.ZERO,small.get_size()),Vector2i(PADDING,PADDING))
 # Anclamos al eje del cuerpo y a la suela más baja.
 registrar(nombre,padded,(eje-box.position.x)*escala+PADDING,h+PADDING)

# La hoja de acciones no está dividida en celdas iguales, y el destello de
# un disparo invade la columna vecina. Etiquetar siluetas conexas permite
# conservar el humo y las llamas propias sin recortar partes de otra pose.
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
 if principales.size()!=cantidad or principales[-1].area<6000:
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
  if elegido>=0 and mejor<65.*65.:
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

func eje_accion(celda:Dictionary,centro=false)->float:
 var img:Image=celda.img
 if centro:return img.get_width()*.5
 # Los pies definen la base al disparar y durante la recuperación. El
 # arma, sombrero, fuego y sangre externos no desplazan el cuerpo.
 var x0=img.get_width();var x1=0
 for y in range(maxi(0,celda.main.end.y-celda.box.position.y-roundi(celda.main.size.y*.105)),mini(img.get_height(),celda.main.end.y-celda.box.position.y)):
  for x in img.get_width():
   var co=img.get_pixel(x,y)
   if co.a>.55 and minf(co.r,minf(co.g,co.b))<.45:
    x0=mini(x,x0);x1=maxi(x,x1)
 return (x0+x1)*.5 if x0<=x1 else img.get_width()*.5

func action_registrar(name:String,celda:Dictionary,scale:float,centro=false,humo=false):
 var img:Image=celda.img
 if humo:
  # En los últimos dibujos, el gris claro translúcido es humo. Eliminar
  # su fondo blanco sin transformar los restos oscuros y las brasas.
  for y in img.get_height():
   for x in img.get_width():
    var c=img.get_pixel(x,y)
    var mn=minf(c.r,minf(c.g,c.b));var mx=maxf(c.r,maxf(c.g,c.b))
    if c.a>.1 and mn>.53 and mx-mn<.21:
     var opacity=clampf((1.-mn)/.75,0.,1.)*c.a
     img.set_pixel(x,y,Color(.40,.41,.42,opacity))
 var rect=Rect2i(Vector2i.ZERO,img.get_size())
 principal(img,rect,eje_accion(celda,centro),scale,name)

func acciones_originales()->bool:
 var fuente=Image.load_from_file(ProjectSettings.globalize_path(ACCIONES))
 if fuente==null or fuente.is_empty() or fuente.get_size()!=Vector2i(1536,2048):
  push_error("Se espera la hoja de acciones de 1536×2048");return false
 var filas=[]
 var cantidades=[5,5,4,6]
 for row in 4:
  var celdas=extraer_fila(fuente.get_region(Rect2i(0,row*512,1536,512)),cantidades[row])
  if celdas.size()!=cantidades[row]:return false
  filas.append(celdas)
 var alturas=[]
 for i in 3:
  for c in filas[i]:alturas.append(c.main.size.y)
 alturas.sort()
 var escala=REF/float(alturas[alturas.size()/2])
 if escala>1.:push_error("No ampliar hoja de acciones");return false
 print("ROMERO ACCIONES ORIGINALES · alturas de pie ",alturas," · escala ",escala)
 for i in 5:
  action_registrar("A%d_F"%(i+1),filas[0][i],escala)
  action_registrar("A%d_L"%(i+1),filas[1][i],escala)
  var frontal={"name":"A%d_F"%(i+1),"flip":false}
  var lado={"name":"A%d_L"%(i+1),"flip":false}
  var otro={"name":"A%d_L"%(i+1),"flip":true}
  frames["A%d"%(i+1)]={"1":frontal,"2":frontal,"3":lado,"4":lado,"5":{"name":"R%d_5"%(1+posmod(i,4)),"flip":false},"6":otro,"7":otro,"8":frontal}
 for i in 4:
  var name="P%d"%(i+1)
  action_registrar(name,filas[2][i],escala)
  # Dolor original frontal; no se finge que hay ocho dibujos de dolor.
  frames[name]={"0":{"name":name,"flip":false}}
 for i in 6:
  var name="D%d"%(i+1)
  action_registrar(name,filas[3][i],escala,i>=2,i>=4)
  frames[name]={"0":{"name":name,"flip":false}}
 return true

func rejilla():
 var cw=320;var ch=256
 var out=Image.create(cw*4,ch*8,false,Image.FORMAT_RGBA8);out.fill(Color("#161c24"))
 for angle in range(1,9):
  for frame in range(1,5):
   var nombre="R%d_%d"%[frame,angle]
   var img=previews[nombre];var data=files[nombre]
   var pos=Vector2i(roundi(float(cw*(frame-1)+cw*.5)-data.ox),ch*angle-data.oy-4)
   out.blend_rect(img,Rect2i(Vector2i.ZERO,img.get_size()),pos)
 out.save_png("/tmp/romero-propio-preview.png")
 var acciones=Image.create(cw*6,ch*4,false,Image.FORMAT_RGBA8);acciones.fill(Color("#161c24"))
 for row in 4:
  var count=[5,5,4,6][row]
  for i in count:
   var nombre="A%d_F"%(i+1) if row==0 else "A%d_L"%(i+1) if row==1 else "P%d"%(i+1) if row==2 else "D%d"%(i+1)
   var img=previews[nombre];var data=files[nombre]
   var pos=Vector2i(roundi(float(cw*i+cw*.5)-data.ox),ch*(row+1)-data.oy-4)
   acciones.blend_rect(img,Rect2i(Vector2i.ZERO,img.get_size()),pos)
 acciones.save_png("/tmp/romero-propio-acciones-preview.png")

func run():
 var source=Image.load_from_file(ProjectSettings.globalize_path(FUENTE))
 if source==null or source.is_empty() or source.get_size()!=Vector2i(1728,2304):
  push_error("Se espera la hoja original de 1728×2304");quit(1);return
 DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(ROOT+"romero"))
 var alturas:Array[int]=[]
 for angle in 8:
  for frame in 4:
   var rect=Rect2i(frame*432,angle*288,432,288)
   var cell=mask(source.get_region(rect))
   var bbox=cell.get_used_rect()
   if bbox.size.y<230 or bbox.size.x<100:
    push_error("Recorte incompleto %s %s: %s"%[angle,frame,bbox]);quit(1);return
   hojas.append(cell);boxes.append(bbox);anchors.append(common_axis(cell,bbox));alturas.append(bbox.size.y)
 var ordenadas=alturas.duplicate();ordenadas.sort()
 var escala=REF/float(ordenadas[ordenadas.size()/2])
 if escala>1.:push_error("No ampliar hoja de marcha");quit(1);return
 print("ROMERO PROPIO · alturas originales ",alturas," · escala ",escala)
 var walk:Array=[]
 for frame in range(1,5):
  var state="R%d"%frame;walk.append(state);var vistas={}
  for angle in range(1,9):
   var i=(angle-1)*4+frame-1
   var name="%s_%d"%[state,angle]
   principal(hojas[i],boxes[i],anchors[i],escala,name)
   vistas[str(angle)]={"name":name,"flip":false}
  frames[state]=vistas
 if not acciones_originales():quit(1);return
 var result={"files":files,"frames":frames,"states":{"walk":walk,"attack":["A1","A2","A3","A4","A5"],"pain":["P1","P2","P3","P4"],"death":["D1","D2","D3","D4","D5","D6"]},"ref":REF,"fuente":"fuentes/romero-marcha.jpg","fuente_acciones":"fuentes/romero-acciones.jpg","nota":"Marcha original en 32 celdas, ángulos 2 y 8 casi frontales. Ataque original frontal y 3/4, lateral izquierdo reflejado, de espaldas usa marcha. Dolor frontal y seis etapas de muerte originales, última brasas y cenizas."}
 var f=FileAccess.open(ROOT+"romero.json",FileAccess.WRITE)
 f.store_string(JSON.stringify(result))
 f.close()
 rejilla()
 print("ROMERO PROPIO · ",files.size()," PNG · 32 marcha, 10 disparo, 4 daño y 6 muerte originales")
 quit()
