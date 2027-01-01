"""Spieler, Übergang, Heimweg und Foto für die vier Ansichten der Runde."""
blue=material('Stoff',(46,96,137))
wool=material('Wolle',(178,59,31))
skin=material('Haut',(168,105,72))
hair=material('Locken',(41,27,23))
black=material('Augen',(23,17,15))
linen=material('Leinen',(216,184,120))

if nr==2:
    # Blick von der Tafel über die beiden Beispielavatare in den Raum.
    face(rig((0,-19.53,.07),pi))
    box('Putz',0,7,33.62,28,14,.45,(97,106,98))
    box('Decke',0,14.3,24,28,.6,21,(119,120,111))
    for side in [-1,1]:
        box('Putz',13.7*side,7,24,.55,14,21,(86,103,98))
    for d in [17,27]:
        box('Holz',0,13.65,d,27.2,.7,.85,(70,50,33))
    box('Holz',-1.5,6.6,33.36,9.8,4.6,.16,(81,52,31))
    box('Kork',-1.5,6.6,33.18,9.3,4.1,.1,(124,92,60))
    for j in range(6):
        box('Notiz',-5+j*1.39,6.55+rnd.uniform(-.7,.7),33.06,1.14,1.7,.025,(172,164,144)).rotation_euler.y=rnd.uniform(-.2,.2)
    for a in [-7.2,1.6]:
        asset('schultisch',[wood,black,linen],(a,-21.6,0))
    for a in [-1.73,1.73]:
        hat=a<0
        m=blue if hat else wool
        ball((a,-16,3.35),(.92,.64,1.14),m)
        for sign in [-1,1]:
            ball((a+sign*.83,-15.94,3.26),(.32,.43,.88),m)
        ball((a,-16,4.83),(.76,.65,.87),skin)
        for sign in [-1,1]:
            ball((a+.28*sign,-15.39,4.84),(.058,.035,.132),black)
        tube([(a+dx,-15.397,4.53+dx*dx*.82) for dx in np.linspace(-.145,.145,9)],.022,hair)
        if hat:
            ball((a,-16,5.35),(.81,.68,.6),blue)
            ball((a,-16,5.99),(.23,.23,.23),linen)
            for i in range(3):
                tube([(a+.796*math.cos(t),-16+.686*math.sin(t),5.21+i*.085) for t in np.linspace(0,2*pi,48)],.061,[blue,linen,blue][i])
        else:
            for j in range(11):
                ball((a+.656*math.cos(j*.57),-16+.49*math.sin(j*.57),5.4+rnd.uniform(-.1,.1)),(.28,.25,.325),hair)
            for side in [-1,1]:
                for j in range(6):
                    ball((a+side*(.74+.06*(j%2)),-15.85,5.12-.203*j),(.17,.22,.2),hair)
                ball((a+.8*side,-15.85,4.06),(.16,.19,.11),wool)
        for j in range(2):
            tube([(a+.68*math.cos(q),-16+.6*math.sin(q),4.07+.15*j+.13*math.cos(q)) for q in np.linspace(0,2*pi,56)],.136,m)
    light((-5,-16,9),(0,-19,5),530,(.27,.63,1),3)
    light((3,-22,7),(0,-17,5),930,(1,.38,.12),3)
    light((0,-11,4),(0,-17,5),190,(.44,.71,.92),4)
    dust((0,-17,6),(6,1,3),170)
