#!/bin/zsh
set -eu
cd "${0:A:h}"
read 'direccion?Dirección del anfitrión: '
[[ -n "$direccion" ]] || exit 1
exec ./Jugar.command -- --centro --vuelo "--join=$direccion"
