#!/usr/bin/env python3
"""Trae de las publicaciones de GitHub la versión de Android para servirla desde la web.

uso: GH_TOKEN=… GH_REPO=dueño/repositorio android.py DESTINO

El paquete lo firma Sebastián en su Mac con tools/android/firmar.sh y queda en las
publicaciones del repositorio. Aquí se baja identificándose, así funciona también en
privado, y descargas.py lo parte. Mientras no haya una nueva se sirve la beta 7 y la
página lo avisa.
"""
import hashlib, json, os, subprocess, sys
from pathlib import Path

NOMBRE = "Andoomjar-Android.apk"
ANTIGUA = ("andoomjar-android-beta-7", "Andoomjar-beta-arm64.apk")
AVISO = "beta 7, sin los mapas nuevos"  # traducido en idiomas.js


def elegir(publicaciones):
    """(archivo, aviso): la última publicación con el paquete de ahora o, si no, la beta 7."""
    visibles = [p for p in publicaciones if not p["draft"]]
    nuevas = [(p["published_at"], a) for p in visibles if not p["prerelease"] for a in p["assets"] if a["name"] == NOMBRE]
    if nuevas:
        return max(nuevas, key=lambda x: x[0])[1], ""
    for p in visibles:
        for a in p["assets"]:
            if (p["tag_name"], a["name"]) == ANTIGUA:
                return a, AVISO
    raise SystemExit("No hay ninguna versión de Android en las publicaciones del repositorio.")


def main():
    destino, repo = Path(sys.argv[1]), os.environ["GH_REPO"]
    destino.mkdir(parents=True, exist_ok=True)
    lista = subprocess.run(["gh", "api", f"repos/{repo}/releases?per_page=100"], check=True, stdout=subprocess.PIPE).stdout
    a, aviso = elegir(json.loads(lista))
    ruta = destino / NOMBRE
    with open(ruta, "wb") as f:
        subprocess.run(["gh", "api", "-H", "Accept: application/octet-stream", f"repos/{repo}/releases/assets/{a['id']}"], check=True, stdout=f)
    huella = "sha256:" + hashlib.sha256(ruta.read_bytes()).hexdigest()
    if ruta.stat().st_size != a["size"] or (a.get("digest") or huella) != huella:
        raise SystemExit("La versión de Android ha llegado incompleta.")
    (destino / "aviso.txt").write_text(aviso)
    print(a["name"], round(a["size"] / 1e6), "MB", aviso)


if __name__ == "__main__":
    main()
