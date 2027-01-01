"""Liest die sichtbaren Teile der Kirmes-Kopie (binäres Roblox-Format)."""
import struct,ctypes as ct
import numpy as np
def lesen(datei):
    f=open(datei,'rb')
    f.seek(32)
    klassen={}
    obj={}
    while True:
        name,c,n,_=struct.unpack('<4sIII',f.read(16))
        if name==b'END\0':break
        d=f.read(c or n)
        if c:
            buf=ct.create_string_buffer(n)
            if d.startswith(b'\x28\xb5\x2f\xfd'):
                assert ct.CDLL('libzstd.so.1').ZSTD_decompress(buf,n,d,c)==n
            else:assert ct.CDLL('liblz4.so.1').LZ4_decompress_safe(d,buf,c,n)==n
            d=buf.raw
        def take(k):
            nonlocal d
            a,d=d[:k],d[k:]
            return a
        def u():return int.from_bytes(take(4),'little')
        def s():return take(u()).decode()
        def vals(k,art='int'):
            a=np.frombuffer(take(k*4),'u1').reshape(4,k).T.copy().view('>u4').astype('uint32').flatten()
            if art=='float':return ((a>>1)|(a<<31)).view('float32')
            if art=='enum':return a
            return np.cumsum((a>>1).astype(int)^-(a&1).astype(int))
        if name==b'INST':
            id,typ,_,k=u(),s(),take(1),u()
            klassen[id]=vals(k)
            for i in klassen[id]:obj[i]={'class':typ}
        if name==b'PROP':
            ids,key,typ=klassen[u()],s(),take(1)[0]
            k=len(ids)
            if key=='Name':v=[s() for _ in ids]
            elif typ==16:
                rot=[]
                for i in ids:
                    j=take(1)[0]-1
                    if j<0:R=np.frombuffer(take(36),'<f4').reshape(3,3)
                    else:
                        ax=np.vstack((np.eye(3),-np.eye(3)))
                        a,b=ax[j//6],ax[j%6]
                        R=np.stack((a,b,np.cross(a,b)),1)
                    rot.append(R)
                v=list(zip(rot,np.stack([vals(k,'float') for _ in range(3)],1)))
            elif typ==14:v=np.stack([vals(k,'float') for _ in range(3)],1)
            elif typ==26:v=np.frombuffer(take(3*k),'u1').reshape(3,k).T
            elif typ==18:v=vals(k,'enum')
            elif typ==4:v=vals(k,'float')
            else:continue
            for i,x in zip(ids,v):obj[i][key]=x
        if name==b'PRNT':
            take(1)
            k=u()
            for i,j in zip(vals(k),vals(k)):obj[i]['parent']=j
    for o in obj.values():
        if 'CFrame' in o and 'size' in o:
            p=o
            path=[]
            while p:
                path.append(p['Name'])
                p=obj.get(p['parent'])
            yield '/'.join(reversed(path)),o
