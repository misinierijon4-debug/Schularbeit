"""Verkleinert ChocoAlan.glb unter 20 MB für den Upload: python fuer_upload.py ChocoAlan.glb klein.glb 90"""
import json,struct,io,sys
from PIL import Image
b=open(sys.argv[1],'rb').read();n=struct.unpack('<I',b[12:16])[0];j=json.loads(b[20:20+n]);B=b[28+n:]
img={i['bufferView']:i for i in j.get('images',[])};out=bytearray()
for k,v in enumerate(j['bufferViews']):
    d=B[v.get('byteOffset',0):][:v['byteLength']]
    if k in img:
        im=Image.open(io.BytesIO(d));gr=im.size[0]>1024 and img[k].get('name','').endswith('Roughness');im=im.resize((1024,1024),Image.LANCZOS) if gr else im;print(img[k].get('name'),img[k]['mimeType'],im.size,im.mode,len(d))
        if len(sys.argv)>3:
            q=io.BytesIO();im.convert('RGB').save(q,'JPEG',quality=int(sys.argv[3]),subsampling=0);
            if len(q.getvalue())<len(d) and im.mode=='RGB': d=q.getvalue();img[k]['mimeType']='image/jpeg'
    while len(out)%4: out.append(0)
    v['byteOffset']=len(out);v['byteLength']=len(d);out+=d
while len(out)%4: out.append(0)
j['buffers'][0]['byteLength']=len(out);s=json.dumps(j,separators=(',',':')).encode();s+=b' '*(-len(s)%4)
r=struct.pack('<III',0x46546C67,2,28+len(s)+len(out))+struct.pack('<II',len(s),0x4E4F534A)+s+struct.pack('<II',len(out),0x4E4942)+bytes(out)
open(sys.argv[2],'wb').write(r);print(len(r)/1e6,'MB',len(j['meshes']),'Netze', [ (m['name']) for m in j['nodes']][:40]); print(j['materials'][0])