if nr==3:
    # Der Ärmel läuft in eine flache, weiß gezeichnete Hand aus.
    dark=material('Schiefer',(9,16,15))
    panel=box('Nacht',0,6.2,.934,2.82,4.48,.045,(9,16,15))
    line([(-1.4,-2.24),(-1.4,2.24),(1.4,2.24),(1.4,-2.24)],(0,-.973,6.2),1,.032)
    line(ellipse(0,0,.094,.094),(1.13,-.98,6.12),1,.017)
    hand=[(.79,-.8),(.32,-.64),(-.09,-.55),(-.59,-.24),(-.97,-.10),(-1.01,.01),(-.92,.08),(-.48,.01),(-.31,.045),(-.76,.79),(-.71,.88),(-.62,.87),(-.10,.25),(-.30,1.12),(-.22,1.19),(-.13,1.16),(.13,.30),(.22,1.07),(.31,1.12),(.39,1.04),(.36,.20),(.67,.77),(.76,.79),(.82,.69),(.62,-.01),(.63,-.29),(.92,-.53)]
    line(hand,(-.32,-.997,6.14),1,.022)
    line([(-.63,-.2),(-.29,-.11),(-.1,-.21),(-.02,-.41)],(-.32,-1,6.14),1,.01)
    for j in range(24):
        a=rnd.uniform(-.22,.41)
        line([(a,-.25),(a+.13,-.2)],(-.32,-1,6.14+rnd.uniform(-.09,.25)),1,.003)
    origin=V((.53,-1.04,5.48))
    direction=V((.94,-1.45,-.68)).normalized()
    def band(k,r,l,m):
        bpy.ops.mesh.primitive_cylinder_add(vertices=48,radius=r,depth=l,location=origin+direction*k)
        ob=b.object;ob.rotation_euler=direction.to_track_quat('Z','Y').to_euler()
        ob.data.materials.append(m)
        bevel=ob.modifiers.new('Saum','BEVEL');bevel.width=.025;bevel.segments=3
    band(1.04,.257,1.72,blue)
    for j in range(7):band(.125+j*.029,.274,.042,linen if j in [2,3] else blue)
    dust((.5,-1.17,5.29),(.39,.17,.52),160)
    dust((.36,-1.1,5.08),(.4,.09,.59),65,glow('Blau',(.04,.18,1),2))
    dust((.42,-1.12,5.06),(.3,.1,.55),50,ochre)
    light((2,-4,7),(0,-1,6),160,(.57,.72,1),3)
    light((-.8,-2,5.9),(.7,-1,5),28,(.9,.62,.4),1)

if nr==6:
    # Der letzte Strich auf dem linken Tafelflügel wird zum Häkchen.
    sun=glow('Morgensonne',(1,.54,.16),1.2)
    # Die Landschaft erscheint wie ausgeschnitten auf der Tafel.
    def cut(points,depth,mat):
        mesh=bpy.data.meshes.new('Papier')
        mesh.from_pydata([(x,-depth,z) for x,z in points],[],[list(range(len(points)))])
        o=bpy.data.objects.new('Papier',mesh);s.collection.objects.link(o);mesh.materials.append(mat)
    cut(ellipse(3.78,7.47,.51,.51,48),.975,glow('Sonne',(1,.86,.55),6))
    cut([(1.34,3.72),(4.65,3.72),(4.65,6.15),(4.24,6.06),(3.2,5.42),(1.34,5.98)],.97,glow('Wiese',(.51,.48,.13),.68))
    cut([(1.34,3.72),(4.65,3.72),(4.65,5.62),(3.8,5.31),(3.1,5.04),(1.34,5.52)],.979,glow('Wiese',(.16,.32,.12),.48))
    for xx,zz,hh in [(4.32,5.58,1.28),(4.03,5.53,.86),(3.77,5.39,.54),(1.53,5.59,.97)]:
        for jj in range(3):
            a=hh*(.225-.048*jj);h=zz+.24*jj*hh
            cut([(xx-a,h),(xx+a,h),(xx,h+.52*hh)],.977,glow('Tanne',(.12,.22,.09),.49))
    
    frame=(2.99,-.95,6.14)
    box('Morgen',3,6.14,.93,3.38,4.87,.05,(255,216,155)).data.materials[0]=sun
    line([(-1.69,-2.44),(-1.69,2.44),(1.69,2.44),(1.69,-2.44)],(3,-.98,6.14),1,.038)
    line([(-.57,.10),(-.1,-.42),(.8,.76)],(-3.89,-.94,7.26),1.04,.048)
    li=[chalk,glow('Türkis',(.10,.92,.85),1.7),glow('Blau',(.015,.08,.45),.57)]
    for i,(a,d,base) in enumerate([(-2.7,1.22,4.07),(-.27,1.57,4.32),(2.14,1.84,4.18)]):
        col=li[i];origin=(a,-d,base)
        def draw(p,r=.032,m=col):line(p,origin,1,r,m)
        draw(ellipse(0,2.19,.421,.44))
        draw(ellipse(.06,2.14,.19,.17,10,3.35,6.18),.026)
        for xx in [-.10,.18]:draw([(xx,2.29),(xx,2.21)],.037)
        if i==0:
            draw([(-.4,2.34),(.4,2.34)])
            draw(ellipse(0,2.74,.094,.1))
        else:draw([(-.41,2.34),(-.39,2.71),(-.23,2.60),(.05,2.78),(.06,2.57),(.33,2.64),(.4,2.33)])
        draw([(-.13,1.75),(-.27,1.49),(-.29,1.17),(.37,1.14),(.23,1.68),(.09,1.76)])
        draw([(-.21,1.61),(-.59,1.55),(-.67,1.09),(-.32,1.13),(-.19,1.59),(.08,1.36)],.044,glow('Ranzen',(1,.09,.018),1.1) if i else col)
        draw([(-.25,1.55),(-.67,1.67),(-.84,1.53)])
        draw([(.24,1.6),(.63,1.42),(.85,1.88),(.82,2.05),(.91,1.94),(1.02,2.02)])
        draw([(-.12,1.12),(-.32,.65),(-.81,.85),(-.86,.69),(-.32,.49),(.026,.95)])
        draw([(.23,1.13),(.55,.87),(.67,.29),(.92,.29),(.74,.40)])
    light((3,-1.2,6.8),(0,-4,5),750,(1,.62,.19),3)
    light((-6,-5,7),(0,-1,6),335,(.36,.68,1),5)
    dust((1,-1.95,6),(5,.67,2.6),230,ochre)

