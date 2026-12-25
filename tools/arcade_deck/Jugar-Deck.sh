#!/bin/sh
set -eu
DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
cd "$DIR"
# Sin opciones se ve la portada mientras carga; el perfil Deck va en la exportación.
[ $# -gt 0 ] || exec "$DIR/AndujarArcade.x86_64" --fullscreen
exec "$DIR/AndujarArcade.x86_64" --fullscreen -- --arcade --centro --deck "$@"
