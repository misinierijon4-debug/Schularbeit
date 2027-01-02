"""Blender-Näherung. Start mit blender -b figur.blend -P karte/filmnachsitzen/render.py -- 6 7 8 10"""
import bpy,sys,os,math,numpy as np
from mathutils import Vector,Matrix
sys.path.insert(0,os.path.abspath('build'))
import posen as P
b=bpy.context
s=b.scene
s.render.engine='CYCLES'
s.cycles.samples=int(os.getenv('PROBEN',6))
s.cycles.use_denoising=False
s.cycles.max_bounces=3
s.render.resolution_x=1600;s.render.resolution_y=900;s.render.resolution_percentage=int(os.getenv('BREITE',60))
s.world=bpy.data.worlds.new('Winter');s.world.color=(.024,.042,.064)
s.view_settings.view_transform='AgX'
s.view_settings.look='AgX - Medium High Contrast'
s.view_settings.exposure=.65
arm=bpy.data.objects['Roan']
def material(name,color):
    key=name+str(color)
    if key in bpy.data.materials:return bpy.data.materials[key]
    m=bpy.data.materials.new(key);m.use_nodes=True
    n=m.node_tree.nodes;l=m.node_tree.links.new
    p=n.get('Principled BSDF')
    tex=n.new('ShaderNodeTexNoise');tex.inputs['Scale'].default_value=3;tex.inputs['Detail'].default_value=7
    coord=n.new('ShaderNodeTexCoord');mul=n.new('ShaderNodeVectorMath');mul.operation='MULTIPLY'
    mul.inputs[1].default_value=(.42,8,14) if name in ['Pultplatte','Heft','Pultblende','Tafelrahmen','Holz','Flügelrahmen'] else (1,1,1)
    l(coord.outputs['Object'],mul.inputs[0]);l(mul.outputs[0],tex.inputs[0])
    ramp=n.new('ShaderNodeValToRGB')
    for el,k,t in zip(ramp.color_ramp.elements,[.2,1.65],[.28,.73]):
        el.position=t;el.color=(*(k*(a/255)**2.2 for a in color),1)
    l(tex.outputs[0],ramp.inputs[0]);l(ramp.outputs[0],p.inputs[0])
    u=n.new('ShaderNodeBump');u.inputs['Strength'].default_value=.56;u.inputs['Distance'].default_value=.048
    l(tex.outputs[0],u.inputs['Height']);l(u.outputs[0],p.inputs['Normal'])
    p.inputs['Roughness'].default_value=.81
    return m
def box(name,x,y,z,w,h,d,col,rot=0):
    if name=='Rohr':bpy.ops.mesh.primitive_cylinder_add(vertices=36,radius=.5,depth=1)
    else:bpy.ops.mesh.primitive_cube_add(size=1)
    o=b.object;o.name=name;o.location=(x,-z,y);o.scale=(w,d,h)
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    o.rotation_euler.z=rot
    mod=o.modifiers.new('Rundung','BEVEL');mod.width=min(.039,min(w,d,h)*.17);mod.segments=3
    o.data.materials.append(material(name,col));return o
for line in open('raum.txt'):
    name,*f=line.split();w,h,d,r,g,bl,x,y,z,rot=map(float,f)
    if z<16:box(name,x+48,y,z,w,h,d,(r,g,bl),rot)
box("Putz",0,7,.23,28,14,.53,(104,107,96))
for x in range(-14,15):
    box("Holz",x,1.55,.53,.967,3.1,.21,(64,53,38))
box("Holz",0,3.09,.62,28,.18,.27,(108,74,44))
box("Holz",1.6,2.74,12.2,5.1,.18,2.25,(110,72,41))
for i in [-1,1]:
    box("Blatt",1.05+.53*i,2.848,12.53,1.04,.032,1.34,(184,169,137))
    for j in range(10):
        box("Zeile",1.05+.53*i,2.867,12.04+.108*j,.90,.003,.006,(102,121,121))
box("Stift",1.92,2.91,12.62,.068,.068,1.34,(202,141,51),.41)
chair=[]
for dx in [-.77,.77]:
    chair.append(box("Holz",-1.46+dx,3.18,3.88,.125,2.38,.12,(83,51,30)))
for dy in [3.71,4.12]:
    chair.append(box("Holz",-1.46,dy,3.88,1.65,.33,.13,(99,60,31)))
for x in [-7.4,7.4]:
    for j in range(3):
        box("Holz",x,6.2+j*.89-1,1.35,2.9,.018,.019,(156,160,135),-np.sign(x)*.18)
def light(loc,aim,power,color,size):
    bpy.ops.object.light_add(type='AREA',location=loc);o=b.object;o.data.energy=power;o.data.color=color;o.data.shape='DISK';o.data.size=size
    o.rotation_euler=(Vector(aim)-o.location).to_track_quat('-Z','Y').to_euler()
