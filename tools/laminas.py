"""Recorte de láminas compartido por los importadores de mapas."""
import numpy as np
from PIL import Image,ImageFilter
def clave(ruta,verde):
    im=Image.open(ruta).convert('RGB');a=np.asarray(im).astype(float);r,g,b=a[...,0],a[...,1],a[...,2]
    m=(g-np.maximum(r,b)) if verde else (np.minimum(r,b)-g)
    al=np.clip((95-m)/45,0,1)
    A=Image.fromarray((al*255).astype('uint8')).filter(ImageFilter.MinFilter(3))
    # El color del fondo que se cuela en los bordes se devuelve a neutro.
    if verde:g=np.minimum(g,np.maximum(r,b)*1.02)
    else:
        ex=np.clip(np.minimum(r,b)-g-6,0,None);r=r-ex*.9;b=b-ex
    out=Image.fromarray(np.stack([r,g,b],-1).clip(0,255).astype('uint8')).convert('RGBA');out.putalpha(A);return out
def sangra(im,n=6):
    # Color hacia fuera del recorte: sin halo al alejarse.
    a=np.asarray(im).astype(float);c=a[...,:3];al=(a[...,3]>127).astype(float)
    for k in range(n):
        s=np.zeros_like(c);w=np.zeros_like(al)
        for dx,dy in((1,0),(-1,0),(0,1),(0,-1)):
            q=np.roll(np.roll(al,dx,1),dy,0);s+=np.roll(np.roll(c,dx,1),dy,0)*q[...,None];w+=q
        n_=(al<.5)&(w>0);c[n_]=s[n_]/w[n_][:,None];al[n_]=1
    c[al<.5]=c[a[...,3]>127].mean(0)
    return Image.fromarray(np.concatenate([c,a[...,3:]],-1).clip(0,255).astype('uint8'))
def bb(c):return Image.fromarray(((np.asarray(c)[...,3]>127)*255).astype('uint8')).getbbox()
def hoja(im,cols,filas,celda,ruta,margen=6):
    W,H=im.size;out=Image.new('RGBA',(cols*celda[0],filas*celda[1]));med=[]
    for j in range(filas):
        for i in range(cols):
            c=im.crop((round(i*W/cols),round(j*H/filas),round((i+1)*W/cols),round((j+1)*H/filas)));c=c.crop(bb(c))
            k=min((celda[0]-2*margen)/c.width,(celda[1]-margen-2)/c.height,1.)
            c=c.resize((max(1,round(c.width*k)),max(1,round(c.height*k))),Image.LANCZOS)
            out.alpha_composite(c,(i*celda[0]+(celda[0]-c.width)//2,(j+1)*celda[1]-c.height-1));med.append((c.width/celda[0],c.height/celda[1]))
    a=np.asarray(out).copy();a[...,3]=np.where(a[...,3]>110,255,0);out=sangra(Image.fromarray(a));out.save(ruta,lossless=False,quality=90,method=6)
    print(ruta,out.size,[tuple(round(v,3) for v in m) for m in med]);return out
def corte(L,R):
    d=((L-R)**2).sum(-1);c=d.copy()
    for y in range(1,len(c)):
        p=np.pad(c[y-1],1,constant_values=np.inf);c[y]+=np.minimum(np.minimum(p[:-2],p[1:-1]),p[2:])
    return c
def cose(a,o,n=None):
    """Hace que la imagen case consigo misma en horizontal: busca el periodo en
    que mejor encajan los bordes y los une por la línea de menor error."""
    if n is None:
        t=a.shape[1]-o;n=min(range(int(t*.80),t+1,2),key=lambda k:corte(a[:,k:k+o],a[:,:o])[-1].min())
    L=a[:,n:n+o];R=a[:,:o];c=corte(L,R);x=int(c[-1].argmin());m=np.zeros(c.shape)
    for y in range(len(c)-1,-1,-1):
        m[y,:x]=1
        if y:lo=max(0,x-1);x=lo+int(c[y-1,lo:x+2].argmin())
    r=a[:,:n].copy();r[:,:o]=L*m[...,None]+R*(1-m[...,None]);return r
