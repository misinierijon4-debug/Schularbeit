#!/usr/bin/env python3
"""One locally synthesized dry vinyl/paper scrape on Scene 3's frame 3424.
No external samples or requests. File begins at the cut; it is not padded.
"""
import argparse
from pathlib import Path
import numpy as np
from scipy.signal import butter,sosfilt
from scipy.io.wavfile import write
SR=48000; N=round(.229*SR)
def scratch():
    rng=np.random.default_rng(3499); t=np.arange(N)/SR
    # Time-warp textured material: a fast pull against the groove, falling in pitch
    # as the hand checks the motion. Irregular close ticks rather than a stock whistle.
    raw=rng.normal(size=N+7000); base=np.arange(len(raw));
    x=np.cumsum(1.48*np.exp(-t*8.6)+.17+.115*np.sin(2*np.pi*7.7*t)+.06*np.sin(2*np.pi*18.1*t+.6));
    fiber=sosfilt(butter(2,[490,6700],btype='bandpass',fs=SR,output='sos'),raw)
    drag=np.interp(x,base,fiber); drag/=np.std(drag)
    bins=[]
    for fv,rate in [(300,12.5),(740,19),(1810,24)]:
        center=fv*(1.62*np.exp(-t*12)+.69)*(1+.045*np.sin(2*np.pi*28*t+fv));p=np.cumsum(center)/SR
        bins.append(np.sin(p*2*np.pi)*np.exp(-t*rate))
    arc=np.clip(t/.012,0,1)**1.35*(.8*np.exp(-t*7.)+.24*np.exp(-.5*((t-.069)/.028)**2));arc*= np.minimum(1,np.maximum(0,(t[-1]-t)/.029))**1.5
    rough=(.60+.25*np.sin(2*np.pi*(37*t-80*t*t))+.14*np.sin(2*np.pi*64*t+.5));
    core=(.314*drag*rough+.11*bins[0]+.14*bins[1]+.025*bins[2])*arc
    # Physical grain at two changing contact points; decay ends before the camera settles.
    for at,fv,g,pan in [(0.007,2440,.030,-.11),(.035,1350,.02,-.05),(.066,850,.019,.02),(.119,650,.011,.11)]:
        u=np.maximum(0,t-at); pluck=np.sin(2*np.pi*(fv*u-4000*u*u))*np.exp(-u*(47+fv/48))*(t>=at)*np.minimum(1,u/.0018)
        core+=g*pluck*arc
    amb=sosfilt(butter(2,[520,2600],btype='bandpass',fs=SR,output='sos'),core)
    delay=lambda f,n:np.pad(f,(n,0))[:-n]
    y=np.column_stack([core*.964+.069*delay(amb,13),core*.91+.104*delay(amb,23)])
    y*=10**(-22.8/20)/abs(y).max();y*=np.minimum(1,np.maximum(0,(t[-1]-t)/.008))[:,None]
    return y
if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('out',type=Path);o=p.parse_args();write(o.out,SR,np.round(scratch()*(2**31-1)).astype(np.int32))
