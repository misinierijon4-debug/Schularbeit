import numpy as np, json,struct,random
from math import sin,cos,pi,radians,exp,sqrt
from pathlib import Path
from contextlib import contextmanager
from collections import defaultdict
random.seed(42)
V=lambda *a:np.array(a,float)
I=np.eye(3)
def unit(a):return a/np.linalg.norm(a)
def R(x=0,y=0,z=0):
 a,b,c=map(radians,(x,y,z))
 return np.array([[1,0,0],[0,cos(a),-sin(a)],[0,sin(a),cos(a)]])@np.array([[cos(b),0,sin(b)],[0,1,0],[-sin(b),0,cos(b)]])@np.array([[cos(c),-sin(c),0],[sin(c),cos(c),0],[0,0,1]])
def axis(a,b,face=(0,0,1)):
 y=unit(np.subtract(b,a))
 if abs(y@face)>.999:face=(0,1,0)
 x=unit(np.cross(y,face))
 return np.stack([x,y,np.cross(x,y)],1)
pos=V(0,0,0); rot=I
@contextmanager
def at(p,r=I):
 global pos,rot
 a,b=pos,rot
 pos,rot=a+b@p,b@r
 yield
 pos,rot=a,b
pieces=defaultdict(list)
def surf(P,F,m,U=None,close=None):
 p=np.array(P);f=np.array(F)
 if U is None:U=np.zeros((len(p),2))+.5
 u=np.array(U)
 if m!=-1:u=(u*[.88,.935]+[.06+m%8,.032+m//8])/[8,4]
 n=np.zeros_like(p,dtype=float)
 a,b,c=p[f[:,0]],p[f[:,1]],p[f[:,2]]
 normal=np.cross(b-a,c-a)
 length=np.linalg.norm(normal,axis=1)
 assert min(length)>1e-11,(part,m,min(length))
 normal/=length[:,None]
 for i in range(3):np.add.at(n,f[:,i],normal)
 if close:
  for i in range(0,len(p),close):
   n[i]=n[i+close-1]=n[i]+n[i+close-1]
 n/=np.linalg.norm(n,axis=1)[:,None]
 pieces[part].append((p@rot.T+pos,n@rot.T,u,f))
def grid(P,U,n,m):
 f=[]
 for i in range(len(P)-n):
  if i%n==n-1:continue
  f.extend([[i,i+1,i+n+1],[i,i+n+1,i+n]])
 surf(P,f,m,U,n if m!=-1 else None)
def lathe(rows,m,N=12,warp=None,caps=True,square=1):
 P=[];U=[]
 for j,row in enumerate(rows):
  y,rx,rz,*other=row;cx,cz=other or (0,0)
  for k in range(N+1):
   a=2*pi*(k/N-.5)
   f=lambda x:np.sign(x)*abs(x)**square
   p=(cx+rx*f(sin(a)),y,cz+rz*f(cos(a)))
   P.append(warp(a,j,*p) if warp else p)
   U.append([k/N,1-j/(len(rows)-1)])
 grid(P,U,N+1,m)
 if caps:
  for top in [False,True]:
   ring=P[-N-1:-1] if top else P[:N]
   surf(ring,[[0,k,k+1] if top else [0,k+1,k] for k in range(1,N-1)],m,[[.5+.47*sin(2*pi*i/N),.5+.47*cos(2*pi*i/N)] for i in range(N)])
def oval(p,d,m,r=I,N=10,H=5):
 with at(p,r):
  lathe([(sin(t)*d[1],cos(t)*d[0],cos(t)*d[2]) for t in np.linspace(-1.52,1.52,H)],m,N)
def rod(a,b,w,m,w2=None,N=7,sq=1):
 w2=w if w2 is None else w2
 def dim(w):return (w,w) if np.isscalar(w) else w
 with at(a,axis(a,b)):
  lathe([(0,*dim(w)),(np.linalg.norm(np.subtract(a,b)),*dim(w2))],m,N,square=sq)
def chain(points,w,m,N=6):
 for a,b in zip(points,points[1:]):rod(a,b,w,m,N=N)
def plate(out,m,t=.04):
 p=np.array(out)
 n=len(p)
 u=p[:,:2];u=(u-u.min(0))/np.ptp(u,axis=0).clip(.001)
 if np.cross(p[1]-p[0],p[2]-p[0])[2]<0:p=p[::-1];u=u[::-1]
 q=p-[0,0,t]
 surf(p,[(0,j,j+1) for j in range(1,n-1)],m,u)
 surf(q,[(0,j+1,j) for j in range(1,n-1)],m,u)
 for j in range(n):surf([p[j-1],q[j-1],q[j],p[j]],[(0,1,2),(0,2,3)],m)
def rivet(p,w=.06,m=8):oval(p,(w,w,w*.61),m,N=8,H=4)
# Kopf nach vorn, zur Seite geneigt
head=V(.065,7.61,.94)
headR=R(9,-6,-14)
with at(head,headR):
 part='Visier'
 # Augenhöhlen, Stirn, Nasenflügel, Wangen und die eingekerbte Mundlinie
 prof=[(-1.145,.072,.393,.459),(-1.109,.246,.32,.615),(-1.00,.443,.225,.729),(-.854,.621,.118,.764),(-.645,.762,.043,.817),(-.37,.852,.009,.866),(-.136,.88,.002,.875),(.10,.913,-.015,.878),(.37,.929,-.049,.91),(.60,.922,-.051,.898),(.88,.781,-.049,.73),(1.06,.58,-.03,.551),(1.154,.061,0,.074)]
 def profile(y):return [np.interp(y,[a[0] for a in prof],[a[j] for a in prof]) for j in [1,2,3]]
 def relief(x,y):
  def bump(cx,cy,w,h):return exp(-((abs(x)-cx)/w)**2-((y-cy)/h)**2)
  return (.137*bump(0,-.163,.108,.283)+.169*bump(0,-.329,.146,.099)+.085*bump(.122,-.37,.075,.075)
    -.155*bump(.41,.012,.235,.101)+.081*bump(.389,.168,.3,.081)+.079*bump(.541,-.249,.238,.18)
    +.052*bump(0,-.858,.336,.144)-.085*bump(0,-.679+.231*(x/.56)**2,.526,.032)-.074*bump(.54,-.46,.079,.085))
 def surface(x,y):
  rx,mid,f=profile(y)
  return mid+(f-mid+relief(x,y))*sqrt(max(0,1-(x/rx)**2))
 P=[];U=[];N=52
 for y in np.linspace(-1.145,1.154,50):
  rx,mid,f=profile(y)
  for a in np.linspace(-pi/2,pi/2,N+1):
   x=rx*sin(a)
   P.append((x,y,mid+(f-mid+relief(x,y))*cos(a)))
   U.append(((627+x*463)/1254,(644-y*506)/1254))
 grid(P,U,N+1,-1)
 part='Kopf'
 oval((0,.02,-.101),(.883,1.138,.673),24,N=14,H=9)
 oval((0,.39,-.19),(.942,.897,.718),17,N=14,H=9)
 for s in [-1,1]:
  oval((s*.895,-.113,-.025),(.183,.311,.154),13,R(0,0,-s*9))
  oval((s*.951,-.1,.096),(.084,.205,.048),15,R(0,0,-s*9))
  for j in range(4):
   oval((s*(.72+.051*j),.48-j*.031,.313-j*.175),(.125,.39,.232),17,R(-25,0,s*(18-j*5)),8,5)
 # kurze, spitz zulaufende Strähnen mit unregelmäßiger Haarkante
 for i in range(25):
  x=(i-12)*.069
  y=.433+random.uniform(-.083,.062)+.069*abs(x)
  z=surface(x,y)
  with at((x,y,z),R(-6,0,random.uniform(-39,33))):
   lathe([(0,.006,.007),(.147,.082,.079,0,.043),(.234,.101,.093,.032,-.048),(.324,.05,.044,.04,-.186)],random.choice([16,17,17,19]),7)
 # Metallklammern über der Bruchkante
 for x,y in [(.4,.365),(.508,.186),(.683,-.251),(.446,-.841)]:
  rod((x-.062,y-.017,surface(x-.062,y-.017)+.014),(x+.057,y+.018,surface(x+.057,y+.018)+.014),.013,11,N=6)
 part='Glut'
 ex=.419;ey=.002
 oval((ex,ey,surface(ex,ey)+.031),(.046,.049,.026),31,N=10)
 part='Kopf'
 # Geborstene, nach innen gedrückte Hutkrone
 with at((-.061,.841,-.183),R(-4,0,4)):
  def brim(a,j,x,y,z):
   return (x,y+.108*sin(2*a+.2)-.088*cos(3*a-.29)+.076*x,z)
  lathe([(-.058,1.354,1.193),(.02,1.37,1.195),(.062,1.315,1.162)],4,40,brim)
  lathe([(-.023,1.371,1.205),(.008,1.371,1.205)],9,40,brim,False)
  def hat(a,j,x,y,z):
   dent=exp(-((a+.43)/.325)**2)
   damage=max(0,1-abs(a-.62)*4)*(.43 if a>.53 else .225)
   return (x+.074*y*sin(2*a),y+.104*x-(damage if j>=4 else 0),z-.235*dent*sin(y*2.34))
  lathe([(-.01,.921,.909),(.246,.906,.883),(.54,.839,.829,-.07,0),(.81,.921,.872,-.135,-.01),(1.219,1.021,.944,-.188,.021),(1.29,1.021,.945,-.188,.021)],4,48,hat)
  for idx in (1,2,3):
   a=.86+idx*.132
   with at((.893*sin(a)-.198,1.27,.925*cos(a)),R(0,a*180/pi,idx*6)):
    plate([(-.085,-.204,0),(.079,-.17,0),(.108,.11+idx*.036,.027)],5)
  lathe([(.078,.946,.931),(.272,.925,.913),(.391,.913,.883,-.028,.001)],0,32,lambda a,j,x,y,z:(x,y+.032*sin(a*4)+x*.064,z),False)
  with at((.46,.326,.863),R(-8,27,-16)):
   plate([(-.19,-.139,0),(.19,-.139,0),(.168,.392,-.078),(-.168,.392,-.078)],12)
   plate([(0,.311,.002),(.09,.179,.027),(0,.042,.034),(-.09,.179,.027)],1)
   rivet((0,-.047,.06),.119)
  for i in range(4):
   y=.61+.127*i
   rod((-.235,y,.798),(-.099,y+.056,.855),.018,11,N=5)
# Gewölbter, über die Hüfte gebeugter Oberkörper
part='Rumpf'
lathe([(3.93,.884,.507,0,-.047),(4.47,.748,.407,0,-.092),(4.86,.664,.39,0,-.074),(5.38,.739,.465,-.023,.025),(5.96,1.004,.589,-.03,.166),(6.38,1.217,.604,0,.253),(6.59,1.076,.553,0,.304),(6.836,.567,.432,.015,.39)],0,20,square=.74)
rod((0,6.36,.308),(0,7.513,.94),.446,6,.319,N=14)
for s in (-1,1):
 # Revers und hoher Kragen
 plate([(0,5.017,.534),(s*.67,6.503,.927),(0,6.646,1.024)],4,.1)
 plate([(0,5.712,.855),(.412*s,6.566,1.009),(0,6.692,1.104)],12,.096)
 plate([(.032*s,5.107,.566),(s*.642,6.759,1.012),(s*1.002,6.341,.854)],5,.101)
 chain([(.032*s,5.107,.583),(s*1.002,6.341,.879),(s*.642,6.759,1.041)],.022,8)
 plate([(s*.291,6.258,1.031),(s*.997,6.586,.751),(s*.625,6.774,1.023)],4)
 plate([(s*.323,6.493,.313),(s*.935,6.513,.081),(s*1.142,7.153,-.089),(s*.465,6.971,.027)],1,.123)
 rod((s*1.142,7.153,-.089),(s*.465,6.971,.027),.026,8)
 for j in range(3):
  x=(.629-.122*j)*s; y=5.619-.314*j;z=[.568,.484,.425][j]
  rivet((x,y,z),.118,9);rivet((x,y,z+.038),.087,8)
  rivet((x,y,z+.092),.036,10)
  chain([(x,y,z+.017),(.302*s,y-.063,z+.058),(0,y-.096,z+.072)],.018,11)
 # schwarze Halsschleife
 plate([(s*.031,6.38,1.104),(s*.397,6.561,1.053),(s*.446,6.243,1.07)],6,.104)
 plate([(s*.058,6.35,1.109),(s*.125,5.824,.954),(s*.237,6.01,1.005)],1,.029)
rivet((0,6.378,1.15),.162,8);rivet((0,6.375,1.227),.115,1)
# Schwalbenschwänze mit tiefen, unterschiedlich langen Rissen
for s in [-1,1]:
 for i in range(6):
  a=.139+i*.185
  h=random.uniform(.14,.78)
  def q(t,y,z,x=0):return (s*(t*(.685+.088*(4.4-y))+.226*(4.37-y)+x),y,z+.365*(t-.4))
  p0=q(a-.136,4.47,-.477);p1=q(a+.121,4.47,-.456)
  p2=q(a+.134,2.37,-.889)
  tip=q(a+.166,.65+h+.325*i,-1.106,.013)
  p3=q(a-.148,2.321,-.896)
  plate([p0,p1,p2,tip,p3],1 if i%3 else 0,.058)
  if i==5:chain([p1,p2,tip],.019,9)
# Hüftgurt
lathe([(4.264,.906,.559),(4.647,.84,.536)],6,20,square=.61)
for y in [4.289,4.614]:
 lathe([(y-.023,.921,.564),(y+.023,.921,.564)],9,20,square=.63)
with at((0,4.473,.587),R(0,0,-4)):
 plate([(-.277,-.208,0),(.277,-.208,0),(.277,.211,0),(-.277,.211,0)],8,.076)
 plate([(-.231,-.16,.008),(.231,-.16,.008),(.231,.161,.008),(-.231,.161,.008)],6)
 for x in [-.085,.085]:rod((x,-.112,.033),(x,.112,.033),.029,8)
 rod((-.085,0,.033),(.085,0,.033),.026,8)
# Gesichter am Gürtel, angeordnet wie gestohlene Spieleridentitäten
part='Trophaeen'
for j,(x,y,z,r,ang,m) in enumerate([(-1.003,3.89,.313,-49,-12,27),(-.566,3.977,.773,-18,14,23),(.023,3.659,.868,7,-8,13),(.59,3.91,.75,16,-19,20),(1.008,4.027,.304,56,21,27)]):
 chain([(x*.774,4.551,.531),(x*.99,4.241,z),(x,y+.253,z)],.024,9)
 rivet((x*.774,4.551,.547),.051)
 with at((x,y,z),R(-9,r,ang)):
  lathe([(-.358,.088,.061,0,.041),(-.281,.183,.101),(-.083,.267,.146),(.144,.286,.147),(.286,.202,.106),(.348,.069,.05)],m,11)
  for s in (-1,1):
   oval((s*.12,.062,.136),(.094,.069,.017),24,R(0,23*s,s*(17-j*7)),8,4)
   if j in [1,3]:plate([(s*.148,-.024,.141),(s*.081,-.027,.151),(s*.135,-.162,.129)],21)
  if j%2==0:oval((0,-.158,.134),(.05,.107,.025),24,N=8,H=4)
  else:chain([(-.151,-.131,.115),(0,-.226 if j==1 else -.096,.153),(.151,-.131,.115)],.015,24)
  rod((0,.035,.146),(0,-.062,.194),.021,27,.043,5)
# Lange Arme, nach außen gebrochene Haltung, ein vorgestreckter Greifarm
for s in [-1,1]:
 part='Griff' if s<0 else 'Klaue'
 shoulder=V(s*1.206,6.4,.229)
 elbow=V(-2.057,4.647,.926) if s<0 else V(1.927,4.38,-.193)
 wrist=V(-1.831,5.165,3.011) if s<0 else V(2.04,2.123,.902)
 upper=unit(elbow-shoulder);lower=unit(wrist-elbow)
 with at(shoulder,axis(shoulder,elbow)):
  L=np.linalg.norm(elbow-shoulder)
  lathe([(-.102,.332,.384),(.295,.383,.4),(.53,.301,.325),(L-.459,.234,.248),(L-.31,.305,.314),(L-.091,.227,.266)],0,12,square=.73)
  for j in [0,1]:
   lathe([(.43+.153*j,.339,.372),(.474+.153*j,.344,.372)],9,12,square=.73)
  for j in range(7):
   a=j*pi*2/7
   rod((.23*sin(a),L-.33,.249*cos(a)),(.267*sin(a+.1),L+random.random()*.33,.27*cos(a+.1)),.083,1,.009,N=5)
 oval(elbow,(.229,.243,.238),6,N=9,H=5)
 with at(shoulder,R(0,0,-s*14)):
  lathe([(.047,.539,.539),(.251,.569,.594),(.342,.404,.481),(.364,.116,.19)],4,14)
  lathe([(.08,.565,.595),(.153,.583,.611)],8,14, caps=False)
  for i in range(13):
   a=i*pi*2/13
   h=random.uniform(.163,.407)
   rod((.52*sin(a),.079,.566*cos(a)),(.563*sin(a),-h,.572*cos(a)),.048,8 if i%2 else 9,.021,5)
  for i in (0,1):
   knots=[(.231*s,.023,.567),(.042*s,-.289-.14*i,.645),(-.24*s,-.434-.141*i,.643),(-.578*s,-.419-.141*i,.637),(-.787*s,-.12,.724)]
   chain(knots,.025,8)
 with at(elbow,axis(elbow,wrist)):
  L=np.linalg.norm(wrist-elbow)
  lathe([(0,.179,.198),(.33,.231,.231),(L-.62,.154,.171),(L-.204,.198,.208),(L,.196,.214)],1,10,square=.76)
  for i in [0,1,2]:
   y=.34+i*.373
   lathe([(y,.242-i*.017,.247-i*.017),(y+.081,.242-i*.017,.247-i*.017)],6,10)
  lathe([(L-.571,.243,.264),(L-.153,.314,.326),(L-.108,.304,.321)],4,12)
  for y,w in [(L-.559,.263),(L-.213,.319),(L-.135,.323)]:
   lathe([(y,w,w+.023),(y+.042,w,w+.023)],8,12,caps=False)
  for i in range(9):
   a=i*pi*2/9
   rod((.209*sin(a),L-.131,.217*cos(a)),(.27*sin(a),L+random.uniform(.031,.197),.274*cos(a)),.092,12,.016,5)
 # Segmentierte, hakenförmige Finger
 handrot=R(-96,11,-14) if s==-1 else R(-22,-21,-7)
 with at(wrist,handrot):
  lathe([(-.783,.309,.157),(-.582,.368,.18),(-.222,.227,.156),(.042,.16,.146)],6,10,square=.69)
  for j in range(4):
   x=(j-1.5)*.172*s
   a=V(x,-.667,.027)
   b=V(x*1.723,-1.221+abs(j-1)*.073,.01+abs(j-1)*.019)
   c=V(x*2.036,-1.598+abs(j-1)*.136,.248)
   tip=V(x*1.75-.067*s,-1.685+abs(j-1)*.18,.692)
   rod(a,b,.104,5,.065);rod(b,c,.071,6,.053);rod(c,tip,.061,26,.004,6)
   oval(b,(.093,.089,.086),9 if j==1 else 4,N=7,H=4)
   rod((x*.51,-.216,.131),(x,-.626,.143),.021,27,.011,N=5)
  rod((-.181*s,-.34,.026),(-.501*s,-.619,.145),.123,6,.09)
  rod((-.501*s,-.619,.145),(-.581*s,-.936,.299),.094,4,.061)
  rod((-.581*s,-.936,.299),(-.407*s,-1.125,.515),.069,26,.004)
 # Knie und hohe Stiefel
 part='Schritt' if s<0 else 'Stand'
 hip=V(s*.451,4.202,-.041)
 knee=V(s*.646,2.238,.311-.381*s)
 boot=V(s*.842,.466,-s*.557-.206)
 rod(hip,knee,(.374,.407),4,(.234,.276),10,.74)
 rod(hip+[s*.341,0,.083],knee+[s*.216,0,.094],.031,0,.021)
 oval(knee,(.263,.27,.282),5,N=9,H=5)
 with at(boot,axis(boot,knee)):
  L=np.linalg.norm(knee-boot)
  lathe([(-.16,.259,.273),(.233,.207,.213),(1.27,.269,.283),(L,.237,.247)],6,11,square=.69)
  for y,w,m in [(.23,.251,14),(L-.278,.304,5),(L-.21,.326,9)]:
   lathe([(y,w,w+.014),(y+.104,w+.013,w+.024)],m,11,square=.71)
  for i in range(5):rivet((.127*s,.493+.206*i,.184+.013*i),.045,11)
 with at(boot,R(0,s*14,0)):
  lathe([(-.466,.316,.781,0,.336),(-.31,.327,.801,0,.336),(-.169,.301,.756,0,.326),(.013,.263,.413,0,.098),(.148,.24,.289)],6,14,square=.7)
  lathe([(-.457,.336,.792,0,.333),(-.374,.331,.803,0,.333)],4,14,square=.7)
  rod((0,-.251,.79),(0,-.17,1.293),(.253,.124),5,(.051,.04),9)
