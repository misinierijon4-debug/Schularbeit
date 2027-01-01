"""Statische 3D-Licht- und Kameraproben zu den vier Rundenfilmen und beiden Enden."""
import bpy as b
import numpy as np
import re, os, math, random
from mathutils import Matrix as M,Vector as V
from math import pi,cos,sin
def kameras():
    with open(os.path.join(os.path.dirname(__file__),'runde.luau')) as f:
        return [list(map(float,re.findall(r'-?(?:\d*\.)?\d+',s.split('kamera=')[1]))) for s in f if 'kamera=' in s]

def tr(p):return M.Translation(p)
def rot(axis,a):return M.Rotation(a,4,axis)
def um(p,R):return tr(p)@R@tr(-V(p))
def schnitz(name,p,s=1,angle=0,tilt=0,farbe=None):
    if name not in cache:
        with open(name+'.mesh','rb') as f:
            n,k=np.fromfile(f,'i',2)
            a=np.fromfile(f,'f',n*9).reshape(n,9)
            tri=np.fromfile(f,'i',k).reshape(-1,3)
        pts=a[:,[0,2,1]]*[1,-1,1]
        g=mesh(name,pts.tolist(),tri[:,::-1].tolist())
        for poly in g.polygons:poly.use_smooth=True
        g.normals_split_custom_set_from_vertices((a[:,[3,5,4]]*[1,-1,1]).tolist())
        c=g.color_attributes.new(name='Lack',type='FLOAT_COLOR',domain='POINT')
        c.data.foreach_set('color',np.c_[a[:,6:]**2.2,np.ones(n)].astype('f').ravel())
        m=mat('ffffff',rough=.57,grain=49)
        tree=m.node_tree
        node=tree.nodes.new('ShaderNodeVertexColor');node.layer_name='Lack'
        tree.links.new(node.outputs[0],tree.nodes.get('Principled BSDF').inputs['Base Color'])
        cache[name]=(g,m)
    g,m=cache[name]
    return obj(g,p,farbe or m,(s,s,s),(tilt,0,angle))

def figur(p=(0,0,0),richtung=0,kopf=0,neigung=0,pose='faden',ohne=False):
    b.ops.import_scene.gltf(filepath=os.path.abspath('Hasan.gltf'))
    basis=tr(p)@rot('Z',richtung)
    brust=um((0,0,3.27),rot('X',neigung))
    hals=um((0,0,6.17),rot('Z',kopf)@rot('Y',.085 if pose=='blick' else -.04))
    for o in list(b.context.selected_objects):
        name=o.name
        if ohne and name in ('Kopf','Glut','Kiefer','Trophaeen'):
            o.hide_render=True
            continue
        for m in o.data.materials:
            tree=m.node_tree
            shader=tree.nodes.get('Principled BSDF')
            for k in ['Normal','Roughness','Metallic']:
                for link in list(shader.inputs[k].links):tree.links.remove(link)
            shader.inputs['Roughness'].default_value=.51
        if name=='Glut':
            o.data.materials.clear();o.data.materials.append(ruby)
        T=basis
        if name.startswith('Arm'):
            a=1 if name[3]=='L' else -1
            spread,vor,knick={
                'faden':(1.17,.12,-.68),'gruss':(.64,.19,-.51),
                'blick':(.12,.17,.1),'klatschen':(.46,.74,-1.18),'gabe':(.24,.14,.26),
                'tausch':(.75,.3,-.69)}[pose]
            T=T@brust@um((.85*a,0,5.52),rot('Z',-a*vor)@rot('Y',-a*spread))
            if not name.endswith('1'):
                T=T@um((a*1.13,.18,4.1),rot('Y',-a*knick))
                if pose=='gabe' and a==-1:
                    shoulder=V((-.86,.03,5.44))
                    elbow=V((-1.14,.18,4.1))
                    target=V((.06,-.56,4.9))
                    if name.endswith('2'):
                        T=tr(target)@(V((0,-.1,-2.55))).rotation_difference(V((1,-1.42,5.1))-target).to_matrix().to_4x4()@tr(-elbow)
                if pose=='klatschen':
                    pivot=V((a*1.13,.18,4.1))
                    wrist=V((a*1.16,-.14,1.54))
                    dest=V((a*.26,-2.03,5.18))
                    T=basis@brust@um((.85*a,0,5.52),rot('Y',-a*.37))
                    T=tr(T@pivot)@(wrist-pivot).rotation_difference(dest-T@pivot).to_matrix().to_4x4()@tr(-pivot)
            elif pose=='gabe' and a==-1:
                    shoulder=V((-.86,.03,5.44))
                    elbow=V((-1.14,.18,4.1))
                    target=V((.06,-.56,4.9))
                    T=tr(basis@shoulder)@(elbow-shoulder).rotation_difference(target-basis@shoulder).to_matrix().to_4x4()@tr(-shoulder)
            elif pose=='klatschen':
                T=basis@brust@um((.85*a,0,5.52),rot('Y',-a*.37))
        elif name in ('Kopf','Kiefer','Glut'):T=T@brust@hals
        elif name in ('Rumpf','Trophaeen','Schoesse'):T=T@brust
        o.matrix_world=T@o.matrix_world
    if ohne:
        center=basis@brust@V((0,0,6.84))
        ball(center,(.64,.61,.8),ink)
        for i in range(22):
            ball(center+V((.53*cos(i*.286),.54*sin(i*.286),-.12)),(.14,.135,.56+.14*cos(i)),ink,(.2,0,i*.286))

