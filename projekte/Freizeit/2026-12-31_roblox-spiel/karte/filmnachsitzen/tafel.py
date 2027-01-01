"""Software-Renderer für die Kreidegeometrie und den Filmrahmen."""
from PIL import Image,ImageDraw,ImageFont
import numpy as np,sys,os
from scipy.ndimage import gaussian_filter
W,H=1600,900
y,x=np.mgrid[-1:1:900j,-1:1:1600j]
rng=np.random.default_rng(424)
def noise(w,h):
    a=rng.normal(size=(h,w)).astype('f')
    return np.asarray(Image.fromarray(a).resize((W,H),Image.Resampling.BICUBIC))
grain=noise(W,H)
v=np.clip(1-.32*x*x-.38*y*y,.18,1)
def finish(im,i):
    im=im.resize((W,H)).convert('RGB')
    d=ImageDraw.Draw(im)
    d.rectangle((0,0,W,44),fill='black')
    d.rectangle((0,783,W,H),fill='black')
    txt=open(f'{i}.txt').readline().strip()
    font=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',43)
    d.text((800,838),txt,font=font,anchor='mm',fill='#eeeae0')
    im.save(f'Roan-{i:02}.jpg',quality=96)
for i in range(1,11):
    if 'film' in sys.argv:
        if i in (6,7,8,10) and os.path.exists(f'{i}.png'):
            a=np.array(Image.open(f'{i}.png').convert('RGB').resize((W,H)),float)
            # Kanten erhalten und das Abtastrauschen der dunklen Flächen dämpfen.
            local=gaussian_filter(a,(1.4,1.4,0))
            var=gaussian_filter((a-local)**2,(1.6,1.6,0)).mean(axis=2,keepdims=True)
            a=local+(a-local)*np.clip((var-60)/750,.18,1)
            a=a*(.54+.56*v[:,:,None])+np.maximum(0,gaussian_filter(a,(12,12,0))-100)*.25+grain[:,:,None]*1.65
            finish(Image.fromarray(np.clip(a,0,255).astype('uint8')),i)
        continue
    a=(26+4*noise(6,5)+2*noise(14,90)+1.7*noise(75,60)+grain*4+2*noise(270,265))*v
    bg=a[:,:,None]*[.86,.97,1]
    if i in (6,7,8,10):bg*=0
    for gold in (False,True):
        z=Image.new('L',(W*2,H*2));d=ImageDraw.Draw(z)
        for X,Y,U,V,w in np.loadtxt(f'{i}.txt',skiprows=2):
            if (w<0)!=gold:continue
            w=abs(w)
            for k in range(8):
                dx,dy=rng.normal(0,w*.24,2)
                pts=[]
                N=max(2,int(np.hypot(U-X,V-Y)/9))
                for t in np.linspace(0,1,N+1):
                    pts.append((2*(X+t*(U-X)+dx+rng.normal(0,.79)),2*(Y+t*(V-Y)+dy+rng.normal(0,.79))))
                d.line(pts,fill=int(rng.integers(148,244)),width=max(1,int(w*rng.uniform(.25,1.22))),joint='curve')
        if gold and i!=1:continue
        q=np.asarray(z.resize((W,H),Image.Resampling.LANCZOS),float)
        ink=q*np.clip(1.06+grain*.23+noise(700,430)*.15,.1,1.45)
        ink+=.24*gaussian_filter(q,4)+(.6 if gold else .055)*gaussian_filter(q,19)
        bg+=ink[:,:,None]*([1.34,.82,.19] if gold else [1,.994,.97])
    im=Image.fromarray(np.clip(bg,0,255).astype('uint8'))
    if i in (6,7,8,10):im.save(f'tafel{i}.png')
    else:finish(im,i)
