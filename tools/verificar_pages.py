"""Comprueba el contenido que se publicará en Cloudflare Pages."""
import hashlib
import json
from pathlib import Path
import zlib

dist = Path(__file__).resolve().parents[1] / "sitio/dist"
files = [p for p in dist.rglob("*") if p.is_file()]
if len(files) > 20000:
    raise SystemExit("Demasiados archivos para Pages Free")
for path in files:
    if path.stat().st_size > 25 * 1024**2:
        raise SystemExit(f"Supera 25 MiB: {path.name}")

manifest = json.loads((dist / "version.json").read_bytes())
assets = manifest["assets"]
total = 0
for base in ("index.wasm", "index.pck"):
    count = manifest["blocks"][base]
    if count < 1:
        raise SystemExit(f"Faltan bloques de {base}")
    decoder = zlib.decompressobj(16 + zlib.MAX_WBITS)
    size = 0
    for i in range(count):
        name = f"{base}.{i}.bin"
        if name not in assets:
            raise SystemExit(f"Falta {name} en version.json")
        total += (dist / name).stat().st_size
        size += len(decoder.decompress((dist / name).read_bytes()))
    if not decoder.eof or decoder.unused_data or size != manifest["sizes"][base]:
        raise SystemExit(f"Tamaño descomprimido incorrecto para {base}")
if total != manifest["total"]:
    raise SystemExit("El tamaño del juego no coincide con version.json")
for name in ("index.html", "index.js", "arranque.js", "equipo.js"):
    if not (dist / name).stat().st_size:
        raise SystemExit(f"Archivo vacío: {name}")
for name, expected in assets.items():
    if hashlib.sha256((dist / name).read_bytes()).hexdigest()[:16] != expected:
        raise SystemExit(f"Huella incorrecta: {name}")
print(f"Pages listo: {len(files)} archivos, {len(assets)} huellas verificadas")
