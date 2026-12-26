"""Monta la imagen de disco de Mac: se abre, se arrastra el juego a Aplicaciones y listo.

Funciona en Linux, con xorriso. El archivo del juego va dentro sin comprimir y seguido,
para que la web lo comparta con Windows y Linux; lo demás va comprimido.
"""
import base64, os, shutil, struct, subprocess, zlib
from pathlib import Path

AQUI = Path(__file__).resolve().parent / "mac"
VOLUMEN = "Andoomjar"
FECHA = 1798200000  # fija: dos montajes iguales dan el mismo archivo
BLOQUE = 1 << 20
SECTOR = 512
CRUDO, ZLIB, FIN = 1, 0x80000005, 0xFFFFFFFF


def suma(n):
    return struct.pack(">II", 2, 32) + struct.pack(">I", n) + bytes(124)


def carpeta(tmp, archivos):
    """archivos: (ruta dentro del disco, permisos, datos)."""
    raiz = tmp / "disco"
    raiz.mkdir()
    for ruta, modo, datos in archivos:
        f = raiz / ruta
        f.parent.mkdir(parents=True, exist_ok=True)
        f.write_bytes(datos)
        f.chmod(modo & 0o777)
    (raiz / ".fondo").mkdir()
    shutil.copy(AQUI / "fondo.png", raiz / ".fondo/fondo.png")
    shutil.copy(AQUI / "ventana.dsstore", raiz / ".DS_Store")
    os.symlink("/Applications", raiz / "Applications")
    for f in raiz.rglob("*"):
        os.utime(f, (FECHA, FECHA), follow_symlinks=False)
    return raiz


def montar(tmp, archivos, juego):
    """Devuelve la imagen entera. `juego` son los datos que han de quedar sin comprimir."""
    raiz, disco = carpeta(tmp, archivos), tmp / "disco.iso"
    subprocess.run(["xorriso", "-as", "mkisofs", "-quiet", "-D", "-l", "-V", VOLUMEN, "-no-pad", "-r",
                    "--modification-date=2026122512000000", "--set_all_file_dates", "2026122512000000",
                    "-o", disco, raiz], check=True)
    shutil.rmtree(raiz)
    b = disco.read_bytes()
    disco.unlink()
    b += bytes(-len(b) % SECTOR)
    donde = b.index(juego[:4096])
    fin = donde + len(juego)
    assert b[donde:fin] == juego and donde % SECTOR == 0
    fin += -fin % SECTOR
    datos, tramos = bytearray(), []
    for a, z, tipo in ((0, donde, ZLIB), (donde, fin, CRUDO), (fin, len(b), ZLIB)):
        for i in range(a, z, BLOQUE):
            t = b[i:min(i + BLOQUE, z)]
            c = zlib.compress(t, 9) if tipo == ZLIB else t
            tramos.append(struct.pack(">IIQQQQ", tipo, 0, i // SECTOR, len(t) // SECTOR, len(datos), len(c)))
            datos += c
    tramos.append(struct.pack(">IIQQQQ", FIN, 0, len(b) // SECTOR, 0, len(datos), 0))
    propia = zlib.crc32(b)
    tabla = (b"mish" + struct.pack(">IQQQII", 1, 0, len(b) // SECTOR, 0, BLOQUE // SECTOR + 8, 0) + bytes(24)
             + suma(propia) + struct.pack(">I", len(tramos)) + b"".join(tramos))
    lista = ('<?xml version="1.0" encoding="UTF-8"?>\n<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" '
             '"http://www.apple.com/DTDs/PropertyList-1.0.dtd">\n<plist version="1.0"><dict><key>resource-fork</key><dict>'
             "<key>blkx</key><array><dict><key>Attributes</key><string>0x0050</string><key>CFName</key>"
             "<string>whole disk (unknown partition : 0)</string><key>Data</key><data>" + base64.b64encode(tabla).decode()
             + "</data><key>ID</key><string>0</string><key>Name</key><string>whole disk (unknown partition : 0)</string>"
             "</dict></array></dict></dict></plist>\n").encode()
    # El 2 del final: con un 1, macOS no la reconoce (el disco no lleva particiones).
    cola = (b"koly" + struct.pack(">IIIQQQQQII", 4, 512, 1, 0, 0, len(datos), 0, 0, 1, 1) + bytes(16) + suma(zlib.crc32(datos))
            + struct.pack(">QQ", len(datos), len(lista)) + bytes(120) + suma(zlib.crc32(struct.pack(">I", propia)))
            + struct.pack(">IQ", 2, len(b) // SECTOR) + bytes(12))
    assert len(cola) == 512
    return bytes(datos) + lista + cola
