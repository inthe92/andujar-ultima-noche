#!/usr/bin/env python3
"""Reúne lo que va en una publicación de GitHub y escribe la ficha version.json que
leen los juegos instalados para actualizarse. No sube nada.

uso: publicacion.py --etiqueta andoomjar-beta-8 --destino CARPETA
                    [--pc JUEGO.pck] [--deck JUEGO.pck] [--android JUEGO.pck] [ZIP o APK...]

La publicación tiene que quedar marcada como la más reciente (latest).
"""
import argparse, hashlib, json, re, shutil, sys
from pathlib import Path

RAIZ = Path(__file__).resolve().parents[2]
SITIO = "https://github.com/inthe92/andujar-ultima-noche/releases/download/"
MOTOR = "4.7.2"


def suma(ruta):
    h = hashlib.sha256()
    with open(ruta, "rb") as f:
        for b in iter(lambda: f.read(1 << 20), b""):
            h.update(b)
    return h.hexdigest()


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--etiqueta", required=True)
    p.add_argument("--destino", required=True, type=Path)
    for q in ("pc", "deck", "android"):
        p.add_argument("--" + q, type=Path)
    p.add_argument("archivos", nargs="*", type=Path)
    a = p.parse_args()
    t = (RAIZ / "project.godot").read_text()
    numero = int(re.search(r"^numero=(\d+)$", t, re.M).group(1))
    nombre = re.search(r'^config/version="([^"]+)"$', t, re.M).group(1)
    a.destino.mkdir(parents=True, exist_ok=True)
    if any(a.destino.iterdir()):
        sys.exit(f"{a.destino} no está vacía")
    paquetes = {}
    for q in ("pc", "deck", "android"):
        r = getattr(a, q)
        if not r:
            continue
        assert r.read_bytes()[:4] == b"GDPC", f"{r} no es un paquete de Godot"
        n = f"actualizacion-{q}-{numero}.pck"
        shutil.copyfile(r, a.destino / n)
        paquetes[q] = {"url": f"{SITIO}{a.etiqueta}/{n}", "bytes": r.stat().st_size, "sha256": suma(r)}
    for f in a.archivos:
        shutil.copyfile(f, a.destino / f.name)
    ficha = {"numero": numero, "nombre": nombre, "motor": MOTOR, "paquetes": paquetes}
    (a.destino / "version.json").write_text(json.dumps(ficha, indent=1) + "\n")
    for f in sorted(a.destino.iterdir()):
        print(f"{f.stat().st_size / 1e6:8.1f} MB  {f.name}")


main()
