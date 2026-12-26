extends CompositorEffect
# Trazado de rayos por hardware (NVIDIA RTX, Radeon RX 6000, Intel Arc y posteriores,
# con Vulkan). Sombras de todas las luces, oclusión, luz que rebota y reflejos. La ciudad
# entra una vez como un solo bulto de triángulos; los demonios, uno por uno, cada cuadro.
const RAYOS="res://noche/arcade/rayos_pc.glsl"
const FILTRO="res://noche/arcade/rayos_filtro.glsl"
const BULTOS=64
const NIVELES=["NO","SOMBRAS","SOMBRAS Y REFLEJOS","TODO"]
# Rayos de sombra, rebotes y reflejos por píxel en cada nivel.
const GASTO=[[0,0,0],[4,0,0],[4,1,1],[8,2,1]]
# Ni cielo, ni efectos, ni cuadros recortados: su bulto no es su dibujo.
const FUERA=["cielo_","efectos_","area_ritual","proyectiles_","pentagrama","atlas_sprite","infierno_","ejecucion","ritos_ciudad","decorado_infernal","sangre","dispersion","impulso","chorro_","fraile_vistas","rotulo_","naranjo_","lava_viva","detalles_pavimento","senales_","niebla","santuario_monte"]
var nivel=0
var luz=Texture2DRD.new()
var rebote=Texture2DRD.new()
var reflejo=Texture2DRD.new()
var listo:=false # ya hay algo que leer
var triangulos:=0
var ms:=0.
var rd:RenderingDevice
var cerrojo:=Mutex.new()
var mudanza:Dictionary={} # ciudad nueva, pendiente de subir
var cuadro:PackedFloat32Array # luces y parámetros del cuadro
var bultos:Array=[]
# De aquí abajo, sólo el hilo de la gráfica.
var roto:=false
var recursos:Dictionary={}
var caras:Dictionary={} # texturas de trabajo, según el tamaño
var viejas:Array=[]
var vp_antes:=Projection()
var cuenta:=0
var medio:RID
var instancias:Array[RDAccelerationStructureInstance]=[]

static func sirve()->bool:
 var d=RenderingServer.get_rendering_device()
 return d!=null and RenderingServer.get_current_rendering_method()=="forward_plus" and d.has_feature(RenderingDevice.SUPPORTS_RAYTRACING_PIPELINE)

func _init():
 effect_callback_type=EFFECT_CALLBACK_TYPE_POST_SKY
 access_resolved_depth=true;access_resolved_color=true;enabled=false

# --- Hilo del juego ---------------------------------------------------------------
static func entra(m:Material)->bool:
 if m is ShaderMaterial and m.shader:
  var f:String=m.shader.resource_path.get_file()
  if FUERA.any(func(x):return f.begins_with(x)):return false
  var c:String=m.shader.code
  return not c.contains("ALPHA_SCISSOR") and not c.contains("blend_add") and not c.contains("INSTANCE_CUSTOM")
 return m is BaseMaterial3D and m.transparency==BaseMaterial3D.TRANSPARENCY_DISABLED and m.billboard_mode==BaseMaterial3D.BILLBOARD_DISABLED

static func media(i:Image)->Color:
 if i==null or i.is_empty():return Color(.4,.36,.32)
 if i.has_mipmaps() and i.is_compressed():
  # El último peldaño que aún llena un bloque: sin abrir la lámina entera.
  var k=0
  while (i.get_width()>>(k+1))>=4 and (i.get_height()>>(k+1))>=4:k+=1
  var de=i.get_mipmap_offset(k);var w=maxi(4,i.get_width()>>k);var h=maxi(4,i.get_height()>>k)
  var hasta=i.get_mipmap_offset(k+1) if k+1<=i.get_mipmap_count() else i.get_data_size()
  i=Image.create_from_data(w,h,false,i.get_format(),i.get_data().slice(de,hasta))
 else:i=i.duplicate()
 if i.is_compressed() and i.decompress()!=OK:return Color(.4,.36,.32)
 i.clear_mipmaps();i.convert(Image.FORMAT_RGBA8);i.resize(8,8,Image.INTERPOLATE_BILINEAR)
 var s=Color(0,0,0,0)
 for y in 8:
  for x in 8:var c=i.get_pixel(x,y).srgb_to_linear();s+=Color(c.r*c.a,c.g*c.a,c.b*c.a,c.a)
 return Color(s.r/s.a,s.g/s.a,s.b/s.a) if s.a>.1 else Color(.2,.18,.16)

