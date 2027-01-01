import sys,types,pickle,numpy as np
sys.path.insert(0,'build')
import modell as m
def mc(a,level,spacing):
 import vtk
 from vtk.util.numpy_support import numpy_to_vtk,vtk_to_numpy
 d=vtk.vtkImageData();d.SetDimensions(*a.shape);d.SetSpacing(*spacing);d.GetPointData().SetScalars(numpy_to_vtk(a.flatten(order='F'),deep=True))
 c=vtk.vtkFlyingEdges3D();c.SetInputData(d);c.SetValue(0,0);c.Update();q=c.GetOutput()
 return vtk_to_numpy(q.GetPoints().GetData()).copy(),vtk_to_numpy(q.GetPolys().GetData()).reshape(-1,4)[:,1:].copy(),0,0
sys.modules['skimage.measure']=types.SimpleNamespace(marching_cubes=mc)
sys.modules['skimage.draw']=types.SimpleNamespace(polygon=None)
sys.modules['gesicht']=types.SimpleNamespace(AUSDRUECKE=['leer'])
np.save('gesicht_leer_hoehe.npy',np.zeros((200,140)))
t=m.alles('.',False)
print([(x.name,x.mat) for x in t])
pickle.dump((t,m.K),open('te.pkl','wb'))
