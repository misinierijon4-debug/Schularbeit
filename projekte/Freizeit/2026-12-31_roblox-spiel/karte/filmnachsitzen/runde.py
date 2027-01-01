"""Baut jeweils ein Standbild aus den Quellen von Klasse, Kunststunde und Roan."""
import re,random
from pathlib import Path
root=Path(__file__).parent
import sys
nr=int(sys.argv[-1])
plan=Path('runde.txt').read_text().splitlines()
name,werte,de,fr=plan[nr-1].split('|')
t,x,y,z,u,v,w,angle=map(float,werte.split())
# Gleiche Materialien, Skelett und Raumteile wie der Vorspann.
source=(root/'render.py').read_text()
exec(source.split("for line in open('raum.txt')")[0])
exec("def light("+source.split("def light(")[1].split("light((-11")[0])
if nr in (1,2,3,6,7):
    exec("for line in open('raum.txt')"+source.split("for line in open('raum.txt')")[1].split("def light(")[0])
    for item in chair:item.hide_render=True
    if nr in (6,7):
        for ob in list(s.objects):
            if not ob.parent and ob.type=='MESH' and -9<ob.location.y<-4.6 and ob.location.z<4:ob.hide_render=True
t,x,y,z,u,v,w,angle=map(float,werte.split())
if nr in (1,2,3,6,7):x+=48;u+=48
bpy.ops.object.camera_add(location=(x,-z,y))
cam=b.object;s.camera=cam;cam.rotation_euler=(Vector((u,-w,v))-cam.location).to_track_quat('-Z','Y').to_euler()
cam.data.lens=36*9/16/(2*math.tan(math.radians(angle/2)))
rnd=random.Random(1603)
school=Path('input/modelle_nachsitzen/schulteile.py').read_text()
parts={}
exec(school[:school.index('# ---------- Backen')].replace('for o in list(bpy.data.objects):\n    bpy.data.objects.remove(o)',''),parts)
s.cycles.samples=int(os.getenv('PROBEN','4'))
s.cycles.max_bounces=3
s.render.use_persistent_data=False
s.render.image_settings.file_format='PNG'
s.world.color=(.014,.024,.041)
s.view_settings.exposure=.85
pi=math.pi
V=Vector
def glow(name,col,power):
    m=bpy.data.materials.new(name);m.use_nodes=True
    p=m.node_tree.nodes.get('Principled BSDF')
    p.inputs['Base Color'].default_value=(*col,1)
    p.inputs['Emission Color'].default_value=(*col,1)
    p.inputs['Emission Strength'].default_value=power
    return m
chalk=glow('Kreide',(.98,.97,.88),2.3)
red=glow('Rotstift',(1,.067,.021),2.2)
ochre=glow('Fenster',(1,.58,.19),3)
gold=material('Messing',(203,134,57))
gold.node_tree.nodes.get('Principled BSDF').inputs['Metallic'].default_value=.74
wood=material('Holz',(85,49,27))
def tube(path,r,m,wiggle=0):
    c=bpy.data.curves.new('Linie','CURVE')
    c.dimensions='3D';c.bevel_depth=r;c.bevel_resolution=2;c.use_fill_caps=True
    p=c.splines.new('POLY');p.points.add(len(path)-1)
    for i,q in enumerate(path):
        p.points[i].co=(*q,1);p.points[i].radius=1+wiggle*rnd.uniform(-.45,.45)
    o=bpy.data.objects.new('Linie',c);s.collection.objects.link(o);c.materials.append(m)
    return o
def ellipse(x,z,a,b,n=24,start=0,end=2*pi):
    return [(x+a*math.cos(t),z+b*math.sin(t)) for t in np.linspace(start,end,n)]
def ball(loc,size,m):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=24,ring_count=14,location=loc)
    obj=b.object;obj.scale=size;obj.data.materials.append(m)
    for p in obj.data.polygons:p.use_smooth=True
    return obj
def line(points,origin,scale=1,r=.015,m=chalk):
    path=[]
    for a1,a2 in zip(points,points[1:]):
        for k in range(max(1,int(math.dist(a1,a2)*15))):
            f=k/max(1,int(math.dist(a1,a2)*15))
            path.append((origin[0]+scale*(a1[0]+(a2[0]-a1[0])*f+rnd.uniform(-.003,.003)),origin[1],origin[2]+scale*(a1[1]+(a2[1]-a1[1])*f+rnd.uniform(-.003,.003))))
    path.append((origin[0]+scale*points[-1][0],origin[1],origin[2]+scale*points[-1][1]))
    return tube(path,r,m,.75)
