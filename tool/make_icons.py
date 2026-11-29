# Generates the launcher icons (Android, iOS, web) from the hoodie layers.
from PIL import Image, ImageDraw, ImageFilter
import numpy as np, glob
def L(n): return np.asarray(Image.open(f'assets/img/{n}.webp').convert('RGBA')).astype(np.float32)/255
fab,st,hg=L('front_fabric'),L('front_strings'),L('front_hanger')
def tint(a,c,k=0.25):
    rgb=np.clip(a[...,:1]*(c/0.74+k)-0.74*k,0,1); return np.dstack([rgb,a[...,3:]])
out=np.zeros(fab.shape)
for l in [tint(fab,np.array([107,69,47])/255),tint(st,np.array([.97,.96,.94]),0),hg]:
    a=l[...,3:]; out[...,:3]=out[...,:3]*(1-a)+l[...,:3]*a; out[...,3:]=out[...,3:]+a*(1-out[...,3:])
hood=Image.fromarray((out*255).astype(np.uint8),'RGBA')
def icon(sz):
    S=1024; im=Image.new('RGBA',(S,S),(245,240,233,255)); d=ImageDraw.Draw(im)
    ly=int(S*0.17); d.line((0,ly,S,ly),fill=(159,155,149,255),width=10)
    h=hood.resize((int(S*0.64),int(S*0.64/0.75)),Image.LANCZOS)
    x=(S-h.width)//2; y=ly-int(h.height*0.047)
    sh=Image.new('RGBA',h.size,(60,45,30,0)); sh.putalpha(h.split()[3].point(lambda v:int(v*0.3)))
    sh=sh.filter(ImageFilter.GaussianBlur(14)); im.alpha_composite(sh,(x+18,y+22)); im.alpha_composite(h,(x,y))
    return im.convert('RGB').resize((sz,sz),Image.LANCZOS)
for dpi,sz in dict(mdpi=48,hdpi=72,xhdpi=96,xxhdpi=144,xxxhdpi=192).items():
    icon(sz).save(f'android/app/src/main/res/mipmap-{dpi}/ic_launcher.png')
for p in glob.glob('ios/Runner/Assets.xcassets/AppIcon.appiconset/*.png'):
    icon(Image.open(p).size[0]).save(p)
for s,fn in [(192,'web/icons/Icon-192.png'),(512,'web/icons/Icon-512.png'),(32,'web/favicon.png'),(192,'web/icons/Icon-maskable-192.png'),(512,'web/icons/Icon-maskable-512.png')]: icon(s).save(fn)
icon(512).save('/tmp/offday-icon-preview4.png')
