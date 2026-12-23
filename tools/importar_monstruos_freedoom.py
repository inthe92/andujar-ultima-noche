#!/usr/bin/env python3
"""Extrae 8 especies y 4 estados desde Freedoom 0.13.0 (BSD-3-Clause).

No necesita el motor Doom ni bibliotecas externas. Utiliza PLAYPAL[0],
interpreta los posts de columna del WAD y conserva los offsets originales.
Usar: python3 tools/importar_monstruos_freedoom.py freedoom2.wad
"""
from pathlib import Path
import argparse
import json
import re
import struct
import zlib

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'noche/arcade/recursos_freedoom'
# Alias interno del juego, prefijo WAD, andar, ataque, dolor, muerte.
SPEC = {
    'zombi': ('POSS', 'ABCD', 'EF', 'G', 'HIJKL'),
    'imp': ('TROO', 'ABCD', 'EFG', 'H', 'IJKLM'),
    'pinky': ('SARG', 'ABCD', 'EFG', 'H', 'IJKLMN'),
    'escopetero': ('SPOS', 'ABCD', 'EF', 'G', 'HIJKL'),
    'caco': ('HEAD', 'A', 'BCD', 'EF', 'GHIJKL'),
    'revenant': ('SKEL', 'ABCDEF', 'GHIJK', 'L', 'MNOPQ'),
    'baron': ('BOSS', 'ABCD', 'EFG', 'H', 'IJKLMNO'),
    'cyber': ('CYBR', 'ABCD', 'EFG', 'H', 'IJKLMNOP'),
}

def chunk(kind, raw):
    return struct.pack('>I', len(raw)) + kind + raw + struct.pack('>I', zlib.crc32(kind + raw))

def png(w, h, rgba):
    width = w * 4
    raw = b''.join(b'\x00' + rgba[y * width:(y + 1) * width] for y in range(h))
    return b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR', struct.pack('>IIBBBBB', w, h, 8, 6, 0, 0, 0)) + chunk(b'IDAT', zlib.compress(raw, 9)) + chunk(b'IEND', b'')

def read_wad(path):
    blob = path.read_bytes()
    sig, count, directory = struct.unpack_from('<4sii', blob)
    if sig not in (b'IWAD', b'PWAD') or count <= 0:
        raise ValueError('Archivo WAD no válido')
    lumps = {}
    sprite_lumps = {}
    sprite = False
    for i in range(count):
        start, size, name = struct.unpack_from('<ii8s', blob, directory + i * 16)
        name = name.rstrip(b'\x00').decode('ascii')
        if name in ('S_START', 'SS_START'):
            sprite = True
        elif name in ('S_END', 'SS_END'):
            sprite = False
        data = blob[start:start + size]
        if size and sprite:
            sprite_lumps[name] = data
        if size:
            lumps[name] = data
    palette = lumps['PLAYPAL'][:768]
    if len(palette) != 768:
        raise ValueError('PLAYPAL incompleta')
    return sprite_lumps, palette

def patch(data, palette):
    w, h, ox, oy = struct.unpack_from('<HHhh', data)
    if not (0 < w < 2048 and 0 < h < 2048):
        raise ValueError(f'Tamaño de patch inválido: {w}x{h}')
    pixels = bytearray(w * h * 4)
    for x, at in enumerate(struct.unpack_from(f'<{w}I', data, 8)):
        prev = -1
        while at < len(data):
            top = data[at]
            if top == 255:
                break
            if at + 3 >= len(data):
                raise ValueError('Post de columna truncado')
            length = data[at + 1]
            if top <= prev:
                top += prev
            prev = top
            for j, index in enumerate(data[at + 3:at + 3 + length]):
                y = top + j
                if 0 <= y < h:
                    dst = (y * w + x) * 4
                    pixels[dst:dst + 4] = palette[index * 3:index * 3 + 3] + b'\xff'
            at += length + 4
    return w, h, ox, oy, png(w, h, pixels)

def importer(path):
    sprites, palette = read_wad(path)
    manifest = {}
    for alias, (prefix, walk, attack, pain, death) in SPEC.items():
        files = {}
        groups = {}
        for name, data in sprites.items():
            m = re.fullmatch(r'([A-Z0-9]{4})([A-Z])([0-8])(?:([A-Z])([0-8]))?', name)
            if not m:
                continue
            pf, a, angle, b, angle2 = m.groups()
            if pf != prefix or a not in walk + attack + pain + death:
                continue
            w, h, ox, oy, image = patch(data, palette)
            rel = f'monstruos/{alias}/{name}.png'
            target = OUT / rel
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_bytes(image)
            files[name] = {'file': rel, 'w': w, 'h': h, 'ox': ox, 'oy': oy}
            for letter, rotation, flip in ((a, angle, False), (b, angle2, True)):
                if letter is not None:
                    groups.setdefault(prefix + letter, {})[int(rotation)] = {'name': name, 'flip': flip}
        states = {state: [prefix + c for c in seq if prefix + c in groups]
                  for state, seq in [('walk', walk), ('attack', attack), ('pain', pain), ('death', death)]}
        if not all(states.values()):
            raise ValueError(f'Faltan estados de {alias}: {states}')
        first = groups[states['walk'][0]].get(1) or next(iter(groups[states['walk'][0]].values()))
        manifest[alias] = {'files': files, 'frames': groups, 'states': states, 'ref': files[first['name']]['h']}
    OUT.mkdir(parents=True, exist_ok=True)
    (OUT / 'monstruos.json').write_text(json.dumps(manifest, separators=(',', ':'), ensure_ascii=False))
    print('Freedoom · especies:', len(manifest), '· fotogramas:', sum(len(v['files']) for v in manifest.values()))
    return manifest

if __name__ == '__main__':
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('archivo', type=Path)
    importer(p.parse_args().archivo)
