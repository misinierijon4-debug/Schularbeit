"""Standproben mit Blender 4.3. Aufruf siehe README."""
import bpy as b, sys, os, math, random, re
from math import pi, sin, cos, radians
from mathutils import Vector as V, Matrix as M
sys.path.insert(0,os.path.dirname(__file__))
from karte import lesen
args=sys.argv[sys.argv.index('--')+1:]
width=int(args[0])
shots=[list(map(float,re.findall(r'-?\d+(?:\.\d+)?',l.split('kamera=')[1]))) for l in open('src/shared/Level/KirmesFilm.luau') if 'bis=' in l]
B=b.data
def mesh(name,v,f):
    m=B.meshes.new(name);m.from_pydata(v,[],f);m.update()
    return m
def obj(data,p,ma=None,sc=(1,1,1),rot=(0,0,0)):
    o=B.objects.new('Probe',data);S.collection.objects.link(o)
    o.location=p;o.scale=sc;o.rotation_euler=rot
    if ma:
        if N in (8,9) and ma==black:o.visible_shadow=False
        if not data.materials:data.materials.append(ma)
        o.material_slots[0].link='OBJECT';o.material_slots[0].material=ma
    return o
def mat(col,glow=0,metal=0,rough=.48,grain=0):
    m=B.materials.new(col);m.use_nodes=True
    nt=m.node_tree;bs=nt.nodes.get('Principled BSDF')
    c=tuple((i/255)**2.2 for i in bytes.fromhex(col))+(1,)
    for k,x in [('Base Color',c),('Metallic',metal),('Roughness',rough),('Emission Color',c),('Emission Strength',glow)]:bs.inputs[k].default_value=x
    if grain:
        n=nt.nodes.new('ShaderNodeTexNoise');n.inputs['Scale'].default_value=grain
        bump=nt.nodes.new('ShaderNodeBump');bump.inputs['Strength'].default_value=.42;bump.inputs['Distance'].default_value=.035
        nt.links.new(n.outputs[0],bump.inputs['Height']);nt.links.new(bump.outputs[0],bs.inputs['Normal'])
    return m
def ball(p,s,m,r=(0,0,0)):return obj(sphere,p,m,s,r)
def box(p,s,m,r=(0,0,0)):return obj(cube,p,m,[x/2 for x in s],r)
def rod(a,z,w,m):
    v=V(z)-V(a)
    return obj(cyl,(V(a)+V(z))/2,m,(w,w,v.length/2),v.to_track_quat('Z','Y').to_euler())
def line(pts,w,m,loop=False):
    d=B.curves.new('Borte','CURVE');d.dimensions='3D';d.bevel_depth=w;d.bevel_resolution=2
    s=d.splines.new('POLY');s.points.add(len(pts)-1);s.points.foreach_set('co',[u for p in pts for u in (*p,1)]);s.use_cyclic_u=loop
    return obj(d,(0,0,0),m)
def light(p,power,col=(1,.63,.29),size=1,target=None,angle=50):
    d=B.lights.new('Lampe','SPOT' if target else 'POINT')
    d.energy=power;d.color=col;d.shadow_soft_size=size
    o=obj(d,p)
    if target:
        d.spot_size=radians(angle);d.spot_blend=.18;o.rotation_euler=(V(target)-V(p)).to_track_quat('-Z','Y').to_euler()
def cloth(x,y,z,w,h,m,amp=.16):
    def at(i):return (x+w*(i-.5),y+amp*(cos(6*w*i)+.32*sin(12*w*i)),z)
    N=int(w*25)
    a=[at(i/N) for i in range(N+1)]
    o=obj(mesh('Samt',a+[(X,Y,z+h) for X,Y,Z in a],[(i,i+1,i+N+2,i+N+1) for i in range(N)]),(0,0,0),m)
    for f in o.data.polygons:f.use_smooth=True
    for dz in [.14,.26]:line([(X,Y-.04,Z+dz) for X,Y,Z in a],.035,gold)
def festoon(x,y,z,w,down,n=20):
    def at(t):return(x+w*(t-.5),y,z-down*4*t*(1-t))
    line([at(i/60) for i in range(61)],.034,gold)
    for i in range(n):ball(at((i+.5)/n),(.087,)*3,bulb)