# Color medio de la primera lámina de color del material. alpha: brilla sola.
static func color_de(m:Material,memoria:Dictionary)->Color:
 if m is BaseMaterial3D:
  var b:Color=m.albedo_color.srgb_to_linear()
  if m.albedo_texture:
   if not memoria.has(m.albedo_texture):memoria[m.albedo_texture]=media(m.albedo_texture.get_image())
   b*=memoria[m.albedo_texture]
  return Color(b.r,b.g,b.b,0.)
 var f:String=m.shader.resource_path.get_file()
 if f.begins_with("mar_lava"):return Color(1.,.27,.045,1.)
 var re=RegEx.create_from_string("uniform\\s+sampler2D(?:Array)?\\s+(\\w+)\\s*:\\s*source_color")
 for hallado in re.search_all(m.shader.code):
  var t=m.get_shader_parameter(hallado.get_string(1))
  if t==null:continue
  if not memoria.has(t):
   if t is Texture2DArray:
    var s=Color(0,0,0,0);var n=mini(t.get_layers(),6)
    for i in n:s+=media(t.get_layer_data(i))
    memoria[t]=s/n
   elif t is Texture2D:memoria[t]=media(t.get_image())
   else:continue
  var c:Color=memoria[t];return Color(c.r,c.g,c.b,0.)
 return Color(.30,.27,.24,0.)

# Junta todo lo que se ve de la ciudad. Tarda menos de un segundo y va con la carga.
func recoger(raiz:Node):
 var puntos=PackedVector3Array();var cual=PackedInt32Array();var colores=PackedFloat32Array();var indice={};var memoria={}
 for n in raiz.find_children("*","GeometryInstance3D",true,false):
  if not n.is_visible_in_tree():continue
  var malla:Mesh=n.mesh if n is MeshInstance3D else (n.multimesh.mesh if n is MultiMeshInstance3D and n.multimesh else null)
  if malla==null:continue
  var sitios:Array=[n.global_transform]
  if n is MultiMeshInstance3D:
   var k:int=n.multimesh.visible_instance_count if n.multimesh.visible_instance_count>=0 else n.multimesh.instance_count
   if k==0 or k>4096:continue
   sitios=range(k).map(func(i):return n.global_transform*n.multimesh.get_instance_transform(i))
  for s in malla.get_surface_count():
   var m:Material=n.material_override if n.material_override else null
   if m==null and n is MeshInstance3D:m=n.get_surface_override_material(s)
   if m==null:m=malla.surface_get_material(s)
   if m==null or not entra(m):continue
   var f:PackedVector3Array=superficie(malla,s)
   if f.is_empty():continue
   if not indice.has(m):
    indice[m]=indice.size();var c=color_de(m,memoria);colores.append_array([c.r,c.g,c.b,c.a])
   var lote=PackedInt32Array();lote.resize(f.size()/3);lote.fill(indice[m])
   for t in sitios:puntos.append_array(t*f);cual.append_array(lote)
 triangulos=cual.size()
 cerrojo.lock();mudanza={"puntos":puntos,"cual":cual,"colores":colores};cerrojo.unlock()

