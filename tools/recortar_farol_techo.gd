extends SceneTree
# Extrae solo la linterna del modelo GLB original, conservando UV y normales.
func _initialize():run.call_deferred()
func run():
 var escena=preload("res://noche/objetos/ollerias/FarolaOllerias.glb").instantiate()
 var original:Mesh=escena.get_node("Mesh").mesh
 var arrays=original.surface_get_arrays(0)
 var verts:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
 var normals:PackedVector3Array=arrays[Mesh.ARRAY_NORMAL]
 var uv:PackedVector2Array=arrays[Mesh.ARRAY_TEX_UV]
 var indices:PackedInt32Array=arrays[Mesh.ARRAY_INDEX]
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var cantidad=0
 var total=indices.size() if not indices.is_empty() else verts.size()
 for i in range(0,total,3):
  var ids=[indices[i],indices[i+1],indices[i+2]] if not indices.is_empty() else [i,i+1,i+2]
  if ids.any(func(j):return verts[j].y<.535):continue
  for j in ids:
   st.set_normal(normals[j])
   st.set_uv(uv[j])
   st.add_vertex(verts[j])
  cantidad+=1
 st.index()
 st.generate_tangents()
 var mesh=st.commit()
 var err=ResourceSaver.save(mesh,"res://noche/objetos/ollerias/CabezaFarolTecho.res")
 print("FAROL TECHO: ",cantidad," de ",total/3," tris · AABB ",mesh.get_aabb()," · resultado ",err)
 escena.free()
 quit(err)
