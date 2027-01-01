"""Lokale Vorschau-Geometrie, Eingaben bleiben unverändert."""
import sys, json, os, struct, re
import numpy as np
from karte import lesen
sys.path.insert(0,'detail')
from masken import maske
from pferde import pferd
from vtkmodules.all import vtkImageData,vtkFlyingEdges3D,vtkQuadricDecimation
from vtkmodules.util.numpy_support import numpy_to_vtk,vtk_to_numpy

def save(name,p,n,c,f):
    data=np.c_[p,n,c].astype('f')
    with open(name+'.mesh','wb') as out:
        out.write(struct.pack('ii',len(p),f.size))
        data.tofile(out)
        f.astype('i').tofile(out)

def carving(name,s,palette,target):
    grid=vtkImageData()
    grid.SetDimensions(*s.d.shape)
    grid.GetPointData().SetScalars(numpy_to_vtk(s.d.ravel(order='F'),deep=True))
    alg=vtkFlyingEdges3D()
    alg.SetInputData(grid)
    alg.SetValue(0,0)
    alg.Update()
    dec=vtkQuadricDecimation()
    dec.SetInputConnection(alg.GetOutputPort())
    dec.SetTargetReduction(max(0,1-target/alg.GetOutput().GetNumberOfCells()))
    dec.Update()
    a=dec.GetOutput()
    q=vtk_to_numpy(a.GetPoints().GetData())
    p=q*s.h+s.lo
    f=vtk_to_numpy(a.GetPolys().GetConnectivityArray()).reshape(-1,3)
    idx=tuple(np.clip(np.rint(q).astype(int),0,np.array(s.form)-1).T)
    n=np.array([v[idx] for v in np.gradient(s.d)]).T
    n/=np.maximum(1e-6,np.linalg.norm(n,axis=1,keepdims=True))
    c=np.asarray([list(bytes.fromhex(x)) for x in palette.split()])[s.art[idx]]/255
    c*=.45+.55*s.offenheit(p)[:,None]
    def rob(x):return x[:,[0,2,1]]*[1,1,-1]
    save(name,rob(p),rob(n),c,f)

def hasan():
    a=json.load(open('Hasan.gltf'))
    raw=open('Hasan.bin','rb').read()
    def read(i):
        x=a['accessors'][i]
        view=a['bufferViews'][x['bufferView']]
        return np.frombuffer(raw,{5126:'f',5123:'H',5125:'I'}[x['componentType']],offset=view.get('byteOffset',0)+x.get('byteOffset',0),count=x['count']*{'VEC3':3,'VEC2':2,'SCALAR':1}[x['type']]).reshape(x['count'],-1)
    for node in a['nodes']:
        if node['name'] in ('Kopf','Kiefer','Glut','Trophaeen'):continue
        z=a['meshes'][node['mesh']]['primitives'][0]
        p,n,uv=[read(z['attributes'][k]) for k in ('POSITION','NORMAL','TEXCOORD_0')]
        save(node['name'],p+node['translation'],n,np.c_[uv,np.full(len(uv),-1)],read(z['indices']))

def mapdata():
    with open('platz.dat','w') as fp:
        for path,o in lesen('Detail.rbxm'):
            if '/Karussell/' not in path:continue
            name=o['Name']
            R,p=o['CFrame']
            horse=re.search(r'/Pferd_(\d+)/',path)
            if horse:
                if name!='Platz':continue
                i=int(horse[1])-1
                name='Pferd'+'ACBACBCB'[i]
                p=np.array([9.75*np.sin(i*np.pi/4),[3.25,4.35,3.7,4.55,3.2,4.3,3.75,4.5][i],9.75*np.cos(i*np.pi/4)])
                size=[1]*3
            else:
                if name=='Platz' or o.get('Transparency',0)>.7:continue
                size=o['size']
                name=['Kugel','Block','Rohr'][o.get('shape',1)]
            print(name,bytes(o.get('Color3uint8',[100,42,25])).hex(),*p,*size,*R.flatten(),file=fp)
hasan()
mapdata()
if not os.path.exists('MaskeLacht.mesh'):
    carving('MaskeLacht',maske('MaskeLacht',.012),'efbc83 ae2422 25100a ae2317 fff0c0 11090a 776958 b5653e',10500)
for i,n in enumerate('ABC'):
    if not os.path.exists('Pferd'+n+'.mesh'):
        carving('Pferd'+n,pferd('Pferd'+n,.034)[0],['ecc896','506277','cf7b42'][i]+' 301c19 130d0a 99241a 7c2622 e8b449 4a2418 a83329 ffc78b 130b08 c81414 827369 f6cc76 79382b',9500)
