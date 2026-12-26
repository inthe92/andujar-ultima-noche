#!/bin/sh
# Da permisos, crea el acceso directo y pide a Steam que lo añada.
# Luego coloca las imágenes de la biblioteca (modo Juego). Sólo añade las que falten:
# no cambia las que hayas puesto tú ni ningún otro archivo de Steam.
# No descarga nada y no necesita contraseña.
#   ./Instalar-en-Steam.sh            instala
#   ./Instalar-en-Steam.sh --imagenes sólo coloca las imágenes
#   ./Instalar-en-Steam.sh --quitar   borra el acceso directo y esas imágenes
set -eu
DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
JUEGO="$DIR/Andoomjar.x86_64"
ORDEN="\"$JUEGO\" --fullscreen"
# Accesos de Steam llamados Andoomjar: "aqui" si ya abre esta carpeta, y la ruta de los que abren otra.
accesos() {
  command -v python3 >/dev/null 2>&1 || return 0
  python3 -I - "$DIR" <<'PY'
import re, sys
from pathlib import Path
aqui, casa, vistos = sys.argv[1], Path.home(), set()
ACCESO = re.compile(rb"\x01appname\x00([^\x00]*)\x00\x01exe\x00([^\x00]*)\x00", re.I)
for b in {(casa / b / "userdata").resolve() for b in (".local/share/Steam", ".steam/steam",
          ".var/app/com.valvesoftware.Steam/.local/share/Steam")}:
    for lista in b.glob("*/config/shortcuts.vdf"):
        for m in ACCESO.finditer(lista.read_bytes()):
            if m[1].decode("utf-8", "replace").strip().lower() != "andoomjar":
                continue
            ruta = m[2].decode("utf-8", "replace").strip().strip('"')
            vistos.add("aqui" if ruta.startswith(aqui + "/") else ruta)
print("\n".join(sorted(vistos)))
PY
}
VIEJOS=$(accesos | grep -vx aqui || true)
imagenes() { # poner|quitar, segundos de espera a que Steam apunte el juego
  command -v python3 >/dev/null 2>&1 || return 1
  python3 -I - "$1" "$2" "$DIR" <<'PY'
import re, shutil, struct, sys, time
from pathlib import Path
modo, espera, aqui = sys.argv[1], float(sys.argv[2]), Path(sys.argv[3])
PIEZAS = {"p": "portada.jpg", "": "ancha.jpg", "_hero": "heroe.jpg", "_logo": "logo.png"}
# Dónde cae el logotipo sobre el fondo: en el cielo, entre la carreta y el santuario.
SITIO = b'{"nVersion":1,"logoPosition":{"pinnedPosition":"UpperCenter","nWidthPct":34,"nHeightPct":46}}'
FICHA = re.compile(rb"\x02appid\x00(.{4})\x01appname\x00([^\x00]*)\x00", re.I | re.S)
casa = Path.home()
bases = {(casa / b / "userdata").resolve() for b in (".local/share/Steam", ".steam/steam",
         ".var/app/com.valvesoftware.Steam/.local/share/Steam")}
fin = time.monotonic() + espera
juegos = []
while True:
    for base in bases:
        for lista in base.glob("*/config/shortcuts.vdf"):
            for m in FICHA.finditer(lista.read_bytes()):
                if m[2].decode("utf-8", "replace").strip().lower() == "andoomjar":
                    juegos.append((lista.parent / "grid", struct.unpack("<I", m[1])[0]))
    if juegos or time.monotonic() >= fin:
        break
    time.sleep(1)
for rejilla, num in juegos:
    if modo == "poner":
        rejilla.mkdir(exist_ok=True)
    for cola, nombre in PIEZAS.items():
        origen = aqui / "steam" / nombre
        destino = rejilla / f"{num}{cola}{origen.suffix}"
        if not origen.is_file():
            continue
        if modo == "quitar":
            if destino.is_file() and destino.read_bytes() == origen.read_bytes():
                destino.unlink()
        elif not any((rejilla / f"{num}{cola}{e}").exists() for e in (".png", ".jpg", ".jpeg", ".webp")):
            shutil.copyfile(origen, destino)
    sitio = rejilla / f"{num}.json"
    if modo == "poner" and not sitio.exists():
        sitio.write_bytes(SITIO)
    elif modo == "quitar" and sitio.is_file() and sitio.read_bytes() == SITIO:
        sitio.unlink()
sys.exit(0 if juegos else 1)
PY
}
avisar() {
  if imagenes poner "$1"; then
    echo "Imágenes puestas. Si no se ven, reinicia Steam."
  else
    echo "Las imágenes, después: cuando Andoomjar esté en tu biblioteca, ejecuta"
    echo "  ./Instalar-en-Steam.sh --imagenes"
  fi
}
if [ "${1:-}" = "--imagenes" ]; then avisar 0; exit 0; fi
FICHA="${XDG_DATA_HOME:-$HOME/.local/share}/applications/andoomjar.desktop"
if [ "${1:-}" = "--quitar" ]; then
  rm -f -- "$FICHA"
  imagenes quitar 0 || true
  echo "Acceso directo borrado. Quita Andoomjar de tu biblioteca desde Steam."
  exit 0
fi
chmod +x "$JUEGO"
mkdir -p "$(dirname -- "$FICHA")"
cat > "$FICHA" <<FIN
[Desktop Entry]
Type=Application
Name=Andoomjar
Comment=Una romería infernal
Exec=$ORDEN
Path=$DIR
Icon=$DIR/icono.png
Terminal=false
Categories=Game;
FIN
chmod +x "$FICHA"
if accesos | grep -qx aqui; then
  echo "Andoomjar ya estaba en tu biblioteca y abre esta carpeta."
  avisar 0
elif command -v steamos-add-to-steam >/dev/null 2>&1 && steamos-add-to-steam "$FICHA"; then
  echo "Listo: Andoomjar está en tu biblioteca, en juegos que no son de Steam."
  avisar 20
else
  echo "Acceso directo creado. En Steam: Juegos > Añadir un juego que no es de Steam > Andoomjar."
  avisar 0
fi
# Dos entradas con el mismo nombre: sin esto se sigue abriendo la copia antigua.
if [ -n "$VIEJOS" ]; then
  AVISO="Steam tiene otro Andoomjar que abre una copia antigua:
$VIEJOS

Quítalo de la biblioteca (Administrar > Eliminar) y usa el nuevo. Tus partidas no se borran."
  echo; echo "$AVISO"
  if command -v kdialog >/dev/null 2>&1; then kdialog --title Andoomjar --msgbox "$AVISO" >/dev/null 2>&1 || true; fi
fi
