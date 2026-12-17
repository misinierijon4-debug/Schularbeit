#!/usr/bin/env python3
"""Separate audio revision for The Creation. Sound only, original 24-fps cue grid.
Input voices are the preserved accented MP3s; all foley, ticks and room samples
come from the original cut. No synthesis, timeline changes or third-party calls.
"""
import argparse
import hashlib
import json
import re
import subprocess as sp
from pathlib import Path

import numpy as np
from scipy import ndimage, signal

P = Path(__file__).resolve().parent.parent
OUT = P / 'out'
PRIVATE = OUT / 's1-audio-private'
SOURCE = PRIVATE / 'quelle'
arg = argparse.ArgumentParser(description=__doc__)
arg.add_argument('--original',type=Path,default=SOURCE/'Szene-1-ElevenLabs-Deutscher-Akzent.mp4',
                 help='Originaler deutscher Akzent-Export (wird nur gelesen, SHA-geprüft).')
arg.add_argument('--takes',type=Path,default=(SOURCE/'stimmen' if (SOURCE/'stimmen').is_dir() else P/'public'/'stimmen'),
                 help='Ordner mit den schon vorhandenen 15 Original-MP3s. Kein Netzaufruf.')
arg.add_argument('--stage-only',action='store_true',help='Separate Kandidatendatei; aktuellen Ton nicht überschreiben.')
args=arg.parse_args()
ORIGINAL = args.original.expanduser().resolve()
TAKES = args.takes.expanduser().resolve()
PRIVATE.mkdir(parents=True,exist_ok=True)
CUTMAP = P / 'src' / 'Schnitt.ts'
TIMING = P / 'zeiten.json'
RATE, FPS, PREROLL = 48000, 24, 8
SPF = RATE // FPS
SCENE_SHOTS = [2, 3, 4, 5, 9, 10, 11, 14, 15, 17, 19, 21, 23]
EMPHASIS = [0, -.3, -.6, 0, -.5, -.8, .5, 2.2, .6, 1.6, -1.3, -.4, -1]
SOURCE_SHA = 'd1dfaffdf0861a37ea682dec3d0a3930dcf6386984872ca9ef53103be7580af6'
TIMING_SHA = '741837b2faed09882df983ff10c0f188535e33abeba56a455f7322d1cf166799'
assert hashlib.file_digest(ORIGINAL.open('rb'), 'sha256').hexdigest() == SOURCE_SHA
assert hashlib.file_digest(TIMING.open('rb'), 'sha256').hexdigest() == TIMING_SHA
maptext = CUTMAP.read_text()
starts = json.loads(re.search(r'export const start:[^=]+=\s*(\[[^\]]+\])', maptext)[1])
cuts5 = json.loads(re.search(r'export const cuts5\s*=\s*(\{[^}]+\})', maptext)[1])
exit_local = int(re.search(r'export const abgang\s*=\s*(\d+)', maptext)[1])
assert len(starts) == 26 and starts[-1] == 3727
LENGTH = starts[-1] * SPF
words = json.loads(TIMING.read_text())['neu']
q = lambda n: round(n * RATE)
f2s = lambda n: round(n * SPF)
db = lambda x: 20 * np.log10(max(float(x), 1e-12))
gain = lambda d: 10 ** (d / 20)

def decode(p: Path, int16=False):
    mode, kind = ('s16le', 'pcm_s16le') if int16 else ('f32le', 'pcm_f32le')
    cmd = ['ffmpeg','-v','error','-nostdin','-i',str(p),'-map','0:a:0',
           '-vn','-ac','1','-ar',str(RATE),'-c:a',kind,'-f',mode,'pipe:1']
    a = np.frombuffer(sp.check_output(cmd), '<i2' if int16 else '<f4')
    return a.astype(np.float32) / 32768 if int16 else a.copy()

def band(x, bounds, btype, order=2):
    sos = signal.butter(order, bounds, btype=btype, fs=RATE, output='sos')
    return signal.sosfiltfilt(sos, x).astype(np.float32)

