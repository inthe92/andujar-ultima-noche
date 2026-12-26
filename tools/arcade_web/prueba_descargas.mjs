// Descargas servidas a trozos desde la web, sin pasar por GitHub. No necesita el juego exportado.
import assert from 'node:assert/strict'
import {chmodSync,mkdirSync,mkdtempSync,readFileSync,rmSync,writeFileSync} from 'node:fs'
import {createHash,randomBytes} from 'node:crypto'
import {spawnSync} from 'node:child_process'
import {fileURLToPath} from 'node:url'
import {tmpdir} from 'node:os'
import {join} from 'node:path'
import {after,test} from 'node:test'
import programa from './descargas.js'

const aqui=n=>fileURLToPath(new URL(n,import.meta.url)),leer=n=>readFileSync(aqui(n),'utf8')
const hash=b=>createHash('sha256').update(b).digest('hex')
const tmp=mkdtempSync(join(tmpdir(),'descargas-'));after(()=>rmSync(tmp,{recursive:true,force:true}))
const python=(...a)=>spawnSync('python3',a,{encoding:'utf8',env:{...process.env,PATH:join(tmp,'bin')+':'+process.env.PATH,GH_REPO:'x/y',GH_TOKEN:'ensayo',PRUEBA:tmp}})

// Un «gh» de mentira: la lista de publicaciones y un archivo.
mkdirSync(join(tmp,'bin'))
writeFileSync(join(tmp,'bin/gh'),'#!/bin/sh\nfor u in "$@"; do :; done\ncase "$u" in *releases\\?*) cat "$PRUEBA/lista.json";; */assets/7) cat "$PRUEBA/viejo.apk";; */assets/9) cat "$PRUEBA/nuevo.apk";; *) exit 1;; esac\n')
chmodSync(join(tmp,'bin/gh'),0o755)
const apk=n=>Buffer.concat([Buffer.from('PK\x03\x04'),randomBytes(n)])
const viejo=apk(1000),nuevo=apk(24*1024*1024+5000)
writeFileSync(join(tmp,'viejo.apk'),viejo);writeFileSync(join(tmp,'nuevo.apk'),nuevo)
const archivo=(id,name,b)=>({id,name,size:b.length,digest:'sha256:'+hash(b)})
const publi=(tag_name,dia,assets,extra={})=>({tag_name,published_at:`2026-12-${dia}T10:00:00Z`,draft:false,prerelease:false,assets,...extra})
const beta7=publi('andoomjar-android-beta-7',24,[archivo(7,'Andoomjar-beta-arm64.apk',viejo)],{prerelease:true})
const traer=(lista,carpeta)=>{writeFileSync(join(tmp,'lista.json'),JSON.stringify(lista));return python(aqui('android.py'),join(tmp,carpeta))}

