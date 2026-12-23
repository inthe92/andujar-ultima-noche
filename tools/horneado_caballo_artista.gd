extends SceneTree
func _initialize():run.call_deferred()
func run():
 if OS.get_cmdline_user_args().size()!=2:
  push_error("Uso: -- <scene.gltf> <salida.res>");quit(2);return
 var d=GLTFDocument.new()
 var s=GLTFState.new()
 if d.append_from_file(OS.get_cmdline_user_args()[0],s)!=OK:quit(1);return
 var n=d.generate_scene(s);root.add_child(n)
 await process_frame
 var m=n.find_children("*","MeshInstance3D",true,false)[0]
 var a=n.find_children("*","AnimationPlayer",true,false)[0]
 var sk=n.find_children("*","Skeleton3D",true,false)[0]
 print("MESH ", m.global_transform, " base ",m.mesh.get_aabb()," anim ",a.get_animation_list())
 # Fotograma de caída del propio artista, sin animación activa en el mapa.
 a.play(a.get_animation_list()[0]);a.seek(40.5,true);a.pause();sk.force_update_all_bone_transforms()
 await process_frame
 print("SKIN ",m.skin," PATH ",m.skeleton," SK ",sk.get_path()," node ",m.get_path())
 var mesh=m.mesh
 var raw=mesh.surface_get_arrays(0)
 var vs:PackedVector3Array=raw[Mesh.ARRAY_VERTEX]
 var ns:PackedVector3Array=raw[Mesh.ARRAY_NORMAL]
 var joints=raw[Mesh.ARRAY_BONES]
 var weights=raw[Mesh.ARRAY_WEIGHTS]
 var skin:Skin=m.skin
 print("bind ",skin.get_bind_count()," bones ",sk.get_bone_count())
 var mats:Array[Transform3D]=[]
 for j in skin.get_bind_count():
  var bone=skin.get_bind_bone(j)
  if bone<0:bone=sk.find_bone(skin.get_bind_name(j))
  mats.append(sk.get_bone_global_pose(bone)*skin.get_bind_pose(j))
 var influence:int=joints.size()/vs.size()
 for i in vs.size():
  var pos=Vector3.ZERO
  var norm=Vector3.ZERO
  for k in influence:
   var idx=i*influence+k
   if weights[idx]<=0.:continue
   var tf=mats[joints[idx]]
   pos+=(tf*vs[i])*weights[idx]
   norm+=(tf.basis*ns[i])*weights[idx]
  vs[i]=pos;ns[i]=norm.normalized()
 raw[Mesh.ARRAY_VERTEX]=vs;raw[Mesh.ARRAY_NORMAL]=ns
 raw[Mesh.ARRAY_BONES]=null;raw[Mesh.ARRAY_WEIGHTS]=null
 mesh=ArrayMesh.new();mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,raw)
 print("BAKED ",mesh.get_aabb()," ",mesh.get_faces().size()/3)
 var arr=mesh.surface_get_arrays(0)
 print("ARRAY ",arr[Mesh.ARRAY_VERTEX].size(), " color ",arr[Mesh.ARRAY_COLOR]," uv ",arr[Mesh.ARRAY_TEX_UV].size())
 var vertices:PackedVector3Array=arr[Mesh.ARRAY_VERTEX]
 var normals:PackedVector3Array=arr[Mesh.ARRAY_NORMAL]
 # source horse points toward +Z; rotate to face -X.
 var tr=Transform3D(Basis(Vector3.UP,-PI/2.),Vector3.ZERO)*m.global_transform
 var box=AABB(tr*vertices[0],Vector3.ZERO)
 for v in vertices:box=box.expand(tr*v)
 print("rotated ",box)
 var center=Vector3(box.get_center().x,box.position.y,box.get_center().z)
 var ratio=2.92/box.size.x
 for i in vertices.size():
  vertices[i]=(tr*vertices[i]-center)*ratio+Vector3.UP*.009
  normals[i]=(tr.basis*normals[i]).normalized()
 arr[Mesh.ARRAY_VERTEX]=vertices;arr[Mesh.ARRAY_NORMAL]=normals
 arr[Mesh.ARRAY_BONES]=null;arr[Mesh.ARRAY_WEIGHTS]=null;arr[Mesh.ARRAY_TANGENT]=null
 var flags=PackedVector2Array();flags.resize(vertices.size());flags.fill(Vector2(4.,0.));arr[Mesh.ARRAY_TEX_UV2]=flags
 var colors=PackedColorArray();colors.resize(vertices.size());colors.fill(Color.WHITE);arr[Mesh.ARRAY_COLOR]=colors
 var out=ArrayMesh.new();out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
 print(out.get_aabb())
 print(ResourceSaver.save(out,OS.get_cmdline_user_args()[1]))
 n.queue_free()
 quit()
