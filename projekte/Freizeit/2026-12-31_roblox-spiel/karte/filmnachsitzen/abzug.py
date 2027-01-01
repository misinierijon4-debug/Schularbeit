"""Entwickelt die neun Blender-Bilder in beiden Sprachen für die Handyansicht."""
from pathlib import Path
import sys
import zipfile
from PIL import Image, ImageDraw, ImageFont
from scipy.ndimage import gaussian_filter
import numpy as np

ziel = Path(sys.argv[1])
ziel.mkdir(exist_ok=True, parents=True)
plan = Path("runde.txt").read_text().splitlines()
assert len(plan) == 9
font = ImageFont.truetype("DejaVuSans.ttf", 32)
with zipfile.ZipFile(ziel / "Nachsitzen-DE-FR.zip", "w") as archiv:
    for i, zeile in enumerate(plan, 1):
        _, _, de, fr = zeile.split("|")
        a = np.asarray(Image.open(f"R{i}.png").convert("RGB"), dtype=np.float32)
        h, w, _ = a.shape
        assert (w,h) == (1152,648)
        # Flächen glätten, Kreideränder und feine Konturen bewahren.
        weich = gaussian_filter(a, (1.45,1.45,0))
        diff = a - weich
        var = gaussian_filter((diff**2).mean(axis=2), 1.6)
        a = weich + diff * np.clip((var[:,:,None]-85)/1450,.10,1)
        y,x = np.ogrid[-1:1:h*1j, -1:1:w*1j]
        rand = 1 - .054*(x*x+y*y)**2
        bild = Image.fromarray(np.uint8(255*(a.clip(0,255)/255)**.91*rand[:,:,None]))
        for sprache, text in [('de',de), ('fr',fr)]:
            datei = f"Nachsitzen-{i:02}.jpg"
            ausgabe = ziel / datei if sprache=='de' else Path('fr') / datei
            ausgabe.parent.mkdir(parents=True,exist_ok=True)
            kopie = bild.copy()
            if text:
                stift = ImageDraw.Draw(kopie,"RGBA")
                breite = font.getlength(text)
                h = 85 if i == 7 else h  # Kreidefinger unter dem Geschenk freihalten
                stift.rounded_rectangle(((w-breite)/2-18,h-69,(w+breite)/2+18,h-16),10,(5,9,12,197))
                stift.text((w/2,h-44), text, font=font, anchor='mm',fill='#fffaf0')
            kopie.save(ausgabe,quality=94,subsampling=0)
            archiv.write(ausgabe, sprache+'/'+datei)
