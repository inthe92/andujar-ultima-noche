# Publicar el juego en Cloudflare Pages

La acción **Publicar Andújar en Cloudflare Pages** exporta la versión de
`main` con Godot 4.7.2 y comprueba el manifiesto y los archivos del juego.
Con la cuenta conectada publica `sitio/dist` en Pages. El enlace de producción
se mantiene entre versiones. La rama `gh-pages` no recibe más copias de este flujo.

## Conexión inicial

1. Entra en [Cloudflare](https://dash.cloudflare.com/) con una cuenta gratuita
   y verifica el correo. En **Workers & Pages**, crea un proyecto **Pages**
   de [carga directa](https://developers.cloudflare.com/pages/get-started/direct-upload/).
   Usa un nombre disponible, por ejemplo `andujar-ultima-noche`, y la rama
   de producción `main`. Si el panel pide archivos para el primer despliegue,
   usa el contenido de `sitio/dist` generado con `python tools/exportar.py`.
   También se puede crear el proyecto desde una terminal con
   `npx wrangler pages project create andujar-ultima-noche --production-branch main`.
2. Copia el identificador de cuenta. Crea un
   [token de API de Pages](https://developers.cloudflare.com/pages/how-to/use-direct-upload-with-continuous-integration/)
   con permiso **Account → Cloudflare Pages → Edit** limitado a esa cuenta.
3. Un administrador del repositorio debe guardar en
   [Secrets de Actions](https://github.com/inthe92/andujar-ultima-noche/settings/secrets/actions)
   los secretos `CLOUDFLARE_ACCOUNT_ID` y `CLOUDFLARE_API_TOKEN`. Introduce el
   token directamente en GitHub. Evita copiarlo a chats o archivos del proyecto.
4. En [Variables de Actions](https://github.com/inthe92/andujar-ultima-noche/settings/variables/actions),
   añade `CLOUDFLARE_PAGES_PROJECT` con el nombre exacto de Pages, sin el dominio.
5. Abre [la acción](https://github.com/inthe92/andujar-ultima-noche/actions/workflows/cloudflare-pages.yml),
   elige **Run workflow** en `main` y comprueba el enlace de producción del
   panel de Pages. Prueba **Jugar solo** y una invitación a una sala.

## Publicaciones posteriores

Los dos colaboradores podéis subir cambios a `main` o integrar una rama
mediante una solicitud de cambios. Las ramas de trabajo no publican.
Con los tres valores sin configurar solo se valida la exportación. Si falta
alguno de los tres, la acción señala la configuración incompleta.
La acción solo incluye archivos guardados en Git, así que los cambios que
siguen en el ordenador no aparecen en la web. Para recuperar una versión,
revierte el cambio en GitHub o selecciona un despliegue anterior en Pages.

## Prueba de memoria en WebKit

La música de la fiesta se reproduce en flujo. En la plantilla web 4.7.2,
reanudar una muestra que ya suena crea otra copia del audio. Cambia
`stream_paused` solo al entrar en pausa o al salir de ella. Los efectos
cortos pueden seguir usando muestras.

Tras exportar, ejecuta `node --test tools/prueba_carga.mjs` para comprobar los
reintentos y el tamaño del lienzo. Para probar una partida, instala Playwright
en un entorno Python con `python -m pip install playwright` y
`python -m playwright install webkit`. Ejecuta en dos terminales desde la raíz
del proyecto.

```sh
python -m http.server 8833 --bind 127.0.0.1 --directory sitio/dist
```

```sh
python tools/prueba_webkit.py
```

También puedes pasar la URL pública como argumento al segundo comando.
La prueba usa el perfil táctil de iPhone 15 en WebKit durante 80 segundos.
Comprueba el cambio de orientación, el mapa, el inventario, las recargas,
la pérdida de WebGL y la creación de búferes largos de audio. Después
comprueba el retumbo de la quinta misión durante seis segundos. Los límites
de memoria de un iPhone físico pueden ser distintos.
