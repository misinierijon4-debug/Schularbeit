#!/usr/bin/env python3
"""Render the production's short, silent, monochrome English credit roll."""
import argparse, json, os, subprocess, sys
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

BASE = Path(__file__).parent
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('output', type=Path)
parser.add_argument('--credits', type=Path, default=BASE/'credits.json')
parser.add_argument('--fps', type=int, default=24, choices=(24, 25, 30))
parser.add_argument('--size', type=int, default=1080, choices=(540, 720, 1080))
opt=parser.parse_args()
data=json.loads(opt.credits.read_text())
W,H=opt.size*16//9,opt.size
scale=H/1080
def px(x): return round(x*scale)
fonts=Path(os.environ.get('CREDIT_FONT_DIR','/usr/share/fonts/truetype/dejavu'))
def font(name,size): return ImageFont.truetype(str(fonts/name),px(size))
regular=font('DejaVuSans.ttf',34)
bold=font('DejaVuSans-Bold.ttf',61)
label=font('DejaVuSansMono.ttf',23)
cast=font('DejaVuSans-Bold.ttf',36)
canvas=Image.new('L',(W,px(1550)),0)
d=ImageDraw.Draw(canvas)
def put(text,x,y,f,fill=236,align='mt'):
    d.text((px(x),px(y)),text,font=f,fill=fill,anchor=align)
put(data['title'],960,40,bold)
put('VOICE CAST',960,185,label,170)
for i,(role,name) in enumerate(data['roles']):
    y=257+i*72
    put(role,925,y+8,label,192,'rt')
    put(name,1005,y,cast,237,'lt')
for y,block in zip((690,927,1090),data['credit_blocks']):
    put(block[0],960,y,label,170)
    for i,line in enumerate(block[1:]): put(line,960,y+52+i*53,regular)
if 'sound' in data:
    put('MUSIC & SOUND',960,1330,label,170)
    for i,line in enumerate(data['sound']): put(line,960,1373+i*44,regular,218)

frames=round(20.0*opt.fps)
out=opt.output
out.parent.mkdir(parents=True,exist_ok=True)
cmd=['ffmpeg','-hide_banner','-v','error','-y','-f','rawvideo','-pix_fmt','gray','-s',f'{W}x{H}','-r',str(opt.fps),'-i','pipe:0','-f','lavfi','-i','anullsrc=r=48000:cl=stereo','-c:v','libx264','-preset','veryfast','-crf','15','-pix_fmt','yuv420p','-c:a','aac','-b:a','128k','-t','20','-movflags','+faststart',str(out)]
p=subprocess.Popen(cmd,stdin=subprocess.PIPE)
# Keep a short clean black tail; the score is deliberately left silent.
for k in range(frames):
    t=k/opt.fps
    shift=max(0,min(1,(t-.55)/18.95))
    # Start with title already centered a little high, then rise at a readable, steady pace.
    y=px(330-1900*shift)
    opacity=max(0,min(1,t/.55,(20-t)/.55))
    im=Image.new('L',(W,H),0)
    if -canvas.height<y<H:
        src=canvas if opacity==1 else canvas.point([int(gray*opacity) for gray in range(256)])
        im.paste(src,(0,y))
    p.stdin.write(im.tobytes())
p.stdin.close()
if p.wait(): sys.exit('ffmpeg failed')
