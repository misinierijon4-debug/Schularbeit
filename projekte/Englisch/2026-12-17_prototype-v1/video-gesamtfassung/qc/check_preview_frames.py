#!/usr/bin/env python3
"""Pull exact time-local frames from the completed film into a compact proof sheet."""
import argparse, io, subprocess
from pathlib import Path
from PIL import Image,ImageDraw,ImageFont
p=argparse.ArgumentParser(description=__doc__)
p.add_argument('movie',type=Path);p.add_argument('sheet',type=Path);a=p.parse_args()
checks=[
 (5.0,'1 | First Victor line'),(138.373,'1 | Door edge'),
 (155.24,'1→2 | Hand left open'),(155.34,'1→2 | Alley door'),
 (155.291667+64.95,'2 | Palm reflection'),(232.57,'2→3 | Alley fade'),
 (232.68,'2→3 | Park opens'),(264.30,'3 | Reading montage'),
 (365.32,'3 | The fall'),(232.625+179.67,'3 | Paperback grip'),
 (425.16,'3→4 | Lab opening'),(425.125+95.21,'4 | V‑1 asks'),
 (425.125+105.63,'4 | Victor responds'),(425.125+188.73,'4 | Victor has no voice'),
 (689.9,'4 | Closing line'),(703.7,'Credits | Music and sound')]
font=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',14)
canvas=Image.new('RGB',(1280,4*206),'#111518')
d=ImageDraw.Draw(canvas)
for ix,(t,cap) in enumerate(checks):
    b=subprocess.check_output(['ffmpeg','-hide_banner','-v','error','-ss',f'{t:.6f}','-i',str(a.movie),'-vf','scale=318:179:flags=area','-frames:v','1','-c:v','png','-f','image2pipe','-threads','1','-'])
    im=Image.open(io.BytesIO(b)).convert('RGB');x=ix%4*320;y=ix//4*206
    canvas.paste(im,(x+1,y+1));d.text((x+4,y+184),f'{t:07.2f}s  {cap}',font=font,fill='white')
a.sheet.parent.mkdir(parents=True,exist_ok=True)
canvas.save(a.sheet,quality=94)
