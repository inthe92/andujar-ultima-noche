#!/usr/bin/env python3
"""Parte las descargas de escritorio y el APK para servirlos desde la propia web.

uso: descargas.py CARPETA_DE_EMPAQUETAR DESTINO/descargas CARPETA_DE_ANDROID

Cloudflare Pages no admite archivos de más de 25 MiB. Los tres sistemas llevan el mismo
Andoomjar.pck, así que se guarda una sola vez: cada descarga es su principio, el juego común
y su final. `_worker.js` los une al vuelo y los juegos instalados bajan sólo el común
para actualizarse. El APK viene ya firmado de android.py: se parte sin tocarlo.
"""
import hashlib, json, re, sys, tempfile, zipfile
from pathlib import Path

RAIZ = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(RAIZ / "tools/pc"))
import imagen_mac
TROZO = 24 * 1024 * 1024
MOTOR = "4.7.2"
SISTEMAS = {"Windows": "zip", "Linux": "zip", "macOS": "dmg"}


def entradas(origen):
    """(nombre, permisos, leer) de cada archivo; el .app de Mac viene en su propio ZIP."""
    for f in sorted(origen.rglob("*")):
        if not f.is_file():
            continue
        rel = f.relative_to(origen.parent).as_posix()
        if f.suffix == ".zip":
            z = zipfile.ZipFile(f)
            for i in z.infolist():
                if not i.is_dir():
                    yield f"{origen.name}/{i.filename}", i.external_attr or 0o100644 << 16, (lambda i=i, z=z: z.read(i))
        else:
            modo = 0o100755 if f.suffix in (".x86_64", ".sh", ".exe") else 0o100644
            yield rel, modo << 16, f.read_bytes


def montar(origen, tmp):
    """Un ZIP normal con el juego al final y sin comprimir. Devuelve (principio, juego, final)."""
    ruta = tmp / (origen.name + ".zip")
    pck = None
    with zipfile.ZipFile(ruta, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as z:
        def meter(nombre, attr, datos, metodo):
            i = zipfile.ZipInfo(nombre, (2026, 12, 25, 12, 0, 0))
            i.create_system, i.external_attr, i.compress_type = 3, attr, metodo
            z.writestr(i, datos)
        for nombre, attr, leer in entradas(origen):
            if nombre.endswith(".pck"):
                assert pck is None, "dos juegos en el mismo paquete"
                pck = (nombre, attr, leer())
            else:
                meter(nombre, attr, leer(), zipfile.ZIP_DEFLATED)
        assert pck and pck[2][:4] == b"GDPC", origen
        meter(*pck, zipfile.ZIP_STORED)
    b = ruta.read_bytes()
    ruta.unlink()
    donde = b.rindex(pck[2][:4096])
    fin = donde + len(pck[2])
    assert b[donde:fin] == pck[2]
    return b[:donde], pck[2], b[fin:]


def montar_mac(origen, tmp):
    """Lo mismo con la imagen de disco: el juego va seguido y sin comprimir."""
    archivos, pck = [], None
    for nombre, attr, leer in entradas(origen):
        ruta, datos = nombre.split("/", 1)[1], leer()
        # Con tilde en el ejecutable, macOS da la app por dañada aunque esté entera.
        assert ruta.isascii(), ruta
        if ruta.endswith(".pck"):
            assert pck is None, "dos juegos en el mismo paquete"
            pck = datos
        if ruta == "CREDITOS.md" or ruta.startswith("licencias/"):
            ruta = "Licencias/" + ruta.split("/")[-1]
        archivos.append((ruta, attr >> 16, datos))
    assert pck and pck[:4] == b"GDPC", origen
    assert any(r.startswith("Andoomjar.app/Contents/MacOS/") for r, _, _ in archivos), "falta Andoomjar.app"
    b = imagen_mac.montar(tmp, archivos, pck)
    donde = b.index(pck[:4096])
    assert b[donde:donde + len(pck)] == pck
    return b[:donde], pck, b[donde + len(pck):]


def partir(datos, nombre, destino):
    lista = []
    for i in range(0, len(datos), TROZO):
        b = datos[i:i + TROZO]
        n = f"{nombre}-{hashlib.sha256(b).hexdigest()[:12]}.bin"
        (destino / n).write_bytes(b)
        lista.append([n, len(b)])
    return lista


def main():
    salida, destino, android = map(Path, sys.argv[1:4])
    destino.mkdir(parents=True)
    t = (RAIZ / "project.godot").read_text()
    numero = int(re.search(r"^numero=(\d+)$", t, re.M).group(1))
    nombre = re.search(r'^config/version="([^"]+)"$', t, re.M).group(1)
    archivos, comun, juego = {}, None, None
    with tempfile.TemporaryDirectory() as tmp:
        for s, tipo in SISTEMAS.items():
            a, pck, z = (montar_mac if tipo == "dmg" else montar)(salida / f"Andoomjar-{s}", Path(tmp))
            if comun is None:
                juego, comun = pck, partir(pck, "juego", destino)
            assert pck == juego, f"{s} lleva otro juego: no se puede compartir"
            trozos = partir(a, s.lower(), destino) + comun + partir(z, s.lower() + "-fin", destino)
            entero = hashlib.sha256(a + pck + z).hexdigest()
            archivos[f"Andoomjar-{s}.{tipo}"] = {"bytes": sum(x[1] for x in trozos), "sha256": entero, "trozos": trozos}
            print(s, round(archivos[f"Andoomjar-{s}.{tipo}"]["bytes"] / 1e6), "MB en", len(trozos), "trozos")
    apk = (android / "Andoomjar-Android.apk").read_bytes()
    assert apk[:4] == b"PK\x03\x04", "el paquete de Android no es un APK"
    archivos["Andoomjar-Android.apk"] = {"bytes": len(apk), "sha256": hashlib.sha256(apk).hexdigest(), "trozos": partir(apk, "android", destino)}
    if (android / "aviso.txt").read_text():
        archivos["Andoomjar-Android.apk"]["aviso"] = (android / "aviso.txt").read_text()
    print("Android", round(len(apk) / 1e6), "MB en", len(archivos["Andoomjar-Android.apk"]["trozos"]), "trozos")
    # Más de 50 lecturas por petición no caben en el plan gratuito.
    assert all(len(a["trozos"]) < 45 for a in archivos.values())
    (destino / "indice.json").write_text(json.dumps({"nombre": nombre, "archivos": archivos}, separators=(",", ":")))
    pc = {"bytes": len(juego), "sha256": hashlib.sha256(juego).hexdigest(), "trozos": comun}
    # "deck": las copias de la antigua edición aparte de Steam Deck. Es el mismo juego.
    ficha = {"numero": numero, "nombre": nombre, "motor": MOTOR, "paquetes": {"pc": pc, "deck": pc}}
    (destino / "version.json").write_text(json.dumps(ficha, separators=(",", ":")))
    # Sólo estas direcciones pasan por el programa; el resto de la web sigue siendo estático.
    web = destino.parent
    (web / "_routes.json").write_text(json.dumps({"version": 1, "include": ["/descargas/Andoomjar-*"], "exclude": []}))
    (web / "_worker.js").write_bytes((Path(__file__).parent / "descargas.js").read_bytes())
    with open(web / "_headers", "a") as f:
        f.write("/descargas/*.bin\n  Cache-Control: public, max-age=31536000, immutable\n/descargas/*.json\n  Cache-Control: no-store\n")
    print(f"Descargas: {sum(f.stat().st_size for f in destino.iterdir()) / 1e6:.0f} MB en {len(list(destino.iterdir()))} archivos")


main()
