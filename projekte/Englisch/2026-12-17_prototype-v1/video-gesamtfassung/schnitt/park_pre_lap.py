#!/usr/bin/env python3
"""A small original S2→S3 sound bridge, not music or sampled wildlife."""
from pathlib import Path
import numpy as np
from scipy import signal
from scipy.io import wavfile

SR=48000
LEAD=.72
DURATION=4.46

def make(out):
    n=round(SR*DURATION); t=np.arange(n)/SR
    rng=np.random.default_rng(180012)
    def sig(lo,hi):
        raw=rng.standard_normal(n)
        y=signal.sosfilt(signal.butter(3,[lo,hi],fs=SR,btype='bandpass',output='sos'),raw)
        return y/(np.std(y)+1e-12)
    def gauss(c,s): return np.exp(-.5*((t-c)/s)**2)
    def smooth(x): x=np.clip(x,0,1); return x*x*(3-2*x)
    env=smooth(t/.50)*smooth((DURATION-t)/.86)
    air=sig(170,830); l=.74*air+.26*sig(190,840);r=.70*air+.3*sig(170,790)
    s=np.stack((l,r),axis=1)*(.0014+.0017*gauss(.78,.33)+.0015*gauss(2.48,.75))[:,None]
    # Two distinct, asymmetric leaf movements, rather than a repeating wind bed.
    for c,sd,g,pan in ((.57,.14,.006,-.34),(1.05,.26,.004,.09),(2.49,.33,.004,-.18)):
        rs=sig(1300,6200)
        amp=g*gauss(c,sd)*(1+.18*np.sin(32*t+2*np.sin(t*5)))
        s+=np.stack([rs*amp*(1-pan), np.roll(rs,11)*amp*(1+pan)],axis=1)
    # Distant descending chirrup; slight breath and irregular pitch avoid a clean UI beep.
    # First phrase reads through the original last black frames. Second arrives with the park.
    for on,secs,f1,f2,g,pan in ((.45,.115,2830,2280,.012,.34),(.675,.073,2590,2730,.007,.28),(1.88,.17,2920,2220,.014,-.15),(2.10,.086,2580,2770,.007,-.16)):
        nn=round(SR*secs); u=np.arange(nn)/SR; phase=2*np.pi*np.cumsum(f1+(f2-f1)*(u/secs)**1.35+55*np.sin(26*u)+19*np.sin(127*u))/SR
        e=np.sin(np.pi*np.minimum(1,u/secs))**1.7; chirp=g*e*(np.sin(phase)+.10*np.sin(2.01*phase)+.038*np.sin(3*phase))
        p=round(on*SR)
        s[p:p+nn,0]+=chirp*(1-pan); s[p+19:p+19+nn,1]+=chirp*(1+pan)
    s*=env[:,None]
    peak=max(abs(s.ravel())); s*=10**(-28/20)/peak
    wavfile.write(out,SR,np.round(s*32767).astype('<i2'));return out

if __name__=='__main__':
    import argparse
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('out',type=Path);args=p.parse_args();make(args.out)
