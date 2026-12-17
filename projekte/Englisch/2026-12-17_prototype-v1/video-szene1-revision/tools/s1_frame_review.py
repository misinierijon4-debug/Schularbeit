#!/usr/bin/env python3
"""Independent scene 1 picture ledger. Python 3.11+, FFmpeg, Pillow, NumPy.

  python3 tools/s1_frame_review.py build FINAL.mp4 --role revision --out out/review/S1-final
  python3 tools/s1_frame_review.py build BASELINE.mp4 --role reference --range 1920:2000 --out out/review/S1-reference-fall
  python3 tools/s1_frame_review.py mark out/review/S1-final --range 0:119 --mode board --reviewer QC --note 'Actual observation'
  python3 tools/s1_frame_review.py status out/review/S1-final

IDs are zero-based *native encoded picture* numbers, both ends included. For the
30-fps source the nearest authored 24-fps frame is labeled separately, not decoded
or resampled as proof. For an excerpt, supply its exact scene-global encoded offset.
PNG extraction never marks a picture as visually reviewed. No audio-quality claim.
"""
import argparse
import bisect
import csv
import hashlib
import json
import math
import os
import re
import subprocess as sp
import sys
import tempfile
from fractions import Fraction
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

SIZES=(320,180,24,4); N=16
ROLES=('reference','proxy','revision')
DEFAULT=Path(__file__).with_name('s1-review-cues.json')

def digest(p):
    with p.open('rb') as f: return hashlib.file_digest(f,'sha256').hexdigest()
def js(p):return json.loads(p.read_text())
def json_out(p,z):
    with tempfile.NamedTemporaryFile('w',dir=p.parent,prefix='.json-',delete=False) as f:
        f.write(json.dumps(z,indent=2,ensure_ascii=False)+'\n');temp=f.name
    os.replace(temp,p)
def run(args):return sp.check_output(args,stderr=sp.PIPE)
def split_range(t):
    m=re.fullmatch(r'(\d+):(\d+)',t)
    if not m or int(m[1])>int(m[2]):raise ValueError('Expected inclusive encoded frame range START:END')
    return int(m[1]),int(m[2])
def ints(g):
    r=[]
    for k in sorted(set(g)):
        if r and r[-1][-1]==k-1:r[-1][1]=k
        else:r.append([k,k])
    return r
def grab(pipe,n):
    b=bytearray()
    while len(b)<n:
        x=pipe.read(n-len(b))
        if not x:break
        b+=x
    return bytes(b)
def read_probe(src):
    raw=json.loads(run(['ffprobe','-v','error','-show_streams','-show_entries','stream=codec_type,codec_name,width,height,avg_frame_rate,time_base', '-of','json',str(src)]))['streams']
    v=next((x for x in raw if x['codec_type']=='video'),None)
    if not v:raise ValueError('No video stream')
    hz=Fraction(v['avg_frame_rate']);ts=Fraction(v['time_base'])
    if hz not in (24,30):raise ValueError(f'Unsupported native rate {hz}, expected exact 24 or 30 without resampling')
    hz=int(hz)
    fr=json.loads(run(['ffprobe','-v','error','-threads','2','-select_streams','v:0','-show_frames','-show_entries','frame=best_effort_timestamp','-of','json',str(src)]))['frames']
    pts=[int(x['best_effort_timestamp']) for x in fr]
    if not pts or any(Fraction((p-pts[0])*hz)*ts!=n for n,p in enumerate(pts)):raise ValueError('Missing, duplicated or uneven presentation timestamps')
    return v,hz,pts,[x['codec_name'] for x in raw if x['codec_type']=='audio']
def source_cues(p):
    z=js(p);sc=z['shots'];starts=[x['start'] for x in sc];dur=[x['duration'] for x in sc]
    if z['scene']!=1 or z['authored_fps']!=24 or len(sc)!=24 or [x['shot'] for x in sc]!=list(range(1,25)) or starts[0]!=0 or min(dur)<=0 or any(starts[i]+dur[i]!=starts[i+1] for i in range(23)) or starts[-1]+dur[-1]!=z['authored_total']:raise ValueError('Cues must cover 24 advancing ordered shots at 24 authored fps')
    return z,sc,starts