def karussell():
    A=M(((1,0,0),(0,0,-1),(0,1,0)))
    mats={}
    for l in open('platz.dat'):
        name,col,*data=l.split()
        v=list(map(float,data));p=A@V(v[:3]);R=M([v[6:9],v[9:12],v[12:15]])
        if name.startswith('Pferd'):
            i=round(math.atan2(p.x,-p.y)*4/pi)
            schnitz(name,p).matrix_world=tr(p)@(A@R@A.transposed()).to_4x4()
            continue
        if col not in mats:mats[col]=mat(col)
        g={'Rohr':cyl,'Kugel':sphere,'Block':cube}[name]
        Q=A@R@M.Diagonal(V(v[3:6])/2)
        if g==cyl:Q=Q@rot('Y',pi/2).to_3x3()
        o=obj(g,(0,0,0),mats[col])
        o.matrix_world=tr(p)@Q.to_4x4()
    for i in range(48):
        a=i*pi/24
        ball((15.26*sin(a),-15.26*cos(a),11.67),(.155,)*3,bulb)
    for a in [-1,1]:
        light((a*8,-10,6),1850,(1,.13,.07))
        light((a*5,-14,9),910,(1,.62,.28))
    light((0,-9,4),1750,(1,.04,.018))
    light((0,-16,12),2300,(1,.72,.37),.38,(0,-14,0),46)

def manege():
    cloth(0,10,0,42,17,red)
    for j in range(-2,3):festoon(8*j,8,9,8,1.7,15)
    for a in [-1,1]:
        cloth(7*a,2,0,4,15,red,.32)
        light((a*5,5,6),820,(1,.067,.03))
    for j in range(3):
        for i in range(-8,9):
            crowd(1.66*i+.65*(j%2),3+1.6*j,2+1.79*j,.92,False,N==9)
        box((0,2.2+1.6*j,.5+1.79*j),(32,.15,1.18),red)
        rod((-16,2+1.6*j,1.1+1.79*j),(16,2+1.6*j,1.1+1.79*j),.05,gold)
    light((0,7.6,5),550,(1,.37,.09) if N==9 else (1,.025,.015))
def wand():
    cloth(0,3.32,-2,45,20,red)
    for j in range(9):
        z=.78+1.63*j
        rod((-18,2.76,z+.71),(18,2.76,z+.71),.034,gold)
        for i in range(-13,14):
            x=i*1.24
            if j==3 and i in (0,1):continue
            schnitz('MaskeLacht',(x,2.4,z),1.13,.07*cos(i*j),0,None if (i+2*j)%3 else bronze)
    for x in [0,1.34]:
        rod((x,1.9,6.84),(x,1.9,5.82),.044,gold)
        line([(x+.22*cos(pi+i*pi/16),1.9,5.84+.26*sin(pi+i*pi/16)) for i in range(17)],.052,gold)
        ball((x+.22,1.9,5.86),(.072,)*3,gold)
    schnitz('MaskeLacht',(0,1.36,5.56),1.94)
    for a in [-1,1]:
        light((6*a,.82,6.1),510,(1,.095,.025))
        light((a*1.8,.65,8.2),190,(1,.43,.16))
    light((.55,-.8,6.1),310,(1,.72,.39),.15,(.55,2,5.6),54)
