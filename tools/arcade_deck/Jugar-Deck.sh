#!/bin/sh
set -eu
DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
cd "$DIR"
exec "$DIR/AndujarArcade.x86_64" -- --arcade --centro --deck "$@"
