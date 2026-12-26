#!/usr/bin/env python3
"""Monta las versiones de escritorio de Andoomjar desde el último commit.

uso: empaquetar.py --godot GODOT --etapa CARPETA --salida CARPETA [--hd CARPETA_HD]
                   [--cache PROYECTO_YA_IMPORTADO] [windows linux macos]

El proyecto no se toca: se trabaja sobre una copia en ETAPA. Con --hd (lo que deja
texturas_hd.py) la copia lleva las texturas grandes comprimidas para la gráfica. Cada
una sigue diciendo que mide lo de antes, así que recortes y animaciones no cambian.
"""
import argparse, hashlib, re, shutil, struct, subprocess, sys, zipfile
from pathlib import Path

RAIZ = Path(__file__).resolve().parents[2]
PRESETS = {"windows": ("Windows Arcade", "Andoomjar-Windows", "Andoomjar.exe"),
           "linux": ("Linux Arcade", "Andoomjar-Linux", "Andoomjar.x86_64"),
           "macos": ("macOS Arcade", "Andoomjar-macOS", "Andoomjar.zip")}
# Sombreadores que pintan la ciudad: con más detalle, el filtro de píxel gordo sobra.
# Los relieves y las tablas de datos siguen leyéndose píxel a píxel.
CIUDAD = """noche/piedra noche/objetos/fraile_vistas noche/objetos/fraile noche/residuos noche/toldos
    noche/atrezzo/Calle/verja_san_miguel noche/objeto noche/fachada noche/soportales noche/pavimento_humedo
    noche/arcade/pavimento_seco noche/arcade/decoracion_2d""".split()
DATOS = {"relief", "surfaces", "grano", "mapa_huecos", "datos_huecos"}


def orden(*a, **k):
    r = subprocess.run([str(x) for x in a], stdout=subprocess.PIPE, stderr=subprocess.STDOUT, **k)
    return r.returncode, r.stdout.decode(errors="replace")


def tamano_png(ruta):
    b = ruta.read_bytes()[:24]
    return struct.unpack(">II", b[16:24])


def meter_hd(etapa, hd):
    medidas = {}
    for f in sorted(hd.rglob("*.png")):
        rel = f.relative_to(hd)
        original = etapa / rel
        ajuste = original.with_suffix(".png.import")
        t = ajuste.read_text()
        simple = 'importer="texture"' in t
        if simple:  # Las de capas no se recortan por píxeles: no hace falta apuntar nada.
            medidas[str(rel)] = tamano_png(original)
        shutil.copyfile(f, original)
        for k, v in (("compress/mode", "2"), ("compress/high_quality", "true"), ("mipmaps/generate", "true"), ("detect_3d/compress_to", "0")):
            t, n = re.subn(rf"^{re.escape(k)}=.*$", f"{k}={v}", t, flags=re.M)
            assert n == 1 or not simple and k.startswith("detect"), (rel, k)
        ajuste.write_text(t)
    for n in CIUDAD:
        r = etapa / (n + ".gdshader")
        t = r.read_text()
        def cambia(m):
            return m.group(0) if m.group(1) in DATOS else re.sub(r"filter_nearest(_mipmap)?(?!_)", "filter_linear_mipmap_anisotropic", m.group(0))
        t = re.sub(r"uniform\s+sampler2D\s+(\w+)\s*:[^;]*;", cambia, t)
        r.write_text(t)
    return medidas


def medida_logica(etapa, medidas):
    """El recurso declara el tamaño original aunque dentro lleve el grande."""
    n = 0
    for rel, (w, h) in medidas.items():
        t = (etapa / (rel + ".import")).read_text()
        destinos = re.findall(r'"res://(\.godot/imported/[^"]+\.ctex)"', re.search(r"dest_files=\[(.*?)\]", t).group(1))
        assert destinos, rel
        suma = hashlib.md5()
        for d in destinos:
            p = etapa / d
            b = bytearray(p.read_bytes())
            assert b[:4] == b"GST2", d
            struct.pack_into("<II", b, 8, w, h)
            p.write_bytes(b)
            suma.update(b)
            n += 1
        # Godot compara esta suma para saber si tiene que volver a importar.
        base = re.sub(r"\.(s3tc|bptc|etc2|astc)\.ctex$", "", destinos[0])
        base = re.sub(r"\.ctex$", "", base)
        m = etapa / (base + ".md5")
        s = m.read_text()
        s, k = re.subn(r'dest_md5="[^"]*"', f'dest_md5="{suma.hexdigest()}"', s)
        assert k == 1, m
        m.write_text(s)
    return n


