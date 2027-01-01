// CPU-Vorschau. Kamera, Strichlisten und Posen kommen aus film.lua / haltung.py.
// Alle Koordinaten hier in Blender-Achsen, Ursprung unter der Tafel.
#include <bits/stdc++.h>
using namespace std;
struct V {
    float x,y,z;
    V operator+(V b)const{return {x+b.x,y+b.y,z+b.z};}
    V operator-(V b)const{return {x-b.x,y-b.y,z-b.z};}
    V operator*(float a)const{return {x*a,y*a,z*a};}
    V operator*(V b)const{return {x*b.x,y*b.y,z*b.z};}
};
float dot(V a,V b){return a.x*b.x+a.y*b.y+a.z*b.z;}
V cross(V a,V b){return {a.y*b.z-b.y*a.z,a.z*b.x-b.z*a.x,a.x*b.y-b.x*a.y};}
V norm(V a){return a*(1/sqrtf(max(dot(a,a),1e-10f)));}
float sat(float a){return min(1.f,max(a,0.f));}
float hash2(int x,int y){
    unsigned v=unsigned(x)*0x9e3779b9u+unsigned(y)*0x3671d28bu;
    v=(v^(v>>16))*0x7feb352d;v=(v^(v>>15))*0x846ca68b;
    return ((v^(v>>16))&65535)*(1.f/65535)-.5f;
}
float noise(float x,float y){
    int a=floorf(x),b=floorf(y);x-=a;y-=b;
    x*=x*(3-2*x);y*=y*(3-2*y);
    return (1-y)*((1-x)*hash2(a,b)+x*hash2(a+1,b))+y*((1-x)*hash2(a,b+1)+x*hash2(a+1,b+1));
}
struct Mat{
    float m[16];
    V apply(V a,float w=1)const{
        return {a.x*m[0]+a.y*m[1]+a.z*m[2]+w*m[3],a.x*m[4]+a.y*m[5]+a.z*m[6]+w*m[7],a.x*m[8]+a.y*m[9]+a.z*m[10]+w*m[11]};
    }
};
struct Vert{V pos,n;float a,b,w,pad;};
struct Tri{int a,b,c;};
struct Mesh{int skin,mode;V col;vector<Vert> v;vector<Tri> tris;};
struct Strich{float x,y,u,v,w,alpha;};
struct Frame{
    int n;float t;V eye,target;float fov,room,light,alpha,mouth,turn,wipe;
    vector<Strich> board,smile;vector<Mat> bones;
};
vector<Mesh> meshes;
vector<Frame> movie;
int W=1280,H=720;
template<class T>void readvec(ifstream &f,vector<T>&v,int n){
    v.resize(n);f.read((char*)v.data(),n*sizeof(T));assert(f);
}
void load(){
    ifstream f("netz.bin",ios::binary);
    int a[7];
    while(f.read((char*)a,sizeof a)){
        Mesh q{a[2],a[3],{float(a[4]),float(a[5]),float(a[6])}};
        readvec(f,q.v,a[0]);readvec(f,q.tris,a[1]);meshes.push_back(move(q));
    }
    ifstream pose("pose.bin",ios::binary);int nb=0;pose.read((char*)&nb,4);assert(nb>0 && nb<100);
    ifstream in("lang.dat");in.imbue(locale::classic());
    Frame r;int m,n;
    while(in>>r.n>>r.t){
        for(V* v:{&r.eye,&r.target}){
            float x,y,z;in>>x>>y>>z;*v={x+48,-z,y};
        }
        in>>r.fov>>r.room>>r.light>>r.alpha>>r.mouth>>r.turn>>r.wipe>>m>>n;
        r.board.resize(m);r.smile.resize(n);
        for(auto l:{&r.board,&r.smile})for(auto &s:*l)in>>s.x>>s.y>>s.u>>s.v>>s.w>>s.alpha;
        if(r.n==6||r.n==7||r.n==8||r.n==10)readvec(pose,r.bones,nb);
        movie.push_back(r);
    }
    assert(movie.size()==1152);
}
struct Projected{V screen,normal,pos;};
struct Render {
    const Frame &r;
    V right,up,fwd;
    float focal;
    vector<float> depth;
    vector<V> color;
    Render(const Frame&frame):r(frame),depth(W*H,0),color(W*H,V{13,19,22}){
        fwd=norm(r.target-r.eye);right=norm(cross(fwd,{0,0,1}));up=cross(right,fwd);
        focal=.5f*H/tanf(r.fov*M_PI/360);
    }
    V project(V p){
        V d=p-r.eye;
        float z=dot(d,fwd);
        if(z<.04f)return {0,0,-1};
        return {W*.5f+focal*dot(d,right)/z,H*.5f-focal*dot(d,up)/z,1/z};
    }
    V shade(const Mesh &m,V p,V n,V uv){
        n=norm(n);
        V cool={.45,.77,1.12},warm={1.18,.77,.44};
        V l={-8,-6,10},h={3,-4,9};
        float a=max(0.f,dot(n,norm(l-p))),b=max(0.f,dot(n,norm(h-p)));
        float f=1/(1+.033f*dot(p-h,p-h));
        float tex=noise(uv.x*3,uv.z*3+uv.y)+.44f*noise(uv.x*15,uv.z*16);
        float base=.98+.24*tex;
        V col=m.col;
        if(m.mode==6||m.mode==5){
            base+=.3f*noise(uv.x*2,uv.z*50+uv.y*19+tex*2);
            base+=.22f*noise(uv.x*3,uv.z*15+uv.y*6);
        }
        if(m.mode==3){
            float check=sinf(uv.x*131+uv.y*35)+sinf(uv.z*131);
            base+=.35f*(check>1.3f)-.32f*(check<-.6f)+.09f*sinf(uv.z*460);
        }
        if(m.mode==1||m.mode==2){
            base+=.26f*noise(uv.x*1.9,uv.z*13)+.15f*noise(uv.x*37,uv.z*54);
            if(m.mode==2)base+=.3f*noise(uv.x*22,uv.z*12);
        }
        float ao=.48f+.52f*sat((p.z-.25f)/3);
        if(!m.skin && p.y> -1.7f){
            float dx=p.x-(r.n==10?2.75f:-1.46f),dy=p.z-5;
            ao*=1-.53f*expf(-dx*dx*.55f-dy*dy*.21f);
        }
        V illum=V{.19,.225,.27}+cool*(a*(.71f-.027f*p.x))+warm*(b*f*1.26f);
        if(m.skin)illum=illum+V{.23,.2,.19};
        V spec={0,0,0};
        if(m.mode==4||m.skin){
            V view=norm(r.eye-p);
            float shine=powf(sat(dot(n,norm(view+norm(h-p)))),26);
            spec=warm*(shine*(m.mode==4?135:19)) +cool*(powf(1-abs(dot(n,view)),3)*(m.mode==2?8:21));
        }
        V result=(col*illum*(ao*base)+spec)*r.light;
        if(r.n==6 && m.mode==1){
            float k=sat((r.t-26)*1.3f);
            result=result*k+V{21,24,26}*((1-k)*base);
        }
        return result;
    }
    void mesh(const Mesh &m){
        if(m.mode==5 && (r.n==10||r.n==8))return;
        vector<Projected> v(m.v.size());
        for(int i=0;i<(int)v.size();++i){
            auto &a=m.v[i];V p=a.pos,n=a.n;
            if(m.skin){
                auto &u=r.bones[int(a.a)],&w=r.bones[int(a.b)];
                p=u.apply(p)*a.w+w.apply(p)*(1-a.w);
                n=u.apply(n,0)*a.w+w.apply(n,0)*(1-a.w);
            }
            v[i]={project(p),n,p};
        }
        for(auto ix:m.tris){
            auto &A=v[ix.a],&B=v[ix.b],&C=v[ix.c];
            auto a=A.screen,b=B.screen,c=C.screen;
            if(min({a.z,b.z,c.z})<0)continue;
            int x0=max(0,int(min({a.x,b.x,c.x}))),x1=min(W-1,int(max({a.x,b.x,c.x})));
            int y0=max(0,int(min({a.y,b.y,c.y}))),y1=min(H-1,int(max({a.y,b.y,c.y})));
            if(x0>x1||y0>y1)continue;
            float det=(b.x-a.x)*(c.y-a.y)-(c.x-a.x)*(b.y-a.y);
            if(abs(det)<1e-6)continue;
            float inv=1/det;
            for(int y=y0;y<=y1;++y)for(int x=x0;x<=x1;++x){
                int j=y*W+x;
                float dx=x+.5f-a.x,dy=y+.5f-a.y;
                float u=(dx*(c.y-a.y)-dy*(c.x-a.x))*inv;
                float w=((b.x-a.x)*dy-(b.y-a.y)*dx)*inv;
                float k=1-u-w;
                if(min({u,w,k})<-.00001f)continue;
                float d=k*a.z+u*b.z+w*c.z;
                if(d<=depth[j])continue;
                depth[j]=d;
                u*=b.z/d;w*=c.z/d;k=1-u-w;
                V p=A.pos*k+B.pos*u+C.pos*w;
                V uv=m.v[ix.a].pos*k+m.v[ix.b].pos*u+m.v[ix.c].pos*w;
                color[j]=shade(m,p,A.normal*k+B.normal*u+C.normal*w,uv);
            }
        }
    }
    V board(float x,float y,bool mouth){
        if(mouth){
            float h=.34f+(.5f-y/900)*.676f;
            return r.bones.back().apply({(x/1600-.5f)*.427f,-.308f-.06f*h,2.87f+h*.9982f});
        }
        return {(x/1600-.5f)*(4.93f*16/9),-.908f,6.2f+(.5f-y/900)*4.93f};
    }
    void ink(const vector<Strich>& lines,bool mouth){
        int i=0;
        for(auto s:lines){
            ++i;
            V a=project(board(s.x,s.y,mouth)),b=project(board(s.u,s.v,mouth));
            if(min(a.z,b.z)<0)continue;
            float width=abs(s.w)*.5f*focal*a.z*(mouth?.676f:4.93f)/900;
            width=max(.68f,width);
            float pad=width*2+2;
            V dir=b-a;
            float l=max(.001f,dir.x*dir.x+dir.y*dir.y);
            for(int y=max(0,int(min(a.y,b.y)-pad));y<=min(H-1,int(max(a.y,b.y)+pad));y++)
            for(int x=max(0,int(min(a.x,b.x)-pad));x<=min(W-1,int(max(a.x,b.x)+pad));x++){
                float u=x+.5f-a.x,v=y+.5f-a.y;
                float t=sat((u*dir.x+v*dir.y)/l);
                float z=a.z+t*dir.z;
                int j=y*W+x;
                float strength=s.alpha;
                if(depth[j]>z+.00008f)strength*=1-r.room;
                if(strength<=0)continue;
                float off=noise(t*sqrtf(l)*.23f,i)*.69f;
                float d=hypotf(u-t*dir.x+off,v-t*dir.y+off);
                float grain=hash2(x,y);
                float q=sat(width+.65f+grain*1.2f-d);
                float glow=sat(1-d/pad);
                V pigment=s.w<0?V{255,191,47}:V{241,239,230};
                V chalk=pigment*strength*((.93f+grain*.41f)*q+.18f*glow);
                V old=color[j];
                color[j]={max(old.x,chalk.x),max(old.y,chalk.y),max(old.z,chalk.z)};
            }
        }
    }
    vector<unsigned char> finish(){
        if(r.room>0)for(auto &m:meshes)mesh(m);
        if(r.room<1){
            for(int y=0;y<H;y++)for(int x=0;x<W;x++){
                float q=25+noise(x*.004,y*.006)*12+noise(x*.014,y*.12)*6+noise(x*.18,y*.28)*4;
                int j=y*W+x;color[j]=color[j]*r.room+V{.87,.97,1}*(q*(1-r.room));
                
            }
        }
        ink(r.board,false);ink(r.smile,true);
        vector<unsigned char> result(W*H*3);
        for(int y=0;y<H;y++)for(int x=0;x<W;x++){
            if(y<H*.045f||y>=H*.87f)continue;
            int j=y*W+x;
            float a=2.f*x/W-1,b=2.f*y/H-1,d=a*a+b*b;
            float grain=hash2(x,y)*10+hash2(x+int(r.t*8),y)*3;
            V c=color[j];
            float vig=1-.27f*d;
            vig*=1+.12f*r.room;
            if(r.n==1 && r.t>=2.5){
                float dx=a+.18f,dy=b-.22f;
                c=c+V{83,47,4}*expf(-81*dx*dx-34*dy*dy);
            }
            auto channel=[&](float x){return (unsigned char)clamp((x*(vig+(1-vig)*sat(x/255)) +grain)*r.alpha,0.f,255.f);};
            result[j*3]=channel(c.x); result[j*3+1]=channel(c.y);result[j*3+2]=channel(c.z);
        }
        return result;
    }
};
int main(int argc,char**argv){
    load();
    if(argc>1){W=atoi(argv[1]);H=W*9/16;}
    vector<int> ids;
    for(int i=2;i<argc;++i)ids.push_back(atoi(argv[i]));
    if(ids.empty())for(int i=0;i<1152;i++)ids.push_back(i);
    if(getenv("KURZ")){
        ids.clear();
        for(int i=0;i<48;i++)ids.push_back(936+(i*5)/2);
        for(int i=1056;i<1152;i++)ids.push_back(i);
    }
    #pragma omp parallel for ordered schedule(dynamic,1)
    for(int i=0;i<int(ids.size());i++){
        int id=ids[i];
        auto frame=Render(movie.at(id)).finish();
        #pragma omp ordered
        {
            if(argc>2){
                ofstream o("probe"+to_string(id)+".ppm",ios::binary);
                o<<"P6\n"<<W<<" "<<H<<"\n255\n";
                o.write((char*)frame.data(),frame.size());
            }else{
                fwrite(frame.data(),1,frame.size(),stdout);
                if(id%48==0)cerr<<id/24<<"s\n";
            }
        }
    }
}
