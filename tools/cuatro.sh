#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
./Jugar.command --headless --quit-after 1300 -- --host --net-test --four "$@" >revision/host4.txt 2>&1 &
sleep .9
for n in 1 2 3;do
 ./Jugar.command --headless --quit-after 1100 -- --join=127.0.0.1 --net-test --four "$@" >"revision/red$n.txt" 2>&1 &
done
wait
for n in host4 red1 red2 red3; do grep 'RED OK' "revision/$n.txt"; done
