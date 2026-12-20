#!/bin/sh
set -eu
cd "$(dirname "$0")"
motor=""
for app in ./Godot.app ../Andujar/local/Godot.app \
    "$HOME/Documents/Codex/Andujar/local/Godot.app" \
    "$HOME/Applications/Godot.app" /Applications/Godot.app; do
    if [ -x "$app/Contents/MacOS/Godot" ]; then
        motor="$app/Contents/MacOS/Godot"
        break
    fi
done
if [ -z "$motor" ]; then
    motor=$(command -v godot || command -v godot4 || true)
fi
if [ -z "$motor" ]; then
    echo "Instala Godot 4.7.2 en Aplicaciones o coloca Godot.app junto a Jugar.command." >&2
    exit 1
fi
cache=.godot/editor/filesystem_cache10
if [ ! -d .godot/imported ] || [ ! -f "$cache" ] || [ -n "$(find andujar noche project.godot -type f -newer "$cache" -print)" ]; then
    "$motor" --headless --import
fi
if [ "$#" -eq 0 ]; then
    set -- -- --centro --vuelo --solo --historia
fi
exec "$motor" --path . "$@"
