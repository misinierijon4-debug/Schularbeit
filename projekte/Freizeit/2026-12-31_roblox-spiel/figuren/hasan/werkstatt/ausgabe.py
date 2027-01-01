raw=bytearray()
gl=dict(asset={'version':'2.0','generator':'Hasan / Nachtwerk'},scene=0,scenes=[{'nodes':[]}],nodes=[],meshes=[],accessors=[],bufferViews=[],images=[],materials=[],textures=[])
def buf(d):
 off=len(raw);raw.extend(d)
 gl['bufferViews'].append({'buffer':0,'byteOffset':off,'byteLength':len(d)})
 raw.extend(bytes((-len(raw))%4))
 return len(gl['bufferViews'])-1
def accessor(a,kind):
 integer=kind=='SCALAR'
 a=np.array(a,dtype='<u2' if integer else '<f4')
 assert np.isfinite(a).all()
 ac=dict(bufferView=buf(a.tobytes()),componentType=5123 if integer else 5126,type=kind,count=len(a))
 if not integer:ac.update(min=a.min(0).tolist(),max=a.max(0).tolist())
 gl['accessors'].append(ac)
 return len(gl['accessors'])-1
for i,(name,ext) in enumerate([('Frack','jpg'),('Holz','png')]):
 gl['images'].append(dict(name=name,bufferView=buf(Path(name+'.'+ext).read_bytes()),mimeType='image/'+('jpeg' if i==0 else 'png')))
 gl['textures'].append(dict(source=i))
 gl['materials'].append(dict(name=name,pbrMetallicRoughness=dict(baseColorTexture=dict(index=i),metallicFactor=0,roughnessFactor=.66),doubleSided=True))
gl['materials'].append(dict(name='Glut',pbrMetallicRoughness=dict(baseColorFactor=[1,.49,.015,1],metallicFactor=0,roughnessFactor=.5),emissiveFactor=[1,.62,.09]))
stats={};total=0
for name,arrays in pieces.items():
 P=[];N=[];U=[];F=[]
 for p,n,u,f in arrays:
  F.extend(f+len(P));P.extend(p);N.extend(n);U.extend(u)
 p=np.array(P);assert len(p)<65535
 mn=p.min(0);mx=p.max(0);origin=.5*(mn+mx)
 stats[name]=[origin.tolist(),(mx-mn).tolist()]
 print(name,len(F),'triangles')
 total+=len(F)
 prim=dict(attributes={'POSITION':accessor(p-origin,'VEC3'),'NORMAL':accessor(N,'VEC3'),'TEXCOORD_0':accessor(U,'VEC2')},indices=accessor(np.array(F).ravel(),'SCALAR'),material={'Visier':1,'Glut':2}.get(name,0))
 gl['scenes'][0]['nodes'].append(len(gl['nodes']))
 gl['nodes'].append(dict(name=name,mesh=len(gl['meshes']),translation=origin.tolist()))
 gl['meshes'].append(dict(name=name,primitives=[prim]))
print('Summe',total)
Path('messung.json').write_text(json.dumps(stats))
gl['buffers']=[dict(byteLength=len(raw))]
j=json.dumps(gl,separators=(',',':')).encode()
j+=b' '*((-len(j))%4)
Path('Hasan-Nacht.glb').write_bytes(struct.pack('<4sIII4s',b'glTF',2,28+len(j)+len(raw),len(j),b'JSON')+j+struct.pack('<I4s',len(raw),b'BIN\0')+raw)
# Studio erhält separate Dateien, damit die Texturen direkt bearbeitbar sind.
idx=gl['accessors'][0]['bufferView']
start=gl['bufferViews'][idx]['byteOffset']
gl['bufferViews']=gl['bufferViews'][idx:]
for view in gl['bufferViews']:view['byteOffset']-=start
for a in gl['accessors']:a['bufferView']-=idx
gl['images']=[{'name':'Frack','uri':'Frack.jpg'},{'name':'Holz','uri':'Holz.png'}]
gl['buffers']=[dict(byteLength=len(raw)-start,uri='Hasan.bin')]
Path('Hasan.gltf').write_text(json.dumps(gl,indent=2))
Path('Hasan.bin').write_bytes(raw[start:])
