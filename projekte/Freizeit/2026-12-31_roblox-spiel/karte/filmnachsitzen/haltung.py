"""Berechnet Roans Filmposen per IK und exportiert relative Gelenkdrehungen."""
import bpy,sys,os,math,numpy as np
from mathutils import Matrix
sys.path.insert(0,os.path.abspath('build'))
import posen as P
arm=bpy.data.objects['Roan']
bones=[b.name for b in arm.data.bones]
def step(t,a,b):
    k=min(1,max(0,(t-a)/(b-a)))
    return k*k*(3-2*k)
def mix(a,b,k):return np.asarray(a)*(1-k)+np.asarray(b)*k
def pose(t,turn,mouth,wipe):
    end=t>=44
    h=P.Haltung(arm)
    reach=step(t,36.65,37.18)
    start=step(t,35.7,36.26)
    stop=step(t,31.5,32.8)
    tilt=9-15*turn+8*step(t,33.56,34.18)-8*start
    h.rumpf(kopf=P.RZ(11*step(t,34.1,35.9)*(1-turn))@P.RY(tilt if not end else 6-15*wipe))
    for side in [-1,1]:
        X=P.M.SEITE[side]
        if not end:h.glied('Oberschenkel.'+X,'Unterschenkel.'+X,'Fuss.'+X,(side*.23,-.77,.54),(0,-1,1))
    h.glied('Oberarm.L','Unterarm.L','Hand.L',(.32,-.48,1.93),(1,0,-1))
    h.hand(1,(-.3,-.8,-.2),(.5,0,1))
    angle=.29+2.63*mouth
    head=h.p['Kopf']@np.linalg.inv(h.ruhe['Kopf'])
    smile=(head@np.r_[P.M.kopfwelt((.168*math.cos(angle),.34-(56+195*math.sin(angle))*.676/900,.009)),1])[:3]
    move=min(t,30.74)
    tip=np.array([-.63-.20*math.sin(move*3),-1.026,3.13+.12*math.cos(move*6)])
    tip=mix(tip,[-.79,-.82,2.86],stop)
    tip=mix(tip,[-.42,-.67,2.24],start)
    tip=mix(tip,smile,reach)
    D=mix([-.49,-.76,.42],[.25,.28,.93],start)
    if end:
        tip=[-.46,-.58,1.79]
        D=[-.28,-.33,-.9]
        lift=step(t,46.10,46.81)
        wrist=mix([.45,-.35,2.1],[.38+.88*wipe,-.56,3.0+.22*math.sin(math.pi*wipe)],lift)
        h.glied('Oberarm.L','Unterarm.L','Hand.L',wrist,(.6,.2,-1))
        h.hand(1,mix([.1,-.35,-1],[.78,-.23,.56-.85*wipe],lift),(0,-1,0))
        h.finger(1,{},daumen=(20,20,20))
    wrist=np.array([-.45,-.64,2.5])
    for _ in range(2):
        h.glied("Oberarm.R","Unterarm.R","Hand.R",wrist,(-1,0,-1))
        h.hand(-1,D,(0,-1,.1))
        h.finger(-1,dict(Zeige=(0,0,0),Mittel=(26,39,29),Ring=(46,45,30),Klein=(54,55,30)))
        pos=(h.p["Zeige3.R"]@np.linalg.inv(h.ruhe["Zeige3.R"])@np.r_[P.M.GEL[-1,"Zeige"][-1],1])[:3]
        wrist=h.p["Hand.R"][:3,3]+tip-pos
    for b in bones:
        if b not in h.p:h.rechne(b)
    world=P.m4(2.14*P.RZ(180*(1-turn) if not end else 180),[2.75,-2.39,-.56] if end else [-1.46,-3.14,-.65])
    raw={b:h.p[b]@np.linalg.inv(h.ruhe[b]) for b in bones}
    transforms=[world@raw[b] for b in bones]+[world@head]
    local={}
    for b in bones:
        parent=h.eltern[b]
        a=raw[b][:3,:3]
        if parent:a=raw[parent][:3,:3].T@a
        local[b]=np.array(Matrix(a).to_quaternion())
    return transforms,local

# Die Voransicht benutzt die vollständigen Matrizen. Für das Handy nur
# geänderte Winkel behalten, mit weniger als 0,25 Grad Interpolationsfehler.
keys={b:[] for b in bones}
def reduce(q,i,j):
    if j<=i+1:return [i]
    a=np.linspace(q[i],q[j],j-i+1)
    a/=np.maximum(1e-8,np.linalg.norm(a,axis=1)[:,None])
    err=np.linalg.norm(q[i:j+1]-a,axis=1)
    k=i+np.argmax(err)
    if err.max()<.002 or k in (i,j):return [i]
    return reduce(q,i,k)+reduce(q,k,j)
times=[]
with open('lang.dat') as f,open('pose.bin','wb') as out:
    np.array([len(bones)+1],'i').tofile(out)
    for line in f:
        row=list(map(float,line.split()))
        for j in range(int(sum(row[-2:]))):next(f)
        if row[0] not in (6,7,8,10):continue
        t=row[1]
        tr,angles=pose(t,row[13] if t<44 else 0,row[12],row[14])
        times.append(t)
        np.asarray(tr,'f').tofile(out)
        for b,q in angles.items():
            if keys[b] and keys[b][-1]@q<0:q=-q
            keys[b].append(q)
with open('src/client/FilmNachsitzen/Haltung.luau','w') as f:
    f.write('-- Von haltung.py berechnet. Zeit, Quaternion w/x/y/z im Koordinatensystem des Modells.\nreturn {\n')
    for b,vals in keys.items():
        q=np.array(vals)
        if np.abs(q[:,1:]).max()<1e-5:continue
        keep=reduce(q,0,311)+[311]+reduce(q,312,len(q)-1)+[len(q)-1]
        f.write('    ["'+b+'"]={\n')
        for i in keep:f.write('        {'+','.join(f'{v:.6g}' for v in [times[i],*q[i]])+'},\n')
        f.write('    },\n')
    f.write('}\n')
