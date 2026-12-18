#!/usr/bin/env python3
"""Replace the 79 frames of cut 2.13 without re-encoding V5 audio/other shots."""
import argparse,hashlib,json,subprocess,tempfile
from pathlib import Path
from fractions import Fraction
p=argparse.ArgumentParser(description=__doc__);p.add_argument('base',type=Path);p.add_argument('cut',type=Path);p.add_argument('out',type=Path);p.add_argument('--report',type=Path);args=p.parse_args()
base,cut,out=(z.resolve() for z in (args.base,args.cut,args.out));first,last=1515,1594;total=1856
def run(*a, cap=False):
    return subprocess.run(list(map(str,a)),check=True,stdout=subprocess.PIPE if cap else None,stderr=None).stdout
def sha(f):
    with open(f,'rb') as h: return hashlib.file_digest(h,'sha256').hexdigest()
def ff(*a): run('ffmpeg','-hide_banner','-loglevel','error','-nostdin','-y',*a)
def pk(f, which='v:0'):
    return json.loads(run('ffprobe','-v','error','-select_streams',which,'-show_packets','-show_data_hash','SHA256','-show_entries','packet=pts,dts,duration,flags,data_hash','-of','json',f,cap=True))['packets']
def pix(f,a=None,b=None):
    cmd=['ffmpeg','-hide_banner','-loglevel','error','-nostdin','-threads','2','-i',f,'-map','0:v:0','-an']
    if a is not None: cmd+=['-vf',f'trim=start_frame={a}:end_frame={b}']
    cmd+=['-threads','1','-fps_mode','passthrough','-pix_fmt','yuv420p','-f','framemd5','-']
    return [l.rsplit(',',1)[1].strip() for l in run(*cmd,cap=True).decode().splitlines() if l.strip() and not l.startswith('#')]
assert sha(base)=='984715b76cddbee5b3ca7c463883b8f5a9b2e0c693913a53515faf5deb707002'
u,v=pk(base),pk(cut);assert len(u)==total and len(v)==last-first
assert 'K' in u[first]['flags'] and 'K' in u[last]['flags']
assert (u[first]['pts'],u[last]['pts'])==(first*1000,last*1000)
out.parent.mkdir(parents=True,exist_ok=True)
with tempfile.TemporaryDirectory(dir=out.parent) as tmp:
    d=Path(tmp)
    ff('-i',base,'-map','0:v:0','-c:v','copy','-f','segment','-segment_format','mp4','-segment_times',f'{first/24:.9f},{last/24:.9f}','-reset_timestamps','1','-segment_format_options','video_track_timescale=24000',d/'v%02d.mp4')
    assert len(pk(d/'v00.mp4'))==first and len(pk(d/'v02.mp4'))==total-last
    (d/'new.mp4').symlink_to(cut)
    (d/'frames.ffconcat').write_text(''.join(f"file '{n}'\nduration {l/24:.9f}\n" for n,l in [('v00.mp4',first),('new.mp4',last-first),('v02.mp4',total-last)]))
    outx=d/'final.mp4'
    ff('-f','concat','-safe','0','-auto_convert','0','-i',d/'frames.ffconcat','-i',base,'-map','0:v:0','-map','1:a:0','-c','copy','-video_track_timescale','24000','-movie_timescale','48000','-movflags','+faststart',outx)
    new=pk(outx)
    # The job is not accepted unless all original/replacement compressed packets survived unchanged.
    assert sorted(x['pts'] for x in new)==[i*1000 for i in range(total)]
    expected=u[:first]+v+u[last:]
    assert [x['data_hash'] for x in new]==[x['data_hash'] for x in expected]
    aa,bb=pk(base,'a:0'),pk(outx,'a:0')
    assert aa==bb
    orig=pix(base);extra=pix(cut);actual=pix(outx)
    assert len(orig)==len(actual)==total and len(extra)==last-first
    assert actual==orig[:first]+extra+orig[last:], 'decoded frames differ from intended master/cut'
    outx.replace(out)
    info={'source_sha256':sha(base),'cut_sha256':sha(cut),'output_sha256':sha(out),'frames':total,'changed_interval_inclusive':[first,last-1],'old_picture_frames_pixel_exact':total-(last-first),'new_picture_frames_pixel_exact':last-first,'untouched_audio_packets_including_timestamps':len(aa),'audio_reencoded':False,'presentation':'1920x1080, 24 fps'}
    if args.report: args.report.write_text(json.dumps(info,indent=2)+'\n')
    print(json.dumps(info))
