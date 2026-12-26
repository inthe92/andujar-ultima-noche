// Une al vuelo los trozos de cada descarga de escritorio y del APK. Se publica como _worker.js y
// sólo atiende /descargas/Andoomjar-*; admite seguir una descarga cortada.
const TIPOS = {zip: 'application/zip', dmg: 'application/x-apple-diskimage', apk: 'application/vnd.android.package-archive'}
export default {
 async fetch(peticion, env, ctx) {
  const url = new URL(peticion.url), nombre = url.pathname.split('/').pop()
  const pedir = n => env.ASSETS.fetch(new Request(new URL('/descargas/' + n, url)))
  // Enlaces de antes: el Mac se bajaba en ZIP.
  if (nombre === 'Andoomjar-macOS.zip') return Response.redirect(new URL('/descargas/Andoomjar-macOS.dmg', url), 302)
  const i = await pedir('indice.json')
  const a = i.ok && (await i.json()).archivos[nombre]
  if (!a) return new Response('No existe', {status: 404})
  if (!['GET', 'HEAD'].includes(peticion.method)) return new Response(null, {status: 405, headers: {Allow: 'GET, HEAD'}})
  const marca = '"' + a.sha256.slice(0, 32) + '"'
  const cab = new Headers({'Content-Type': TIPOS[nombre.split('.').pop()], 'Content-Disposition': `attachment; filename="${nombre}"`, 'Accept-Ranges': 'bytes', ETag: marca, 'Cache-Control': 'no-cache, no-transform'})
  let desde = 0, hasta = a.bytes - 1, estado = 200
  const r = /^bytes=(\d*)-(\d*)$/.exec(peticion.headers.get('Range') || ''), si = peticion.headers.get('If-Range')
  if (r && (r[1] || r[2]) && (!si || si === marca)) {
   if (r[1]) { desde = +r[1]; if (r[2]) hasta = Math.min(hasta, +r[2]) } else desde = Math.max(0, a.bytes - r[2])
   if (desde > hasta) return new Response(null, {status: 416, headers: {'Content-Range': `bytes */${a.bytes}`}})
   estado = 206; cab.set('Content-Range', `bytes ${desde}-${hasta}/${a.bytes}`)
  }
  cab.set('Content-Length', hasta - desde + 1)
  if (peticion.method === 'HEAD') return new Response(null, {status: estado, headers: cab})
  const {readable, writable} = new FixedLengthStream(hasta - desde + 1)
  ctx.waitUntil(unir(a.trozos, desde, hasta, pedir, writable).catch(e => writable.abort(e).catch(() => {})))
  return new Response(readable, {status: estado, headers: cab, encodeBody: 'manual'})
 }
}
async function unir(trozos, desde, hasta, pedir, salida) {
 let inicio = 0
 for (const [n, largo] of trozos) {
  const a = Math.max(0, desde - inicio), b = Math.min(largo, hasta - inicio + 1)
  inicio += largo
  if (a >= largo) continue
  if (b <= 0) break
  const t = await pedir(n)
  if (!t.ok) throw new Error(n)
  // Entero pasa de largo sin tocarlo; sólo se recorta donde empieza o acaba.
  if (a === 0 && b === largo) await t.body.pipeTo(salida, {preventClose: true})
  else {
   const w = salida.getWriter()
   await w.write(new Uint8Array(await t.arrayBuffer()).subarray(a, b)); w.releaseLock()
  }
 }
 await salida.close()
}
