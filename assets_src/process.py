import cv2, numpy as np
from PIL import Image
def key(img):
    f=img.astype(np.float32)/255
    b,g,r=f[...,0],f[...,1],f[...,2]
    spill=g-np.maximum(r,b)          # green dominance
    a=1-np.clip((spill-0.08)/0.30,0,1)
    a=cv2.GaussianBlur(a,(3,3),0)
    # erode edge 1px
    a=np.clip((a-0.15)/0.85,0,1)
    # despill
    g2=np.minimum(g,np.maximum(r,b)+0.02)
    out=np.dstack([b,g2,r])
    return out,a
for name in ['front','side','back']:
    img=cv2.imread(name+'.jpg')
    out,a=key(img)
    hsv=cv2.cvtColor((out*255).astype(np.uint8),cv2.COLOR_BGR2HSV)
    h,s,v=hsv[...,0].astype(int),hsv[...,1].astype(int),hsv[...,2].astype(int)
    H,W=a.shape
    ys=np.arange(H)[:,None]*np.ones((1,W))
    wood=((h>=5)&(h<=25)&(s>55)&(a>0.5)).astype(np.float32)
    wood=cv2.morphologyEx(wood,cv2.MORPH_CLOSE,np.ones((5,5)))
    # hook: above top of wood region
    wy=np.where(wood.sum(1)>0)[0]
    top=wy.min() if len(wy) else 120
    hook=((ys<top+4)&(a>0.05)&(wood<0.5)).astype(np.float32)
    hanger=np.clip(wood+hook,0,1)
    hanger=cv2.GaussianBlur(hanger,(3,3),0)
    lum=(0.114*out[...,0]+0.587*out[...,1]+0.299*out[...,2])
    strings=np.zeros_like(a)
    if name=='front':
        box=(ys>268)&(ys<556)&(np.arange(W)[None,:]>372)&(np.arange(W)[None,:]<488)
        strings=((lum>0.9)&box).astype(np.float32)
        strings=cv2.morphologyEx(strings,cv2.MORPH_OPEN,np.ones((3,3)))
        n,lab,st,_=cv2.connectedComponentsWithStats(strings.astype(np.uint8));keep=[i for i in range(1,n) if st[i,4]>400];strings=np.isin(lab,keep).astype(np.float32)
        strings=cv2.dilate(strings,np.ones((3,3)))
        strings=cv2.GaussianBlur(strings,(3,3),0)
    fab_a=a*(1-hanger)*(1-strings)
    m=fab_a>0.9
    print(name,'top',top,'fabric mean lum',lum[m].mean())
    g=lum/lum[m].mean()*0.74
    g=np.clip(g,0,1)
    def save(rgb,alpha,fn):
        rgb=rgb*(alpha[...,None]>0.003); rgba=np.dstack([rgb[...,2],rgb[...,1],rgb[...,0],alpha])
        Image.fromarray((np.clip(rgba,0,1)*255).astype(np.uint8),'RGBA').save(fn,optimize=True)
    gray=np.dstack([g,g,g])
    save(gray,fab_a,f'../assets/img/{name}_fabric.png')
    save(out,a*hanger,f'../assets/img/{name}_hanger.png')
    if name=='front':
        ms=strings>0.9; sg=np.clip(lum/lum[ms].mean()*0.74,0,1); save(np.dstack([sg,sg,sg]),a*strings,'../assets/img/front_strings.png')
    save(out,a,f'/tmp/offday-ref/{name}_cut.png')
