#!/bin/zsh
set -eu
cd "${0:A:h}"
exec ./Jugar.command -- --centro --vuelo --host