def hat(p,s,angle):
    T=M.Translation(p)@M.Rotation(angle,4,'Y')@M.Scale(s,4)
    for z,h,r,m in [(0,.085,1,ink),(.61,1.19,.68,ink),(.21,.29,.7,red),(.365,.025,.704,gold),(1.2,.055,.715,ink)]:
        o=obj(cyl,(0,0,0),black if N==9 else m);o.matrix_world=T@M.Translation((0,0,z))@M.Diagonal((r,r*.9,h/2,1))
def crowd(x,y,z,s,mask=False,arms=False,m=None):
    m=m or ink
    def e(dx,dz,w,h,r=0):ball((x+s*dx,y,z+s*dz),(w*s,.32*s,h*s),m,(0,r,0))
    e(0,0,.41,.54);e(0,-1.46,.79,1.02);e(0,-.59,.22,.4)
    if N==2:
        for a in (-1,1):
            e(.31*a,-2.85,.26,1.48,.045*a)
            e(.71*a,-1.65,.19,.84,-.13*a)
        if x%2<.7:ball((x,y,z+.42*s),(.53*s,.43*s,.22*s),ink)
    if arms:
        for a in [-1,1]:
            e(a*.84,-.73,.13,.66,a*.39);e(a*1.1,-.05,.17,.3,a*.32)
    if mask:face(x,y-.28*s,z,.51*s)
def face(x,y,z,s):
    def at(a,b,c):return(x+a*s,y+b*s,z+c*s)
    def e(a,b,c,w,d,h,m,r=0):ball(at(a,b,c),(w*s,d*s,h*s),m,(0,r,0))
    e(0,0,0,.79,.33,1,wood)
    for a in [-1,1]:
        e(a*.34,-.30,.15,.213,.064,.117,black,-.22*a)
        e(a*.34,-.29,.39,.25,.046,.046,ink,-.3*a)
        e(a*.55,-.242,-.19,.099,.04,.12,red)
        for i in range(8):e(a*.34,-.318,.61+i*.033,.096-i*.012,.02,.025,red)
    e(0,-.36,-.035,.11,.13,.21,wood)
    for i in range(-24,25):
        t=i/24
        e(.54*t,-.287+.045*t*t,-.48+.24*t*t,.034,.045,.103*(1-t*t)+.012,black,-t*.65)
    line([at(.12,-.276,.83),at(.02,-.31,.64),at(.11,-.33,.55),at(.04,-.34,.35)],.012*s,ink)
def stage():
    cloth(0,11,0,64,26,red)
    for j in range(-2,3):festoon(8*j,9,10,8,2,14)
    for j in range(3):
        for i in range(-11,12):
            x=i*1.75+.69*(j%2)
            crowd(x,3+j*1.8,2+j*1.85,.94,N==6 and (i+j)%3!=0,True)
    for j in range(3):
        box((0,2+j*1.8,.49+j*1.85),(45,.12,1.26),red)
        rod((-22,1.9+j*1.8,1.12+j*1.85),(22,1.9+j*1.8,1.12+j*1.85),.046,gold)
    light((0,8,5),650 if N==3 else 2600);light((-6,6,5),1400);light((6,6,5),1400)
def realmap():
    mats={}
    A=M(((1,0,0),(0,0,-1),(0,1,0)))
    for path,o in lesen('Kirmes.rbxm'):
        if '/Karussell/' not in path or o.get('Transparency',0)>.6:continue
        R,t=o['CFrame'];color=bytes(o.get('Color3uint8',[80,30,25])).hex()
        if color not in mats:mats[color]=mat(color)
        m=mats[color]
        if o['Name']=='Birne' and (N==2 or t[2]>14):m=bulb
        g={0:sphere,2:cyl}.get(o.get('shape'),cube)
        Q=A@M(R)@M.Diagonal(V(o['size'])/2)
        if g==cyl:Q=Q@M.Rotation(pi/2,3,'Y')
        ob=obj(g,(0,0,0),m);ob.matrix_world=M.Translation(A@V(t))@Q.to_4x4()
def hasan():
    b.ops.import_scene.gltf(filepath=os.path.abspath('Hasan.gltf'))
    for o in list(b.context.selected_objects):
        if o.name in ['Glut','Kopf','Kiefer','Trophaeen']:o.hide_render=True
        for m in o.data.materials:
            nt=m.node_tree
            for k in ['Normal','Roughness','Metallic']:
                for link in list(nt.nodes.get('Principled BSDF').inputs[k].links):nt.links.remove(link)
    ball((0,0,6.77),(.64,.62,.83),ink)
    for i in range(21):
        t=i*.3;ball((.54*cos(t),.54*sin(t),6.74),(.16,.14,.44+random.random()*.24),ink,(.17,0,t))
    hat((0,0,7.25),.99,-.075)