static func superficie(malla:Mesh,s:int)->PackedVector3Array:
 if malla.get_surface_count()==1:return malla.get_faces()
 if malla is ArrayMesh and malla.surface_get_primitive_type(s)!=Mesh.PRIMITIVE_TRIANGLES:return PackedVector3Array()
 var a=malla.surface_get_arrays(s);var v:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
 if a[Mesh.ARRAY_INDEX]==null or a[Mesh.ARRAY_INDEX].is_empty():return v
 var uno=ArrayMesh.new();var b=[];b.resize(Mesh.ARRAY_MAX);b[Mesh.ARRAY_VERTEX]=v;b[Mesh.ARRAY_INDEX]=a[Mesh.ARRAY_INDEX]
 uno.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,b);return uno.get_faces()

# Una vez por cuadro, con las mismas luces que usa el resto.
func mandar(l,g,mojado:float,ambiente:float,cielo:Color):
 var c=PackedFloat32Array();c.resize(16+32*12);var i=0
 var gasto=GASTO[nivel]
 for x in [l.n,gasto[0],gasto[1],gasto[2],fmod(l.reloj,4096.),mojado,ambiente,0.,cielo.r,cielo.g,cielo.b,0.]:c[i]=x;i+=1
 for k in 32:
  var j=16+k*4
  c[j]=l.luz[k].x;c[j+1]=l.luz[k].y;c[j+2]=l.luz[k].z;c[j+3]=l.luz[k].w
  c[128+j]=l.tono[k].x;c[129+j]=l.tono[k].y;c[130+j]=l.tono[k].z;c[256+j]=l.foco[k].x
 var b=[]
 for e in g.sim.enemies:
  if b.size()>=BULTOS-1:break
  if e.life<=0 or e.p.distance_squared_to(g.camera.global_position)>1600.:continue
  var h:float=e.get("brutal_altura",1.9);b.append(Transform3D(Basis.from_scale(Vector3(.26+h*.05,h*.5,.26+h*.05)),e.p+Vector3.UP*h*.5))
 cerrojo.lock();cuadro=c;bultos=b;cerrojo.unlock()

func estrenar(a:RID,b:RID,c:RID):
 luz.texture_rd_rid=a;rebote.texture_rd_rid=b;reflejo.texture_rd_rid=c;listo=true
func soltar_vistas():
 luz.texture_rd_rid=RID();rebote.texture_rd_rid=RID();reflejo.texture_rd_rid=RID();listo=false

# --- Hilo de la gráfica -----------------------------------------------------------
static func sombreador(ruta:String,d:RenderingDevice)->RID:
 var f:RDShaderFile=load(ruta);var s=f.get_spirv();return d.shader_create_from_spirv(s)
func arrancar()->bool:
 rd=RenderingServer.get_rendering_device()
 if rd==null or not rd.has_feature(RenderingDevice.SUPPORTS_RAYTRACING_PIPELINE):return false
 var sh=sombreador(RAYOS,rd);var fi=sombreador(FILTRO,rd)
 if not sh.is_valid() or not fi.is_valid():return false
 var et=RDPipelineShader.new();et.shader=sh;var gr=RDHitGroup.new();gr.closest_hit_shader=et
 recursos.sh=sh;recursos.fi=fi
 recursos.tubo=rd.raytracing_pipeline_create([et],[et],[gr],1)
 recursos.sbt=rd.hit_sbt_create(recursos.tubo,8);recursos.gama=rd.hit_sbt_range_alloc(recursos.sbt,1)
 if rd.hit_sbt_range_update(recursos.sbt,recursos.gama,0,PackedInt32Array([0]))!=OK:return false
 recursos.limpia=rd.compute_pipeline_create(fi)
 var e=RDSamplerState.new();e.min_filter=RenderingDevice.SAMPLER_FILTER_NEAREST;e.mag_filter=RenderingDevice.SAMPLER_FILTER_NEAREST;recursos.punto=rd.sampler_create(e)
 e=RDSamplerState.new();e.min_filter=RenderingDevice.SAMPLER_FILTER_LINEAR;e.mag_filter=RenderingDevice.SAMPLER_FILTER_LINEAR;recursos.lineal=rd.sampler_create(e)
 recursos.ubo=rd.uniform_buffer_create(4*(64+16+32*12))
 var bola=SphereMesh.new();bola.radius=1.;bola.height=2.;bola.radial_segments=10;bola.rings=5
 recursos.bola=bulto(bola.get_faces())
 return recursos.tubo.is_valid() and recursos.limpia.is_valid() and not recursos.bola.is_empty()

