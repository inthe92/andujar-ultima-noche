@tool
extends MultiMeshInstance3D
# A single draw for all floor litter. Cell data is never expanded into nodes.
const TILES=[
 [56,377,190,225,.084],[645,367,272,234,.14],[334,168,276,105,.28],
 [691,60,181,235,.107],[977,118,227,174,.142],[311,359,301,229,.44]]
@export_storage var datos:Dictionary
@export_range(0,100,1) var densidad:int=15:
 set(value):
  densidad=value
  if is_node_ready():prepare()
var cells={}
var last=Vector2.INF
var total=0

func _validate_property(property):
 # Only store the compact positions, never the temporary graphics buffer.
 if property.name=="multimesh":property.usage=PROPERTY_USAGE_NONE

func _ready():
 prepare()
 set_process(not Engine.is_editor_hint())

func prepare():
 cells.clear()
 total=0
 for key in datos:
  var items:PackedFloat32Array=datos[key]
  total+=items.size()/6
  var count=roundi(items.size()/6.*densidad*.01)
  if count==0:continue
  var data=PackedFloat32Array()
  data.resize(count*16)
  for i in count:
   var j=i*6
   var t=TILES[int(items[j])]
   var w=t[4]
   var h=w*t[3]/t[2]
   var a=items[j+4]
   var b=items[j+5]
   var k=i*16
   data[k]=a*w
   data[k+2]=b*h
   data[k+3]=items[j+1]
   data[k+5]=h
   data[k+7]=items[j+2]+(.058 if items[j]==5 else .035)
   data[k+8]=-b*w
   data[k+10]=a*h
   data[k+11]=items[j+3]
   for c in 4:data[k+12+c]=t[c]
  cells[key]=data
 var batch=MultiMesh.new()
 batch.transform_format=MultiMesh.TRANSFORM_3D
 batch.use_custom_data=true
 batch.mesh=QuadMesh.new()
 multimesh=batch
 last=Vector2.INF
 if Engine.is_editor_hint():upload(Vector2.ZERO,true)
 else:_process(0.)

func _process(_delta):
 var cam=get_viewport().get_camera_3d()
 if not cam:return
 var pos=to_local(cam.global_position)
 var center=(Vector2(pos.x,pos.z)/4.).floor()*4.+Vector2(2,2)
 if center!=last:upload(center,false)

func upload(center,all_cells):
 last=center
 var data=PackedFloat32Array()
 # 14 m visible + both half-cell diagonals, refreshed only on cell changes.
 for key in cells:
  if all_cells or key.distance_squared_to(center)<=400.:data.append_array(cells[key])
 var count=data.size()/16
 if count>multimesh.instance_count:multimesh.instance_count=count
 multimesh.visible_instance_count=count
 if count:
  data.resize(multimesh.instance_count*16)
  multimesh.buffer=data