test('sin versión nueva se sirve la beta 7 con su aviso',()=>{
 const r=traer([publi('borrador',30,[archivo(9,'Andoomjar-Android.apk',nuevo)],{draft:true}),beta7],'a')
 assert.equal(r.status,0,r.stderr)
 assert.deepEqual(readFileSync(join(tmp,'a/Andoomjar-Android.apk')),viejo)
 const aviso=readFileSync(join(tmp,'a/aviso.txt'),'utf8')
 assert.ok(aviso&&leer('idiomas.js').includes(`'${aviso}':`),'el aviso tiene inglés')
})
test('un paquete incompleto o ausente no se publica',()=>{
 assert.notEqual(traer([publi('b12',28,[{...archivo(9,'Andoomjar-Android.apk',nuevo),size:5}])],'m').status,0)
 assert.notEqual(traer([publi('b12',28,[{...archivo(9,'Andoomjar-Android.apk',nuevo),digest:'sha256:'+hash(viejo)}])],'m').status,0)
 assert.notEqual(traer([],'m').status,0)
})
test('la web parte y vuelve a unir los cuatro paquetes',async()=>{
 const r=traer([publi('b11',27,[archivo(7,'Andoomjar-Android.apk',viejo)]),publi('b12',28,[archivo(9,'Andoomjar-Android.apk',nuevo)]),beta7],'b')
 assert.equal(r.status,0,r.stderr);assert.equal(readFileSync(join(tmp,'b/aviso.txt'),'utf8'),'')
 const juego=Buffer.concat([Buffer.from('GDPC'),randomBytes(30000)])
 for(const s of ['Windows','Linux','macOS']){const d=join(tmp,'salida/Andoomjar-'+s);const app=join(d,s==='macOS'?'Andoomjar.app/Contents':'');mkdirSync(join(app,'MacOS'),{recursive:true});writeFileSync(join(app,'MacOS/Andoomjar'),s);writeFileSync(join(app,'Andoomjar.pck'),juego);writeFileSync(join(d,'LEEME.txt'),s)}
 const web=join(tmp,'web');mkdirSync(web)
 const p=python(aqui('descargas.py'),join(tmp,'salida'),join(web,'descargas'),join(tmp,'b'))
 assert.equal(p.status,0,p.stderr)
 const indice=JSON.parse(readFileSync(join(web,'descargas/indice.json')))
 assert.deepEqual(Object.keys(indice.archivos),['Andoomjar-Windows.zip','Andoomjar-Linux.zip','Andoomjar-macOS.dmg','Andoomjar-Android.apk'])
 assert.equal(indice.archivos['Andoomjar-Android.apk'].trozos.length,2)
 assert.equal(indice.archivos['Andoomjar-Android.apk'].aviso,undefined)
 // Lo mínimo de Cloudflare que usa el programa.
 globalThis.FixedLengthStream=class extends TransformStream{constructor(){super()}}
 const env={ASSETS:{fetch:async q=>new Response(readFileSync(join(web,new URL(q.url).pathname)))}}
 const pedir=async(n,cab={})=>{const esperas=[];const x=await programa.fetch(new Request('https://x/descargas/'+n,{headers:cab}),env,{waitUntil:e=>esperas.push(e)});const b=Buffer.from(await x.arrayBuffer());await Promise.all(esperas);return [x,b]}
 for(const [n,a] of Object.entries(indice.archivos)){
  const [x,b]=await pedir(n)
  assert.equal(x.status,200);assert.equal(b.length,a.bytes);assert.equal(hash(b),a.sha256)
  assert.equal(x.headers.get('content-type'),{apk:'application/vnd.android.package-archive',dmg:'application/x-apple-diskimage',zip:'application/zip'}[n.split('.').pop()])
 }
 // La imagen de Mac acaba con su cabecera; el 2 es lo que hace que macOS la reconozca.
 const [,imagen]=await pedir('Andoomjar-macOS.dmg'),cola=imagen.subarray(-512)
 assert.equal(cola.toString('latin1',0,4),'koly');assert.equal(cola.readUInt32BE(488),2)
 assert.equal((await programa.fetch(new Request('https://x/descargas/Andoomjar-macOS.zip'),env,{})).headers.get('location'),'https://x/descargas/Andoomjar-macOS.dmg')
 // Con una tilde en la aplicación, macOS la da por dañada: no se monta.
 writeFileSync(join(tmp,'salida/Andoomjar-macOS/Andoomjar.app/Contents/MacOS/Romería'),'x')
 assert.notEqual(python(aqui('descargas.py'),join(tmp,'salida'),join(tmp,'web2'),join(tmp,'b')).status,0)
 // Seguir una descarga cortada, a caballo entre dos trozos.
 const desde=24*1024*1024-10,[x,b]=await pedir('Andoomjar-Android.apk',{Range:`bytes=${desde}-`})
 assert.equal(x.status,206);assert.deepEqual(b,nuevo.subarray(desde))
 assert.equal((await programa.fetch(new Request('https://x/descargas/Andoomjar-Otro.apk'),env,{})).status,404)
})
test('la página no depende del repositorio ni lo enlaza',()=>{
 for(const n of ['index.html','portada.js','arranque.js','idiomas.js','descargas.js','../../docs/creditos.md','../../docs/creditos-historia.md'])
  assert.ok(!/api\.github|github\.com\/inthe92\/andujar|Código en GitHub/.test(leer(n)),n)
})