def ramps(x, ms):
    n = min(len(x)//2,q(ms/1000))
    y = x.copy()
    if n:
        s = np.linspace(0,1,n,dtype=np.float32)
        y[:n] *= s; y[-n:] *= s[::-1]
    return y

def approximate_rms(x, n):
    return np.sqrt(np.maximum(ndimage.uniform_filter1d(x*x,n,mode='constant'),1e-12))

def source_take(file):
    a = decode(TAKES/f'{file}.mp3', int16=True)
    # Same zero-phase 65-Hz rumble rejection as the approved version.
    X,f = np.fft.rfft(a), np.fft.rfftfreq(len(a),1/RATE)
    return np.fft.irfft(X/(1+(65/np.maximum(f,1e-6))**4)**.5,n=len(a)).astype(np.float32)

def dialogue(n,name):
    x = source_take(name)
    w = [list(r) for r in words[name]]
    if n==6:
        t,d=3.78,.25; p,r=q(t),RATE//50; s=np.linspace(0,1,r,dtype=np.float32)
        x=np.concatenate((x[:p-r],x[p-r:p]*(1-s),np.zeros(q(d),np.float32),x[p:p+r]*s,x[p+r:]))
        w = [[word,a+d*(a>t),b+d*(b>t)] for word,a,b in w]
    if n==4:
        t,u=11.80,12.56; p,k,r=q(t),q(u),RATE//50; s=np.linspace(0,1,r,dtype=np.float32)
        x=np.concatenate((x[:p-r],x[p-r:p]*(1-s)+x[k-r:k]*s,x[k:]))
        w = [[word,a-(u-t)*(a>t),b-(u-t)*(b>t)] for word,a,b in w]
    lead = max(0,w[0][1]-.10)
    x = ramps(x[q(lead):q(lead)+q(w[-1][2]-lead+.32)],8)
    rms = approximate_rms(x,4800)
    reference_level = np.sqrt((rms[rms>rms.max()*.18]**2).mean())
    return x*gain(EMPHASIS[n-1])*(5300/32768)/reference_level, (w[0][1]-lead,w[-1][2]-lead)

def add(bus, at, x):
    off=max(0,-at); origin=max(0,at); n=max(0,min(len(bus)-origin,len(x)-off))
    bus[origin:origin+n] += x[off:off+n]

orig=decode(ORIGINAL)
assert abs(len(orig)-LENGTH)<=1024,(len(orig),LENGTH)
orig=np.pad(orig,(0,max(0,LENGTH-len(orig))))[:LENGTH].copy()
dry=np.zeros(LENGTH,np.float32); wet=np.zeros((LENGTH,2),np.float32)
ranged=[]

def pan(x,p):
    a=(p+1)*np.pi/4
    return np.stack((x*np.cos(a),x*np.sin(a)),axis=1)*np.sqrt(2)

def evidence(a,x,tag):
    # A narrow normalized correlation window against the independently decoded published master
    # verifies the real take, cut and sample onset; no estimator result drives picture timing.
    mod = band(x,(170,3500),'bandpass')
    step = 4; j=q(.040)
    p0=max(0,a-j); p1=min(LENGTH,a+len(x)+j)
    probe=band(orig[p0:p1],(170,3500),'bandpass')[::step]
    test=mod[::step]
    c=signal.fftconvolve(probe,test[::-1],mode='valid')
    jj=int(c.argmax())
    fragment=probe[jj:jj+len(test)]
    dot=float(np.dot(fragment,test))
    similarity=dot/(float(np.linalg.norm(fragment))*float(np.linalg.norm(test))+1e-12)
    alignment=(p0+jj*step-a)*1000/RATE
    assert similarity>(.72 if tag.startswith('S1-X') else .985),(tag,similarity,alignment)
    assert abs(alignment)<3.0,(tag,similarity,alignment)
    return round(similarity,6),round(alignment,4)

for i,s in enumerate(SCENE_SHOTS,1):
    name=next(k for k in words if k.startswith(f'S1-{i:02}_'))
    actor=name.split('_',1)[1]
    a=f2s(starts[s]+PREROLL)
    x,(first,last)=dialogue(i,name)
    similarity,alignment=evidence(a,x,name)
    add(dry,a,x)
    # Voices retain their character. EQ is gentle and broadband amplitude only; no pitch/tempo changes.
    # Small reflected paths draw a room around the clean center without smearing consonants.
    colored=x.copy()
    colored += band(x,(1550,3300),'bandpass')*{'VICTOR':.10,'VANCE':.065,'ASSISTANT':.103}[actor]
    ss=band(x,(5550,9200),'bandpass')
    deess=np.clip(1-.043/approximate_rms(ss,q(.018)),0,.43)
    colored-=ss*deess
    env=approximate_rms(colored,q(.059))
    comp=np.power(10,np.minimum(0,(-19-20*np.log10(env))*.21)/20).astype(np.float32)
    colored*=comp
    colored*=gain({'VICTOR':.1,'VANCE':-.15,'ASSISTANT':.45}[actor])
    center={'VICTOR':0.,'VANCE':-.115,'ASSISTANT':.112}[actor]
    add(wet,a,pan(colored,center))
    reflect=band(colored,(370,4100),'bandpass')
    add(wet,a+q(.013),pan(reflect*.031,-center*.5-.19))
    add(wet,a+q(.028),pan(reflect*.016,-center*.5+.17))
    ranged.append({'id':name,'shot':f'1.{s:02}','take_start_sample':a,
                   'first_word_sec':round(a/RATE+first,6),'last_word_sec':round(a/RATE+last,6),
                   'corr_against_original_master':similarity,'measured_lag_ms_no_shift_applied':alignment})

def breath(tag,shot,frame,x,y,level,panpos,label):
    a=f2s(starts[shot]+frame)
    voice=ramps(source_take(tag)[q(x):q(y)],25)
    voice=voice*(level/32768)/np.sqrt((voice**2).mean())
    co,lag=evidence(a,voice,tag)
    add(dry,a,voice);add(wet,a,pan(voice*gain(.5),panpos))
    ranged.append({'id':tag,'shot':f'1.{shot:02}','take_start_sample':a,
                   'source_slice_sec':[x,y],'character_sound':label,
                   'corr_against_original_master':co,'measured_lag_ms_no_shift_applied':lag})

breath('S1-X2_ASSISTANT',16,90,.95,1.6,3600,.07,'OOF')
breath('S1-X1_V-1',20,2,.04,.56,520,-.05,'short breath')
breath('S1-X1_V-1',20,23,1.04,1.92,1500,-.035,'deep breath')
breath('S1-X1_V-1',20,43,2.24,2.94,950,-.025,'strained breath')

# Recover original Foley and tones without the dialogue. AAC and limiting leave voice traces
# only in the difference under the voices; a syllable-aware duck takes those out.
residual=orig-dry
voice_power=approximate_rms(dry,q(.024))
voice_hold=ndimage.gaussian_filter1d(ndimage.maximum_filter1d(voice_power,size=q(.024)),q(.003))
duck=1-.94*np.clip((voice_hold-.005)/.040,0,1)
# Original residual at these independently confirmed hard-contact frames is a real
# transient (it jumps more than 19 dB over the surrounding residual). Preserve that
# short attack even when the voice bus is active; do not release the gate between words.
for shot,local,floor,tails in ((5,cuts5['schalter'][0]+15,.88,.081),(17,15,.65,.061)):
    a=f2s(starts[shot]+local)
    tt=np.arange(q(tails))/RATE
    accent=np.minimum(1.,tt/.002)*np.maximum(0,1-tt/tails)**.75*floor
    duck[a:a+len(tt)]=np.maximum(duck[a:a+len(tt)],accent)
fx=band(residual,44,'highpass')*duck.astype(np.float32)
fx*=gain(-.6)
fx_pan=np.zeros(LENGTH,np.float32)
moments=[]

def contact(shot,local,name,level,p,tail):
    f=starts[shot]+local; a=f2s(f); n=min(q(tail),LENGTH-a)
    # Shape the existing transient in place; avoid doubling or moving a physical contact.
    t=np.arange(n)/RATE
    trem=1-np.clip(t/tail,0,1)
    ramp=np.minimum(1,t/.002)
    fx[a:a+n]*=1+(gain(level)-1)*ramp*trem
    fx_pan[a:a+n]+=p*ramp*trem
    moments.append({'cue':name,'shot':f'1.{shot:02}','frame_24fps':f,'time_sec':round(f/24,6),'method':'existing practical transient enhanced in place','gain_db_at_onset':level})

contact(5,cuts5['schalter'][0]+15,'V-2 switch latch',1.7,.16,.16)
contact(5,cuts5['taste']+9,'ENTER key bottoms out',1.55,.075,.15)
# The low bench impact at 1.08/44 is already intact in the original; keep gain and position.
contact(8,44,'forearm catches the medical bench',0,0,.16)
for f in [18,32,49,63,91,104]:
    contact(12,f,'chair/cloth shifts under weight',1.1,-.095,.14)
contact(13,18,'chair/hand knock',1.35,-.10,.18)
contact(16,92,'physical stumble',1.0,.048,.18)
contact(16,118,'foot lands after stumble',1.15,.015,.24)
contact(17,15,'palm contact under line',1.7,.09,.15)
contact(18,1,'diagnostic cue A',-.25,.043,.20)
contact(18,7,'diagnostic cue B',-.4,.043,.22)
for f in [2,9,17,24,32]:
    contact(21,exit_local+f,'shoe weight along exit',1.05, .08-.18*f/32,.14)
contact(21,exit_local+42,'door closes',1.3,-.19,.34)

# Small console ticks selected from the real opening keyboard stem and retimed only as effects.
# No modification to original recording or to visual/voice keyframes.
def key_sample(frame):
    y=fx[f2s(frame):f2s(frame)+q(.067)]
    y=ramps(band(y,(730,3580),'bandpass'),2.6)
    return y/max(abs(y).max(),.0001)
for j,(lf,src,vol) in enumerate(zip([5,17,31,39,53,59],[15,28,36,49,63,76],[-36,-34,-33,-32,-35,-30])):
    f=starts[6]+lf
    a=f2s(f); y=key_sample(src)*gain(vol)
    add(fx,a,y)
    fx_pan[a:a+len(y)]+=.12*np.sin(np.linspace(0,np.pi,len(y)))**2
    moments.append({'cue':'soft console progress tick','shot':'1.06','frame_24fps':f,'time_sec':round(f/24,6),'method':f'actual original key transient, intro frame {src}; filtered and level-matched','peak_dBFS_before_master_trim':vol})

# A low room bed sampled from the empty lab after the closing door; steady under dialogue.
# Even crossfades are deliberately longer than one mains cycle. Side component remains mono-safe.
quiet=band(orig[q(139.50):q(141.58)],(74,850),'bandpass')
quiet-=quiet.mean(); n=q(.230); stride=len(quiet)-n; ramp=np.linspace(0,1,n,dtype=np.float32)
room=np.zeros(LENGTH+len(quiet),np.float32)
room[:len(quiet)]=quiet
for k in range(stride,LENGTH,stride):
    room[k:k+n]=room[k:k+n]*(1-ramp)+quiet[:n]*ramp
    room[k+n:k+len(quiet)]=quiet[n:]
room=room[:LENGTH];rms=np.sqrt(np.mean(room[SPF:-SPF]**2))
assert .00015<rms<.050,('quiet donor level',rms)
room=ramps(room/rms*gain(-46.5),280)
room *= .88+.12*duck
widen=band(room,(156,740),'bandpass')
side=(np.roll(widen,q(.019))-np.roll(widen,q(.032)))*.075
wet[:,0]+=room+side;wet[:,1]+=room-side
fx_pan=np.clip(fx_pan,-.26,.24)
wet[:,0]+=fx*np.sqrt(2)*np.cos((fx_pan+1)*np.pi/4)
wet[:,1]+=fx*np.sqrt(2)*np.sin((fx_pan+1)*np.pi/4)
assert np.isfinite(wet).all() and np.isfinite(dry).all()

# Master audition and archive are exact-length lossless PCM. Master gain is static after
# selection from loudness/true-peak measurements, so the planned actor dynamics remain intact.
def pcm(path,frames):
    arr=np.asarray(frames,dtype='<f4')
    c=1 if arr.ndim==1 else arr.shape[1]
    sp.run(['ffmpeg','-v','error','-nostdin','-y','-f','f32le','-ar',str(RATE),'-ac',str(c),'-i','pipe:0',
            '-c:a','pcm_s24le',str(path)],input=arr.tobytes(),check=True)
def measure(path):
    p=sp.run(['ffmpeg','-hide_banner','-nostdin','-i',str(path),'-vn','-af','ebur128=peak=true:framelog=verbose',
              '-f','null','-'],capture_output=True,text=True,check=True)
    s=p.stderr.rsplit('Integrated loudness:',1)[-1]
    read=lambda k:float(re.search(r'(?m)^\s*'+k+r':\s*(-?\d+\.\d+)',s)[1])
    return {'LUFS_I':read('I'),'LRA_LU':read('LRA'),'true_peak_dBTP':read('Peak')}

p=PRIVATE/'premaster.wav'
peak1=float(abs(wet).max())
if peak1>.89:wet*=.89/peak1
pcm(p,wet)
before=measure(p)
trim=min(-17.7-before['LUFS_I'],-1.65-before['true_peak_dBTP'])
wet*=gain(trim)
t=PRIVATE/'mix-final-candidate.wav';pcm(t,wet)
after=measure(t)
probe=json.loads(sp.check_output(['ffprobe','-v','error','-show_entries','stream=sample_rate,channels,duration_ts,codec_name','-of','json',str(t)]))['streams'][0]
assert probe['duration_ts']==LENGTH and probe['codec_name']=='pcm_s24le' and probe['sample_rate']==str(RATE) and probe['channels']==2
assert after['true_peak_dBTP']<=-1.45 and -21<after['LUFS_I']<-16
assert len(ranged)==17
mix=OUT/('Szene-1-Revision-Ton-stage.wav' if args.stage_only else 'Szene-1-Revision-Ton.wav');t.replace(mix)
pcm(PRIVATE/'dialogue-cut-map-dry.wav',dry)
original=measure(ORIGINAL)
p.unlink(missing_ok=True)
qc={'file':mix.name,'sha256':hashlib.file_digest(mix.open('rb'),'sha256').hexdigest(),
    'frames_at_24fps':starts[-1],'samples':LENGTH,'sample_rate':RATE,'channels':2,'duration_sec':LENGTH/RATE,
    'source_picture_sha256':SOURCE_SHA,'source_word_map_sha256':TIMING_SHA,
    'voice_assets_reused':15,'line_count':13,'reaction_regions':4,'new_voice_or_synthesized_fx':False,
    'source_loudness':original,'final_loudness':after,'static_master_trim_db':round(trim,3),
    'ear_check':'Not personally audible via this review surface. Digital decode, spectrum, exact audiovisual cue map and waveform alignment checked independently.',
    'audio_events':moments,'voices':ranged,
    'edit_policies':{'preserve_cut_word':'4 original duplicate Ours removed at source 11.80–12.56 s',
      'preserve_deliberate_pause':'6 original silence inserted at source 3.78 s, duration 0.25 s',
      'sound_sources':'accented takes, foley/quiet room and loading tick donors from original authorized Scene 1 only',
      'dialogue_timing_changed':False,'music':False}}
log=OUT/('S1-Audio-stage-QC.json' if args.stage_only else 'S1-Audio-QC.json'); tmp=PRIVATE/'audio-qc.tmp';tmp.write_text(json.dumps(qc,indent=2,ensure_ascii=False)+'\n');tmp.replace(log)
print(json.dumps({k:qc[k] for k in ['file','sha256','samples','duration_sec','source_loudness','final_loudness','static_master_trim_db']},indent=2))
print('Minimum verified voice correlation with the independent original AAC mix: ',min(x['corr_against_original_master'] for x in ranged))