def build(a):
    v,hz,pts,au=read_probe(a.video); z,sc,starts=source_cues(a.cues); need=math.ceil(Fraction(z['authored_total']*hz,24)); source_len=len(pts)
    if a.offset is None and source_len!=need:raise ValueError(f'Expected full scene {need} encoded frames at {hz}fps; got {source_len}. For known excerpts set --offset.')
    offset=a.offset or 0
    if not 0<=offset<offset+source_len<=need:raise ValueError('Source clip exceeds Scene 1 timeline')
    lo,hi=split_range(a.range) if a.range else (offset,offset+source_len-1)
    if not offset<=lo<=hi<offset+source_len:raise ValueError('Selected range exceeds decoded source')
    out=a.out
    if out.exists() and any(out.iterdir()):raise ValueError('Never overwrite review evidence: choose a NEW output folder')
    (out/'frames').mkdir(parents=True,exist_ok=True);(out/'boards').mkdir();ph={}; policy=z['picture_policy']
    if a.placeholders:
        p=js(a.placeholders)
        if p['encoded_fps']!=hz:raise ValueError('Placeholder numbers must be at the native encoded rate')
        for m in p['ranges']:
            x,y=m['first'],m['last'];why=m['reason'].strip()
            if type(x)!=int or type(y)!=int or not 0<=x<=y<need or not why:raise ValueError('Invalid declared placeholder')
            ph.update({f:why for f in range(max(x,lo),min(y,hi)+1)})
    sha=digest(a.video); info={'source_file':a.video.name,'source_relative_to_review':os.path.relpath(a.video.resolve(),out.resolve()),'source_sha256':sha,'cue_sha256':digest(a.cues),'role':a.role,'encoded_fps':hz,'native_size':[v['width'],v['height']],'time_base':v['time_base'],'source_frames':source_len,'source_global_offset':offset,'expected_full_encoded_frames':need,'coverage':[lo,hi],'audio_stream_codecs':au,'placeholder_ranges':ints(ph),'native_frame_mapping':'exact encoded IDs; authored 24fps labels nearest in movie time','complete':False}
    json_out(out/'source.json',info)
    W,H,L,G=SIZES; size=W*H*3
    filt=f'[0:v:0]trim=start_frame={lo-offset}:end_frame={hi-offset+1},split=2[a][b];[a]format=rgb24,split=2[png][hash];[b]scale={W}:{H}:flags=area,format=rgb24[board]'
    cmd=['ffmpeg','-hide_banner','-nostdin','-v','error','-xerror','-threads','2','-i',str(a.video),'-filter_complex_threads','1','-filter_complex',filt,'-map','[png]','-fps_mode','passthrough','-c:v','png','-pred','sub','-compression_level','3','-threads:v','2','-start_number',str(lo),str(out/'frames/f%06d.png'),'-map','[hash]','-fps_mode','passthrough','-c:v','rawvideo','-threads:v','1','-f','framehash','-hash','sha256',str(out/'pictures.framehash'),'-map','[board]','-fps_mode','passthrough','-c:v','rawvideo','-threads:v','1','-f','rawvideo','pipe:1']
    fontp=Path('/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf');font=ImageFont.truetype(str(fontp),12) if fontp.is_file() else ImageFont.load_default()
    wanted=list(range(lo,hi+1)); near=lambda n:min(z['authored_total']-1,(n*48+hz)//(2*hz))
    events=[]; active={}; last=None; older=None; pastshot=None; st=None; shRange={}
    def flag(kind,f,rule=None):
        key=(kind,rule)
        if key in active and active[key]['last']==f-1:
            active[key]['last']=f
        else:
            e={'kind':kind,'first':f,'last':f,'scripted_reason':rule};events.append(e);active[key]=e
    with (out/'decode.log').open('wb') as err,(out/'frames.csv').open('w',newline='') as cf:
        writer=csv.writer(cf);writer.writerow(['encoded_frame','encoded_fps','source_pts','global_seconds','near_authored_frame_24','authored_shot','near_authored_local_24','kind','placeholder_reason','png','board'])
        p=sp.Popen(cmd,stdout=sp.PIPE,stderr=err)
        try:
            for f in wanted:
                pix=grab(p.stdout,size)
                if len(pix)!=size:raise ValueError(f'Frame extraction stopped before native f{f}; see decode.log')
                nn=f-lo;aa=near(f);idx=bisect.bisect_right(starts,aa)-1;shot=sc[idx];nshot=shot['shot'];shRange.setdefault(nshot,[]).append(f)
                if not (nn%N):
                    begin=f;end=min(f+N-1,hi); bpath=f'boards/b{begin:06d}-{end:06d}.jpg';canvas=Image.new('RGB',(G+4*(W+G),G+4*(H+L+G)),(20,24,28));draw=ImageDraw.Draw(canvas)
                col=nn%4;row=(nn%N)//4;x=G+col*(W+G);y=G+row*(H+L+G)
                canvas.paste(Image.frombytes('RGB',(W,H),pix),(x,y)); kind='placeholder' if f in ph else 'picture';lbl=('PLATZHALTER | ' if f in ph else '')+f'f{f:05d}/{hz} | 1.{nshot:02d} +{aa-starts[idx]:03d} @24'
                draw.text((x+2,y+H+3),lbl,font=font,fill=(255,207,131) if f in ph else (238,239,241))
                writer.writerow([f,hz,pts[f-offset],round(f/hz,7),aa,f'1.{nshot:02d}',aa-starts[idx],kind,ph.get(f,''),f'frames/f{f:06d}.png',bpath]);
                if f==end:canvas.save(out/bpath,quality=91,subsampling=0)
                A=np.frombuffer(pix,dtype=np.uint8).reshape(H,W,3)
                intended=next(('1.07 starts with eyelids, two glitch bursts and the dark fade' for u,w in policy['scripted_black_or_flash_ranges_authored'] if u<=aa<=w),None)
                blk=np.percentile(A[::3,::3,:].max(2),98)<9
                if blk:flag('black',f,intended)
                elif np.percentile(A[::3,::3,:].std(axis=(0,1)),80)<1.1:flag('very_flat',f,intended)
                if pastshot!=nshot:
                    if st is not None and f-st>=math.ceil(.9*hz):
                        for g in range(st,f):flag('near_freeze',g,'1.06 initializing and 1.18 error text intentionally hold' if pastshot in policy['scripted_hold_shots'] else None)
                    st=f;last=older=None
                if last is not None:
                    md=lambda u,w:abs(u.astype(np.int16)-w).max(axis=2)
                    d=md(A,last);diff=float(d.mean());moved=int((d>=10).sum())
                    if diff>=0.085 or moved>=7:
                        if st is not None and f-st>=math.ceil(.9*hz):
                            for g in range(st,f):flag('near_freeze',g,'1.06 initializing and 1.18 error text intentionally hold' if nshot in policy['scripted_hold_shots'] else intended)
                        st=f
                    if older is not None and diff>23 and float(md(last,older).mean())>23 and float(md(A,older).mean())<2.0:flag('one_frame_flash',f-1,intended)
                older,last,pastshot=last,A.copy(),nshot
            if st is not None and hi+1-st>=math.ceil(.9*hz):
                for g in range(st,hi+1):flag('near_freeze',g,'authorised text hold' if pastshot in policy['scripted_hold_shots'] else None)
            if p.stdout.read(1) or p.wait()!=0:raise RuntimeError(f'Decoder failed or supplied extra pictures. See {err.name}')
        finally:
            if p.poll() is None:p.kill();p.wait()
    pngs=list((out/'frames').glob('*.png')); phash=out/'pictures.framehash'; refs=sum(not ln.startswith('#') and bool(ln.strip()) for ln in phash.read_text().splitlines())
    if len(pngs)!=len(wanted) or refs!=len(wanted) or not all((out/f'frames/f{f:06d}.png').is_file() for f in wanted):raise ValueError('Decoded output numbering does not match exact expected PNG/hash counts')
    info.update(complete=True,decoded_frames=len(wanted),board_count=math.ceil(len(wanted)/N),placeholder_frames=len(ph),non_placeholder_frames=len(wanted)-len(ph),picture_rgb_hash_manifest_sha256=digest(phash),shot_ranges={i:[g[0],g[-1]] for i,g in shRange.items()},critical_shots={s['shot']:s['critical'] for s in sc if 'critical' in s})
    if sha!=digest(a.video):raise ValueError('Source video changed during decode')
    json_out(out/'source.json',info);json_out(out/'machine-events.json',{'source_sha256':sha,'events':events,'note':'Automated black/flat/near-freeze/isolated flash indicators. Does not replace viewing.'});
    (out/'review.html').write_text('''<!doctype html><meta charset="utf-8"><title>Szene 1 | Einzelbildprüfung</title><style>body{background:#14191e;color:#fff;font:18px system-ui}img{display:block;max-width:98vw;max-height:86vh;margin:auto}a{color:skyblue}input,button{font:inherit}</style><button id="p">←</button><input type="number" id="f"><button id="n">→</button> <a id="b">Prüfbogen</a> · <a href="frames.csv">Bildindex</a><p id="c"></p><img id="i"><script>const lo=__LO__,hi=__HI__,fps=__FPS__,q=x=>document.getElementById(x),pad=n=>String(n).padStart(6,'0');let current=lo;function show(s){current=Math.max(lo,Math.min(hi,Number(s)||lo));q('f').value=current;q('i').src='frames/f'+pad(current)+'.png';let a=lo+16*Math.floor((current-lo)/16);q('b').href='boards/b'+pad(a)+'-'+pad(Math.min(a+15,hi))+'.jpg';q('c').textContent='Native f'+current+' | '+(current/fps).toFixed(3)+' s. Dieses Bild gilt nicht automatisch als gesichtet.'}q('p').onclick=()=>show(current-1);q('n').onclick=()=>show(current+1);q('f').onchange=e=>show(e.target.value);document.addEventListener('keydown',e=>{if(e.target.tagName==='INPUT')return;if(e.key==='ArrowLeft')show(current-1);if(e.key==='ArrowRight')show(current+1)});show(lo)</script>'''.replace('__LO__',str(lo)).replace('__HI__',str(hi)).replace('__FPS__',str(hz)))
    return report(out)

def ledger(out,s):
    for p in (out/'visual-entries.jsonl',out/'prior-identical-pictures.jsonl'):
        for line in p.read_text().splitlines() if p.exists() else []:
            if not line.strip():continue
            e=json.loads(line)
            if e['source_sha256']!=s['source_sha256']:raise ValueError('Stale review evidence SHA')
            yield e

def report(out):
    s=js(out/'source.json')
    if not s['complete']:raise ValueError('Frames are still extracting or formerly failed')
    origin=out/s['source_relative_to_review']
    if origin.exists() and digest(origin)!=s['source_sha256']:raise ValueError('Master was replaced after this exact PNG ledger was made; start a fresh build')
    lo,hi=s['coverage']; all_frames=set(range(lo,hi+1));ph={f for a,b in s['placeholder_ranges'] for f in range(a,b+1)}
    by={k:set() for k in ('board','native','sequence','playback','fix')}; waived={}; records=list(ledger(out,s))
    for e in records:
        r=set(range(e['first'],e['last']+1))
        if e['mode']=='permit':waived.setdefault(e['kind'],set()).update(r)
        else:
            by[e['mode']].update(r)
            if e['verdict']=='fix':by['fix'].update(r)
    seen=by['board']|by['native']; direct={f for e in records if e['mode'] in ('board','native') and not e.get('from_source_sha256') for f in range(e['first'],e['last']+1)};tech=[]
    for e in js(out/'machine-events.json')['events']:
        if e['scripted_reason']:continue
        for a,b in ints(set(range(e['first'],e['last']+1))-waived.get(e['kind'],set())):tech.append(dict(e,first=a,last=b))
    open_actions={}
    for h,why in s['critical_shots'].items():
        if h not in s['shot_ranges']:continue
        a,b=s['shot_ranges'][h]; actual=set(range(a,b+1))-ph
        if not actual:continue
        triad=any(y-x+1>=min(len(actual),3) for x,y in ints(actual & by['native']));seq=ints(actual-(by['sequence']|by['playback']))
        if not triad or seq:open_actions[h]={'action':why,'native_triad_opened':triad,'adjacent_frames_not_compared':seq}
    whole=(lo==0 and hi+1==s['expected_full_encoded_frames']); missing=(all_frames-ph)-seen
    ready=s['role']=='revision' and whole and not(ph or missing or by['fix'] or tech or open_actions) and bool(s['audio_stream_codecs'])
    z={'role':s['role'],'source_sha256':s['source_sha256'],'exact_native_pngs':s['decoded_frames'],'placeholder_pngs':len(ph),'story_pngs':len(all_frames-ph),'story_pictures_visually_checked':len(seen-ph),'placeholders_visually_checked':len(seen & ph),'direct_story_pictures_visually_checked':len(direct-ph),'identical_prior_story_pictures_only':len(seen-direct-ph),'story_pictures_no_visual_check':len(missing),'unchecked_story_ranges':ints(missing),'seen_at_native_size':ints(by['native']),'compared_adjacent_frames':ints(by['sequence']),'actual_playback_frames':ints(by['playback']),'open_visual_fixes':ints(by['fix']),'open_picture_indicator_ranges':tech,'critical_actions_open':open_actions,'covers_whole_scene':whole,'has_an_encoded_audio_stream':bool(s['audio_stream_codecs']),'release_picture_gate':'PASS' if ready else 'NOT RELEASED','warning':'Picture gate only. A PNG, hold, or placeholder is never automatically considered visually seen; presence of an audio stream is not validation of voices or a complete listening pass.'}
    json_out(out/'status.json',z);print(json.dumps({k:z[k] for k in ['exact_native_pngs','placeholder_pngs','story_pictures_visually_checked','story_pictures_no_visual_check','release_picture_gate']},ensure_ascii=False));return 0 if ready else 2

def log(a):
    s=js(a.out/'source.json');lo,hi=s['coverage']; rows=[]
    if not s['complete'] or not a.reviewer.strip() or len(a.note.strip())<12:raise ValueError('Require completed decode and a specific actual observation')
    for r in a.range:
        x,y=split_range(r)
        if not lo<=x<=y<=hi:raise ValueError('Attestation exceeds decoded span')
        e=dict(source_sha256=s['source_sha256'],first=x,last=y,mode=a.mode,reviewer=a.reviewer,note=a.note,verdict=a.verdict)
        if a.mode=='permit':
            ov={f for r in ledger(a.out,s) if r['mode'] in ('board','native') for f in range(r['first'],r['last']+1)};events=js(a.out/'machine-events.json')['events']
            if not a.kind or not set(range(x,y+1))<=ov or not all(any(t['kind']==a.kind and t['first']<=f<=t['last'] for t in events) for f in range(x,y+1)):raise ValueError('Permit requires matching alert and already visually reviewed frames')
            e['kind']=a.kind
        rows.append(e)
    with (a.out/'visual-entries.jsonl').open('a') as fp:fp.write(''.join(json.dumps(e,ensure_ascii=False)+'\n' for e in rows))
    return report(a.out)

def carry(a):
    old,new=a.prior,a.out; so,sn=js(old/'source.json'),js(new/'source.json'); keys=('encoded_fps','native_size','expected_full_encoded_frames','coverage','cue_sha256','placeholder_ranges')
    if not so['complete'] or not sn['complete'] or so['source_sha256']==sn['source_sha256'] or any(so[k]!=sn[k] for k in keys):raise ValueError('Expected independently decoded distinct revisions with identical timeline, coverage and size')
    def rf(d,z):
        v=d/z['source_relative_to_review']; ph=d/'pictures.framehash'; entries=[]
        if not v.is_file() or digest(v)!=z['source_sha256'] or digest(ph)!=z['picture_rgb_hash_manifest_sha256']:raise ValueError('Source or RGB evidence changed on disk')
        for ln in ph.read_text().splitlines():
            if ln.startswith('#') or not ln.strip():continue
            a,b,c,t,n,e=[x.strip() for x in ln.split(',')]
            entries.append((int(c),int(t),int(n),e))
        if len(entries)!=z['decoded_frames'] or len(set(x[0] for x in entries))!=len(entries):raise ValueError('Invalid RGB timeline receipt')
        return sorted(entries)
    va,vb=rf(old,so),rf(new,sn);lo,hi=sn['coverage']; changed={lo+i for i,(p,q) in enumerate(zip(va,vb)) if p!=q}
    blocked=set(changed)
    for x,y in ints(changed):blocked.update(range(max(lo,x-2),min(hi,y+2)+1))
    for r in a.fresh or []:
        x,y=split_range(r)
        if not lo<=x<=y<=hi:raise ValueError('Fresh review guard exceeds ledger')
        blocked.update(range(x,y+1))
    prev=list(ledger(old,so))
    for e in prev:
        if e['verdict']=='fix':blocked.update(range(e['first'],e['last']+1))
    rows=[]
    for e in prev:
        if e['verdict']!='ok' or e['mode'] not in ('board','native','sequence'):continue
        for x,y in ints(set(range(e['first'],e['last']+1))-blocked):
            rows.append(dict(e,first=x,last=y,source_sha256=sn['source_sha256'],from_source_sha256=so['source_sha256'],from_ledger=os.path.relpath(old,new),from_entry_range=[e['first'],e['last']],from_entry_sha256=hashlib.sha256(json.dumps(e,sort_keys=True,ensure_ascii=False).encode()).hexdigest(),provenance='Actually examined on other export. Independently decoded RGB24 hash, duration and timestamp match at every reused picture. No new viewing, FIX, playback or exception transferred.'))
    with tempfile.NamedTemporaryFile('w',dir=new,prefix='.prior-',delete=False) as f:
        f.writelines(json.dumps(e,ensure_ascii=False)+'\n' for e in rows);t=f.name
    os.replace(t,new/'prior-identical-pictures.jsonl')
    summary=dict(prior_sha256=so['source_sha256'],final_sha256=sn['source_sha256'],unchanged_decoded_pictures=len(va)-len(changed),changed_decoded_pictures=len(changed),changed_ranges=ints(changed),not_copied_needs_fresh_check=ints(blocked),new_linked_evidence_rows=len(rows),prior_direct_ledger_sha256=digest(old/'visual-entries.jsonl') if (old/'visual-entries.jsonl').exists() else None)
    json_out(new/'carry-manifest.json',summary);print(json.dumps(summary));return report(new)

def main():
    p=argparse.ArgumentParser(description=__doc__,formatter_class=argparse.RawDescriptionHelpFormatter);sub=p.add_subparsers(dest='cmd',required=True); b=sub.add_parser('build');b.add_argument('video',type=Path);b.add_argument('--out',type=Path,required=True);b.add_argument('--role',choices=ROLES,required=True);b.add_argument('--cues',type=Path,default=DEFAULT);b.add_argument('--offset',type=int);b.add_argument('--range');b.add_argument('--placeholders',type=Path,help='JSON {encoded_fps:24, ranges:[{first,last,reason}]} with native encoded frame numbers.')
    m=sub.add_parser('mark');m.add_argument('out',type=Path);m.add_argument('--range',action='append',required=True);m.add_argument('--mode',choices=('board','native','sequence','playback','permit'),required=True);m.add_argument('--verdict',choices=('ok','fix'),default='ok');m.add_argument('--kind');m.add_argument('--reviewer',required=True);m.add_argument('--note',required=True)
    s=sub.add_parser('status');s.add_argument('out',type=Path)
    c=sub.add_parser('carry');c.add_argument('prior',type=Path);c.add_argument('out',type=Path);c.add_argument('--fresh',action='append',help='inclusive additional changed-shot seam guard')
    a=p.parse_args()
    return build(a) if a.cmd=='build' else log(a) if a.cmd=='mark' else carry(a) if a.cmd=='carry' else report(a.out)

if __name__=='__main__':
    try:sys.exit(main())
    except (ValueError,OSError,sp.CalledProcessError,RuntimeError) as e:print('Scene 1 picture QA failed:',e,file=sys.stderr);sys.exit(1)
