from PIL import Image
import numpy as np
bg=(244,239,232)
def tint(fn,col):
    im=np.array(Image.open(fn)).astype(np.float32)/255
    L=im[...,0]; c=np.array(col)/255
    rgb=np.clip(L[...,None]*c/0.74,0,1)
    return np.dstack([rgb,im[...,3:]])
def comp(layers):
    out=np.ones(layers[0].shape[:2]+(3,))*np.array(bg)/255
    for l in layers:
        a=l[...,3:]; out=out*(1-a)+l[...,:3]*a
    return Image.fromarray((out*255).astype(np.uint8))
def raw(fn): return np.array(Image.open(fn)).astype(np.float32)/255
ims=[]
for v,col in [('front',(190,190,190)),('front',(18,72,255)),('side',(40,40,42)),('back',(255,120,10)),('front',(110,72,52))]:
    L=[tint(f'{v}_fabric.png',col)]
    if v=='front': L.append(tint('front_strings.png',(255,255,255) if col[0]>100 and col!=(255,120,10) else col))
    L.append(raw(f'{v}_hanger.png'))
    ims.append(comp(L).resize((384,512)))
W=Image.new('RGB',(384*5,512)); [W.paste(im,(i*384,0)) for i,im in enumerate(ims)]; W.save('/tmp/offday-ref/tintprev.png')
