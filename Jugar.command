#!/bin/zsh
set -eu
cd "${0:A:h}"
motor=../Andujar/local/Godot.app/Contents/MacOS/Godot
for candidato in "$HOME/Documents/Codex/Andujar/local/Godot.app/Contents/MacOS/Godot" "$HOME/Applications/Godot.app/Contents/MacOS/Godot" /Applications/Godot.app/Contents/MacOS/Godot godot;do
  if [[ -x "$motor" ]];then break;fi
  motor=$candidato
done
[[ -d .godot/imported ]] || "$motor" --headless --import
exec "$motor" --path . "$@"
