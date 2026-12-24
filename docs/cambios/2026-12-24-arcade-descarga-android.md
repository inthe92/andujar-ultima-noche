# APK beta en la portada de Arcade
## Qué cambia y por qué
El inicio ofrece jugar en navegador o descargar el APK nativo Android ARM64. No se hace precarga del APK ni se cambia el arranque web.
## Dónde está
`tools/arcade_web/index.html`; archivo en GitHub Releases (Cloudflare Pages limita los archivos a 25 MiB).
## Cómo comprobarlo
Verificar enlace a `arcade-android-beta-1/Andujar-Arcade-beta-arm64.apk`, 209487970 bytes, SHA-256 `4c55596eb1e79e27e7d87be353b1a2e76e13ad9a53c51e012a534e85d1934ece`. Comprobar ambos controles y que pulsar JUGAR o descargar no accionan el otro control.
## Al integrar
Subir sólo el APK beta firmado y verificado a GitHub Releases (no al repositorio de código ni Pages), nunca claves privadas. Publicar antes la descarga, después la página, para evitar enlaces rotos. Android 7+, ARM64, no requiere red, prueba física pendiente.
