#!/usr/bin/env python3
"""Prepara las texturas del mapa del Santuario.

Las láminas completas permanecen locales. Uso:
  python3 tools/importar_santuario.py CARPETA
donde CARPETA contiene arboles, carretas, fachada, casas, objetos, retablos,
altar y murales (.jpg o .png). Sin CARPETA sólo rehace los suelos dibujados.
"""
import sys
from pathlib import Path
import numpy as np
from PIL import Image,ImageDraw,ImageFilter,ImageOps
D=str(Path(__file__).resolve().parents[1]/'noche/arcade/santuario')+'/'
def lamina(n):
    for e in('.jpg','.jpeg','.png'):
        p=Path(sys.argv[1])/(n+e)
        if p.exists():return p
    raise SystemExit('Falta la lámina '+n)
def clave(f,verde):
    im=Image.open(lamina(f)).convert('RGB');a=np.asarray(im).astype(float);r,g,b=a[...,0],a[...,1],a[...,2]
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
def hoja(im,cols,filas,celda,nombre,margen=6):
    W,H=im.size;out=Image.new('RGBA',(cols*celda[0],filas*celda[1]));med=[]
    for j in range(filas):
        for i in range(cols):
            c=im.crop((round(i*W/cols),round(j*H/filas),round((i+1)*W/cols),round((j+1)*H/filas)))
            bb=Image.fromarray(((np.asarray(c)[...,3]>127)*255).astype('uint8')).getbbox();c=c.crop(bb)
            k=min((celda[0]-2*margen)/c.width,(celda[1]-margen-2)/c.height,1.)
            c=c.resize((max(1,round(c.width*k)),max(1,round(c.height*k))),Image.LANCZOS)
            out.alpha_composite(c,(i*celda[0]+(celda[0]-c.width)//2,(j+1)*celda[1]-c.height-1));med.append((c.width/celda[0],c.height/celda[1]))
    a=np.asarray(out).copy();a[...,3]=np.where(a[...,3]>110,255,0);out=sangra(Image.fromarray(a));out.save(D+nombre,lossless=False,quality=90,method=6)
    print(nombre,out.size,[tuple(round(v,3) for v in m) for m in med]);return out
def bb(c):return Image.fromarray(((np.asarray(c)[...,3]>127)*255).astype('uint8')).getbbox()
def fin(o,n):
    a=np.asarray(o).copy();a[...,3]=np.where(a[...,3]>110,255,0);o=sangra(Image.fromarray(a),8);o.save(D+n,quality=90,method=6);print(n,o.size);return o
def mete(o,c,x,y,w,h):o.alpha_composite(c.resize((w,h),Image.LANCZOS),(x,y))
N=512;rng=np.random.default_rng(7)
Y,X=np.mgrid[0:N,0:N]/N
def ruido(f,o=5,semilla=0,anis=(1,1)):
    r=np.random.default_rng(semilla);a=np.zeros((N,N));amp=1;t=0
    for k in range(o):
        gx,gy=int(f*anis[0]*2**k),int(f*anis[1]*2**k);g=r.random((gy,gx))
        u=X*gx;v=Y*gy;i=u.astype(int);j=v.astype(int);fu=u-i;fv=v-j;fu=fu*fu*(3-2*fu);fv=fv*fv*(3-2*fv)
        q=lambda a_,b_:g[b_%gy,a_%gx]
        a+=amp*((q(i,j)*(1-fu)+q(i+1,j)*fu)*(1-fv)+(q(i,j+1)*(1-fu)+q(i+1,j+1)*fu)*fv);t+=amp;amp*=.55
    return a/t
def mezcla(a,b,t):return np.asarray(a)[None,None]*(1-t[...,None])+np.asarray(b)[None,None]*t[...,None]
def guarda(n,c,niveles=26):
    c=np.clip(c,0,1);c=np.round(c*niveles)/niveles # paleta corta, como el resto del juego
    Image.fromarray((c*255).astype('uint8')).save(n,optimize=True);print(n)
def relieve(h,k):return 1+k*((np.roll(h,1,1)-np.roll(h,-1,1))+(np.roll(h,1,0)-np.roll(h,-1,0)))
# Losas, hierba, tierra y granito: dibujados por fórmula.
def suelos():
    # Losas irregulares: celdas de Voronoi que casan por los bordes, con la junta hundida.
    m=8;P=[]
    for i in range(m):
        for j in range(m):P.append(((i+.5+(rng.random()-.5)*.86)/m,(j+.5+(rng.random()-.5)*.86)/m))
    wx=X+(ruido(9,3,3)-.5)*.022;wy=Y+(ruido(9,3,4)-.5)*.022
    d1=np.full((N,N),9.);d2=d1.copy();quien=np.zeros((N,N),int)
    for k,(a,b) in enumerate(P):
        dx=np.abs(wx-a);dx=np.minimum(dx,1-dx);dy=np.abs(wy-b);dy=np.minimum(dy,1-dy);d=np.hypot(dx,dy)
        c=d<d1;d2=np.where(c,d1,np.minimum(d2,d));quien=np.where(c,k,quien);d1=np.where(c,d,d1)
    borde=(d2-d1)*m;losa=np.clip((borde-.055)/.10,0,1);losa=losa*losa*(3-2*losa)
    tono=np.random.default_rng(5).random(len(P))[quien];cal=np.random.default_rng(6).random(len(P))[quien]
    g=ruido(24,4,8);h=losa*(.8+.2*ruido(12,4,9))
    base=mezcla([.50,.44,.36],[.70,.62,.50],tono)*(1+.16*(cal[...,None]-.5)*np.array([1.2,.2,-1.1]))
    base*=(.80+.40*g)[...,None]
    grieta=np.abs(ruido(6,4,12)-.5);base*=(1-.35*(grieta<.008))[...,None]
    junta=mezcla([.17,.15,.10],[.24,.23,.12],ruido(30,3,10))
    c=junta*(1-losa[...,None])+base*losa[...,None]
    guarda(D+'losas.png',c*relieve(h,.55)[...,None])
    # Hierba seca de abril quemada: tierra, matas doradas y briznas.
    a=ruido(5,5,20);b=ruido(40,3,21);br=ruido(70,2,22,(1,.22))
    c=mezcla([.27,.20,.12],[.47,.37,.18],np.clip((a-.38)*3.2,0,1))
    c=c*(1-.55*np.clip((b-.55)*4,0,1)[...,None])+np.array([.62,.51,.25])*(.55*np.clip((b-.55)*4,0,1))[...,None]
    c*=(.70+.62*br)[...,None];pied=(ruido(48,2,24)>.74)
    c[pied]=c[pied]*.4+np.array([.48,.45,.40])*.6
    guarda(D+'hierba.png',c*relieve(b*.5+br*.6,.5)[...,None])
    # Tierra pisada con rodadas de carreta y chinas.
    a=ruido(6,5,30);b=ruido(52,2,31);c=mezcla([.38,.28,.19],[.56,.43,.29],a)*(.82+.36*ruido(30,3,33))[...,None]
    ch=np.clip((b-.70)*9,0,1);c=c*(1-ch[...,None])+np.array([.60,.54,.45])*ch[...,None]
    guarda(D+'tierra.png',c*relieve(a*.8+ch*.35,.7)[...,None])
    # Granito vivo de los bolos de la sierra: lajas, vetas y líquenes.
    a=ruido(4,6,40);b=ruido(5,4,41,(1,2.2));gr=ruido(110,2,42);c=mezcla([.33,.30,.27],[.62,.57,.50],a)*(.78+.44*gr)[...,None]
    f=np.abs(b-.5);fr=np.clip(1-f/.022,0,1);c*=(1-.62*fr)[...,None]
    l=np.clip((ruido(11,4,43)-.60)*7,0,1)*(gr>.4);c=c*(1-.6*l[...,None])+np.array([.56,.50,.22])*(.6*l)[...,None]
    guarda(D+'granito.png',c*relieve(a*1.6-fr*.35,.9)[...,None])
def exterior():
    arb=hoja(clave('arboles',False),4,2,(512,512),'arboles.webp')
    car=hoja(clave('carretas',True),3,2,(576,576),'carretas.webp')
    # Fachada: fuera la hoja de la puerta, que se entra.
    f=clave('fachada',False);W=f.width;e=W/1932
    al=f.getchannel('A');d=ImageDraw.Draw(al)
    x0,x1=864*e,1068*e;d.rectangle((x0,1690*e,x1,W),fill=0);d.ellipse((x0,1586*e,x1,1794*e),fill=0);f.putalpha(al)
    # Las alas salían cortadas: se completan por su eje (la puerta lateral y los hastiales).
    izq=ImageOps.mirror(f.crop((round(22*e),0,round(398*e),f.height)));der=ImageOps.mirror(f.crop((round(1775*e),0,W,f.height)));med=f.crop((round(22*e),0,W,f.height))
    g=Image.new('RGBA',(izq.width+med.width+der.width,f.height));x=0
    for q in(izq,med,der):g.paste(q,(x,0));x+=q.width
    f=g;W=f.width
    f=f.crop((0,round(50*e),W,round(1861*e)));print('fachada',f.size)
    a=np.asarray(f).copy();a[...,3]=np.where(a[...,3]>110,255,0);f=sangra(Image.fromarray(a))
    f=f.resize((2000,round(2000*f.height/f.width)),Image.LANCZOS);a=np.asarray(f).copy();a[...,3]=np.where(a[...,3]>110,255,0);f=Image.fromarray(a);f.save(D+'fachada.webp',quality=90,method=6);print(f.size)
    c=clave('casas',False);out=Image.new('RGB',(1536,1312))
    for j,y in enumerate((200,1167)):
        for i,x in enumerate((104,1070)):
            q=c.crop((round(x*e),round((y+3)*e),round((x+758)*e),round((y+667)*e)))
            q=sangra(q,40).convert('RGB').resize((768,656),Image.LANCZOS);out.paste(q,(i*768,j*656))
    out.save(D+'casas.webp',quality=88,method=6)
# Sillares sin costura a partir de la propia fachada: costura de error mínimo.
def sillares():
    f=Image.open(lamina('fachada')).convert('RGB');e=f.width/1932
    a=np.asarray(f.crop(tuple(round(v*e) for v in(120,1060,520,1465)))).astype(float);o=70
    def cose(a):
        n=a.shape[1]-o;L=a[:,n:];R=a[:,:o];d=((L-R)**2).sum(-1);c=d.copy()
        for y in range(1,len(c)):
            for x in range(o):c[y,x]+=c[y-1,max(0,x-1):x+2].min()
        x=int(c[-1].argmin());m=np.zeros(d.shape)
        for y in range(len(c)-1,-1,-1):
            m[y,:x]=1
            if y:lo=max(0,x-1);x=lo+int(c[y-1,lo:x+2].argmin())
        r=a[:,:n].copy();r[:,:o]=L*m[...,None]+R*(1-m[...,None]);return r
    a=cose(a);a=cose(a.transpose(1,0,2)).transpose(1,0,2)
    im=Image.fromarray(a.clip(0,255).astype('uint8')).resize((512,512),Image.LANCZOS)
    im.save(D+'sillares.webp',quality=90,method=6)
def interior():
    e=2576/2000
    r=clave('retablos',False);o=Image.new('RGBA',(2048,1024))
    for i in range(4):
        c=r.crop((round((i*500)*e),0,round((i+1)*500*e),r.height));b=bb(c)
        # mismo encuadre para los cuatro: pies en 1068, corona en 86
        q=c.crop((b[0],round(86*e),b[2],round(1068*e)));mete(o,q,i*512+16,8,480,1008)
    R=fin(o,'retablos.webp')
    m=clave('altar',False);o=Image.new('RGBA',(2048,1024))
    q=m.crop((round(76*e),round(52*e),round(924*e),round(1070*e)));mete(o,q,8,8,848,1008)
    def hoja_(p):# endereza una hoja dibujada en perspectiva
        p=[v*e for v in p];return m.transform((200,1008),Image.QUAD,p,Image.BICUBIC)
    h=hoja_((1310,472,1306,1064,1418,1042,1418,506))
    al=m.getchannel('A');d=ImageDraw.Draw(al);d.polygon([(1309*e,470*e),(1691*e,470*e),(1691*e,1075*e),(1309*e,1075*e)],fill=0);m.putalpha(al)
    q=m.crop((round(1058*e),round(122*e),round(1942*e),round(1070*e)));mete(o,q,880,8,920,1008);mete(o,h,1824,8,200,1008)
    A=fin(o,'altar.webp')
    l=clave('murales',False);o=Image.new('RGBA',(2048,1024))
    for j,y in enumerate((110,598)):
        for i,x in enumerate((100,1025)):mete(o,l.crop((round(x*e),round(y*e),round((x+875)*e),round((y+415)*e))),i*1024+8,j*512+8,1008,496)
    L=fin(o,'murales.webp')
    O=hoja(clave('objetos',True),3,2,(512,576),'objetos.webp')
suelos()
if len(sys.argv)>1:exterior();sillares();interior()