def hand(p,s,m,r=0):
    T=tr(p)@rot('Y',r)@M.Scale(s,4)
    def e(x,y,z,w,d,h,a=0):
        o=ball((0,0,0),(1,1,1),m)
        o.matrix_world=T@tr((x,y,z))@rot('Y',a)@M.Diagonal((w,d,h,1))
    e(0,0,0,.37,.19,.45)
    for i in range(4):
        a=i-1.5
        e(a*.178,-.025,.49-.035*abs(a),.094,.119,.34-.046*abs(a),a*.092)
    e(-.34,-.07,.12,.141,.149,.33,-.55)
    return T
def spieler(x,y,z,s,maske=True,klatscht=False):
    ball((x,y,z),(s*.57,s*.49,s*.62),ink)
    for j in range(13):
        a=j*2*pi/13
        ball((x+.45*s*sin(a),y+.36*s*cos(a),z+.29*s),(.17*s,.162*s,(.38+.09*sin(j))*s),ink)
    ball((x,y,z-1.56*s),(.92*s,.55*s,1.24*s),blau if x<0 else ink)
    ball((x,y,z-.67*s),(.7*s,.56*s,.15*s),blau if x<0 else red)
    if maske:schnitz('MaskeLacht',(x,y-.47*s,z),1.23*s)
    if klatscht:
        for a in [-1,1]:
            ball((x+.59*a*s,y-.45*s,z-1.55*s),(.226*s,.28*s,.8*s),ink,(0,.55*a,0))
            rod((x+.78*a*s,y-.58*s,z-1.92*s),(x+.29*a*s,y-.93*s,z-1.18*s),.169*s,ink)
            hand((x+.26*a*s,y-.93*s,z-1.01*s),.62*s,wood,-.25*a)

