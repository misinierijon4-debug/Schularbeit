#!/usr/bin/env python3
"""Compare individual native full-chroma and luma pixels on important performance/transition frames.
This confirms encode fidelity in a sample. It cannot certify anatomical/acting quality."""
import argparse,subprocess as sp,numpy as np,json,tempfile,hashlib
from pathlib import Path
from fractions import Fraction as F
def rnd(v):return (2*v.numerator+v.denominator)//(2*v.denominator)
WIDTH=1920;HEIGHT=1080;WH=WIDTH*HEIGHT;FB=WH*3//2
def extract(src,frames,out):
 args=['ffmpeg','-hide_banner','-v','error','-y','-threads','2','-i',src,'-map','0:v:0','-an','-sn','-dn','-filter_threads','1','-vf','select='+ '+'.join(f'eq(n\\,{n})' for n in frames),'-fps_mode','passthrough','-pix_fmt','yuv420p','-f','rawvideo',out]
 sp.run(args,check=True);assert out.stat().st_size==FB*len(frames),(src,out.stat().st_size,FB*len(frames))
def sha(p):
 h=hashlib.sha256()
 with open(p,'rb') as f:
  for b in iter(lambda:f.read(1<<20),b''):h.update(b)
 return h.hexdigest()
def block_ssim(x,y):
 # Standard C1/C2, 8×8 local luma populations. Frame height is divisible by 8.
 x=x.reshape(HEIGHT//8,8,WIDTH//8,8).astype(np.float32);y=y.reshape(HEIGHT//8,8,WIDTH//8,8).astype(np.float32)
 ax=(1,3);mx=x.mean(ax);my=y.mean(ax)
 vx=(x*x).mean(ax)-mx**2;vy=(y*y).mean(ax)-my**2;cov=(x*y).mean(ax)-mx*my
 ssim=((2*mx*my+6.5025)*(2*cov+58.5225))/((mx**2+my**2+6.5025)*(vx+vy+58.5225))
 return float(ssim.mean())
def main():
 ap=argparse.ArgumentParser(description=__doc__);ap.add_argument('film',type=Path);ap.add_argument('sources',nargs=5,type=Path);ap.add_argument('--report',type=Path,required=True);a=ap.parse_args();ref=json.loads(a.film.with_suffix('.qc.json').read_text())
 assert ref['output_sha256']==sha(a.film)
 # Scene clock fixed in authoring; inspect story-important anchors across all five segments.
 focus=[[135,1056,1494,2630,3067,3370],[23,216,706,1215,1356,1663],[138,1566,3504,3919,3964,3980,4665,5373],[133,840,2008,2590,3528,3811,4700,5338,6330],[105,224,360]]
 plan=[];gbase=0
 for i,(p,c) in enumerate(zip(a.sources,ref['scenes'])):
  assert sha(p)==c['source_sha256'],c
  native_n=c['source_frames'];rate=F(c['source_rate'])
  local=sorted(set([0,1,native_n-2,native_n-1]+focus[i]))
  assert all(0<=j<native_n for j in local)
  global_frames=[gbase+rnd(F(j*30,rate)) for j in local]; assert len(set(global_frames))==len(local)
  plan.append((i,p,local,global_frames));gbase+=c['video_frames']
 frames=[j for _,_,_,gs in plan for j in gs];results=[]
 with tempfile.TemporaryDirectory(dir=a.report.parent,prefix='detail-') as td:
  d=Path(td);film=d/'film.yuv';extract(a.film,frames,film);filmdata=np.memmap(film,'u1',mode='r').reshape(-1,FB)
  g=0
  for i,p,local,gs in plan:
   pf=d/f's{i+1}.yuv';extract(p,local,pf);orig=np.memmap(pf,'u1',mode='r').reshape(-1,FB)
   for k,(n,q) in enumerate(zip(local,gs)):
    x,y=orig[k],filmdata[g]; yy=(x.astype(np.int16)-y.astype(np.int16)).astype(np.float32);rms=np.sqrt([np.mean(yy[s]**2) for s in (slice(WH),slice(WH,WH*5//4),slice(WH*5//4,None))]);psnr=20*np.log10(255/np.maximum(rms,1e-8));p999=np.percentile(np.abs(yy[:WH]),99.9)
    results.append(dict(scene=i+1,native_frame=n,master_frame=q,luma_psnr_db=round(float(psnr[0]),2),u_psnr_db=round(float(psnr[1]),2),v_psnr_db=round(float(psnr[2]),2),avg_block_ssim_y=round(block_ssim(x[:WH],y[:WH]),6),p999_luma_abs_error=round(float(p999),3)))
    g+=1
   del orig;pf.unlink()
  del filmdata
 worst={k:min(r[k] for r in results) for k in ('luma_psnr_db','u_psnr_db','v_psnr_db','avg_block_ssim_y')};passed=worst['luma_psnr_db']>38 and worst['avg_block_ssim_y']>.98
 o=dict(film_sha256=ref['output_sha256'],frame_scope='Full 1920x1080 Y plus encoded 960x540 U+V samples; performance/seam sample only, not a visual anatomy sign-off',measurements=len(results),minimum=worst,frames=results,passed=passed)
 a.report.write_text(json.dumps(o,indent=2)+'\n');print(len(results),worst,passed);assert passed,'Inspect failure'
if __name__=='__main__':main()
