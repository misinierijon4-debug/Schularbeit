#!/usr/bin/env python3
"""Photometric and cadence check directly against the decoded 30fps classroom export.
Not a substitute for judging performance or faces at native size. Receipt covers EVERY frame
as a compact 96x54 luma fingerprint; use the upstream native image reviews for drawings.
"""
import argparse,json,subprocess as sp,sys
from fractions import Fraction as F
from pathlib import Path
import numpy as np
W,H=96,54
def raw(p):
 b=sp.check_output(['ffmpeg','-hide_banner','-v','error','-threads','2','-i',p,'-an','-sn','-dn','-map','0:v:0','-filter_threads','1','-vf',f'scale={W}:{H}:flags=area,format=gray','-fps_mode','passthrough','-f','rawvideo','-'])
 return np.frombuffer(b,dtype=np.uint8).reshape(-1,W*H)
def rnd(v):return (2*v.numerator+v.denominator)//(2*v.denominator)
def main():
 ap=argparse.ArgumentParser(description=__doc__);ap.add_argument('film',type=Path);ap.add_argument('sources',type=Path,nargs='+');ap.add_argument('--report',type=Path,required=True);a=ap.parse_args()
 receipt=json.loads(a.film.with_suffix('.qc.json').read_text()); assert len(receipt['scenes'])==len(a.sources)
 assert receipt['mode']=='30'
 f=raw(a.film); n0=0; report=[]
 for p,m in zip(a.sources,receipt['scenes']):
  r=raw(p);n=m['video_frames'];native=F(m['source_rate'])
  s=f[n0:n0+n];assert len(r)==m['source_frames'] and len(s)==n
  # FFmpeg fps=30 round=near assigns each input timestamp to a 30Hz tick.
  start=np.array([rnd(F(j*30,native)) for j in range(len(r))],dtype=np.int32)
  k=np.minimum(len(r)-1,np.searchsorted(start,np.arange(n),side='right')-1)
  assert len(set(map(int,k)))==len(r),'Native images dropped in presentation'
  errs=np.concatenate([np.mean(np.abs(s[z:z+150].astype(np.int16)-r[k[z:z+150]].astype(np.int16)),axis=1) for z in range(0,n,150)])
  li=np.argsort(errs)[-5:][::-1]
  report.append(dict(scene=m['scene'],native_drawings=len(r),presentation_frames=n,held_ticks=n-len(r),exact_cadence_all_native_seen=True,luma_fingerprint_size=[W,H],mean_abs_luma_error=float(errs.mean()),p99=float(np.percentile(errs,99)),worst_frame_errors=[{'global_frame':n0+int(j),'source_frame':int(k[j]),'abs_error_0_255':round(float(errs[j]),5)} for j in li]))
  n0+=n
 assert len(f)==n0
 maxerr=max(e['worst_frame_errors'][0]['abs_error_0_255'] for e in report)
 result={'source_master_sha256':receipt['output_sha256'],'total_presentation_frames':len(f),'all_native_pictures_represented':True,'all_presentation_frames_compared_at_expected_native_image':True,'maximum_low_resolution_luma_mae_0_255':maxerr,'scenes':report,'pass':maxerr<2.8}
 a.report.write_text(json.dumps(result,indent=2)+'\n');print(result['pass'],len(f),maxerr);assert result['pass'],'Inspect frames flagged in report'
if __name__=='__main__':main()