func bulto(puntos:PackedVector3Array)->Dictionary:
 var b=puntos.to_byte_array()
 var modo=RenderingDevice.BUFFER_CREATION_DEVICE_ADDRESS_BIT|RenderingDevice.BUFFER_CREATION_ACCELERATION_STRUCTURE_BUILD_INPUT_READ_ONLY_BIT|RenderingDevice.BUFFER_CREATION_AS_STORAGE_BIT
 var vb=rd.vertex_buffer_create(b.size(),b,modo)
 var geo=RDAccelerationStructureGeometry.new();geo.flags=RenderingDevice.ACCELERATION_STRUCTURE_GEOMETRY_OPAQUE_BIT
 geo.vertex_buffer=vb;geo.vertex_stride=12;geo.vertex_count=puntos.size();geo.vertex_format=RenderingDevice.DATA_FORMAT_R32G32B32_SFLOAT
 var bl=rd.blas_create([geo],RenderingDevice.ACCELERATION_STRUCTURE_PREFER_FAST_TRACE_BIT)
 if not bl.is_valid() or rd.blas_build(bl)!=OK:return {}
 return {"vb":vb,"bl":bl}
func ejemplar(bl:RID,t:Transform3D,id:int)->RDAccelerationStructureInstance:
 var r=RDAccelerationStructureInstance.new();r.blas=bl;r.transform=t;r.id=id;r.hit_sbt_range=recursos.gama
 r.mask=1 if id==0 else 2
 # Un muro tapa por los dos lados; de un demonio sólo cuenta la cara de fuera, para que
 # su propio bulto no se haga sombra.
 if id==0:r.flags=RenderingDevice.ACCELERATION_STRUCTURE_INSTANCE_TRIANGLE_FACING_CULL_DISABLE_BIT
 return r

func tirar(lista:Array):
 for r in lista:
  if r is RID and r.is_valid():rd.free_rid(r)
func subir(m:Dictionary):
 if recursos.has("ciudad"):tirar([recursos.tlas,recursos.ciudad.bl,recursos.ciudad.vb,recursos.cual,recursos.colores]);recursos.erase("ciudad")
 if m.puntos.is_empty():return
 var c=bulto(m.puntos)
 if c.is_empty():roto=true;return
 recursos.ciudad=c
 var b:PackedByteArray=m.cual.to_byte_array();recursos.cual=rd.storage_buffer_create(b.size(),b)
 b=m.colores.to_byte_array();recursos.colores=rd.storage_buffer_create(b.size(),b)
 recursos.tlas=rd.tlas_create(BULTOS,0)
 instancias=[ejemplar(c.bl,Transform3D.IDENTITY,0)]
 for i in BULTOS-1:instancias.append(ejemplar(recursos.bola.bl,Transform3D.IDENTITY,1))
 cuenta=0

func lienzos(t:Vector2i):
 if not caras.is_empty():viejas.append([4,[caras.a,caras.b,caras.c,caras.la,caras.ra,caras.lh,caras.rh]])
 caras={"t":t}
 for k in ["a","b","c","la","ra","lh","rh"]:
  var f=RDTextureFormat.new();f.width=t.x;f.height=t.y;f.format=RenderingDevice.DATA_FORMAT_R16G16B16A16_SFLOAT
  f.usage_bits=RenderingDevice.TEXTURE_USAGE_STORAGE_BIT|RenderingDevice.TEXTURE_USAGE_SAMPLING_BIT|RenderingDevice.TEXTURE_USAGE_CAN_COPY_FROM_BIT|RenderingDevice.TEXTURE_USAGE_CAN_COPY_TO_BIT
  caras[k]=rd.texture_create(f,RDTextureView.new());rd.texture_clear(caras[k],Color(0,0,0,0),0,1,0,1)
 cuenta=0
 estrenar.call_deferred(caras.la,caras.ra,caras.c)

