#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
./Jugar.command --headless --quit-after 1400 -- --host --net-test >revision/servidor.txt 2>&1 &
h=$!
sleep .8
./Jugar.command --headless --quit-after 1350 -- --join=127.0.0.1 --net-test >revision/cliente.txt 2>&1
wait "$h"
grep 'RED OK' revision/cliente.txt
grep 'RED OK' revision/servidor.txt
