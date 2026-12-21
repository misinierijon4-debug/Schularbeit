import sys,time; sys.path.insert(0,'.')
import numpy as np, cv2
from spark import sky, bl, post, shots
sh=shots.s6(); D=np.full((270,480),1e5,np.float32); A=np.zeros((270,480),np.float32); ims=[]
for i in (100,124,167): o=sky.render(D,A,sh.cam[i+1],float(sh.lens[i+1]),(sh.f0+i)/24.,float(sh.g['front'][i+1])); ims.append((post.finish(cv2.resize(o[...,4:],(960,540)),grain=0,tint=None,exposure=.1)[...,::-1]*255).astype(np.uint8) if False else (post.finish(cv2.resize(o[...,4:],(960,540)),0,.1,((.96,1,1.02),(1.04,1,.95)),0)[...,::-1]*255).astype(np.uint8))
o=sky.render(D,A,bl.look((-2.6,9.6,1.2),(-1,-12,1.2)),19,20.,0); ims.append((post.finish(cv2.resize(o[...,4:],(960,540)),0,.1,None,0)[...,::-1]*255).astype(np.uint8))
cv2.imwrite('/tmp/claude-0/s/476693979476/scratchpad/bench/sky.jpg',np.vstack([np.hstack(ims[:2]),np.hstack(ims[2:])]))