func u(tipo:int,donde:int,ids:Array)->RDUniform:
 var r=RDUniform.new();r.uniform_type=tipo;r.binding=donde
 for x in ids:r.add_id(x)
 return r
static func plana(p:Projection)->Array:
 var r=[]
 for k in 4:r.append_array([p[k].x,p[k].y,p[k].z,p[k].w])
 return r

func _render_callback(_tipo:int,datos:RenderData):
 if roto:return
 if recursos.is_empty() and not arrancar():roto=true;printerr("ARCADE RAYOS · esta gráfica no ha podido");return
 cerrojo.lock()
 var m=mudanza;mudanza={};var c=cuadro;var bs=bultos
 cerrojo.unlock()
 if not m.is_empty():subir(m)
 for i in range(viejas.size()-1,-1,-1):
  viejas[i][0]-=1
  if viejas[i][0]<=0:tirar(viejas[i][1]);viejas.remove_at(i)
 if roto or c.is_empty() or not recursos.has("ciudad"):return
 var bu:RenderSceneBuffersRD=datos.get_render_scene_buffers();var es=datos.get_render_scene_data()
 var t:Vector2i=bu.get_internal_size()
 if t.x<8 or t.y<8:return
 if caras.is_empty() or caras.t!=t:lienzos(t)
 leer_tiempo()
 for i in bs.size():instancias[i+1].transform=bs[i]
 if rd.tlas_build(recursos.tlas,instancias.slice(0,bs.size()+1))!=OK:roto=true;return
 var cam:Transform3D=es.get_cam_transform();var pr:Projection=Projection.create_depth_correction(true)*es.get_cam_projection()
 var vp=pr*Projection(cam.affine_inverse())
 var f=PackedFloat32Array();f.append_array(plana(pr.inverse()));f.append_array(plana(Projection(cam)));f.append_array(plana(vp));f.append_array(plana(vp_antes if cuenta>0 else vp))
 f.append_array([cam.origin.x,cam.origin.y,cam.origin.z,c[4]]);f.append_array([0.,0.,0.,0.]);f.append_array([t.x,t.y,float(cuenta%4096),c[5]]);f.append_array([c[8],c[9],c[10],c[6]]);f.append_array(c.slice(16))
 var by=f.to_byte_array();var aqui=4*(64+4)
 for k in 4:by.encode_s32(aqui+k*4,int(c[k]))
 rd.buffer_update(recursos.ubo,0,by.size(),by)
 var hondo:RID=bu.get_depth_texture();var color:RID=bu.get_color_texture()
 var R=RenderingDevice
 var j1=UniformSetCacheRD.get_cache(recursos.sh,0,[u(R.UNIFORM_TYPE_ACCELERATION_STRUCTURE,0,[recursos.tlas]),u(R.UNIFORM_TYPE_SAMPLER_WITH_TEXTURE,1,[recursos.punto,hondo]),u(R.UNIFORM_TYPE_SAMPLER_WITH_TEXTURE,2,[recursos.lineal,color]),
  u(R.UNIFORM_TYPE_IMAGE,3,[caras.a]),u(R.UNIFORM_TYPE_IMAGE,4,[caras.b]),u(R.UNIFORM_TYPE_IMAGE,5,[caras.c]),u(R.UNIFORM_TYPE_UNIFORM_BUFFER,6,[recursos.ubo]),
  u(R.UNIFORM_TYPE_STORAGE_BUFFER,7,[recursos.ciudad.vb]),u(R.UNIFORM_TYPE_STORAGE_BUFFER,8,[recursos.cual]),u(R.UNIFORM_TYPE_STORAGE_BUFFER,9,[recursos.colores])])
 rd.capture_timestamp("rayos_de")
 var l=rd.raytracing_list_begin()
 rd.raytracing_list_bind_raytracing_pipeline(l,recursos.tubo);rd.raytracing_list_bind_uniform_set(l,j1,0)
 rd.raytracing_list_trace_rays(l,0,recursos.sbt,t.x,t.y,1);rd.raytracing_list_end()
 var j2=UniformSetCacheRD.get_cache(recursos.fi,0,[u(R.UNIFORM_TYPE_SAMPLER_WITH_TEXTURE,1,[recursos.punto,hondo]),u(R.UNIFORM_TYPE_SAMPLER_WITH_TEXTURE,2,[recursos.punto,caras.a]),u(R.UNIFORM_TYPE_SAMPLER_WITH_TEXTURE,3,[recursos.punto,caras.b]),
  u(R.UNIFORM_TYPE_SAMPLER_WITH_TEXTURE,4,[recursos.lineal,caras.lh]),u(R.UNIFORM_TYPE_SAMPLER_WITH_TEXTURE,5,[recursos.lineal,caras.rh]),u(R.UNIFORM_TYPE_UNIFORM_BUFFER,6,[recursos.ubo]),u(R.UNIFORM_TYPE_IMAGE,7,[caras.la]),u(R.UNIFORM_TYPE_IMAGE,8,[caras.ra])])
 l=rd.compute_list_begin();rd.compute_list_bind_compute_pipeline(l,recursos.limpia);rd.compute_list_bind_uniform_set(l,j2,0)
 rd.compute_list_dispatch(l,(t.x+7)/8,(t.y+7)/8,1);rd.compute_list_end()
 var tam=Vector3(t.x,t.y,1)
 rd.texture_copy(caras.la,caras.lh,Vector3.ZERO,Vector3.ZERO,tam,0,0,0,0);rd.texture_copy(caras.ra,caras.rh,Vector3.ZERO,Vector3.ZERO,tam,0,0,0,0)
 rd.capture_timestamp("rayos_a")
 vp_antes=vp;cuenta+=1

