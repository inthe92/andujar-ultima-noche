// Entra en la web exportada, elige La Subida, espera la carga y juega unos segundos.
// Lo lanza tools/taller/taller.py web. Necesita Playwright.
const { chromium }=require(process.env.PW || 'playwright')
const {spawn}=require('node:child_process')
const {setTimeout:sleep}=require('node:timers/promises')
const path=require('node:path')
const os=require('node:os')
const assert=require('node:assert/strict')
async function main(){
 const port=Number(process.env.PORT||8867)
 const dist=process.env.DIST
 const server=spawn('python3',['-m','http.server',String(port),'--bind','127.0.0.1','--directory',dist],{stdio:['ignore','ignore','pipe']})
 const issues=[]; let browser;let warnings=0;let started=false;let cargado=0
 try{
  await sleep(900)
  const args=process.env.SOFTWARE_GL==='1'?['--use-angle=swiftshader','--enable-unsafe-swiftshader']:[]
  browser=await chromium.launch({executablePath:process.env.CHROME||undefined,headless:true,args})
  const page=await browser.newPage({viewport:{width:960,height:540}})
  page.on('console',m=>{let t=m.text();if(t.includes('ARCADE CARGA · subida'))cargado=Date.now();if(m.type()==='warning'){warnings++;return}console.log('console',m.type(),t);if(t.includes('SCRIPT ERROR')||t.includes('Shader compilation failed'))issues.push(t);if(t.includes('CENTRO · romeros'))started=true})
  page.on('pageerror',e=>{issues.push(String(e));console.error('pageerror',e)})
  page.on('crash',()=>issues.push('page crash'))
  await page.goto('http://127.0.0.1:'+port+'/')
  assert.ok(await page.evaluate(()=>!!document.createElement('canvas').getContext('webgl2')),'WebGL2')
  await page.locator('#solo').click()
  await page.locator('#status').waitFor({state:'detached',timeout:180000})
  await page.waitForTimeout(10000)
  assert.ok(started,'Escena arcade inicializada')
  await page.screenshot({path:path.join(process.env.CAPTURAS,'subweb-menu.png')})
  await page.locator('#canvas').click({position:{x:300,y:420}})
  await page.waitForTimeout(2500)
  await page.screenshot({path:path.join(process.env.CAPTURAS,'subweb-mapas.png')})
  await page.locator('#canvas').click({position:{x:600,y:240}})
  // Pantalla de carga: no se entra hasta que acaba, y entonces pide un clic.
  const antes=Date.now();await page.waitForTimeout(1500)
  await page.screenshot({path:path.join(process.env.CAPTURAS,'subweb-carga.png')})
  while(!cargado&&Date.now()-antes<240000)await page.waitForTimeout(500)
  assert.ok(cargado,'La pantalla de carga termina')
  console.log('carga',cargado-antes,'ms')
  await page.waitForTimeout(1500)
  await page.screenshot({path:path.join(process.env.CAPTURAS,'subweb-listo.png')})
  await page.locator('#canvas').click({position:{x:480,y:200}});await page.waitForTimeout(600)
  await page.keyboard.down('w');await page.waitForTimeout(1200);await page.keyboard.up('w')
  await page.waitForTimeout(5000)
  await page.screenshot({path:path.join(process.env.CAPTURAS,'subweb-play.png')})
  assert.ok(await page.evaluate(()=>document.pointerLockElement!==null),'El cartel de la plaza arranca la partida')
  assert.deepEqual(await page.locator('#canvas').evaluate(c=>[c.width,c.height]),[960,540])
  assert.deepEqual(issues,[])
  console.log('WEB ARCADE: menú y partida comprobados, avisos WebGL:',warnings)
 }finally{if(browser)await browser.close();server.kill()}
}
main().catch(e=>{console.error(e);process.exitCode=1})