def build():
    if N==1:
        cloth(-9,0,0,18,15,red,.24);cloth(9,0,0,18,15,red,.24)
        for i in [-1,1]:
            cloth(i*10,-1,0,6,14,red,.44)
            for j in range(3):festoon(i*4,-.61,11+j*.25,8,2.6,15 if j==0 else 0)
        light((0,-10,7),5800,(1,.77,.51),.12,(0,0,5),40)
        light((-7,-3,2),520);light((7,-3,2),520)
        for i in range(160):
            ball((random.uniform(-7,7),random.uniform(-5,-1),random.uniform(0,10)),(.009,)*3,gold)
    if N in [2,10]:
        realmap()
        if N==2:
            for i in range(4):
                x=20+i*6
                for j in range(16):
                    a=j*pi/8
                    pts=[(x,6,17),(x+4*cos(a),6+4*sin(a),10),(x+4*cos(a+pi/8),6+4*sin(a+pi/8),10)]
                    obj(mesh('Zelt',pts,[(0,1,2)]),(0,0,0),red if j%2 else wood)
                rod((x,6,0),(x,6,10),3.94,red)
                festoon(x,1,10,6,1,9)
            for i in [-1,1]:
                cloth(i*15,-40,0,6,23,red,.42)
                for j in range(3):light((i*10,-17+j*14,9),5000,[(1,.35,.08),(.12,.65,1),(1,.12,.17)][j])
            for j in range(3):festoon(0,-26+j*3,22+j*3,49,6,44)
            for i in range(13):
                x=-52+4*i
                rod((x,16,0),(x,16,6),.10,gold)
                festoon(x+2,16,6,4,.85,5)
            for i in range(64):crowd(random.uniform(-19,19),random.uniform(-31,-18),random.uniform(3.4,5),1.18)
            for j in range(3):
                for i in range(32):
                    a=i*pi/16
                    ball(((14.9-j*.67)*sin(a),-(14.9-j*.67)*cos(a),11.7+j*.42),(.17,)*3,bulb)
            def wheel(t,r):return(-23+r*cos(t),31,28+r*sin(t))
            for r in [18,20,21,4]:
                line([wheel(i*pi/64,r) for i in range(128)],.113,bulb,True)
            for i in range(16):
                t=i*pi/8
                line([wheel(t,0),wheel(t,21)],.08,bulb)
                ball(wheel(t,20),(1.6,1,1.45),[red,gold][i%2])
                ball(wheel(t,19.6),(1.62,1.02,.19),bulb)
            for i in [-1,1]:rod(wheel(0,0),(-23+i*11,29,0),.6,gold)
            light((-23,24,25),29000)
            for i in range(6):
                x=18+i*5
                rod((x,8,0),(x,8,15),.14,gold)
                festoon(x+2.5,8,15,5,2,8)
            light((17,1,11),1450,(1,.05,.02))
        else:
            ball((0,-15.42,11.83),(.32,.31,.45),mat('ff2409',35))
            for i in [-1,1]:
                light((i*7,-19,8),2300,(1,.065,.05))
                light((i*4,-5,4),2100,(1,.012,.009))
            light((0,-15.95,11.6),1250,(1,.012,.006),.55)
            light((-8,-18,6),780,(1,.032,.025));light((6,-10,6),1400,(1,.01,.005))
    if N in [3,4,6]:
        stage()
        if N==3:
            hasan()
            light((0,1,12),18000,(1,.82,.46),.32,(0,0,0),35)
            light((-3,-4,6),2200);light((0,1.6,6.7),1900);light((4,-4,3),850);light((4,1,7),2300,(1,.17,.05))
        if N==4:
            hat((.66,-.6,.96),1,1.32)
            ball((-3,-1,.39),(1.13,.43,.4),red)
            rod((-2.4,-1,.37),(-2.22,-1,.37),.43,gold)
            ball((-1.87,-1,.26),(.49,.35,.23),ink)
            for j in range(4):
                y=-1.31+.19*j
                ball((-1.36,y,.18),(.41-.03*j,.102,.131),ink,(0,.19,0))
                ball((-1.05-.03*j,y,.1),(.11,.095,.086),gold)
            light((-3,-2,9),7500,(1,.75,.36),.27,(-3,0,0),38)
            light((1,-3,3),520);light((3,1,2),480,(1,.08,.025))
            for i in range(75):ball((random.uniform(-5,4),random.uniform(-2,2),.014),(.036,.065,.009),gold)
        if N==6:
            light((0,-2,6),3200,(1,.38,.18))
            # Innenseite einer Maske mit zwei echten Ausschnitten
            shell=box((0,-8,4),(5,.12,3),wood)
            for i in [-1,1]:
                tool=ball((i*.62,-8,4),(.556,.5,.39),black,(0,i*-.18,0))
                tool.hide_render=True
                mod=shell.modifiers.new('Loch','BOOLEAN');mod.object=tool;mod.operation='DIFFERENCE'
            light((0,-9,4.8),6,(1,.2,.06))
    if N==5:
        face(0,0,0,1)
        for i in [-1,1]:
            ball((i*1.13,0,-.43),(.4,.32,.58),ink,(0,i*-.45,0))
            for j in range(4):
                ball((i*(.88+j*.127),-.15,-.32-j*.104),(.102,.133,.32),ink,(0,i*-.46,0))
                ball((i*(.81+j*.127),-.25,-.12-j*.104),(.098,.11,.15),ink,(0,i*-.31,0))
            ball((i*.79,-.28,-.59),(.29,.16,.15),ink,(0,-i*.73,0))
        rod((1.32,-.45,-.42),(.86,-.41,-.31),.061,gold)
        rod((.86,-.41,-.31),(.49,-.34,-.26),.026,gold)
        cloth(0,2,-3,12,8,red)
        light((-1.7,-1,1),125);light((1.5,1,1),260,(1,.14,.025));light((1.7,-1,.5),48)
    if N==7:
        ticket()
    if N in [8,9]:shadow()
