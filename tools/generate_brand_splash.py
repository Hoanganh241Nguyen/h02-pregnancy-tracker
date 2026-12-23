#!/usr/bin/env python3
"""Mamá Journey's original, all-vector Lottie logo animation.
No external images, frame sprites, character rigging, or dependencies.
60 fps, 2.4 sec composition. Flutter owns the final stationary app icon.
"""
from pathlib import Path
import json

def prop(v): return {'a':0,'k':v}
def anim(values):
    keys=[]
    for i,(t,v) in enumerate(values):
        k={'t':t,'s':v if isinstance(v,list) else [v]}
        if i+1<len(values):
            k.update({'i':{'x':[.42],'y':[1]},'o':{'x':[.25],'y':[0]}})
        keys.append(k)
    return {'a':1,'k':keys}
def rgb(h): return [int(h[i:i+2],16)/255 for i in (0,2,4)]
def shape(first, segments, close=False):
    vs=[list(first)]; ins=[[0,0]]; outs=[[0,0]]
    for c1,c2,end in segments:
        outs[-1]=[c1[0]-vs[-1][0],c1[1]-vs[-1][1]]
        vs.append(list(end)); ins.append([c2[0]-end[0],c2[1]-end[1]]); outs.append([0,0])
    if close and vs[-1]==vs[0]:
        ins[0]=ins.pop(); vs.pop(); outs.pop()
    return {'ty':'sh','ks':prop({'v':vs,'i':ins,'o':outs,'c':close})}
def circle(x,y,r):
    return {'ty':'el','p':prop([x,y]),'s':prop([r*2,r*2]),'d':1}
def fill(h,o=100):
    return {'ty':'fl','c':prop(rgb(h)+[1]),'o':prop(o),'r':1}
def grad(colors, a, b, o=100, stroke=None):
    bits=[]
    for at,h in colors: bits += [at]+rgb(h)
    d={'ty':'gs' if stroke else 'gf','o':prop(o),'s':prop(a),'e':prop(b),
       't':1,'g':{'p':len(colors),'k':prop(bits)}}
    if stroke: d.update({'w':prop(stroke),'lc':2,'lj':2,'ml':4})
    else: d.update({'r':1})
    return d
def stroke(h,w): return {'ty':'st','c':prop(rgb(h)+[1]),'o':prop(100),'w':prop(w),'lc':2,'lj':2,'ml':4}
def trim(values): return {'ty':'tm','s':prop(0),'e':anim(values),'o':prop(0),'m':1}
def transform(anchor=(0,0), pos=(0,0), scale=None, opacity=None):
    return {'o':opacity or prop(100),'r':prop(0),'p':prop(list(pos)),
            'a':prop(list(anchor)), 's':scale or prop([100,100])}
layers=[]
def layer(name, items, at=(160,160), scale=None, opacity=None, pos=None):
    layers.append({'ddd':0,'ind':len(layers)+1,'ty':4,'nm':name,'sr':1,
       'ks':transform(at,pos or at,scale,opacity),'ao':0,'shapes':items,
       'ip':0,'op':144,'st':0,'bm':0})

# Two heads and sweeping, non-anatomical ribbons evoke a mother embracing a child.
# These are actual Bézier curves, not moving source photographs or pose frames.
heart=shape((160,238),[
 ((144,225),(66,181),(66,124)),
 ((66,90),(90,70),(119,75)),
 ((137,78),(152,91),(160,104)),
 ((168,91),(183,78),(201,75)),
 ((230,70),(254,90),(254,124)),
 ((254,181),(176,225),(160,238)),
],True)
mother=shape((126,140),[
 ((106,151),(115,182),(137,194)),
 ((155,204),(184,198),(196,180)),
])
baby=shape((181,164),[
 ((193,176),(174,190),(159,185)),
 ((147,182),(142,174),(144,168)),
])
palette=[(0,'F78CB2'),(.5,'DB4C90'),(1,'8954D0')]
# Layers are in painter's top-to-bottom order.
def sparkle(x,y,r,h,delay):
    path=shape((x,y-r),[
      ((x+1,y-2),(x+2,y-1),(x+r,y)),
      ((x+2,y+1),(x+1,y+2),(x,y+r)),
      ((x-1,y+2),(x-2,y+1),(x-r,y)),
      ((x-2,y-1),(x-1,y-2),(x,y-r))
    ],True)
    layer('A little glimmer', [path,fill(h)],at=(x,y),
       scale=anim([(0,[0,0]),(delay,[0,0]),(delay+12,[110,110]),(delay+25,[85,85]),(122,[85,85]),(143,[65,65])]),
       opacity=anim([(0,0),(delay,0),(delay+12,100),(122,100),(143,0)]))
sparkle(253,69,10,'D98CF0',65)
sparkle(55,187,8,'F88AB1',72)
sparkle(276,150,6,'F39BC8',80)
layer('Baby • little seed', [circle(177,148,10.5),grad([(0,'F6AFBC'),(1,'DF5896')],[169,137],[188,160])],
      at=(177,148), scale=anim([(0,[0,0]),(63,[0,0]),(79,[113,113]),(89,[100,100])]), opacity=anim([(0,0),(63,0),(76,100)]))
layer('Mother • warm presence', [circle(132,118,16),grad([(0,'FFC1C7'),(1,'DF5896')],[122,104],[143,130])],
      at=(132,118),scale=anim([(0,[0,0]),(40,[0,0]),(59,[109,109]),(69,[100,100])]),opacity=anim([(0,0),(40,0),(58,100)]))
layer('Baby • curled ribbon', [baby,stroke('D75B9E',8),trim([(0,0),(65,0),(92,100)])])
layer('Mother • protective ribbon', [mother,grad([(0,'EC77AB'),(1,'9255D2')],[112,141],[198,201],stroke=10),trim([(0,0),(43,0),(79,100)])])
layer('Heart • drawn in one continuous curve', [heart,grad(palette,[82,76],[245,231],stroke=8.5),trim([(0,0),(7,0),(60,100)])])
layer('Heart • soft translucent interior',[heart,grad([(0,'FFE5F0'),(1,'E8D6FB')],[90,75],[237,231],o=72)],opacity=anim([(0,0),(28,0),(62,100)]))
# Quiet halo: low-contrast, vector only, fading in rather than spinning.
layer('Halo',[circle(160,160,124),fill('FFFFFF',48)],scale=anim([(0,[84,84]),(44,[100,100]),(111,[102,102]),(143,[100,100])]),opacity=anim([(0,0),(34,100)]))
doc={'v':'5.12.2','fr':60,'ip':0,'op':144,'w':320,'h':320,
     'nm':'Mamá Journey · A little heartbeat','ddd':0,'assets':[],'layers':layers}
out=Path(__file__).resolve().parents[1]/'assets/animations/mama_brand_intro.json'
out.parent.mkdir(exist_ok=True,parents=True)
out.write_text(json.dumps(doc,separators=(',',':'),ensure_ascii=False)+'\n', encoding='utf-8')
print(out, out.stat().st_size, 'bytes • vector only')
