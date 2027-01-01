import bpy as b,sys,os,math
from mathutils import Vector as V
from math import sin,cos,pi
b.ops.wm.read_factory_settings(use_empty=True)
args=sys.argv[sys.argv.index('--')+1:]
mode,w,samples=args[:3]
sc=b.context.scene
sc.render.engine='CYCLES'
sc.cycles.samples=int(samples)
sc.cycles.use_denoising=False
sc.cycles.max_bounces=2
sc.cycles.diffuse_bounces=1
sc.cycles.glossy_bounces=1
sc.cycles.sample_clamp_indirect=1.0
sc.view_settings.view_transform='AgX'
sc.view_settings.look='AgX - Medium High Contrast'
sc.render.resolution_percentage=100
sc.render.resolution_x=int(w)
sc.render.resolution_y=int(int(w)*(1.07 if mode=='Maske' else 1.27 if mode=='Angriff' else 1.43))
sc.world=b.data.worlds.new('Nacht')
sc.world.color=(.032,.041,.065)
b.ops.import_scene.gltf(filepath=os.path.abspath('Hasan-Nacht.glb'))
b.data.materials['Holz'].node_tree.nodes.get('Principled BSDF').inputs['Specular IOR Level'].default_value=.09
eye=b.data.objects['Glut']
p=eye.data.materials[0].node_tree.nodes.get('Principled BSDF')
p.inputs['Emission Strength'].default_value=12
p.inputs['Emission Color'].default_value=(1,.335,.027,1)
def light(n,pos,color,power,sz=0,tar=(0,0,5)):
 l=b.data.lights.new(n,'AREA' if sz else 'POINT');l.energy=power;l.color=color
 o=b.data.objects.new(n,l);sc.collection.objects.link(o);o.location=pos
 if sz:
  l.shape='DISK';l.size=sz
  o.rotation_euler=(V(tar)-o.location).to_track_quat('-Z','Y').to_euler()
 else:l.shadow_soft_size=.08
 return o
light('Glutlicht',eye.location+V((0,-.133,.032)),(1,.139,.006),1.37)
light('Schein',(-4.9,-5.2,8.59),(1,.652,.429),557,3.55,(0,0,6.1))
light('Neon',(3.3,1.93,9.6),(.12,.53,.77),1440,3,(0,0,6.4))
light('Rand',(-3.2,2,7),(1,.082,.026),1200,2.37)
light('Reflex',(4.1,-6,3.76),(.49,.62,1),129,4.3)
light('Spots',(-2,1,13.5),(.79,.85,1),765,2.1)
def box(p,d,c,e=0):
 b.ops.mesh.primitive_cube_add(size=1,location=p)
 o=b.context.object;o.dimensions=d
 ma=b.data.materials.new('Kulisse')
 ma.use_nodes=True
 pr=ma.node_tree.nodes.get('Principled BSDF')
 pr.inputs['Base Color'].default_value=(*c,1)
 pr.inputs['Roughness'].default_value=.41
 if e:pr.inputs['Emission Color'].default_value=(*c,1);pr.inputs['Emission Strength'].default_value=e
 o.data.materials.append(ma)
box((0,3,-.109),(60,50,.2),(.019,.021,.029))
box((0,8,7),(50,.3,19),(.027,.056,.078))
light('Halle',(.3,5,6),(.15,.53,.74),297,5,(0,8,6))
for s in (-1,1):
 for i in range(3):
  box(((4.4+.62*i)*s,4,5),(.55,.65,16),(.037,.046,.061))
  box(((4.4+.62*i)*s,3.69,3.4+i*.31),(.16,.12,2),(.8,.154,.028),1.8)
 for i in range(4):
  box((s*3.8,6,7.33+i*.85),(2.5,.09,.07),(.08,.27,.31),.37)
 for i in range(5):
  box((s*3.75,5,1+i*.28),(3.15,.3,.14),(.015,.029,.043))
camdata=b.data.cameras.new('Linse');cam=b.data.objects.new('Kamera',camdata);sc.collection.objects.link(cam);sc.camera=cam
if mode=='Maske':loc=(.27,-9,7.19);target=(.14,-1.31,8.08);lens=69
elif mode=='Angriff':loc=(.96,-11.87,5.018);target=(-.30,-1.21,6.64);lens=54
else:loc=(.72,-19.74,4.29);target=(-.08,-.41,4.97);lens=62
cam.location=loc;cam.rotation_euler=(V(target)-cam.location).to_track_quat('-Z','Y').to_euler()
camdata.lens=lens;camdata.dof.use_dof=True;camdata.dof.focus_distance=(V((0,-1.57,7.56) if mode!='Ganz' else target)-cam.location).length
camdata.dof.aperture_fstop=1.57 if mode!='Ganz' else 1.35
sc.use_nodes=True
nt=sc.node_tree;nt.nodes.clear()
a=nt.nodes.new('CompositorNodeRLayers')
g=nt.nodes.new('CompositorNodeGlare');g.glare_type='FOG_GLOW';g.quality='HIGH';g.threshold=1.2;g.size=7 if int(w)<1000 else 8
out=nt.nodes.new('CompositorNodeComposite')
nt.links.new(a.outputs['Image'],g.inputs[0]);nt.links.new(g.outputs[0],out.inputs[0])
sc.render.image_settings.color_mode='RGB'
sc.render.filepath=os.path.abspath(mode+'.png')
b.ops.render.render(write_still=True)