def asset(n,mats,at):
    obj=parts[n]()
    for m in mats:obj.data.materials.append(m)
    obj.location=at
    return obj
def rig(loc,rot=0,hanging=False,kind=''):
    arm.location=loc;arm.rotation_euler=(0,pi if hanging else 0,rot);arm.scale=(2.14,)*3
    h=P.Haltung(arm)
    h.rumpf(kopf=P.RY(10 if hanging else -6)@P.RX(-14 if hanging else 2))
    for side in (-1,1):
        X=P.M.SEITE[side]
        foot=(side*1.08,-.07,.87) if hanging else (side*.19,.03,.15)
        h.glied('Oberschenkel.'+X,'Unterschenkel.'+X,'Fuss.'+X,foot,(side,-.75,0))
        wrist=(side*.42,-.25,1.63);D=(.03,-.17,-1)
        if hanging:
            wrist=(side*1.18,-.18,2.32+side*.22)
            D=(side*.55,.1,-.84)
        if kind=='zeichnen' and side==1:
            wrist=(.91,-.69,2.82);D=(.36,-.92,.43)
        if kind=='gabe' and side==-1:
            wrist=(-.17,-1.02,2.36);D=(.08,-1,-.05)
        h.glied('Oberarm.'+X,'Unterarm.'+X,'Hand.'+X,wrist,(side,.15,1 if hanging else -1))
        h.hand(side,D,(0,-1,.05) if kind!='gabe' or side==1 else (0,0,-1))
        h.finger(side,{k:((-5,-7,-3) if kind=="gabe" and side==-1 else (15,22,12) if not hanging else (22,52,35)) for k in ('Zeige','Mittel','Ring','Klein')},daumen=(12,25,10))
    h.setzen();b.view_layer.update()
    return arm.matrix_world @ Matrix((h.p['Kopf']@np.linalg.inv(h.ruhe['Kopf'])).tolist())
def face(mat,happy=False):
    def stroke(points,thick):
        tube([mat@V(P.M.kopfwelt((a,b,.009))) for a,b in points],thick,chalk,.8)
    for sign in [-1,1]:
        if happy:stroke(ellipse(.096*sign,.427,.041,.028,14,.15,3),.011)
        else:
            stroke(ellipse(.10*sign,.43,.056,.072,24),.009)
            stroke([(.1*sign,.46),(.1*sign,.422)],.015)
    stroke(ellipse(0,.315,.164,.116,28,3.36,6.05),.016)
    if not happy:
        for i in range(-5,6):
            a=i*.026;d=.315-.116*math.sqrt(1-(a/.164)**2)
            stroke([(a,d-.019),(a+.006,d+.033)],.006)
def dust(center,spread,count,mat=chalk):
    # Ein Netz für alle Staubkörner.
    verts=[];faces=[]
    for i in range(count):
        pos=V([v+rnd.uniform(-r,r) for v,r in zip(center,spread)])
        r=rnd.uniform(.002,.016);j=len(verts)
        verts.extend([pos+V(v)*r for v in ((1,0,0),(-1,0,0),(0,1,0),(0,0,1.7))])
        faces.extend([(j,j+1,j+2),(j,j+1,j+3),(j+1,j+2,j+3),(j+2,j,j+3)])
    mesh=bpy.data.meshes.new('Staub');mesh.from_pydata(verts,[],faces)
    o=bpy.data.objects.new('Staub',mesh);s.collection.objects.link(o);mesh.materials.append(mat)
if nr in (3,6,8,9):
    for o in arm.children:o.hide_render=True
