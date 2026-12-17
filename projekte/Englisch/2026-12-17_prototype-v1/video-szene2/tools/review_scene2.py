#!/usr/bin/env python3
"""Before/after contact strips for readable motion, hand and shape review."""
import argparse, io, json, subprocess
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
parser=argparse.ArgumentParser(description=__doc__)
parser.add_argument("before",type=Path);parser.add_argument("after",type=Path)
parser.add_argument("--out",type=Path,required=True)
parser.add_argument("--cues",type=Path,default=Path(__file__).resolve().parents[1]/"src/scene2-accent-cues.json")
parser.add_argument("--shots",nargs="+",type=int,default=[3,9,11,12])
options=parser.parse_args()
cues=json.loads(options.cues.read_text()); fps=cues["fps"]; fractions=(.09,.26,.48,.68,.89)
font=ImageFont.load_default(size=17); small=ImageFont.load_default(size=13)
options.out.mkdir(parents=True,exist_ok=True)
def frame(video,at):
    # Seeking before the input is frame-accurate with ffmpeg's default accurate seek.
    data=subprocess.check_output(["ffmpeg","-v","error","-ss",f"{(at+.04)/fps:.6f}","-i",str(video),"-frames:v","1","-vf","scale=340:192:force_original_aspect_ratio=decrease,pad=340:192:(ow-iw)/2:(oh-ih)/2","-c:v","png","-f","image2pipe","-threads","1","-"])
    return Image.open(io.BytesIO(data)).convert("RGB")
for shot in options.shots:
    i=shot-1
    if not 0<=i<len(cues["starts"]):raise SystemExit(f"Unknown shot 2.{shot:02}")
    frames=[cues["starts"][i]+round((cues["durations"][i]-1)*x) for x in fractions]
    sheet=Image.new("RGB",(1724,478),"#1c2531")
    d=ImageDraw.Draw(sheet)
    for row,(label,file) in enumerate(zip(("REVISION 2","REVISION 3"),(options.before,options.after))):
        y=row*234
        d.text((10,y+5),f"SCENE 2 · SHOT 2.{shot:02} · {label}",fill="#ebeff6",font=font)
        for k,f in enumerate(frames):
            x=4+k*344
            sheet.paste(frame(file,f),(x,y+30))
            d.text((x+5,y+222),f"frame {f:04d} · {f/fps:.2f} s",fill="#ebeff6",font=small)
    sheet.save(options.out/f"Shot-2-{shot:02}-Vergleich.jpg",quality=92,optimize=True)
