#!/usr/bin/env python3
"""Per-frame visual QA on the decoded MP4. Python 3, FFmpeg/ffprobe, Pillow, NumPy.

  python3 tools/s4_frame_review.py build out/final.mp4 --cues src/s4-cues.json --out out/review/final
  python3 tools/s4_frame_review.py build part.mp4 --cues src/s4-cues.json --offset 96 --out out/review/part
  python3 tools/s4_frame_review.py mark out/review/final --range 0:15 --mode board --verdict fix --reviewer QC --note 'At f12 thumb intersects ...'
  python3 tools/s4_frame_review.py status out/review/final

All indices and both ends of a range are zero-based, inclusive, in the complete scene. No synthetic fps conversion.
Mode board = every frame on a labeled board; native = original opened, sequence = adjacent-frame movement
comparison, motion = actual real-time playback. Critical S4 action must have adjacent-frame or real-time review
for its whole span and at least three neighboring native PNGs opened. Exit 2 = evidence incomplete / blockers.
For a short cut-out the offset is the original global number of its first decoded frame. Use a NEW out folder per
export/range. Machine checks never mark anything as seen. A review entry only documents work a reviewer actually did.
"""
import argparse
import contextlib
import io
import tempfile
import bisect
import csv
import hashlib
import json
import os
import re
import subprocess as sp
import sys
from fractions import Fraction
from pathlib import Path
from urllib.parse import quote, unquote

import numpy as np
from PIL import Image, ImageDraw, ImageFont

FPS, W, H = 24, 320, 180
COLS, ROWS, LABEL, GAP = 4, 4, 25, 4
BATCH = ROWS*COLS
FREEZE_MIN = 20  # frames of negligible *local* and total motion; shot-specific intentional holds below
KINDS = {'blank','flat','freeze','flash','missing_title'}
# A regularly spaced sample must not excuse missing the few frames where fingers actually meet a prop.
CRITICAL_S4 = {2:'pacing/feet',3:'lapels',4:'book/desk',5:'turn',6:'eyes into light',10:'turn/eyelines',13:'phone grip',14:'phone hand-off',21:'hope/eyes',23:'facial turn',24:'hand/cable',27:'unplug/spark',28:'LED dies',29:'screen loss',30:'slow blink',32:'grip/seat',33:'blazer handover',34:'lapels',36:'breath',38:'laptop lifted',43:'faces/eyelines',45:'key/finger',46:'lighting change',47:'exit/feet',48:'dark face',49:'crouch/faces',50:'lid closure'}
FMT = 's4-visual-review/1'

def die(s): raise ValueError(s)
def writej(path,obj):
    # Status can be refreshed by independent artists; readers must never see half-written JSON.
    with tempfile.NamedTemporaryFile('w',dir=path.parent,prefix='.'+path.name+'.',delete=False) as t:
        t.write(json.dumps(obj,indent=2,ensure_ascii=False)+'\n'); tmp=t.name
    os.replace(tmp,path)
def readj(path): return json.loads(path.read_text())
def sha(path):
    with path.open('rb') as f: return hashlib.file_digest(f,'sha256').hexdigest()
def tc(n):
    s,f=divmod(n,FPS); return f'{s//60:02}:{s%60:02}:{f:02}'
def intervals(values):
    result=[]
    for i in sorted(set(values)):
        if result and result[-1][1]==i-1: result[-1][1]=i
        else: result.append([i,i])
    return result

def parse_range(s):
    if not re.fullmatch(r'\d+(:\d+)?',s): die('frame range must be a nonnegative frame or FIRST:LAST inclusive')
    a,*b=map(int,s.split(':')); b=b[0] if b else a
    if b<a: die('range end before start')
    return a,b

def read_probe(path):
    cmd=['ffprobe','-v','error','-threads','2','-select_streams','v:0','-show_entries','stream=width,height,time_base,r_frame_rate,avg_frame_rate,codec_name,nb_frames:frame=best_effort_timestamp','-show_streams','-show_frames','-of','json',str(path)]
    result=json.loads(sp.check_output(cmd)); streams=result.get('streams',[])
    if len(streams)!=1: die('exactly one selected video stream required')
    s=streams[0]; pts=[int(f['best_effort_timestamp']) for f in result.get('frames',[])]; tb=Fraction(s['time_base'])
    if not pts or any(Fraction(s[k])!=FPS for k in ('r_frame_rate','avg_frame_rate')): die('input must be native 24 fps with real decoded frames')
    for i,p in enumerate(pts):
        if (i and p<=pts[i-1]) or abs((p-pts[0])*tb-Fraction(i,FPS))>min(tb/2,Fraction(1,2*FPS)):
            die(f'input presentation timestamp gap/drift at local frame {i}; no duplicated/resampled screenshots permitted')
    if s.get('nb_frames') not in (None,'N/A') and int(s['nb_frames'])!=len(pts): die('container vs decoded frame count mismatch')
    return s,pts

