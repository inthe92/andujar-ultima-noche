"""Genera escenas reutilizables, catálogo de Godot y muestrario web. Nunca escribe mapas."""
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED
import json
if __package__:
    from .vehiculos import MODELS
else:
    from vehiculos import MODELS
import shutil

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "noche/atrezzo"
WEB = ROOT / "sitio/dist/objetos"
# Nombre, familia, modo, ancho real en metros, límites inclusivos del sprite en el atlas.
# F fijo, M anclaje mural, B billboard vertical, S suelo.
DATA = """
CocheRojo Vehiculos F 3.75 18 33 476 222
CochePolicia Vehiculos F 4.45 524 17 1007 222
Furgoneta Vehiculos F 4.4 1061 8 1518 222
VallaJardin Calle F 1.96 42 275 469 472
VallaPolicia Calle F 2.15 556 275 979 480
VallaObras Calle F 2.0 1078 251 1488 480
BarracaChurros Feria F 5.2 32 512 477 762
BarracaDardos Feria F 5.25 551 514 983 762
BarracaDulces Feria F 5.1 1054 515 1504 766
FarolMural Calle M 0.9 116 771 352 1006
Contenedor Calle F 1.69 601 780 928 1017
MontonBasura Residuos B 1.37 1053 782 1502 1013
Ambulancia112 Vehiculos F 5.4 22 16 476 251
AmbulanciaSiniestrada Vehiculos F 5.28 530 28 1008 242
MotoCaida Vehiculos B 1.72 1114 35 1454 250
CadaverRomero Restos B 1.84 14 304 495 495
CadaverRomera Restos B 1.73 523 305 1005 494
CadaverPolicia Restos B 1.86 1036 306 1520 493
CaballoCastano Restos B 2.83 15 544 496 747
CaballoTordo Restos B 2.75 527 548 1008 745
BalaPaja Feria B 1.06 1090 537 1462 748
CharcoSangre Suelo S 1.49 34 818 464 1003
RastroSangre Suelo S 2.25 515 816 992 990
PajaSuelta Suelo S 1.52 1043 826 1499 978
TercioAmbar Terraza B 0.085 112 10 204 304
TercioVerdeCaido Residuos B 0.28 334 168 609 272
VasoCerveza Terraza B 0.107 691 60 871 294
VasoTirado Residuos B 0.142 977 118 1203 291
LataChafada Residuos B 0.084 56 377 245 601
Periodico Suelo S 0.44 311 359 611 587
Servilleta Residuos B 0.14 645 367 916 600
BolsaBasura Residuos B 0.56 964 327 1233 611
Cono Calle B 0.44 48 642 266 917
CajaTercios Terraza B 0.46 334 662 607 910
SillaTerraza Terraza B 0.67 657 631 900 931
MesaTerraza Terraza B 0.79 963 644 1231 922
MacetaGeranios Calle B 0.71 27 946 291 1244
Papelera Calle B 0.64 378 946 558 1244
Bolardo Calle B 0.29 721 946 841 1244
Hidrante Calle B 0.56 993 946 1196 1244
"""
ATLASES = ['calle', 'siniestro', 'verbena']


def footprint(name):
    if name in MODELS:
        return MODELS[name][1]
    if name.startswith('Valla'):
        return .14
    if name.startswith('Barraca'):
        return .48
    return 0


def mask(name):
    if name in ('CharcoSangre', 'RastroSangre'):
        return 1
    return 2 if name in ('PajaSuelta', 'BalaPaja') else 0