func leer_tiempo():
 var de=-1;var a=-1
 for i in rd.get_captured_timestamps_count():
  var n=rd.get_captured_timestamp_name(i)
  if n=="rayos_de":de=i
  elif n=="rayos_a":a=i
 if de>=0 and a>de:ms=float(rd.get_captured_timestamp_gpu_time(a)-rd.get_captured_timestamp_gpu_time(de))/1e6

# Al soltarlo, en el hilo de la gráfica y sin tocar este objeto, que ya no está.
func _notification(que):
 if que!=NOTIFICATION_PREDELETE or rd==null or recursos.is_empty():return
 var l=[]
 for v in viejas:l.append_array(v[1])
 if not caras.is_empty():l.append_array([caras.a,caras.b,caras.c,caras.la,caras.ra,caras.lh,caras.rh])
 if recursos.has("ciudad"):l.append_array([recursos.tlas,recursos.ciudad.bl,recursos.ciudad.vb,recursos.cual,recursos.colores])
 if recursos.has("bola") and not recursos.bola.is_empty():l.append_array([recursos.bola.bl,recursos.bola.vb])
 for k in ["ubo","punto","lineal","limpia","tubo","fi","sh"]:
  if recursos.has(k):l.append(recursos[k])
 var d=rd;luz.texture_rd_rid=RID();rebote.texture_rd_rid=RID();reflejo.texture_rd_rid=RID()
 RenderingServer.call_on_render_thread(func():
  for r in l:
   if r is RID and r.is_valid():d.free_rid(r))
