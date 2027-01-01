import sys,os,pickle,bpy,numpy as np
sys.path.insert(0,os.path.abspath('build'))
import bauen as b
teile,b.M.K=pickle.load(open('te.pkl','rb'))
bpy.ops.wm.read_factory_settings(use_empty=True)
arm=b.skelett()
colors=dict(haut='68655d',kreide='ede2ce',gesicht_leer='223e37',holz='744326',messing='cf995d',haar='281c17',tweed='633e2c',hemd='bbb09a',strick='35483e',krawatte='791b18',flicken='36241b')
def stoff(name):
    if name in bpy.data.materials:return bpy.data.materials[name]
    m=bpy.data.materials.new(name);m.use_nodes=True
    n=m.node_tree.nodes;l=m.node_tree.links.new
    p=n.get('Principled BSDF');p.inputs['Roughness'].default_value=.74
    if name=='messing':p.inputs['Metallic'].default_value=.8
    uv=n.new('ShaderNodeTexCoord').outputs['Object']
    def noise(scale):
        q=n.new('ShaderNodeTexNoise');q.inputs['Scale'].default_value=scale;q.inputs['Detail'].default_value=5;l(uv,q.inputs[0]);return q.outputs[0]
    a=noise(11)
    if name=='tweed':
        for axis in 'XZ':
            w=n.new('ShaderNodeTexWave');w.bands_direction=axis;w.inputs['Scale'].default_value=7;w.inputs['Distortion'].default_value=1.3;l(uv,w.inputs[0])
            t=n.new('ShaderNodeMath');t.operation='LESS_THAN';l(w.outputs[0],t.inputs[0]);t.inputs[1].default_value=.08
            u=n.new('ShaderNodeMath');u.operation='ADD';l(a,u.inputs[0]);l(t.outputs[0],u.inputs[1]);a=u.outputs[0]
    r=n.new('ShaderNodeValToRGB')
    for e,k in zip(r.color_ramp.elements,[.12,2.2]):
        e.color=(*(k*(i/255)**2.2 for i in bytes.fromhex(colors.get(name,'36231a'))),1)
    l(a,r.inputs[0]);l(r.outputs[0],p.inputs[0])
    bump=n.new('ShaderNodeBump');bump.inputs['Distance'].default_value=.002;bump.inputs['Strength'].default_value=.45;l(noise(340),bump.inputs['Height']);l(bump.outputs[0],p.inputs['Normal'])
    return m
for t in teile:
    if t.name.startswith(('Klassenbuch','Lese','Krawatte_')):continue
    o=b.netz(t.name,np.concatenate(t.v),np.concatenate(t.f),np.concatenate(t.uv),stoff(t.mat));b.gruppen(o,t)
    o.parent=arm;o.modifiers.new('Rig','ARMATURE').object=arm
bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath('figur.blend'))
