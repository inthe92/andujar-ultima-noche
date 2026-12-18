"""Efectos y banda sonora originales. Síntesis PCM mono 22 kHz."""
import numpy as np,wave
from pathlib import Path
out=Path(__file__).resolve().parents[1]/'noche'
rng=np.random.default_rng(16)
sr=22050
def time(length):return np.arange(int(sr*length))/sr
def noise(t,n=1):
 return np.interp(t*sr/n,np.arange(len(t)//n+2),rng.uniform(-1,1,len(t)//n+2))
def tone(t,freq):return np.sin(np.cumsum(t*0+freq)*np.pi*2/sr)
def save(name,x):
 x=np.tanh(x);x[-110:]*=np.linspace(1,0,110)
 with wave.open(str(out/(name+'.wav')),'wb') as w:
  w.setparams((1,2,sr,0,'NONE','NONE'));w.writeframes((x*29300).astype('<i2').tobytes())
def hit(t,f):return np.exp(-10*t)*tone(t,f+212*np.exp(-54*t))
for i,name in enumerate(['pistola','bomba']):
 t=time(.68)
 x=hit(t,74-i*27)*1.6+noise(t,6)*np.exp(-(17-i*7)*t)*2+noise(t)*np.exp(-45*t)*2.1
 for n in [.053,.129,.19]:x[int(n*sr):]+=x[:-int(n*sr)]*.19
 if i:
  for n in [.324,.435]:
   u=np.maximum(0,t-n);x+=(t>n)*np.exp(-39*u)*(noise(t,4)+noise(t)*.55+.28*tone(u,958))
 save(name,x)
t=time(1.2)
freq=75+18*np.sin(t*5)+noise(t,1700)*9+np.sin(t*48)*4
growl=tone(t,freq)+.66*tone(t,2*freq)+.5*tone(t,4*freq)+.38*tone(t,6*freq)+.7*noise(t,13)
save('grito',growl*np.sin(t*np.pi/1.2)**1.5*(.56+.31*tone(t,13)))
t=time(.42)
save('herida',hit(t,72)+noise(t,9)*np.exp(-10*t))
save('paso',(hit(t,50)+noise(t,16)*np.exp(-14*t))*.42)
save('recoge',(.52*tone(t,np.where(t<.083,550,830))+.21*tone(t,1100))*np.exp(-6*t))
save('salto',np.exp(-9*t)*noise(t,21))
t=time(16)
x=noise(t,55)*.17+noise(t)*.018+tone(t,55)*.15+tone(t,56)*.11
for i in range(32):
 a=i*sr//2;u=t[:sr//2];f=[55,55,58.27,49][i//8]
 x[a:a+len(u)]+=.5*hit(u,f)+.29*np.tanh(3*tone(u,f*2))*np.exp(-7*u)
 if i%4==2:x[a:a+len(u)]+=.47*noise(u,5)*np.exp(-13*u)
for i,f in enumerate([220,233.08,164.81,146.83]):
 a=i*4*sr;u=t[:4*sr]
 for j,v in enumerate([1,2.01,2.76,3.98,5.4]):
  x[a:a+len(u)]+=tone(u,f*v)*.21*np.exp(-(.73+.17*j)*u)
x[:500]*=np.linspace(0,1,500)
save('vigilia',x*.83)
