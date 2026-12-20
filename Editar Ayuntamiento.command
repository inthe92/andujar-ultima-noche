#!/bin/sh
set -eu
cd "$(dirname "$0")"
exec ./Jugar.command --editor res://noche/centro.tscn
