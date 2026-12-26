// Sensor optativo. Sólo vive en RAM de esta pestaña, sin red ni persistencia.
// Euler DeviceOrientation: Rz(alpha)*Rx(beta)*Ry(gamma), no usa ejes
// rotationRate (interpretaciones históricas distintas entre navegadores).
(function(w,d){
 const rad=Math.PI/180
 const touch=!!(w.matchMedia?.('(pointer: coarse)')?.matches||('ontouchstart' in w)||((w.navigator?.maxTouchPoints||0)>0&&w.matchMedia?.('(hover: none)')?.matches))
 const supported=touch&&!!w.isSecureContext&&typeof w.DeviceOrientationEvent!=='undefined'
 const buttons=['gyro-start','gyro-pause'].map(id=>d.getElementById(id)).filter(Boolean)
 let enabled=false,playing=false,state='landing',previous=null,lastTime=0,lastAngle=null,pending=[0,0],filtered=[0,0],message='',generation=0,requesting=false
 const clamp=(v,n)=>Math.max(-n,Math.min(n,v))
 const reset=()=>{previous=null;lastTime=0;lastAngle=null;pending=[0,0];filtered=[0,0]}
 const screenAngle=()=>{const v=w.screen?.orientation?.angle??w.orientation??0;return ((Number(v)||0)%360+360)%360}
 const mul=(a,b)=>[
  a[3]*b[0]+a[0]*b[3]+a[1]*b[2]-a[2]*b[1],
  a[3]*b[1]-a[0]*b[2]+a[1]*b[3]+a[2]*b[0],
  a[3]*b[2]+a[0]*b[1]-a[1]*b[0]+a[2]*b[3],
  a[3]*b[3]-a[0]*b[0]-a[1]*b[1]-a[2]*b[2]
 ]
 function quat(a,b,c){
  const x=b*rad*.5,y=c*rad*.5,z=a*rad*.5
  return mul(mul([0,0,Math.sin(z),Math.cos(z)],[Math.sin(x),0,0,Math.cos(x)]),[0,Math.sin(y),0,Math.cos(y)])
 }
 function updateButtons(){
  for(const button of buttons){
   button.hidden=!supported||(button.id==='gyro-start'?state!=='landing':state!=='pause')
   button.disabled=requesting
   button.textContent=T(requesting?'Esperando permiso…':enabled?'Giroscopio: ACTIVADO':(message||'Activar giroscopio'))
   button.setAttribute('aria-pressed',String(enabled))
  }
 }
 function orientation(e){
  if(!enabled||!playing||d.hidden)return
  if(![e.alpha,e.beta,e.gamma].every(v=>typeof v==='number'&&Number.isFinite(v))){reset();return}
  const angle=screenAngle(),now=w.performance.now(),q=quat(e.alpha,e.beta,e.gamma)
  if(!previous||angle!==lastAngle||now-lastTime>180||now-lastTime<0){
   reset();previous=q;lastAngle=angle;lastTime=now;return
  }
  let dq=mul([-previous[0],-previous[1],-previous[2],previous[3]],q)
  previous=q;lastTime=now
  if(dq[3]<0)dq=dq.map(v=>-v)
  const len=Math.hypot(dq[0],dq[1],dq[2])
  const amount=2*Math.atan2(len,dq[3])
  // Rechaza relocalizaciones de orientación y salto del proveedor de sensor.
  if(amount>.35){reset();return}
  const k=len>1e-8?amount/len:0
  const x=dq[0]*k,y=dq[1]*k,t=angle*rad
  const sx=x*Math.cos(t)+y*Math.sin(t),sy=-x*Math.sin(t)+y*Math.cos(t)
  const dead=v=>Math.abs(v)<.0008?0:v
  // yaw positivo mira a la derecha; pitch de drag positivo mira hacia abajo.
  const input=[dead(-sy),dead(-sx)]
  for(let i=0;i<2;i++){
   // Suaviza el primer movimiento; no deja cola de deriva cuando está quieto.
   filtered[i]=input[i]===0?0:clamp(input[i]*.72+filtered[i]*.28,.085)
   pending[i]=clamp(pending[i]+filtered[i]*.82,.14)
  }
 }
 async function toggle(){
  if(!supported||requesting)return
  if(enabled){
   ++generation;enabled=false;message='';reset();w.removeEventListener('deviceorientation',orientation);updateButtons();return
  }
  requesting=true;message='';updateButtons();const id=++generation
  try{
   // Safari iOS requiere que esta llamada ocurra en el gesto de pulsar.
   const api=w.DeviceOrientationEvent
   const permission=typeof api.requestPermission==='function'?await api.requestPermission():'granted'
   if(id!==generation)return
   if(permission!=='granted'){message='Permiso denegado · reintentar';return}
   enabled=true;reset();w.addEventListener('deviceorientation',orientation,{passive:true})
  }catch(_){message='Sensor no disponible · reintentar'}
  finally{requesting=false;updateButtons()}
 }
 function setState(next){
  if(typeof next!=='string'||state===next)return
  state=next;playing=next==='play';reset();updateButtons()
 }
 function consume(){
  if(!playing||!enabled||d.hidden||w.performance.now()-lastTime>180){reset();return '0,0'}
  const result=pending.join(',');pending=[0,0];return result
 }
 for(const button of buttons)button.addEventListener('click',toggle)
 d.addEventListener('visibilitychange',reset)
 w.addEventListener('blur',reset);w.addEventListener('focus',reset);w.addEventListener('orientationchange',reset)
 w.screen?.orientation?.addEventListener?.('change',reset)
 // Expuesta a Godot únicamente. No se guarda ni transmite ninguna muestra.
 w.arcadeGyro={setState,consume,recenter:reset}
 updateButtons()
})(window,document)
