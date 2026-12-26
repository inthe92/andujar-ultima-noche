#!/bin/sh
# Da permisos, crea el acceso directo y pide a Steam que lo añada.
# No descarga nada, no necesita contraseña y no toca los archivos de Steam.
#   ./Instalar-en-Steam.sh            instala
#   ./Instalar-en-Steam.sh --quitar   borra el acceso directo
set -eu
DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
# Vale para la edición Linux y para la antigua de Steam Deck.
JUEGO="$DIR/Andoomjar.x86_64"
ORDEN="\"$JUEGO\" --fullscreen"
if [ ! -f "$JUEGO" ]; then
  JUEGO="$DIR/AndujarArcade.x86_64"
  ORDEN="\"$DIR/Jugar-Deck.sh\""
  chmod +x "$DIR/Jugar-Deck.sh"
fi
FICHA="${XDG_DATA_HOME:-$HOME/.local/share}/applications/andoomjar.desktop"
if [ "${1:-}" = "--quitar" ]; then
  rm -f -- "$FICHA"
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
if command -v steamos-add-to-steam >/dev/null 2>&1 && steamos-add-to-steam "$FICHA"; then
  echo "Listo: Andoomjar está en tu biblioteca, en juegos que no son de Steam."
else
  echo "Acceso directo creado. En Steam: Juegos > Añadir un juego que no es de Steam > Andoomjar."
fi