if nr in (8,9):
    asset('schulvitrine',[wood,gold,wool],(0,-49.5,0))
    box('Samt',0,5.53,50.34,7.4,2.1,.14,(49,28,21))
    for idx,a in enumerate([-2.4,0,2.4]):
        box('Papier',a,5.42,48.93,1.48,1.15,.039,(156,131,93))
        box('Foto',a,5.47,48.9,1.35,.94,.023,(38,43,39))
    # Vorderseite zeigt nach Norden, daher spiegeln wir die X-Achse.
    def draw(p,r=.004,m=chalk):
        line([(-a,z) for a,z in p],(0,-48.874,5.47),1,r,m)
    old=glow('Vergilbt',(.42,.34,.23),.48)
    for row in range(2):
        for k in range(5):
            a=(k-2)*.24;h=.324-row*.275
            draw(ellipse(a,h,.056,.064),.004,old)
            draw([(a-.091,h-.158),(a-.078,h-.093),(a,h-.067),(a+.078,h-.093),(a+.091,h-.158)],.004,old)
        draw([(-.62,h-.17),(.62,h-.17)],.005,old)
    for a in [-.205,.205]:
        draw(ellipse(a,-.189,.069,.072),.0055)
        draw([(a-.10,-.344),(a-.096,-.284),(a,-.26),(a+.096,-.284),(a+.1,-.344)],.005)
        if a<0:
            draw([(a-.076,-.157),(a+.075,-.157)],.007)
            draw(ellipse(a,-.099,.017,.017))
        else:
            for side in [-1,1]:
                draw([(a+.062*side,-.15),(a+.083*side,-.192),(a+.075*side,-.21),(a+.089*side,-.248)],.009)
        draw([(a-.155,-.433),(a-.155,-.34),(a+.156,-.34),(a+.156,-.433)],.006)
        draw([(a-.15,-.36),(a+.15,-.36)],.003)
    for a in [-.71,.71]:
        for h in [-.49,.49]:ball((a,-48.889,5.45+h),(.016,.012,.016),gold)
    light((.91,-47.7,6.74),(0,-49,5.2),34,(1,.71,.43),1.6)
    light((-2,-47.86,5.2),(0,-49,5.3),15,(.32,.63,1),1.1)
    if nr==8:
        # Die übrigen Abzüge bleiben matt und sepiafarben.
        for a in (-2.4,2.4):
            for row in range(3):
                for col in range(5):
                    xx=a+(col-2)*.24;hh=5.78-row*.297
                    line(ellipse(0,0,.051,.062,14),(xx,-48.874,hh),1,.005,old)
                    line([(-.089,-.16),(-.072,-.09),(0,-.065),(.072,-.09),(.089,-.16)],(xx,-48.874,hh),1,.004,old)
        for i in range(6):
            for j in range(4):
                box('Marmor',-16.2+i*6.48,.02,37.8+j*6.8,6.38,.04,6.7,(128,122,110) if (i+j)%2==0 else (54,52,48))
        box('Putz',0,7,62.5,40,14,.5,(61,72,65))
        box('Holz',0,5,62,12,10,.8,(66,38,26))
        for j in range(5):
            box('Holz',0,1.8+j*1.85,61.22,13.6,.82,.32,(123,91,67)).rotation_euler.y=.07 if j%2 else -.05
        for xx in (-3.45,3.45):
            for hh in [2.46,4.66,6.81]:
                ball((xx,-48.16,hh),(.063,.07,.063),gold)
        for j in range(3):
            tube([(-3.62,-48.24,2.58+j*2.08),(3.62,-48.24,2.58+j*2.08)],.025,gold)
        light((3,-46,8),(0,-49,4.7),540,(1,.62,.32),3.7)
        light((-6,-49,7),(0,-48,5),710,(.26,.6,1),3.7)
        light((0,-56,5),(1,-62,4),260,(.32,.51,1),4)
        dust((0,-47.3,5),(4,.6,2.4),70)