def ticket():
    root=M.Rotation(-.24,4,'Z')@M.Rotation(.34,4,'X')
    def card(o):o.matrix_world=root@o.matrix_basis; o.location.z+=.235
    card(box((0,0,0),(2.28,1.2,.016),wood))
    for w,h in [(1.09,.55),(1.06,.52)]:card(line([(-w,-h,.01),(w,-h,.01),(w,h,.01),(-w,h,.01)],.009,red,True))
    for y,txt,sz in [(.27,'★   HEUTE!   ★',.23),(-.05,'FREIER EINTRITT',.22),(-.34,'A U J O U R D’ H U I  •  E N T R É E   L I B R E',.091)]:
        d=B.curves.new('Einlass','FONT');d.body=txt;d.align_x='CENTER';d.align_y='CENTER';d.font=B.fonts.load('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf')
        d.size=sz;card(obj(d,(0,y,.014),red if y>0 else ink))
    for i in [-1,1]:
        ball((i*1.35,-.76,.16),(.39,.65,.24),ink)
        for j in range(5):rod((i*1.35-.22,-.72-j*.085,.386),(i*1.35+.22,-.72-j*.085,.386),.018,gold)
    for x,y in [(-1,1.36),(1.4,1.67),(.14,2.42)]:
        for r in [.32,.43,.54]:
            line([(x+r*cos(j*pi/24),y+r*sin(j*pi/24),.001) for j in range(48)],.007,ink,True)
    light((0,1,2),255,(.72,.76,.82));light((-2,-1,1),60,(1,.04,.03))
    for i in range(210):
        x=random.uniform(-5,5);y=random.uniform(-1,6)
        ball((x,y,.007),(.016,.026,.012),gold)