def scenes_data(write=False):
    items = []
    for i, line in enumerate(DATA.strip().splitlines()):
        name, folder, mode, width, *bounds = line.split()
        x, y, right, bottom = map(int, bounds)
        w, h = right-x+1, bottom-y+1
        width = float(width)
        atlas = ATLASES[min(i//12, 2)]
        base = OUT / folder
        items.append(dict(name=name, family=folder, atlas=atlas, rect=[x,y,w,h],
                          mode="3" if name in MODELS else mode, solid=bool(footprint(name)), mask=mask(name), width=width, height=round(width*h/w,3)))
        if not write:
            continue
        base.mkdir(exist_ok=True)
        px = width / w
        ox, oy = (w/2, 0) if mode == 'M' else (0, h/2)
        reach = 20 if width < .3 else (48 if width < 1.6 else 95)
        props = f'[node name="{name}" type="Sprite3D" groups=["atrezzo"]]\noffset = Vector2({ox}, {oy})'
        if mode == 'S':
            lift = {'Periodico': .058, 'PajaSuelta': .055, 'RastroSangre': .052}.get(name, .049)
            props = f'''[node name="{name}" type="Node3D"]

[node name="Huella" type="Sprite3D" parent="." groups=["atrezzo"]]
position = Vector3(0, {lift}, 0)
axis = 1'''
        if mode == 'M' or name.startswith('Barraca'):
            props += '\nmetadata/luminoso = true'
        resources = collider = ''
        depth = footprint(name)
        if depth:
            height = MODELS[name][2] if name in MODELS else round(h*px, 5)
            resources = f"""[sub_resource type="BoxShape3D" id="Box"]
size = Vector3({width}, {height}, {depth})

"""
            collider = f"""
[node name="Barrera" type="StaticBody3D" parent="."]

[node name="Limite" type="CollisionShape3D" parent="Barrera" groups=["obstaculo_centro"]]
position = Vector3(0, {height/2:.6f}, 0)
shape = SubResource("Box")
"""
        if name in MODELS:
            (base / (name+'.tscn')).write_text(f"""[gd_scene format=3]

[ext_resource type="PackedScene" path="res://noche/atrezzo/modelos/{name}.glb" id="1"]

{resources}[node name="{name}" type="Node3D" groups=["vehiculo_centro"]]

[node name="Modelo" parent="." instance=ExtResource("1")]
{collider}""")
            continue
        if mask(name):
            resources = f"""[ext_resource type="Shader" path="res://noche/atrezzo/atlas/recorte.gdshader" id="2"]

[sub_resource type="ShaderMaterial" id="Borde"]
shader = ExtResource("2")
shader_parameter/atlas = ExtResource("1")
shader_parameter/mascara = {mask(name)}
shader_parameter/girar = {str(mode=="B").lower()}

"""
            props += f'\nmaterial_override = SubResource("Borde")\nmetadata/mascara = {mask(name)}'
        (base / (name+'.tscn')).write_text(f'''[gd_scene format=3]

[ext_resource type="Texture2D" path="res://noche/atrezzo/atlas/{atlas}.png" id="1"]

{resources}{props}
cast_shadow = 0
visibility_range_end = {reach}.0
pixel_size = {px:.10f}
billboard = {2 if mode == "B" else 0}
alpha_cut = 1
alpha_scissor_threshold = 0.47
texture_filter = 2
texture = ExtResource("1")
region_enabled = true
region_rect = Rect2({x}, {y}, {w}, {h})
{collider}''')
    return items


def catalog(items):
    nodes = ['[gd_scene format=3]']
    for a in ATLASES:
        nodes.append(f'[ext_resource type="Texture2D" path="res://noche/atrezzo/atlas/{a}.png" id="{a}"]')
    nodes.append('''[ext_resource type="Shader" path="res://noche/atrezzo/atlas/muestra.gdshader" id="mask"]

[sub_resource type="ShaderMaterial" id="mask1"]
shader = ExtResource("mask")
shader_parameter/mascara = 1

[sub_resource type="ShaderMaterial" id="mask2"]
shader = ExtResource("mask")
shader_parameter/mascara = 2''')
    nodes.append('[node name="Catalogo" type="Node2D"]')
    for i, item in enumerate(items):
        name = item['name']
        x, y, w, h = item['rect']
        u, v = i%5 * 228, i//5 * 161
        material = f'material = SubResource("mask{mask(name)}")\n' if mask(name) else ''
        scale = min(204/w, 112/h)
        nodes.append(f'''[node name="{name}" type="Sprite2D" parent="."]
{material}position = Vector2({u+114}, {v+64})
scale = Vector2({scale}, {scale})
texture = ExtResource("{item["atlas"]}")
region_enabled = true
region_rect = Rect2({x}, {y}, {w}, {h})

[node name="Nombre{i}" type="Label" parent="."]
offset_left = {u}.0
offset_top = {v+124}.0
offset_right = {u+228}.0
offset_bottom = {v+152}.0
text = "{name}"
horizontal_alignment = 1''')
    (OUT / 'Catalogo.tscn').write_text('\n\n'.join(nodes)+'\n')


def web(items):
    WEB.mkdir(exist_ok=True, parents=True)
    for vehicle in MODELS:
        shutil.copy(ROOT/'tools/vistas'/(vehicle+'.png'), WEB)
    for atlas in ATLASES:
        shutil.copy(OUT/'atlas'/(atlas+'.png'), WEB)
    template = (ROOT/'tools/atrezzo.html').read_text(encoding='utf-8')
    (WEB/'index.html').write_text(template.replace('/*LISTA*/', json.dumps(items, ensure_ascii=False)), encoding='utf-8')
    with ZipFile(WEB/'objetos-godot.zip', 'w', ZIP_DEFLATED) as z:
        for path in sorted(OUT.rglob('*')):
            if path.suffix in ('.tscn', '.png', '.import', '.md', '.gdshader', '.gdshaderinc', '.uid', '.glb', '.gd'):
                z.write(path, path.relative_to(ROOT))


if __name__ == '__main__':
    items = scenes_data(write=True)
    catalog(items)
    web(items)