def stellen(env):
    global cache,bronze,blau
    globals().update({k:v for k,v in env.items() if not k.startswith('_')})
    cache={}
    if width>600: S.cycles.samples=20
    S.world.color=(.026,.009,.016)
    if N in [1,2]:
        light((0,-12,7),1450 if N==1 else 160,(.25,.44,1))
        light((0,-17,8),510,(1,.72,.38))
        cloth(0,18,0,88,30,red,.4)
        if N==2:
            festoon(-14,0,9,25,3,31)
            light((1,-21,5.1),920,(1,.62,.28))
        light((0,-23,7),1780,(1,.81,.65))
        light((-6,-18,6),950,(.18,.39,1))
    if N in [3,4,5,6,7,8,9,10,11]:
        light((0,-5.7,4.6),336 if N!=5 else 148,(1,.7,.6))
    bronze=mat('633827',metal=.33,grain=45)
    blau=mat('21425d',grain=60)
    if N in (1,2):
        karussell()
        if N==1:
            figur((0,-14.6,2))
            for x,y,z in [(0,-14.6,10.47),(-3.16,-14.9,6.04),(3.16,-14.9,6.04),(-1.92,-14.6,6.95),(1.92,-14.6,6.95)]:
                rod((x,y,z),(x*1.15,y,13.8),.021,bulb)
        else:figur((0,-14,0),neigung=.83,pose='gruss')
        light((2,-20,6),1190,(1,.6,.39))
        light((-4,-15,6),860,(1,.042,.021))
    if N in (3,4):
        wand()
        if N==3:figur((-3.32,.3,0),.62,pose='blick')
        else:
            figur((-1.69,0,0),.38,pose='tausch')
            ball((.47,-3.7,5.9),(.67,.26,.84),wood)
            for a in [-1,1]:
                ball((.47+a*.23,-3.949,6.02),(.06,.038,.115),black)
            line([(.47+.29*cos(a*pi/22),-3.95,5.8-.14*sin(a*pi/22)) for a in range(23)],.031,black)
            hand((.99,-3.51,5.29),1,ink,-.34)
            rod((1.1,-3.5,5.22),(.38,-.83,4.61),.255,red)
            rod((1.1,-3.5,5.22),(1.03,-3.3,5.18),.31,gold)
            light((.4,-5,6.64),109,(1,.69,.38))
        light((-3.4,-2.3,7),560,(1,.42,.18))
    if N in (5,6,7):
        manege()
        if N==5:
            spieler(0,0,4.47,1.18,False)
            schnitz('MaskeLacht',(0,-.55,4.45),1.55)
            pts=[(-.05,5.13),(.04,5.04),(-.09,4.89),(.02,4.67),(-.05,4.49),(.17,4.35),(.04,4.25),(.15,4.02),(.09,3.79)]
            line([(x,-1.15,z) for x,z in pts],.012,ruby)
            line([(.02,-1.15,4.67),(.19,-1.15,4.81),(.22,-1.15,4.94)],.009,ruby)
            light((0,-2,6),245,(1,.69,.41))
        elif N==6:
            figur(pose='klatschen')
            for a in [-1,1]:
                for i in range(19):
                    x=a*random.uniform(1.96,4.4);z=random.uniform(2.6,7.7)
                    obj(mesh('Span',[(0,0,0),(.18,0,.7),(.31,.07,.236),(.16,.15,.23)],[(0,1,2),(1,3,2),(0,3,1),(0,2,3)]),(x,-1.5,z),wood,(1,1,1),(random.random(),a*i*.6,.35))
            light((0,-5,7),870)
        else:
            figur(kopf=pi-.08,pose='blick')
            light((1,-2.4,7.5),248,(1,.58,.33))
        light((-2,1,7),800,(1,.07,.03))
        light((3,-.6,7),400,(1,.12,.028))
    if N==8:
        manege()
        hat((2.11,.54,1.01),1,1.42)
        rod((-5,.08,.34),(-1.45,.08,.37),.37,red)
        rod((-1.6,.08,.37),(-1.41,.08,.37),.415,gold)
        hand((-1,.05,.52),.84,ink,1.12)
        rod((2,-2.23,3.28),(.67,-1.03,1.21),.235,blau)
        hand((.46,-.8,1.13),.94,wood,-1.99)
        light((-.2,-1,6),2300,(1,.69,.29),.13,(0,0,.32),44)
        light((2.36,-1.5,1.82),205,(.4,.52,1))
        light((-3,-1,2),400,(1,.1,.04))
    if N==9:
        manege()
        figur((-1.26,.2,0),pi,pose='gabe',ohne=True)
        schnitz('MaskeLacht',(-2.61,-.56,3.06),1.25,.2)


        choc=mat('572515',rough=.3)
        for i in range(2):
            for j in range(2):
                o=box((1.36+i*.48,-1.93,5.52+j*.46),(.47,.23,.45),choc)
                bevel=o.modifiers.new('Kante','BEVEL');bevel.width=.067;bevel.segments=4
        box((1.60,-1.93,5.26),(1.03,.29,.31),gold)
        light((1,-3,6),125,(1,.83,.46))
        light((-3,-2,5),1060,(.26,.59,1))
        light((0,1,8),810,(1,.77,.39))
    if N==10:
        cloth(0,4,0,20,12,red)
        for a in [-1,1]:
            spieler(a*1.38,0,4.73,1.12)
            box((a*3.53,-1,4.1),(.24,.41,7),gold)
            for i in range(9):ball((a*3.53,-1.26,1.5+i*.66),(.1,)*3,ruby)
            light((a*2,-2,6),331,(1,.32,.18))
        for z in [2.17,6.18]:box((0,-1,z),(9,.45,.22),gold)
        for i in range(5):
            line([(-3.3+i*.062,-1,2.2),(-1.72+i*.062,-1,6.12)],.016,mat('9d7958',.46))
        for a in [-1,1]:
            ball((a*3.06,-3.28,4.84),(.79,.65,.92),ink)
            ball((a*3.06,-3.28,3.13),(1.15,.62,1.13),ink)
            ball((a*3.06,-3.28,3.99),(.93,.69,.15),blau if a<0 else red)
        for i in range(15):
            x=random.uniform(-4.1,4.1)
            line([(x,-1,2.3),(x+1.52,-1,6.1)],.006,bronze)
        light((0,2,4),640,(1,.08,.02))
    if N==11:
        cloth(0,6,0,25,14,red)
        for j in [-1,0,1]:
            for i in range(-4,5):
                if j==0 and abs(i)<2:continue
                x=i*2.58+.73*(j%2)
                spieler(x,2.52*j,4.74+2.43*j,1,True,True)
            box((0,2.52*j-1.24,2.27+2.43*j),(30,.15,1.12),red)
            rod((-15,2.52*j-1.35,2.83+2.43*j),(15,2.52*j-1.35,2.83+2.43*j),.06,gold)
        for a in [-1,1]:
            spieler(a*1.34,0,4.74,1.1,True,True)
            light((a*3,-2,6),220,(1,.13,.07))
        light((0,-3,7),640,(1,.62,.37),.3,(0,0,4),58)
        light((0,4,6),920,(1,.04,.02))