def acompanar(destino, plataforma):
    docs = RAIZ / "tools/pc"
    shutil.copy(docs / f"LEEME-{plataforma}.txt", destino / "LEEME.txt")
    shutil.copy(RAIZ / "docs/creditos.md", destino / "CREDITOS.md")
    if plataforma == "linux":  # Steam Deck: el mismo juego, con su acceso directo.
        shutil.copy(RAIZ / "tools/arcade_deck/Instalar-en-Steam.sh", destino)
        (destino / "Instalar-en-Steam.sh").chmod(0o755)
        shutil.copy(RAIZ / "noche/arcade/marca/icono_hd.png", destino / "icono.png")
        (destino / "steam").mkdir(exist_ok=True)
        for f in ("portada.jpg", "ancha.jpg", "heroe.jpg", "logo.png"):
            shutil.copy(RAIZ / "tools/arcade_deck/steam" / f, destino / "steam")
    lic = destino / "licencias"
    lic.mkdir(exist_ok=True)
    for f in [*(RAIZ / "noche/tipos").glob("*.txt"), RAIZ / "noche/arcade/recursos_freedoom/COPYING.txt",
              RAIZ / "noche/arcade/recursos_freedoom/CREDITOS-FREEDOOM.txt"]:
        shutil.copy(f, lic)
    shutil.copy(RAIZ / "docs/creditos-historia.md", lic / "creditos-historia.md")
    shutil.copy(RAIZ / "noche/arcade/voces_cc0/CREDITOS.md", lic / "voces-cc0.md")
    shutil.copy(RAIZ / "tools/arcade_deck/licencia-godot.txt", lic / "godot.txt")


def comprimir(carpeta, zip_):
    zip_.unlink(missing_ok=True)
    with zipfile.ZipFile(zip_, "w", zipfile.ZIP_DEFLATED, compresslevel=6) as z:
        for f in sorted(carpeta.rglob("*")):
            if f.is_file():
                i = zipfile.ZipInfo.from_file(f, f.relative_to(carpeta.parent))
                i.compress_type = zipfile.ZIP_STORED if f.suffix in (".pck", ".zip") else zipfile.ZIP_DEFLATED
                i.external_attr = (0o755 if f.suffix in (".x86_64", ".sh", ".exe") else 0o644) << 16
                with open(f, "rb") as a, z.open(i, "w", force_zip64=True) as b:
                    shutil.copyfileobj(a, b, 1 << 20)


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--godot", required=True)
    p.add_argument("--etapa", required=True, type=Path)
    p.add_argument("--salida", required=True, type=Path)
    p.add_argument("--hd", type=Path)
    p.add_argument("--cache", type=Path)
    p.add_argument("--solo-preparar", action="store_true")
    p.add_argument("--solo-exportar", action="store_true")
    p.add_argument("--sin-zip", action="store_true")
    p.add_argument("plataformas", nargs="*", default=list(PRESETS))
    a = p.parse_args()
    etapa = a.etapa.resolve()
    if not a.solo_exportar:
        if etapa.exists():
            sys.exit(f"{etapa} ya existe: indica una carpeta nueva")
        etapa.mkdir(parents=True)
        tar = subprocess.Popen(["git", "-C", str(RAIZ), "archive", "HEAD"], stdout=subprocess.PIPE)
        subprocess.run(["tar", "-x", "-C", str(etapa)], stdin=tar.stdout, check=True)
        if a.cache:
            shutil.copytree(a.cache / ".godot", etapa / ".godot", symlinks=True)
        medidas = meter_hd(etapa, a.hd.resolve()) if a.hd else {}
        c, t = orden(a.godot, "--headless", "--path", etapa, "--import")
        (etapa.parent / "importar.log").write_text(t)
        if medidas:
            print("texturas HD:", medida_logica(etapa, medidas), flush=True)
    if a.solo_preparar:
        return
    for q in a.plataformas:
        preset, nombre, archivo = PRESETS[q]
        destino = a.salida.resolve() / nombre
        destino.mkdir(parents=True, exist_ok=True)
        c, t = orden(a.godot, "--headless", "--path", etapa, "--export-release", preset, destino / archivo)
        (a.salida / f"exportar-{q}.log").write_text(t)
        if not (destino / archivo).exists():
            sys.exit(f"{q}: la exportación ha fallado\n" + t[-1500:])
        acompanar(destino, q)
        if a.sin_zip:
            continue
        comprimir(destino, a.salida / f"{nombre}.zip")
        print(q, round((a.salida / f"{nombre}.zip").stat().st_size / 1e6), "MB", flush=True)


main()
