#!/bin/bash
# Firma la versión de Android con la clave de Sebastián y, si se quiere, la sube a las
# publicaciones de GitHub: de ahí la coge la web cada vez que se publica. Se ejecuta en su Mac. La contraseña sale del
# Llavero y no se enseña ni se guarda.
set -euo pipefail
cd "$(dirname "$0")"
SIN=Andoomjar-sin-firmar.apk
SALE=Andoomjar-Android.apk
CLAVE="${ANDOOMJAR_CLAVE:-$HOME/Documents/Codex/Andoomjar/Signing/andoomjar-release.p12}"
HUELLA=c6decebb03b1f5a86904abb37a20f9cdfb1e930c07bcaab9a683c844af86148d
REPO=inthe92/andujar-ultima-noche
VERSION=$(cat version.txt)
[ -f "$SIN" ] || { echo "Falta $SIN en esta carpeta."; exit 1; }
[ -f "$CLAVE" ] || { echo "No encuentro la clave en $CLAVE"; exit 1; }
firma() { java -cp apksigner.jar:apksig.jar com.android.apksigner.ApkSignerTool "$@" 2>/dev/null; }
java -version >/dev/null 2>&1 || { echo "Falta Java en este equipo."; exit 1; }
shasum -a 256 -c suma.txt >/dev/null || { echo "El paquete ha llegado incompleto: descárgalo otra vez."; exit 1; }
echo "Firmando $VERSION… (el Llavero puede pedirte permiso)"
ANDOOMJAR_SIGNING_PASS="$(security find-generic-password -a com.inthe92.andoomjar -s 'Andoomjar Android Release Signing' -w)"
export ANDOOMJAR_SIGNING_PASS
rm -f "$SALE"
firma sign --v4-signing-enabled false --ks "$CLAVE" --ks-key-alias andoomjar-release --ks-pass env:ANDOOMJAR_SIGNING_PASS --key-pass env:ANDOOMJAR_SIGNING_PASS --out "$SALE" "$SIN" || { echo "No se ha podido firmar."; exit 1; }
unset ANDOOMJAR_SIGNING_PASS
if ! firma verify --print-certs "$SALE" | grep -q "SHA-256 digest: $HUELLA"; then
 echo "La firma no es la de siempre: no la publiques."; rm -f "$SALE"; exit 1
fi
echo "Firmada y comprobada: $PWD/$SALE"
ETIQUETA="andoomjar-$VERSION"
if command -v gh >/dev/null && gh auth status >/dev/null 2>&1; then
 read -r -p "¿La subo ya a GitHub? (s/n) " si
 if [ "$si" = s ] || [ "$si" = S ]; then
  gh release create "$ETIQUETA" "$SALE" --repo "$REPO" --target arcade/ultima-resaca --title "Andoomjar $VERSION" --notes "Versión de Android (ARM64, Android 7 o posterior)."
  echo "Subida. Saldrá en la web la próxima vez que se publique: pídelo cuando quieras."
 fi
else
 echo "Falta subirla: en la página que se abre, arrastra $SALE y pulsa «Publish release». Saldrá en la web la próxima vez que se publique."
 open "https://github.com/$REPO/releases/new?tag=$ETIQUETA&target=arcade%2Fultima-resaca&title=Andoomjar%20$VERSION" 2>/dev/null || true
 open -R "$SALE" 2>/dev/null || true
fi