def shadow():
    cloth(0,6.3,0,43,23,screen,.055)
    light((1.5,-1,9.6),8200,(1,.2,.09),.15,(1.5,6,9.6),104)
    for i in [-1,1]:
        x=i*3.4
        crowd(x,5.63,8,2.27,False,False,black)
        ball((x,5.5,2.5),(1.46,.35,2.9),black)
        for j in [-1,1]:
            ball((x+j*1.84,5.5,3.55),(.38,.24,2.67),black,(0,-j*.116,0))
        if N==9 and i==1:
            # markantes Nasenprofil unter der Krempe
            hat((x,5.1,8.81),1.89,-.18)
            ball((x-.86,5.53,7.94),(.44,.24,.175),black,(0,.58,0))
            ball((x-.67,5.53,7.42),(.34,.24,.29),black)
            line([(x-.96,5.08,7.62),(x-.61,5.07,7.57),(x-.29,5.07,7.79)],.038,ruby)
        crowd(i*1.42,0,4.54,1.23)
        ball((i*1.42,0,4.87),(.56,.46,.42),ink)
        for j in range(12):
            a=j*pi/6
            ball((i*1.42+.43*cos(a),.33*sin(a),4.73),(.15,.16,.26+random.random()*.2),ink)
        ball((i*1.42,0,3.86),(.68,.56,.18),red)
        line([(i*1.42+.64*cos(j*pi/16),.56*sin(j*pi/16),3.83) for j in range(32)],.03,gold,True)
        light((i*2.7,-2,5),380,(1,.08,.05))
        ball((i*1.42,0,1.88),(.88,.51,1.5),ink)
        for j in [-1,1]:
            ball((i*1.42+j*.38,0,.79),(.38,.39,1.21),ink)
        for j in [-1,1]:ball((i*1.42+j*.86,0,2.3),(.245,.33,1.3),ink,(0,-j*.13,0))
        cloth(i*11,3,0,5,18,red,.35)
        light((i*6,1,5),1120,(1,.018,.009))
    festoon(0,5,15.3,24,2,24)
    if N==8:
        for i in [-1,1]:
            rod((i*7,-2,0),(i*7,-2,13),.21,gold)
            for j in range(10):ball((i*7,-2.21,j+1),(.14,)*3,ruby)
if '--runde' in args:
    import runde
    args.remove('--runde')
    shots=runde.kameras()
for N in map(int,args[1:]):
    random.seed(98)
    b.ops.wm.read_factory_settings(use_empty=True)
    S=b.context.scene
    S.render.engine='CYCLES';S.cycles.samples=32 if width>600 else 5;S.cycles.use_denoising=False;S.cycles.max_bounces=2;S.cycles.sample_clamp_indirect=2
    S.render.resolution_x=width;S.render.resolution_y=width*9//16;S.render.resolution_percentage=100
    S.world=B.worlds.new('Nacht');S.world.color=(.012,.003,.004) if N!=2 else (.011,.035,.095)
    S.view_settings.view_transform='AgX';S.view_settings.look='AgX - Medium High Contrast'
    for func,name in [(b.ops.mesh.primitive_cube_add,'cube'),(b.ops.mesh.primitive_uv_sphere_add,'sphere'),(b.ops.mesh.primitive_cylinder_add,'cyl')]:
        func();o=b.context.object;globals()[name]=o.data;o.hide_render=True
        if name=='sphere':
            for poly in o.data.polygons:poly.use_smooth=True
    red=mat('a3101c',grain=55);gold=mat('e8a34d',0,.67,.31);ink=mat('151019',0,.14,.46)
    wood=mat('dfb67c',grain=28);black=mat('040102');screen=mat('c53628',.12,grain=120)
    black.node_tree.nodes.get('Principled BSDF').inputs['Specular IOR Level'].default_value=0
    bulb=mat('ffba51' if N<7 else 'ff1905',8);ruby=mat('ff1704',3)
    box((0,0,-2 if N==5 and "runde" not in globals() else -.105),(180,160,.2),mat('45211b' if N<7 else '232327',0,.18,.21,270))
    t,x,z,y,a,c,d,f=shots[N-1]
    cam=obj(B.cameras.new('Kamera'),(x,-y,z));S.camera=cam
    cam.rotation_euler=(V((a,-d,c))-cam.location).to_track_quat('-Z','Y').to_euler()
    cam.data.sensor_fit='VERTICAL';cam.data.lens=cam.data.sensor_height/(2*math.tan(radians(f)/2));cam.data.clip_end=250
    if 'runde' in globals():
        runde.stellen(globals())
    else:
        build()
    S.use_nodes=True;nt=S.node_tree;g=nt.nodes.new('CompositorNodeGlare');g.glare_type='FOG_GLOW';g.threshold=1.2;g.size=7;g.quality='HIGH'
    nt.links.new(nt.nodes.get('Render Layers').outputs[0],g.inputs[0]);nt.links.new(g.outputs[0],nt.nodes.get('Composite').inputs[0])
    S.render.filepath=os.path.abspath(('Runde-%02d.png' if 'runde' in globals() else 'bild%02d.png')%N)
    b.ops.render.render(write_still=True)
