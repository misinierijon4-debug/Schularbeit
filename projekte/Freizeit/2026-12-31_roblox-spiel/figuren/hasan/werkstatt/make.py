import json
from pathlib import Path
stats=json.load(open('messung.json'))
link=dict(Visier='Head',Kopf='Head',Glut='Head',Rumpf='Torso',Trophaeen='Torso',Griff='Arm1',Klaue='Arm-1',Schritt='Bein1',Stand='Bein-1')
spec=[]
for name,(p,s) in stats.items():
 spec.append('        '+name+' = {'+', '.join('%.7f'%x for x in p+s)+', "'+link[name]+'"},')
Path('Montage.luau').write_text(Path(__file__).with_name('Montage.template').read_text().replace('SPEZIFIKATION','\n'.join(spec)))
