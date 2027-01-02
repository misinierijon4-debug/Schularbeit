"""Export der neutralen Geometrie und Knochengewichte für die CPU-Vorschau."""
import os, numpy as np, bpy
root=os.path.dirname(__file__)
exec(open(root+'/render.py').read().split('for i in map(int,sys.argv')[0])
palette=dict(haut='847e75',kreide='fff4de',gesicht_leer='22403c',holz='824629',messing='d69853',haar='2c1e17',tweed='794b36',hemd='c9bba0',strick='35483e',krawatte='881b18',flicken='36241b')
bones=[x.name for x in arm.data.bones]
out=open('netz.bin','wb')
dg=b.evaluated_depsgraph_get()
for o in list(s.objects):
    if o.type!='MESH':continue
    skin=o.parent==arm
    if skin:
        o.modifiers.clear()
        limit=32000 if o.name in ('Haende','Haare','Jacke','Aermel') else 7500
        if len(o.data.polygons)>limit:
            o.modifiers.new('Film','DECIMATE').ratio=limit/len(o.data.polygons)
        dg.update()
    ob=o.evaluated_get(dg)
    me=ob.to_mesh()
    me.calc_loop_triangles()
    n=len(me.vertices)
    tri=np.empty((len(me.loop_triangles),3),'i')
    me.loop_triangles.foreach_get('vertices',tri.ravel())
    a=np.zeros((n,10),'f')
    for k,attr in enumerate(('co','normal')):
        q=np.empty((n,3),'f')
        me.vertices.foreach_get(attr,q.ravel())
        a[:,3*k:3*k+3]=q@np.array(o.matrix_world)[:3,:3].T+(0 if k else np.array(o.location))
    mat=o.data.materials[0].name
    if skin:
        col=list(bytes.fromhex(palette.get(mat,'38211a')))
        ids=[bones.index(g.name) for g in o.vertex_groups]
        for i,v in enumerate(me.vertices):
            gs=sorted(v.groups,key=lambda g:-g.weight)[:2]
            if gs:
                a[i,6:8]=[ids[gs[0].group],ids[gs[-1].group]]
                a[i,8]=gs[0].weight/max(.00001,sum(g.weight for g in gs))
    else:
        col=eval(mat[mat.index('('):],{'__builtins__':{}})
    mode=1 if o.name=='Tafel' else 2 if mat=='gesicht_leer' else 3 if mat=='tweed' else 4 if mat=='messing' else 5 if o in chair else 6 if o.name.startswith(('Holz','Pult','Lehrerpult','Heft','Flügelrahmen','Tafelrahmen','Tafelrueckseite','Dielen','Podest','Schublade')) else 0
    np.array([n,len(tri),int(skin),mode,*col],'i').tofile(out)
    a.tofile(out);tri.tofile(out)
    ob.to_mesh_clear()
out.close()