def cue_map(path,scene):
    c=readj(path); starts=c.get('starts'); ds=c.get('durations')
    if not isinstance(starts,list) or not isinstance(ds,list) or not starts or len(starts)!=len(ds): die('expected cue JSON with starts[], durations[], fps, length')
    if c.get('fps')!=FPS or any(type(n)!=int or n<0 for n in starts) or any(type(n)!=int or n<=0 for n in ds): die('bad fps, shot start or shot duration')
    if starts[0]!=0 or [a+d for a,d in zip(starts,ds)]!=starts[1:]+[c.get('length')]: die('shot map is not exactly contiguous')
    if scene==4 and len(ds)!=51: die('S4 delivery map must include precisely 51 script shots')
    return starts,ds

def rulebook(scene,starts,ds,infile):
    result=[]
    def add(kind,shot,lo,hi,reason):
        a,b=starts[shot-1],ds[shot-1]; lo=max(0,lo); hi=min(b-1,hi)
        if hi>=lo: result.append(dict(kind=kind,first=a+lo,last=a+hi,reason=reason))
    if scene==4 and len(ds)==51:
        # Never blanket-exempt the dark laboratory or any cut from semantic QA.
        add('blank',1,0,5,'script: first keystroke appears on black'); add('flat',1,0,5,'script: pre-typing black')
        add('blank',50,ds[49]//2,ds[49]-1,'script: closed laptop leaves total black'); add('flat',50,ds[49]//2,ds[49]-1,'script: closed laptop leaves total black')
        for shot,reason in [(7,'actors deliberately freeze'),(31,'Vance and Assistant freeze'),(51,'four-second static title')]: add('freeze',shot,0,ds[shot-1]-1,'script: '+reason)
        add('freeze',1,max(0,ds[0]-FPS),ds[0]-1,'script: fully typed card read hold')
    if scene==2 and len(ds)==14:
        for kind in ('blank','flat','freeze'): add(kind,14,ds[13]-49,ds[13]-1,'S2 V3 documented final fade only')
    if infile:
        for r in readj(infile):
            if r.get('kind') not in KINDS or type(r.get('first'))!=int or type(r.get('last'))!=int or not 0<=r['first']<=r['last']<starts[-1]+ds[-1] or not str(r.get('reason') or '').strip(): die('invalid allowlist entry')
            result.append(r)
    return result

def read_n(stream,n):
    out=bytearray()
    while len(out)<n:
        d=stream.read(n-len(out))
        if not d: break
        out.extend(d)
    return bytes(out)

def norms(a,b):
    # Detect a motion local to a small face or hand, even in a mostly stationary wide shot.
    v=np.abs(a.astype(np.int16)-b).max(axis=2)
    return float(v.mean()),int((v>=8).sum()),int(v.max())

def html(out):
    (out/'index.html').write_text('''<!doctype html><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Frame review</title><style>body{background:#121417;color:#fff;font:16px system-ui;margin:1rem}img{display:block;max-width:100%;max-height:76vh;margin:.5rem auto}body.native img{max-width:none;max-height:none}button,input{font:inherit;margin:4px}#summary{color:#bed5e5}nav{display:flex;flex-wrap:wrap;align-items:center}output{font-variant-numeric:tabular-nums}</style><h2>Einzelbildprüfung</h2><p id="summary"></p><nav><button id="prev">←</button><button id="next">→</button><input id="num" type="number"><button id="zoom">1:1 / Einpassen</button><button id="play">Einzelbilder durchlaufen</button><button id="videoBtn">Echte MP4 ab diesem Frame</button><a id="sheet" style="color:#adf">Prüfbogen</a></nav><output id="caption"></output><img id="pic" alt="Dekodiertes Einzelbild"><video id="vid" style="display:none;width:min(100%,1080px);max-height:74vh" controls playsinline preload="none"></video><output id="playstatus"></output><script src="review-data.js"></script><script>const D=window.REVIEW,Q=x=>document.getElementById(x),pad=n=>String(n).padStart(6,'0');let n=D.a,timer=null;function show(k){n=Math.min(D.b,Math.max(D.a,Number(k)||0));const si=D.starts.findLastIndex(x=>x<=n), local=n-D.starts[si],i=n-D.a,first=D.a+16*Math.floor(i/16),last=Math.min(D.b,first+15);Q('pic').src='frames/f'+pad(n)+'.png'; Q('num').value=n; Q('caption').textContent='Frame '+n+' | '+D.scene+'.'+String(si+1).padStart(2,'0')+' +'+local+' | '+(n/24).toFixed(3)+' s'; Q('sheet').href='boards/b'+pad(first)+'-'+pad(last)+'.jpg'}const halt=()=>{clearInterval(timer);timer=null};const vd=Q('vid');vd.src=D.video;Q('videoBtn').onclick=()=>{halt();vd.style.display='block';vd.currentTime=(n-D.offset)/24;vd.play().catch(e=>{Q('playstatus').textContent='MP4 bitte gemeinsam mit dem Frameordner im Projekt oeffnen.'})};vd.ontimeupdate=()=>{const q=vd.getVideoPlaybackQuality?.();Q('playstatus').textContent='Original-MP4 | f'+(D.offset+Math.floor(vd.currentTime*24))+(q?' | Browser drops: '+q.droppedVideoFrames:'');if(vd.currentTime>(D.b-D.offset+1)/24+.05)vd.pause()};Q('prev').onclick=()=>{halt();show(n-1)};Q('next').onclick=()=>{halt();show(n+1)};Q('num').onchange=()=>{halt();show(Q('num').value)};Q('zoom').onclick=()=>document.body.classList.toggle('native');Q('play').onclick=()=>{if(timer)return halt();timer=setInterval(()=>n>=D.b?halt():show(n+1),1000/24)};onkeydown=e=>{if(e.target.tagName==='INPUT')return;if(['ArrowRight','ArrowLeft'].includes(e.key)){e.preventDefault();halt();show(n+(e.key==='ArrowRight'?1:-1))}};Q('summary').textContent='Original-PNGs, nullbasiert. Geöffnete Dateien gelten nicht automatisch als freigegeben. Befunde ausdrücklich protokollieren.';show(n)</script>''')

def build(a):
    s,pts=read_probe(a.video); starts,ds=cue_map(a.cues,a.scene); length=starts[-1]+ds[-1]
    if a.offset is None and len(pts)!=length: die(f'expected full cue length {length}; got {len(pts)}. For a known clip, explicitly supply --offset GLOBAL_FRAME_OF_FIRST_SOURCE_FRAME.')
    o=a.offset or 0
    if not 0<=o<=o+len(pts)-1<length: die('clip exceeds scene cue limits')
    first,last=parse_range(a.range) if a.range else (o,o+len(pts)-1)
    if not o<=first<=last<o+len(pts): die('range outside source coverage')
    out=a.out
    if out.exists() and any(out.iterdir()): die('output folder not empty; use a new name (never clobber proof or old review)')
    (out/'frames').mkdir(parents=True,exist_ok=True); (out/'boards').mkdir(); allow=rulebook(a.scene,starts,ds,a.allow)
    signature=sha(a.video); src=dict(source_name=a.video.name,source_sha256=signature,cues_sha256=sha(a.cues),source_first=o,source_frames=len(pts),full_scene_frames=length,starts=starts,durations=ds,scene=a.scene,fps=FPS,source_width=s['width'],source_height=s['height'],decoded_time_base=s['time_base'],source_first_pts=pts[0],source_last_pts=pts[-1],coverage=[first,last],format=FMT)
    writej(out/'source.json',src)
    graph=f"[0:v:0]trim=start_frame={first-o}:end_frame={last-o+1},split=2[a][b];[a]format=rgb24,split=2[full][rgbhash];[b]scale={W}:{H}:flags=area,format=rgb24[small]"
    cmd=['ffmpeg','-hide_banner','-nostdin','-v','error','-xerror','-threads','2','-i',str(a.video),'-filter_complex_threads','1','-filter_complex',graph,'-map','[full]','-fps_mode','passthrough','-c:v','png','-pred','sub','-compression_level','3','-threads:v','2','-start_number',str(first),str(out/'frames/f%06d.png'),'-map','[rgbhash]','-fps_mode','passthrough','-c:v','rawvideo','-threads:v','1','-f','framehash','-hash','sha256',str(out/'pictures.framehash'),'-map','[small]','-fps_mode','passthrough','-c:v','rawvideo','-threads:v','1','-f','rawvideo','pipe:1']
    d=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf',13) if Path('/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf').exists() else ImageFont.load_default()
    events=[]; eventmap={}; board=None; prev=prevprev=None; prevshot=None; run=None
    def flag(kind,f):
        i=bisect.bisect_right(starts,f)-1; reason=next((x['reason'] for x in allow if x['kind']==kind and x['first']<=f<=x['last']),None)
        key=(kind,i,reason); eventmap.setdefault(key,[]).append(f)
    def flush_freeze(end):
        if run is not None and end-run+1>=FREEZE_MIN:
            for k in range(run,end+1): flag('freeze',k)
    err=out/'decode.log'
    with err.open('w') as log, (out/'frames.csv').open('w',newline='') as cf:
        writer=csv.writer(cf); writer.writerow(['frame','shot','shot_frame','timecode_mm_ss_ff','pts','png','board','luma_mean','max_channel_delta','mean_delta','moving_px_ge8'])
        with sp.Popen(cmd,stdout=sp.PIPE,stderr=log) as p:
            try:
                for f in range(first,last+1):
                    buf=read_n(p.stdout,W*H*3)
                    if len(buf)!=W*H*3: die(f'incomplete real decode at f{f}; see decode.log')
                    si=bisect.bisect_right(starts,f)-1; shot=f'{a.scene}.{si+1:02}'; local=f-starts[si]; ar=np.frombuffer(buf,np.uint8).reshape((H,W,3)); yy=np.array(Image.frombytes('RGB',(W,H),buf).convert('L'))
                    fraction_bright=float((yy>12).mean()); lum=float(yy.mean()); is_flat=int(yy.max())-int(yy.min())<=4
                    if fraction_bright<=.01 and int(yy.max())<56: flag('blank',f)
                    if is_flat: flag('flat',f)
                    if a.scene==4 and si==50 and int((yy>160).sum()) < (W*H*.0012): flag('missing_title',f)
                    mean=0.; active=peak=0
                    if prev is not None:
                        mean,active,peak=norms(ar,prev)
                        if si!=prevshot: flush_freeze(f-1); run=None
                        elif active<=5 and mean<=.05 and peak<35:
                            if run is None: run=f-1
                        else: flush_freeze(f-1); run=None
                    if prevprev is not None and si==prevshot and f-2>=starts[si]:
                        # Short bright/dark OR chromatic pulse returning close to its prior visual state.
                        if mean>=22 and lastmean>=22 and norms(ar,prevprev)[0] < min(mean,lastmean)*.22: flag('flash',f-1)
                    pos=(f-first)%BATCH; bstart=f-pos; bend=min(bstart+BATCH-1,last); bname=f'boards/b{bstart:06}-{bend:06}.jpg'; png=f'frames/f{f:06}.png'
                    if pos==0:
                        board=Image.new('RGB',(COLS*(W+GAP)+GAP,ROWS*(H+LABEL+GAP)+GAP),(19,23,29)); draw=ImageDraw.Draw(board)
                    x=GAP+(pos%COLS)*(W+GAP);y=GAP+(pos//COLS)*(H+LABEL+GAP); board.paste(Image.frombytes('RGB',(W,H),buf),(x,y)); draw.text((x+3,y+H+4),f'f{f:05} | {shot} +{local:04} | {tc(f)}',font=d,fill=(240,244,251))
                    if f==bend: board.save(out/bname,'JPEG',quality=92,subsampling=0)
                    writer.writerow([f,shot,local,tc(f),pts[f-o],png,bname,round(lum,3),peak,round(mean,4),active]); prevprev,prev=prev,ar; prevshot=si; lastmean=mean
                if p.stdout.read(1): die('unexpected extra decoded frame(s)')
                if p.wait()!=0: die('FFmpeg reported failure; see decode.log')
            except BaseException:
                p.kill(); p.wait(); raise
    flush_freeze(last)
    names=sorted(p.name for p in (out/'frames').glob('*.png'))
    if names!=[f'f{f:06}.png' for f in range(first,last+1)]: die('PNG directory is not exactly contiguous')
    # Read full IHDR of ALL files, not just file count. FFmpeg -xerror + signature and lossless PNG preserve archive provenance.
    with (out/'frames.sha256').open('w') as hf:
        for name in names:
            with (out/'frames'/name).open('rb') as fh:
                header=fh.read(24); digest=hashlib.sha256(header)
                for block in iter(lambda:fh.read(1024*1024),b''):digest.update(block)
            if len(header)!=24 or header[:8]!=b'\x89PNG\r\n\x1a\n' or header[12:16]!=b'IHDR' or [int.from_bytes(header[i:i+4],'big') for i in (16,20)]!=[s['width'],s['height']]: die('invalid/mis-sized screenshot: '+name)
            hf.write(f'{digest.hexdigest()}  frames/{name}\n')
    for (kind,si,reason),nums in eventmap.items():
        for lo,hi in intervals(nums): events.append(dict(kind=kind,first=lo,last=hi,shot=f'{a.scene}.{si+1:02}',first_local=lo-starts[si],last_local=hi-starts[si],timecode=tc(lo),permitted_reason=reason))
    machine=dict(source_sha256=signature,rgb_framehash_sha256=sha(out/'pictures.framehash'),decoded_frames_checked=len(names),native_png_count=len(names),native_size=[s['width'],s['height']],range=[first,last],contact_sheets=(len(names)+BATCH-1)//BATCH,rules=allow,events=sorted(events,key=lambda e:(e['first'],e['kind'])),notes=['Automatic findings are review blockers unless explicitly justified. Machine results cannot attest to faces, hands, movement, clipping, continuity or real-time audio.','Shot-specific masks never imply visual approval. Check title text, dark lighting, the intervening gestures and every native screenshot.']);writej(out/'machine.json',machine)
    html(out); (out/'review-data.js').write_text('window.REVIEW='+json.dumps(dict(a=first,b=last,starts=starts,scene=a.scene,offset=o,video=quote(os.path.relpath(a.video.resolve(),out.resolve()))))+';\n')
    return status(out,verbose=False)

def manual_rows(out,src):
    for p in (out/'manual.jsonl',out/'inherited-identical-pictures.jsonl'):
        for line in (p.read_text().splitlines() if p.exists() else []):
            if line.strip():
                e=json.loads(line)
                if e['source_sha256']!=src['source_sha256']: die('manual log refers to a different export')
                yield e

def permit(a):
    # Classify a false alarm only AFTER the pixels were actually visually examined.
    src=readj(a.out/'source.json');m=readj(a.out/'machine.json'); x,y=parse_range(a.range); ns=set(range(x,y+1)); known=set(); viewed=set()
    for e in m['events']:
        if e['kind']==a.kind and not e['permitted_reason']: known.update(range(e['first'],e['last']+1))
    for e in manual_rows(a.out,src):
        if e['mode'] in ('native','board'): viewed.update(range(e['first'],e['last']+1))
    if not ns<=known or not ns<=viewed or len(a.note.strip())<15 or not a.reviewer.strip(): die('exception must match this flagged interval, have actual viewed frames and a specific reason')
    with (a.out/'manual-exceptions.jsonl').open('a') as f: f.write(json.dumps(dict(source_sha256=src['source_sha256'],kind=a.kind,first=x,last=y,reviewer=a.reviewer,note=a.note),ensure_ascii=False)+'\n')
    return status(a.out,verbose=False)

def detail(a):
    # Pixel-coordinate crop from the FULL-RES PNGs. Compact consecutive boards; no AI enhancement or upscaling.
    src=readj(a.out/'source.json'); m=readj(a.out/'machine.json'); lo,hi=parse_range(a.range); box=tuple(int(i) for i in a.box.split(',')); iw,ih=m['native_size'];
    if len(box)!=4 or not 0<=box[0]<box[2]<=iw or not 0<=box[1]<box[3]<=ih or not m['range'][0]<=lo<=hi<=m['range'][1]: die('crop/range outside source pixels')
    dest=a.out/'details'/f'f{lo:06}-{hi:06}_xy{box[0]}-{box[1]}-{box[2]}-{box[3]}'
    if dest.exists() and any(dest.iterdir()): die('detail proofs already exist')
    dest.mkdir(parents=True,exist_ok=True); bw,bh=box[2]-box[0],box[3]-box[1]; scale=min(1.,520/bw,324/bh); cw,ch=round(bw*scale),round(bh*scale)
    for st in range(lo,hi+1,9):
        en=min(st+8,hi); panel=Image.new('RGB',(3*(cw+4)+4,3*(ch+24)+4),(21,24,29)); draw=ImageDraw.Draw(panel)
        for f in range(st,en+1):
            i=f-st; x=4+(i%3)*(cw+4); y=4+(i//3)*(ch+24); ix=bisect.bisect_right(src['starts'],f)-1
            with Image.open(a.out/'frames'/f'f{f:06}.png') as im: crop=im.crop(box); crop.thumbnail((cw,ch),Image.Resampling.LANCZOS);panel.paste(crop,(x,y))
            draw.text((x+1,y+ch+2),f'f{f:06} | {src["scene"]}.{ix+1:02} +{f-src["starts"][ix]}',fill='white')
        panel.save(dest/f'd{st:06}-{en:06}.png')
    writej(dest/'origin.json',dict(source_sha256=src['source_sha256'],first=lo,last=hi,native_xyxy=box,display_size=[cw,ch],scale=scale));print(dest); return 0

def status(out,verbose=True):
    m=readj(out/'machine.json');s=readj(out/'source.json'); lo,hi=m['range']; total=hi-lo+1; coverage={k:set() for k in ('board','native','sequence','motion')}; verdicts={}; entries=[]
    for e in manual_rows(out,s):
        entries.append(e); coverage[e['mode']].update(range(e['first'],e['last']+1))
        for k in range(e['first'],e['last']+1):
            # A defect is not removed by unrelated broad pass coverage; fix in a NEW export.
            if verdicts.get(k)!='fix': verdicts[k]=e['verdict']
    seen=coverage['board']|coverage['native']; unseen=set(range(lo,hi+1))-seen; allowed={}; permits=[]
    exp=out/'manual-exceptions.jsonl'
    for line in (exp.read_text().splitlines() if exp.exists() else []):
        e=json.loads(line)
        if e['source_sha256']!=s['source_sha256']: die('mismatched exception provenance')
        permits.append(e);allowed.setdefault(e['kind'],set()).update(range(e['first'],e['last']+1))
    blockers=[]
    for e in m['events']:
        if not e['permitted_reason']:
            for x,y in intervals(set(range(e['first'],e['last']+1))-allowed.get(e['kind'],set())):
                blockers.append(dict(e,first=x,last=y,first_local=e['first_local']+x-e['first'],last_local=e['first_local']+y-e['first'],timecode=tc(x)))
    visual_fix=[k for k,v in verdicts.items() if v=='fix']; full=(lo==0 and hi+1==s['full_scene_frames'])
    critical={}; closer=coverage['sequence']|coverage['motion']
    if s['scene']==4:
        for k,what in CRITICAL_S4.items():
            fi=s['starts'][k-1]; la=fi+s['durations'][k-1]-1; x,y=max(fi,lo),min(la,hi)
            if x>y: continue
            rr=set(range(x,y+1)); native=sorted(rr & coverage['native']); native_runs=intervals(native)
            contiguous=any(b-a+1>=min(3,y-x+1) for a,b in native_runs); missing=intervals(rr-closer)
            if not contiguous or missing: critical[f'4.{k:02}']={'action':what,'three_adjacent_native_opened':contiguous,'sequence_or_motion_missing':missing}
    ok=(not unseen and not visual_fix and not blockers and not critical and full)
    direct=set(); linked=set()
    for e in entries:
        if e['mode'] in ('board','native'):(linked if 'from_source_sha256' in e else direct).update(range(e['first'],e['last']+1))
    result=dict(directly_checked_on_this_part=len(direct),checked_on_identical_prior_pixels_only=len(linked-direct),linked_prior_source_shas=sorted({e['from_source_sha256'] for e in entries if 'from_source_sha256' in e}),source_name=s['source_name'],source_sha256=s['source_sha256'],primary_range=[lo,hi],whole_scene_range=full,decoded_native_screenshots=total,manual_visual_frames=len(seen),seen_on_boards=intervals(coverage['board']),seen_at_native_size=intervals(coverage['native']),compared_as_adjacent_sequence=intervals(coverage['sequence']),seen_in_realtime_motion=intervals(coverage['motion']),critical_review_open=critical,machine_only_frames=len(unseen),machine_only_ranges=intervals(unseen),visual_fixes=intervals(visual_fix),unapproved_machine_events=blockers,framewise_visual_gate='passed' if ok else 'NOT RELEASED',manual_entries=len(entries),direct_manual_entries=sum('from_source_sha256' not in e for e in entries),linked_prior_evidence_entries=sum('from_source_sha256' in e for e in entries),manual_categorized_exceptions=permits); writej(out/'status.json',result)
    print(json.dumps(result if verbose else {k:result[k] for k in ('source_name','decoded_native_screenshots','manual_visual_frames','machine_only_frames','unapproved_machine_events','framewise_visual_gate')},ensure_ascii=False,indent=2))
    return 0 if ok else 2

def mark(a):
    src=readj(a.out/'source.json');m=readj(a.out/'machine.json');x,y=parse_range(a.range)
    if not m['range'][0]<=x<=y<=m['range'][1] or not a.note.strip() or not a.reviewer.strip(): die('review outside range / empty manual evidence')
    # Explicit, append-only attestations; never generated by screenshot extraction or machine checks.
    with (a.out/'manual.jsonl').open('a') as f: f.write(json.dumps(dict(source_sha256=src['source_sha256'],first=x,last=y,mode=a.mode,verdict=a.verdict,reviewer=a.reviewer,note=a.note),ensure_ascii=False)+'\n')
    return status(a.out,verbose=False)

def rgb_hashes(path,out):
    sp.run(['ffmpeg','-hide_banner','-nostdin','-v','error','-xerror','-y','-threads','2','-i',str(path),'-map','0:v:0','-an','-sn','-dn','-vf','format=rgb24','-fps_mode','passthrough','-c:v','rawvideo','-threads:v','2','-f','framehash','-hash','sha256',str(out)],check=True)

def read_picture_hashes(path):
    rows=[]
    for line in path.read_text().splitlines():
        if line.startswith('#') or not line.strip():continue
        cols=[i.strip() for i in line.split(',')]
        if len(cols)!=6 or not re.fullmatch('[a-f0-9]{64}',cols[5]): die('unexpected RGB framehash row')
        rows.append((int(cols[4]),cols[5]))
    return rows

def relocate(a):
    src=readj(a.out/'source.json')
    if sha(a.video)!=src['source_sha256']:die('refused relocation: container SHA256 changed')
    js=a.out/'review-data.js'; payload=json.loads(js.read_text().strip().removeprefix('window.REVIEW=').removesuffix(';'))
    old=payload['video'];new=quote(os.path.relpath(a.video.resolve(),a.out.resolve()))
    payload['video']=new;js.write_text('window.REVIEW='+json.dumps(payload)+';\n')
    writej(a.out/'relocation.json',{'source_sha256':src['source_sha256'],'original_name':src['source_name'],'previous_link':old,'new_link':new,'note':'Only viewer target updated; old container SHA checked and manual attestations unchanged.'})
    print(new);return 0

def carry(a):
    # A revision can contain re-encoded GOPs around an edit, even in otherwise identical drawings.
    # Require exact source and per-picture fingerprints. Never convert earlier FIX or exemption into a pass.
    old,new=a.prior,a.out; osrc,nsrc=readj(old/'source.json'),readj(new/'source.json');om,nm=readj(old/'machine.json'),readj(new/'machine.json')
    if any(osrc[k]!=nsrc[k] for k in ('cues_sha256','scene','source_first','source_frames','coverage','source_width','source_height')):die('incompatible timelines/raster or coverage for carry')
    if osrc['source_sha256']==nsrc['source_sha256']:die('these are not distinct revisions')
    hh=[]
    for d,sc,m in [(old,osrc,om),(new,nsrc,nm)]:
        ph=d/'pictures.framehash'; payload=json.loads((d/'review-data.js').read_text().strip().removeprefix('window.REVIEW=').removesuffix(';'))
        if sha(d/unquote(payload['video']))!=sc['source_sha256']:die('source moved/changed: use relocate against original archive for '+str(d))
        if not ph.exists() or sha(ph)!=m.get('rgb_framehash_sha256'):die('RGB hashes unavailable/unverified for '+str(d))
        hh.append(read_picture_hashes(ph))
    z0,z1=hh;lo,hi=nsrc['coverage']
    if not len(z0)==len(z1)==hi-lo+1:die('parts hash count mismatch')
    changed={lo+n for n,pair in enumerate(zip(z0,z1)) if pair[0]!=pair[1]}
    explicit=set()
    for r in a.fresh or []:
        x,y=parse_range(r)
        if not lo<=x<=y<=hi:die('fresh-review interval outside part')
        explicit.update(range(x,y+1))
    needs=set(explicit)|changed
    # Guard neighbouring images and shot changes for motion, not just pixel-identical statics.
    for f in intervals(changed):
        x,y=f;needs.update(range(max(lo,x-2),min(hi,y+2)+1))
    rows=list(manual_rows(old,osrc))
    for e in rows:
        if e['verdict']=='fix':needs.update(range(e['first'],e['last']+1))
    reusable=set(range(lo,hi+1))-needs;entries=[]
    manifest=old/'manual.jsonl';ledger_digest=sha(manifest) if manifest.exists() else None
    for e in rows:
        if e['verdict']!='ok':continue
        for x,y in intervals(reusable & set(range(e['first'],e['last']+1))):
            ent=dict(e,source_sha256=nsrc['source_sha256'],first=x,last=y,from_source_sha256=osrc['source_sha256'],from_entry_range=[e['first'],e['last']],from_entry_sha256=hashlib.sha256(json.dumps(e,sort_keys=True,ensure_ascii=False).encode()).hexdigest(),from_ledger=os.path.relpath(old,new),from_ledger_sha256=ledger_digest,provenance='Reviewed on the other identified edit. RGB24 pixels for each included frame independently match exactly; no new viewing claimed and continuity guards excluded.')
            entries.append(ent)
    dst=new/'inherited-identical-pictures.jsonl'
    with tempfile.NamedTemporaryFile('w',dir=new,prefix='.carry.',delete=False) as t:
        for e in entries:t.write(json.dumps(e,ensure_ascii=False)+'\n')
        tt=t.name
    os.replace(tt,dst)
    report={'prior_source_sha256':osrc['source_sha256'],'current_source_sha256':nsrc['source_sha256'],'prior_manual_sha256':ledger_digest,'identical_rgb_frames':len(z0)-len(changed),'changed_rgb_frames':len(changed),'changed_ranges':intervals(changed),'supplied_fresh_ranges':intervals(explicit),'excluded_from_carry_ranges':intervals(needs),'prior_review_entries_linked':len(entries),'warning':'Only exact byte-identical decoded pictures with direct or linked evidence are inherited. No prior FIX or technical exception is inherited. Reinspect changed pictures, their adjacent frames, and requested transitions. Full chronological/real-time viewing of the revised master is not implied.'}
    writej(new/'revision-comparison.json',report);print(json.dumps(report,indent=2));return status(new,verbose=False)

def combine(a):
    # Reuse attestations only as explicit evidence tied to visual content, never as new independent reviews.
    dst=a.out; dst.mkdir(parents=True,exist_ok=True)
    master=a.video.resolve(); full_sha=sha(master)
    master_record=dst/'joined-rgb-source.json'; mh=dst/'joined-rgb.framehash'
    saved=readj(master_record) if master_record.exists() else {}
    if saved.get('source_sha256')!=full_sha or not mh.exists() or saved.get('framehash_sha256')!=sha(mh):
        st,ts=read_probe(master);rgb_hashes(master,mh)
        saved={'source_sha256':full_sha,'framehash_sha256':sha(mh),'count':len(ts),'size':[st['width'],st['height']],'fps':FPS};writej(master_record,saved)
    allframes=read_picture_hashes(mh); expected=len(allframes); nextf=0; parts=[]; counts={k:set() for k in ('viewed','native','sequence','motion','fix')}; blockers=[]; critical={}; cues_sha=None
    if expected!=saved['count'] or not expected:die('master decoded frame count mismatch')
    provenance=[]
    for folder in a.parts:
        src=readj(folder/'source.json'); machine=readj(folder/'machine.json'); lo,hi=machine['range']
        if not (lo==src['source_first']==nextf and hi-lo+1==src['source_frames']==machine['native_png_count'] and src['full_scene_frames']==expected):die('non-contiguous part or part is an excerpt: '+str(folder))
        if machine['native_size']!=saved['size'] or machine['source_sha256']!=src['source_sha256']:die('part raster/identity mismatch')
        if cues_sha is None:cues_sha=src['cues_sha256']
        if cues_sha!=src['cues_sha256']:die('incompatible cue maps across parts')
        js=(folder/'review-data.js').read_text().strip(); payload=json.loads(js.removeprefix('window.REVIEW=').removesuffix(';'))
        video=(folder/unquote(payload['video'])).resolve()
        if sha(video)!=src['source_sha256']:die('part source replaced since review: '+str(video))
        ph=folder/'pictures.framehash'
        if machine.get('rgb_framehash_sha256') and ph.exists() and sha(ph)==machine['rgb_framehash_sha256']:
            partpix=read_picture_hashes(ph)
        else:
            ph=dst/f'part-{lo:06}-{hi:06}-{src["source_sha256"][:12]}.framehash';rgb_hashes(video,ph);partpix=read_picture_hashes(ph)
        if len(partpix)!=hi-lo+1:die('incorrect decoded part length')
        for k,(x,y) in enumerate(zip(partpix,allframes[lo:hi+1])):
            if x!=y:die(f'PIXEL MISMATCH at global f{lo+k}; refused to transfer visual attestation')
            provenance.append(f'{lo+k},{src["source_sha256"]},{x[1]},frames/f{lo+k:06}.png')
        with contextlib.redirect_stdout(io.StringIO()):status(folder,verbose=False)
        z=readj(folder/'status.json')
        for c,field in [('viewed','seen_on_boards'),('viewed','seen_at_native_size'),('native','seen_at_native_size'),('sequence','compared_as_adjacent_sequence'),('motion','seen_in_realtime_motion'),('fix','visual_fixes')]:
            for x,y in z[field]:counts[c].update(range(x,y+1))
        critical.update(z['critical_review_open']);blockers.extend(z['unapproved_machine_events'])
        parts.append({'source':src['source_name'],'source_sha256':src['source_sha256'],'global_range':[lo,hi],'native_pngs':hi-lo+1,'ledger':os.path.relpath(folder,dst),'rgb_sha256_per_frame_verified':True,'manual_visual_frames':z['manual_visual_frames'],'directly_checked_on_this_part':z['directly_checked_on_this_part'],'checked_on_identical_prior_pixels_only':z['checked_on_identical_prior_pixels_only'],'linked_prior_source_shas':z['linked_prior_source_shas'],'manual_entries':z['manual_entries'],'linked_prior_evidence_entries':z.get('linked_prior_evidence_entries',0)})
        nextf=hi+1
    if nextf!=expected:die('parts do not cover whole master')
    if not parts:die('no parts provided')
    with (dst/'same-decoded-pictures.csv').open('w') as f:f.write('global_frame,part_sha256,decoded_rgb_pixels_sha256,native_png_within_part_ledger\n'+'\n'.join(provenance)+'\n')
    seen=counts['viewed']; allset=set(range(expected));ok=not (allset-seen or counts['fix'] or blockers or critical)
    result={'master':master.name,'master_sha256':full_sha,'decoded_picture_count':expected,'identical_rgb_frames':expected,'native_png_count_across_parts':sum(p['native_pngs'] for p in parts),'directly_viewed_on_current_parts':sum(p['directly_checked_on_this_part'] for p in parts),'viewed_on_identical_prior_pixels_only':sum(p['checked_on_identical_prior_pixels_only'] for p in parts),'parts':parts,'manual_visual_frames':len(seen),'seen_at_native_size':intervals(counts['native']),'compared_as_adjacent_sequence':intervals(counts['sequence']),'seen_in_realtime_motion':intervals(counts['motion']),'machine_only_frames':len(allset-seen),'machine_only_ranges':intervals(allset-seen),'open_visual_defects':intervals(counts['fix']),'unapproved_machine_events':blockers,'critical_review_open':critical,'framewise_visual_gate':'passed' if ok else 'NOT RELEASED','note':'Rendered master and parts match every normalized RGB24 picture byte for byte. Manual review was performed on the identified part files or their individually verified identical pictures in the listed earlier revisions; this comparison does not imply any extra viewing, soundtrack approval, or a full native-resolution inspection of all frames.'}
    writej(dst/'combined-review.json',result)
    print(json.dumps({k:result[k] for k in ('master','identical_rgb_frames','manual_visual_frames','machine_only_frames','framewise_visual_gate')},indent=2));return 0 if ok else 2

def main():
    ap=argparse.ArgumentParser(description=__doc__,formatter_class=argparse.RawDescriptionHelpFormatter); sub=ap.add_subparsers(dest='sub',required=True)
    b=sub.add_parser('build');b.add_argument('video',type=Path);b.add_argument('--cues',required=True,type=Path);b.add_argument('--out',required=True,type=Path);b.add_argument('--scene',type=int,default=4);b.add_argument('--range',help='inclusive global FIRST:LAST');b.add_argument('--offset',type=int);b.add_argument('--allow',type=Path,help='authored JSON [{kind,first,last,reason}]')
    m=sub.add_parser('mark');m.add_argument('out',type=Path);m.add_argument('--range',required=True);m.add_argument('--mode',choices=('board','native','sequence','motion'),required=True);m.add_argument('--verdict',choices=('ok','fix'),required=True);m.add_argument('--reviewer',required=True);m.add_argument('--note',required=True)
    d=sub.add_parser('detail');d.add_argument('out',type=Path);d.add_argument('--range',required=True);d.add_argument('--box',required=True,help='native left,top,right,bottom in pixels')
    w=sub.add_parser('permit');w.add_argument('out',type=Path);w.add_argument('--kind',choices=sorted(KINDS),required=True);w.add_argument('--range',required=True);w.add_argument('--reviewer',required=True);w.add_argument('--note',required=True)
    c=sub.add_parser('combine');c.add_argument('video',type=Path);c.add_argument('--parts',nargs='+',required=True,type=Path,help='contiguous final per-part review folders in global frame order');c.add_argument('--out',required=True,type=Path)
    v=sub.add_parser('relocate');v.add_argument('out',type=Path);v.add_argument('video',type=Path)
    k=sub.add_parser('carry');k.add_argument('prior',type=Path);k.add_argument('out',type=Path);k.add_argument('--fresh',action='append',help='additional interval excluded from carry e.g. continuity around adjacent cuts (repeat)')
    s=sub.add_parser('status');s.add_argument('out',type=Path);a=ap.parse_args()
    if a.sub=='carry':return carry(a)
    if a.sub=='relocate':return relocate(a)
    if a.sub=='combine':return combine(a)
    if a.sub=='build':return build(a)
    if a.sub=='mark':return mark(a)
    if a.sub=='detail':return detail(a)
    if a.sub=='permit':return permit(a)
    return status(a.out)

if __name__=='__main__':
    try: sys.exit(main())
    except (OSError,ValueError,KeyError,sp.CalledProcessError) as e: print('Frame review failed:',e,file=sys.stderr);sys.exit(1)
