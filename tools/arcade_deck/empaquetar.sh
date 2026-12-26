#!/bin/sh
# Exporta la edición Steam Deck y monta la carpeta que se entrega, con su zip.
#   GODOT=/ruta/godot tools/arcade_deck/empaquetar.sh DESTINO
# Trabaja sobre el proyecto actual: hazlo desde una copia si lo tienes abierto en Godot.
set -eu
REPO=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
DESTINO=${1:?Falta la carpeta de destino}
GODOT=${GODOT:-godot}
NOMBRE=Andoomjar-SteamDeck
mkdir -p "$DESTINO/$NOMBRE"
DESTINO=$(CDPATH= cd -- "$DESTINO" && pwd)
SALIDA="$DESTINO/$NOMBRE"
"$GODOT" --headless --path "$REPO" --import > "$DESTINO/importar.log" 2>&1
"$GODOT" --headless --path "$REPO" --export-release "Steam Deck Arcade" "$SALIDA/AndujarArcade.x86_64" > "$DESTINO/exportar.log" 2>&1
cp "$REPO/tools/arcade_deck/Instalar-en-Steam.sh" "$REPO/tools/arcade_deck/Jugar-Deck.sh" "$REPO/tools/arcade_deck/LEEME.txt" "$SALIDA/"
cp "$REPO/noche/arcade/marca/icono_hd.png" "$SALIDA/icono.png"
mkdir -p "$SALIDA/steam"
for f in portada.jpg ancha.jpg heroe.jpg logo.png; do cp "$REPO/tools/arcade_deck/steam/$f" "$SALIDA/steam/"; done
cp "$REPO/docs/creditos.md" "$SALIDA/CREDITOS.md"
mkdir -p "$SALIDA/licencias"
cp "$REPO/noche/tipos/"*.txt "$REPO/noche/arcade/recursos_freedoom/COPYING.txt" "$REPO/noche/arcade/recursos_freedoom/CREDITOS-FREEDOOM.txt" "$SALIDA/licencias/"
cp "$REPO/docs/creditos-historia.md" "$SALIDA/licencias/"
cp "$REPO/noche/arcade/voces_cc0/CREDITOS.md" "$SALIDA/licencias/voces-cc0.md"
cp "$REPO/tools/arcade_deck/licencia-godot.txt" "$SALIDA/licencias/godot.txt"
chmod +x "$SALIDA/AndujarArcade.x86_64" "$SALIDA/"*.sh
cd "$DESTINO"
rm -f "$NOMBRE.zip"
zip -q -r "$NOMBRE.zip" "$NOMBRE"
ls -l "$SALIDA" "$NOMBRE.zip"