light((-11,-6,9),(0,-1,5),1150,(.41,.67,1),5)
light((3,-3.8,8.55),(0,-4,4),490,(1,.61,.31),3)
light((1,-8,7),(-1,-2,5),185,(.7,.85,1),4)
light((-2,-2.1,7.8),(-1,-3,6),125,(.55,.88,1),1.6)
bpy.ops.object.camera_add();cam=b.object;s.camera=cam
def ink(i):
    bpy.ops.mesh.primitive_plane_add(size=1)
    ob=b.object;ob.scale=(8.77,4.93,1);ob.rotation_euler.x=math.pi/2;ob.location=(0,-.908,6.2)
    m=bpy.data.materials.new('Kreide');m.use_nodes=True;ob.data.materials.append(m)
    n=m.node_tree.nodes;l=m.node_tree.links.new
    t=n.new('ShaderNodeTexImage');t.image=bpy.data.images.load(os.path.abspath(f'tafel{i}.png'))
    e=n.new('ShaderNodeEmission');e.inputs[1].default_value=2.7 if i!=6 else 1.0
    a=n.new('ShaderNodeBsdfTransparent');mix=n.new('ShaderNodeMixShader')
    l(t.outputs[0],mix.inputs[0]);l(a.outputs[0],mix.inputs[1]);l(e.outputs[0],mix.inputs[2]);l(mix.outputs[0],n.get('Material Output').inputs[0])
    return ob
for i in map(int,sys.argv[sys.argv.index('--')+1:]):
    x,y,z,u,v,w,f=map(float,open(f'{i}.txt').readlines()[1].split())
    cam.location=(x+48,-z,y);cam.rotation_euler=(Vector((u+48,-w,v))-cam.location).to_track_quat('-Z','Y').to_euler()
    cam.data.lens=36*9/16/(2*math.tan(math.radians(f/2)))
    arm.location=(-1.46,-3.14,-.65);arm.scale=(2.14,)*3;arm.rotation_euler.z=0 if i==8 else math.pi
    h=P.Haltung(arm);h.rumpf(kopf=P.RY(-6) if i==8 else P.RY(9))
    for side in [-1,1]:
        X=P.M.SEITE[side]
        h.glied('Oberschenkel.'+X,'Unterschenkel.'+X,'Fuss.'+X,(side*.23,-.77,.54),(0,-1,1))
        if side==-1:
            target=(-.2,-.58,2.46) if i==8 else (-.69,-.71,2.65)
            D=(.23,.37,.91) if i==8 else (-.49,-.76,.42)
            h.glied("Oberarm.R","Unterarm.R","Hand.R",target,(-1,0,-1));h.hand(-1,D,(0,-1,.1))
            h.finger(-1,dict(Zeige=(0,0,0),Mittel=(26,39,29),Ring=(46,45,30),Klein=(54,55,30)))
        else:
            h.glied("Oberarm.L","Unterarm.L","Hand.L",(.32,-.48,1.93),(1,0,-1));h.hand(1,(-.3,-.8,-.2),(.5,0,1))
    # Fingerspitze exakt auf den letzten Kreidepunkt führen.
    tip=P.M.GEL[-1,"Zeige"][-1]
    def spitze():
        return (h.p["Zeige3.R"]@np.linalg.inv(h.ruhe["Zeige3.R"])@np.r_[tip,1])[:3]
    ziel=(h.p["Kopf"]@np.linalg.inv(h.ruhe["Kopf"])@np.r_[P.M.kopfwelt((-.164,.256,.009)),1])[:3] if i==8 else np.array([-.84,-1.028,2.88])
    if i==10:
        arm.location=(2.75,-2.39,-.56)
        ziel=np.array([-.56,-.69,2.31])
        D=(-.32,-.5,-.83)
        h.glied("Oberarm.L","Unterarm.L","Hand.L",(1.04,-.55,3.13),(.6,.2,-1))
        h.hand(1,(.82,-.23,.44),(0,-1,0))
        h.finger(1,{},daumen=(20,20,20))
    for _ in range(2):
        wrist=h.p["Hand.R"][:3,3]+ziel-spitze()
        h.glied("Oberarm.R","Unterarm.R","Hand.R",wrist,(-1,0,-1));h.hand(-1,D,(0,-1,.1))
        h.finger(-1,dict(Zeige=(0,0,0),Mittel=(26,39,29),Ring=(46,45,30),Klein=(54,55,30)))
    h.setzen();b.view_layer.update()
    for o in chair:o.hide_render=i in (8,10)
    for o in arm.children:o.hide_render=False
    panel=ink(6 if i==8 else i)
    if i==8:
        grin=ink(8)
        mat=h.p['Kopf']@np.linalg.inv(h.ruhe['Kopf'])
        grin.matrix_world=arm.matrix_world @ Matrix(mat.tolist()) @ Matrix.Translation(P.M.kopfwelt((0,.34,.004))) @ Matrix.Rotation(math.pi/2-.06,4,'X') @ Matrix.Diagonal((.427,.676,1,1))
    s.render.filepath=os.path.abspath(f'{i}.png')
    bpy.ops.render.render(write_still=True)
    bpy.data.objects.remove(panel,do_unlink=True)
    if i==8:bpy.data.objects.remove(grin,do_unlink=True)
