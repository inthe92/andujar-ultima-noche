"""Generate foley for the magazine, pump and shell, using no external samples."""
from pathlib import Path
import numpy as np
import wave
rng=np.random.default_rng(815)
for name,steps in [('cerrojo',[(0,1.3,1),(.058,.85,.7),(.079,1.2,.9)]),('cartucho',[(0,.62,.6),(.038,1,.95),(.063,1.76,.46)]),('cargador',[(0,.64,.65),(.045,.83,.44),(.102,1.22,1),(.124,1.44,.45)]),('laton',[(0,2.4,.51),(.091,2.35,.24),(.161,2.33,.12)])]:
 s=32000
 x=np.zeros(s//3)
 for at,p,g in steps:
  a=int(at*s)
  u=np.arange(len(x)-a)/s
  n=rng.normal(size=len(u))
  tick=(n-np.roll(n,1)*.5)*np.exp(-u*130)
  for i,f in enumerate([447,869,1481,2122,3192]):
   tick+=np.sin(2*np.pi*f*p*u)*.43*np.exp(-u*((21 if name=='laton' else 64)+4*i))
  x[a:]+=g*tick
 if name!='laton':x+=.15*rng.normal(size=len(x))*np.exp(-np.arange(len(x))/1600)
 with wave.open(str(Path(__file__).resolve().parents[1]/'noche'/(name+'.wav')),'wb') as f:
  f.setparams((1,2,s,0,'NONE','NONE'))
  f.writeframes((np.tanh(x*.64)*29500).astype('<i2').tobytes())