if nr in (4,5):
    schoolmap=Path('input/karte/nachsitzen/erdgeschoss.luau').read_text()
    ropes=re.findall(r'\{ ([-\d]+), ([-\d]+) \}',schoolmap.split('local SEILE = {')[1].split('for i, s')[0])
    assert len(ropes)==12
    for a,d in ropes:
        a,d=int(a),-int(d)
        o=asset('kletterseil',[material('Seil',(154,114,72)),gold],(a,d,3.2))
        if (a,d) in ((8,78),(18,74)):
            for vertex in o.data.vertices:
                k=math.exp(-((vertex.co.z-15.7)/5.2)**4)
                vertex.co.x+=(13-a)*.49*k
                vertex.co.y+=(75.94-d)*k
    face(rig((13,76,22.6),hanging=True))
    box('Wand',0,13,-90.55,68,26,1,(67,88,85))
    box('Dach',0,26.5,-62,68,1,56,(52,60,58))
    for a in [-33.7,33.7]:box('Wand',a,13,-62,1,26,56,(68,76,72))
    for a in range(-30,31,10):box('Feld',a,.09,-62,.14,.02,48,(206,203,176))
    for d in range(38,87,8):box('Feld',0,.09,-d,60,.02,.14,(206,203,176))
    box('Schiefer',0,0,-62,68,.12,56,(24,34,30))
    for d in range(40,85,11):box('Holz',0,24.9,-d,67,1.8,1.1,(77,51,35))
    for a in (-2.5,2.5):box('Tor',a,5,-89.5,4.95,10,.8,(45,72,54))
    for a,d in [(-16,54),(0,62),(16,72)]:
        box('Stahl',a,23.65,-d,8,.4,1.4,(55,62,62))
        for k in [-.45,.45]:
            tube([(a-3.77,d+k,23.4),(a+3.77,d+k,23.4)],.094,glow('Röhre',(.71,.99,1),9 if d==72 else .03))
    for a in range(-30,33,6):
        box('Fenster',a,17,-89.93,4.9,9,.12,(30,54,76)).data.materials[0]=glow('Nacht',(.1,.29,.42),.65)
        for offset in [-1.2,0,1.2]:box('Holz',a+offset,17,-89.7,.12,9,.14,(50,55,54))
        for hh in [14,16.5,19]:box('Holz',a,hh,-89.7,5,.15,.13,(56,63,62))
    light((16,72,23),(13,76,18),3300,(.61,.91,1),5)
    light((12,77,15),(13,76,19),1350,(1,.43,.18),2.8)
    light((4,63,14),(8,75,20),1700,(.32,.54,.81),9)
    dust((13,73,18),(7,4,5),180)
if nr==1:
    rig((3.24,-3.11,.23),pi,kind='zeichnen')
    for i,row in enumerate(Path('konturen.txt').read_text().splitlines()):
        points=np.fromstring(row,sep=' ').reshape(-1,2)
        line(points,(0,-.92,6.2),1,.024,red)
    line([(-2.5,.48),(-1.96,.48)],(0,-.93,6.2),1,.021,red)
    line(ellipse(-2.23,.78,.088,.088),(0,-.93,6.2),1,.021,red)
    for a in [-1,1]:
        line([(.28+a*.18,.35),(.28+a*.27,.23),(.28+a*.23,.12),(.28+a*.28,.02)],(0,-.93,6.2),1,.026,red)
    light((1,-5.5,7.7),(0,-1,6),285,(.73,.85,1),4)
    light((5,-2,9),(2,-3,6),430,(1,.47,.19),2)
    light((-8,-4,8),(0,-1,5),640,(.33,.62,.96),3)
    dust((1,-2,6),(1.5,.3,1),55)
if nr==7:
    face(rig((.08,-3.68,-.15),kind='gabe'),True)
    # Ein einziges geprägtes Viertel der Tafel, leicht zur Kamera geneigt.
    base=Matrix.Translation((-.235,-6.27,5.331))@Matrix.Rotation(.78,4,"X")@Matrix.Rotation(-.18,4,"Z")
    def slab(w,h,d,z,c):
        o=box('Kakao',0,0,0,w,d,h,c)
        o.matrix_world=base @ Matrix.Translation((0,0,z))
        o.modifiers[0].width=.048
        o.data.materials[0].node_tree.nodes.get('Principled BSDF').inputs['Roughness'].default_value=.32
    slab(.95,.78,.15,0,(76,33,19))
    slab(.85,.68,.12,.086,(78,36,17))
    slab(.691,.52,.03,.148,(63,27,15))
    for a in [0,pi*.31,-pi*.31]:
        tube([base@V((math.cos(a)*qx-math.sin(a)*qy,math.sin(a)*qx+math.cos(a)*qy,.169)) for qx,qy in ellipse(0,0,.066,.194)],.014,gold)
    light((-.65,-7.45,6),(-.3,-6,5.4),17,(1,.62,.28),.9)
    light((-3,-6,9),(0,-4,6),720,(1,.67,.35),4)
    light((4,-2,7),(0,-4,6),740,(1,.85,.56),2)
    light((1,-8,5),(0,-5,6),120,(.48,.69,.9),3)
    dust((0,-5,6),(3,1,2),90,ochre)
extra=root/'details.py'
if nr in (2,3,6,8,9):exec(extra.read_text())
s.render.filepath=os.path.abspath('R%d.png'%nr)
bpy.ops.render.render(write_still=True)
