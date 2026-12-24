extends SceneTree
# Datos geométricos de recursos del propio proyecto para rasterizar 8 vistas.
const FUENTES={
 "CaballoCastano":"res://noche/atrezzo/Restos/CaballoCastanoArtista.res",
 "CaballoTordo":"res://noche/atrezzo/Restos/CaballoTordoArtista.res",
 "BancoForja":"res://noche/objetos/BancoForjaDetallado.res",
}
func _initialize():
 for alias in FUENTES:
  var mesh=load(FUENTES[alias]) as ArrayMesh
  var records=[]
  for i in mesh.get_surface_count():
   var a=mesh.surface_get_arrays(i)
   var m={}
   m.p=[];for p in a[Mesh.ARRAY_VERTEX]:m.p.append([p.x,p.y,p.z])
   m.n=[];if a[Mesh.ARRAY_NORMAL]!=null:
    for n in a[Mesh.ARRAY_NORMAL]:m.n.append([n.x,n.y,n.z])
   m.uv=[];if a[Mesh.ARRAY_TEX_UV]!=null:
    for u in a[Mesh.ARRAY_TEX_UV]:m.uv.append([u.x,u.y])
   m.uv2=[];if a[Mesh.ARRAY_TEX_UV2]!=null:
    for u in a[Mesh.ARRAY_TEX_UV2]:m.uv2.append([u.x,u.y])
   m.col=[];if a[Mesh.ARRAY_COLOR]!=null:
    for c in a[Mesh.ARRAY_COLOR]:m.col.append([c.r,c.g,c.b])
   m.idx=Array(a[Mesh.ARRAY_INDEX]) if a[Mesh.ARRAY_INDEX]!=null else []
   records.append(m)
  print(alias," AABB ",mesh.get_aabb()," tris=",mesh.surface_get_array_index_len(0)/3)
  var f=FileAccess.open("user://"+alias+"_mesh.json",FileAccess.WRITE)
  f.store_string(JSON.stringify(records));f.close()
 print("Directorio: ",OS.get_user_data_dir())
 quit()
