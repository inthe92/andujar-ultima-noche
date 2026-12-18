"""Convierte solo residuos sueltos del Centro. Conserva los objetos de mesas."""
from pathlib import Path
import math, re, random, sys
from collections import defaultdict
root=Path(__file__).resolve().parents[1]
src=Path(sys.argv[1]).read_text()
names=['LataChafada','Servilleta','TercioVerdeCaido','VasoCerveza','VasoTirado','Periodico']
types={ident:names.index(name) for name,ident in re.findall(r'path="res://noche/atrezzo/\w+/(\w+)\.tscn" id="(.*?)"',src) if name in names}
cells=defaultdict(list)
def pack(m):
    if m[1] not in types:return m[0]
    t=list(map(float,m[2].split(', ')))
    a,b=t[0],t[2]
    x,y,z=t[-3:]
    if y>.12 or max(abs(v) for v in [t[1],t[3],t[4]-1,t[5],t[6]+b,t[7],t[8]-a])>1e-4:return m[0]
    u,v=4*math.floor(x/4)+2,4*math.floor(z/4)+2
    cells[u,v].append((types[m[1]],x,y,z,a,b))
    return ''
scene=re.sub(r'^\[node name="[^"]+" parent="\." unique_id=\d+ instance=ExtResource\("([^"]+)"\)\]\ntransform = Transform3D\(([^\n]+)\)\n(?:\n|\Z)',pack,src,flags=re.M)
assert cells and 'id="LotesCalle"' not in scene
lines=['''[gd_scene format=3]

[ext_resource type="Script" path="res://noche/residuos.gd" id="1"]
[ext_resource type="Shader" path="res://noche/residuos.gdshader" id="2"]
[ext_resource type="Texture2D" path="res://noche/atrezzo/atlas/verbena.png" id="3"]

[sub_resource type="ShaderMaterial" id="mat"]
shader = ExtResource("2")
shader_parameter/atlas = ExtResource("3")

[node name="Residuos" type="MultiMeshInstance3D"]
cast_shadow = 0
material_override = SubResource("mat")
script = ExtResource("1")
datos = {''']
rng=random.Random(36)
for (x,z),items in sorted(cells.items()):
    rng.shuffle(items)
    buffer=', '.join(format(n,'.9g') for row in items for n in row)
    lines.append(f'Vector2({x}, {z}): PackedFloat32Array({buffer}),')
lines.append('}')
scene=scene.replace('[node name="UltimaNoche"', '[ext_resource type="PackedScene" path="res://noche/residuos.tscn" id="LotesCalle"]\n\n[node name="UltimaNoche"',1)
scene=scene.rstrip()+'\n\n[node name="Residuos" parent="." instance=ExtResource("LotesCalle")]\n'
assert scene.count('LotesCalle')==2
path=root/'noche/centro.tscn'
assert path.read_text() in (src,scene), 'El mapa ha cambiado. Guarda otra copia antes de convertir.'
(root/'noche/residuos.tscn').write_text('\n\n'.join(lines)+'\n')
if path.read_text()!=scene:path.write_text(scene)
print(sum(map(len,cells.values())),len(cells),scene.count('[node '))
