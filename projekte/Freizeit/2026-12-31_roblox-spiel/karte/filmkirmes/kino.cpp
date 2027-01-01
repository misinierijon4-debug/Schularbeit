// Nur für die MP4-Vorschau. OpenGL-Kompatibilitätsprofil auf Mesa ohne Fenster.
#include <bits/stdc++.h>
using namespace std;
using P=void*;
using U=unsigned;
extern "C" {
P eglGetDisplay(P);int eglInitialize(P,int*,int*);int eglBindAPI(int);int eglChooseConfig(P,const int*,P*,int,int*);
P eglCreatePbufferSurface(P,P,const int*);P eglCreateContext(P,P,P,const int*);int eglMakeCurrent(P,P,P,P);
void glEnable(int);void glClear(int);void glClearColor(float,float,float,float);void glMatrixMode(int);void glLoadIdentity();
void glPushMatrix();void glPopMatrix();void glTranslatef(float,float,float);void glRotatef(float,float,float,float);
void glMultMatrixf(const float*);void glScalef(float,float,float);void glFrustum(double,double,double,double,double,double);
void glReadPixels(int,int,int,int,int,int,P);void glColor4f(float,float,float,float);
void glGenBuffers(int,U*);void glBindBuffer(int,U);void glBufferData(int,long,const void*,int);
void glEnableClientState(int);void glVertexPointer(int,int,int,P);void glColorPointer(int,int,int,P);void glNormalPointer(int,int,P);
void glDrawElements(int,int,int,P);void glTexParameteri(int,int,int);void glTexImage2D(int,int,int,int,int,int,int,int,P);
void glGenTextures(int,U*);void glBindTexture(int,U);U glCreateProgram();U glCreateShader(int);
void glShaderSource(U,int,const char**,int*);void glCompileShader(U);void glAttachShader(U,U);void glLinkProgram(U);
void glUseProgram(U);void glGetShaderInfoLog(U,int,int*,char*);int glGetUniformLocation(U,const char*);
void glUniform4f(int,float,float,float,float);void glActiveTexture(int);void glUniform1i(int,int);
P luaL_newstate();void luaL_openlibs(P);int luaL_loadstring(P,const char*);int lua_pcallk(P,int,int,int,long,P);
void lua_pushcclosure(P,int(*)(P),int);void lua_setglobal(P,const char*);const char* lua_tolstring(P,int,size_t*);
double lua_tonumberx(P,int,int*);
}
int W,H,N,loc,col,params;float T,fade,eye,light,sat,bulb;
U program;
struct Vertex{float x,y,z,a,b,c,r=1,g=1,b2=1;};
struct Mesh{
    U buf[2];int count;
    void init(vector<Vertex> v,vector<int> f){
        count=f.size();glGenBuffers(2,buf);
        glBindBuffer(34962,buf[0]);glBufferData(34962,v.size()*36,v.data(),35044);
        glBindBuffer(34963,buf[1]);glBufferData(34963,count*4,f.data(),35044);
    }
    void draw(){
        glBindBuffer(34962,buf[0]);glBindBuffer(34963,buf[1]);
        glVertexPointer(3,5126,36,0);glNormalPointer(5126,36,(P)12);glColorPointer(3,5126,36,(P)24);
        glDrawElements(4,count,5125,0);
    }
};
map<string,Mesh> meshes;
void primitives(){
    for(string k:{"Block","Kugel","Walze"}){
        vector<Vertex> v;vector<int> f;
        if(k=="Block"){
            for(int j=0;j<3;j++)for(int s:{-1,1}){
                int n=v.size();
                for(int i=0;i<4;i++){
                    Vertex q{};float a[3]={},b[3]={};
                    a[j]=.5*s;a[(j+1)%3]=(i&1)-.5;a[(j+2)%3]=(i>>1)-.5;b[j]=s;
                    v.push_back({a[0],a[1],a[2],b[0],b[1],b[2]});
                }
                f.insert(f.end(),{n,n+1,n+2,n+1,n+2,n+3});
            }
        }else{
            int rings=k=="Kugel"?10:5,seg=k=="Kugel"?16:32;
            for(int i=0;i<=rings;i++)for(int j=0;j<=seg;j++){
                float a=M_PI*(float(i)/rings-.5),b=2*M_PI*j/seg;
                float x=cos(a)*cos(b),y=sin(a),z=cos(a)*sin(b);
                if(k=="Kugel")v.push_back({x/2,y/2,z/2,x,y,z});
                else{
                    float r=i==0||i==5?0:.5,side=(i==2||i==3)?1:0,h=i<3?-1:1;
                    v.push_back({r*cos(b),h/2,r*sin(b),side*cos(b),h*(1-side),side*sin(b)});
                }
                int m=i*(seg+1)+j;
                if(i*j)f.insert(f.end(),{m,m-1,m-seg-1,m-1,m-seg-2,m-seg-1});
            }
        }
        meshes[k].init(v,f);
    }
}
void render(string name,int color,int kind=0){
    glUniform4f(col,(color>>16)/255.f,(color>>8&255)/255.f,(color&255)/255.f,kind);
    if(!meshes.count(name)){
        ifstream in(name+".mesh",ios::binary);if(!in)throw runtime_error(name);
        int n,m;in.read((char*)&n,4);in.read((char*)&m,4);vector<Vertex> v(n);vector<int> f(m);
        in.read((char*)v.data(),36*n);in.read((char*)f.data(),4*m);
        meshes[name].init(v,f);
    }
    meshes.at(name).draw();
}
void shader(int type,const char* code){
    U id=glCreateShader(type);glShaderSource(id,1,&code,nullptr);glCompileShader(id);
    char log[4096]={};glGetShaderInfoLog(id,4096,nullptr,log);
    if(*log)cerr<<log;glAttachShader(program,id);
}
void setup(){
    setenv("EGL_PLATFORM","surfaceless",1);
    P d=eglGetDisplay(nullptr),cfg;int n=0;
    if(!eglInitialize(d,nullptr,nullptr)||!eglBindAPI(0x30a2))throw runtime_error("EGL");
    int options[]={0x3033,1,0x3040,8,0x3025,24,0x3024,8,0x3023,8,0x3022,8,0x3038};
    eglChooseConfig(d,options,&cfg,1,&n);if(!n)throw runtime_error("EGL config");
    int size[]={0x3057,W,0x3056,H,0x3038};P surf=eglCreatePbufferSurface(d,cfg,size);
    if(!eglMakeCurrent(d,surf,surf,eglCreateContext(d,cfg,nullptr,nullptr)))throw runtime_error("GL");
    program=glCreateProgram();
    shader(35633,R"(#version 120
    varying vec3 normal,pos,c,local;
    void main(){
        local=gl_Vertex.xyz;pos=(gl_ModelViewMatrix*gl_Vertex).xyz;
        normal=normalize(gl_NormalMatrix*gl_Normal);c=gl_Color.rgb;
        gl_Position=gl_ModelViewProjectionMatrix*gl_Vertex;
    })");
    shader(35632,R"(#version 120
    uniform vec4 tint,film,param;
    uniform sampler2D atlas,paper,face;
    varying vec3 normal,pos,c,local;
    void main(){
        float shot=film.x,t=film.y,k=tint.w;
        vec3 N=normalize(normal),V=normalize(-pos);
        vec3 L=normalize(vec3(-.56,.74,.43));
        vec3 base=tint.rgb;
        if(k==5.) base=texture2D(atlas,c.xy).rgb;
        if(k==6.) base=c;
        if(k==9.) base=texture2D(face,c.xy).rgb;
        if(k==7.) base=texture2D(paper,vec2(.5+local.x,.5-local.y)).rgb*.79;
        vec2 uv=gl_FragCoord.xy/param.xy-.5;uv.x*=1.77778;
        float gleam=pow(max(0.,dot(N,normalize(V+L))),25.);
        float rim=pow(1.-abs(dot(N,V)),2.);
        vec3 lit=base*(.36+.93*max(0.,dot(L,N)))+vec3(1.,.64,.3)*(.31*gleam+.17*rim);
        if(k==6.||k==5.)lit+=base*.21;
        if(k==8.)lit=base*(.42+abs(N.z)*.68)+vec3(.22,.075,.02)*gleam;
        if(k==1.)lit=vec3(1.,.88,.57);
        if(k==2.)lit=vec3(.008,.003,.006);
        if(k==3.)lit=vec3(1.,.22,.09);
        if(k==4.){
            vec2 v=pos.xz;
            float g=.5+.5*sin(53.*v.x+4.*sin(19.*v.y)+sin(47.*v.x));
            lit=base*(.63+g*.24)+vec3(1.,.51,.19)*exp(-abs(pos.x)*.55)*(.3+g*.25);
            if(shot==7.)lit=vec3(.13,.145,.16)*(.85+g*.13)+vec3(.38,.4,.4)*exp(-abs(pos.x)*2.)*(g*.48+.21);
        }
        if(shot==1.&&k!=1.){
            float circle=1.-smoothstep(.337,.389,length(uv-vec2(.028*sin(t*1.9),0.)));
            lit=lit*(.45+circle*1.14)+circle*vec3(.17,.086,.043);
        }
        if(shot==2.)lit+=vec3(.014,.054,.085)*smoothstep(38.,95.,-pos.z);
        if(shot==3.||shot==4.){
            float focus=1.-smoothstep(.13,.45,abs(uv.x+(shot==4.?.48:0.)));
            if(k!=1.)lit*=.59+.66*focus;
            if(shot==3.)lit+=vec3(1.,.68,.24)*focus*.1*max(0.,uv.y+.6);
        }
        if(shot==5.&&k==6.)lit*=.75+.07*sin(t*3.);
        if(shot==7.&&k!=7.)lit=mix(lit,vec3(.39,.41,.45),smoothstep(3.,10.,-pos.z));
        if(shot>=8.&&shot<=9.&&k==8.){
            float h=1.-smoothstep(.58,.76,length(uv+vec2(.04,.05)));
            lit=vec3(1.,.33,.22)*(.42+.69*h)*(.74+.26*N.z)+h*vec3(.1,.12,.09);
        }
        if(shot==10.&&k!=3.){
            vec3 glow=vec3(1.,.085,.02)*param.z;
            lit=lit*vec3(.77,.24,.22)+glow*(.21+.93*exp(-4.*length(uv-vec2(-.064,.32))))*(.35+.8*abs(N.z));
        }
        if(shot>=3.&&shot!=7.&&k!=1.&&k!=3.)lit.gb*=vec2(.65+.35*film.w,.51+.49*film.w);
        if(shot>=8.&&shot<=10.&&k!=2.&&k!=3.)lit=vec3(lit.r+.18*lit.g,.32*lit.g,.35*lit.b);
        if(shot>=8.&&shot<=9.&&k==8.)lit.gb*=2.8;
        if(k==3.&&shot==10.)lit=vec3(1.,.82,.65)*param.z;
        if(shot>10.){
            float focus=1.-smoothstep(.08,.93,length(uv*vec2(1.,.86)));
            float pulse=.5+.5*cos(t*4.98665);
            if(k==8.) lit*=.48+.16*focus;
            if(k==9.||k==5.||k==6.){
                vec3 edge=vec3(.65,.26,.105)*rim;
                lit=base*(.54+.66*max(dot(N,L),0.)+.21*focus)+edge+.13*gleam;
                lit+=vec3(.16,.058,.028)*max(dot(N,normalize(vec3(.88,.12,.15))),0.);
            }
            if(k==4.) lit*=.65+.27*pulse;
            if(k==1.) lit=vec3(1.,.82,.47);
            if(k==3.) lit=vec3(1.,.27,.11);
            if(k!=1.&&k!=3.){
                lit*=mix(vec3(1.,.42,.32),vec3(1.,.96,.96),film.w);
                lit*=.72+.34*focus;
                if(shot==11.)lit+=vec3(.11,.061,.027)*pow(focus,3.);
                if(shot==17.)lit*=.85+.26*focus;
            }
            if(shot==18.||shot==22.||shot==19.){
                lit+=focus*vec3(.11,.068,.053);
                if(k==4.||k==5.||k==0.)lit*=1.26;
                if(shot==19.)lit+=max(0.,-N.x)*vec3(.035,.14,.34)*film.w;
            }
            if(shot==17.&&k==9.)lit+=vec3(.085,.069,.042);
            if(shot==20.) {
                float glass=fract(uv.x-.43*uv.y+.035*sin(t*.8));
                lit=lit*vec3(.92,.91,.91)+vec3(.96,.82,.63)*(.17*exp(-20.*abs(glass-.54))+.09*exp(-80.*abs(glass-.45)));
            }
        }
        gl_FragColor=vec4(lit*film.z,1.);
    })");
    glLinkProgram(program);glUseProgram(program);
    loc=glGetUniformLocation(program,"film");col=glGetUniformLocation(program,"tint");params=glGetUniformLocation(program,"param");
    for(int i=0;i<3;i++){
        int w=i==1?1024:2048,h=i==1?540:2048;vector<char> raw(w*h*3);
        if(!ifstream(i==2?"kopf.rgb":i?"ticket.rgb":"body.rgb",ios::binary).read(raw.data(),raw.size()))throw runtime_error("Textur");
        U tx;glGenTextures(1,&tx);glActiveTexture(33984+i);glBindTexture(3553,tx);
        glTexParameteri(3553,10241,9729);glTexParameteri(3553,10240,9729);
        glTexImage2D(3553,0,6407,w,h,0,6407,5121,raw.data());
        glUniform1i(glGetUniformLocation(program,i==2?"face":i?"paper":"atlas"),i);
    }
    glEnable(2929);glEnableClientState(32884);glEnableClientState(32885);glEnableClientState(32886);primitives();
}
struct Item{string name;int color;float pos[3],size[3],R[16]={};};
vector<Item> park;
float num(P l,int i){return lua_tonumberx(l,i,nullptr);}
int start(P l){
    N=num(l,1);T=num(l,2);fade=num(l,3);eye=num(l,4);light=num(l,5);sat=num(l,6);bulb=num(l,7);
    glUniform4f(loc,N,T,light,sat);glUniform4f(params,W,H,bulb,0);
    if(N==2)glClearColor(.026,.096,.19,1);else if(N==7)glClearColor(.39,.41,.45,1);else glClearColor(.026,.008,.015,1);
    glClear(16640);glMatrixMode(5889);glLoadIdentity();
    double f=.08*tan(num(l,14)*M_PI/360),r=f*W/H;
    glFrustum(-r,r,-f,f,.08,255);glMatrixMode(5888);glLoadIdentity();
    float x=num(l,8),y=num(l,9),z=num(l,10),dx=num(l,11)-x,dy=num(l,12)-y,dz=num(l,13)-z;
    glRotatef(-num(l,15),0,0,1);glRotatef(-atan2(dy,hypot(dx,dz))*180/M_PI,1,0,0);
    glRotatef(atan2(dx,-dz)*180/M_PI,0,1,0);glTranslatef(-x,-y,-z);return 0;
}
void orb(float x,float y,float z,float w,float h,float d,int color){
    glPushMatrix();glTranslatef(x,y,z);glScalef(w,h,d);render("Kugel",color);glPopMatrix();
}
int part(P l){
    string k=lua_tolstring(l,1,nullptr),m=lua_tolstring(l,2,nullptr);
    if(k=="-"){glPopMatrix();return 0;}
    glPushMatrix();glTranslatef(num(l,3),num(l,4),num(l,5));
    for(int i=0;i<3;i++)if(num(l,i+9))glRotatef(num(l,i+9)*180/M_PI,i==0,i==1,i==2);
    if(k=="+")return 0;
    glScalef(num(l,6),num(l,7),num(l,8));
    static map<string,pair<int,int>> colors={
        {"Filz",{0x17111c,0}},{"Haar",{0x251a17,0}},{"Hand",{0x341e19,0}},{"Samt",{0xbd101c,8}},
        {"Licht",{0xffe293,1}},{"Gold",{0xe49b45,0}},{"Schatten",{0x030305,2}},{"Rotlicht",{0xff200d,3}},
        {"Boden",{0x452623,4}},{"Hasan",{0xffffff,5}},{"Holz",{0xd49c65,6}},{"Papier",{0xffffff,7}},
        {"Maske",{0xefffff,9}},{"Blau",{0x295480,0}},{"Kakao",{0x783318,0}},{"Leinwand",{0xff462a,8}},{"Creme",{0xf4cb96,0}},{"Regen",{0x929397,0}}};
    if(k=="Karussell"){
        for(auto &q:park){
            glPushMatrix();glTranslatef(q.pos[0],q.pos[1],q.pos[2]);glMultMatrixf(q.R);
            glScalef(q.size[0],q.size[1],q.size[2]);
            if(q.name=="Rohr")glRotatef(90,0,0,1);
            render(q.name=="Rohr"?"Walze":q.name,q.color,q.name.starts_with("Pferd")?6:0);
            glPopMatrix();
        }
    }else if(k=="Angebot"){
        orb(0,0,0,1,1,1,0xf1d4a0);
        for(int i:{-1,1})orb(i*.159,.091,.47,.095,.151,.09,0x151118);
        for(int i=0;i<=20;i++){
            float a=M_PI*i/20;
            orb(.21*cos(a),-.087-.091*sin(a),.456,.043,.028,.066,0x1a1111);
        }
    }else if(k.starts_with("Gast")){
        if(N==20&&num(l,5)==0&&T<5.43){
            glPushMatrix();glRotatef(180,0,1,0);
            orb(0,4.57,.21,1.07,1.24,1.07,0xf1d4a0);
            for(int i:{-1,1})orb(i*.17,4.72,.72,.093,.16,.074,0x201111);
            for(int i=0;i<=20;i++){
                float a=M_PI*i/20;
                orb(.208*cos(a),4.5-.125*sin(a),.703,.043,.04,.062,0x181012);
            }
        }
        if(N==20&&num(l,5)==0&&T<5.43)glPopMatrix();
        orb(0,4.57,0,1.12,1.27,1,0x271921);
        orb(0,4.86,0,1.18,.92,1.09,0x120f18);
        for(int j=0;j<13;j++)orb(.43*sin(j*.49),4.8,.42*cos(j*.49),.32,.57+.19*sin(j),.28,0x1b1316);
        orb(0,2.64,0,1.83,2.69,1.02,0x21161d);orb(0,3.83,0,1.3,.42,1.13,0xd11c21);
        for(int j:{-1,1}){
            orb(j*.39,.94,0,.76,2.33,.83,0x16131a);orb(j*.91,2.5,0,.51,2.47,.72,0x21161d);
        }
    }else{
        auto [rgb,kind]=colors.at(m);
        render(k=="Karte"?"Block":k,rgb,kind);
    }
    glPopMatrix();return 0;
}
void output(){
    vector<unsigned char> raw(W*H*3),dst(raw.size());
    glReadPixels(0,0,W,H,6407,5121,raw.data());
    // Weiches Leuchten der Glühbirnen und Vignette aus dem aktuellen 3D-Bild.
    int w=W/4,h=H/4;
    vector<float> glow(w*h),tmp(w*h);
    for(int i=0;i<W*H;i++){
        int j=(i/W/4)*w+(i%W)/4;
        if(raw[3*i]>229&&raw[3*i+1]>158)glow[j]+=.0625;
    }
    for(int pass=0;pass<4;pass++)for(int y=0;y<h;y++)for(int x=0;x<w;x++){
        auto &a=pass%2?tmp:glow;auto &b=pass%2?glow:tmp;float v=0;
        for(int i=-3;i<=3;i++)v+=a[pass%2?clamp(y+i,0,h-1)*w+x:y*w+clamp(x+i,0,w-1)];
        b[y*w+x]=v/7;
    }
    for(int y=0;y<H;y++)for(int x=0;x<W;x++){
        float dx=float(x)/W-.5,dy=float(y)/H-.5;
        float fl=fade*max(.1f,1.06f-.92f*(dx*dx+dy*dy)),g=glow[y/4*w+x/4];
        float X=(fabs(dx)-.233f)/.208f,Y=(dy-.06f*X)/.27f;
        float mask=clamp((X*X+Y*Y-1.f)*16.f,0.f,1.f)*eye;
        for(int i=0;i<3;i++){
            float v=raw[(y*W+x)*3+i]+g*(i==0?179:i==1?74:27);
            v+=(i==0?27:6)*mask-v*mask;
            dst[((H-1-y)*W+x)*3+i]=clamp(v*fl,0.f,255.f);
        }
    }
    fwrite(dst.data(),1,dst.size(),stdout);
}
int main(int argc,char** argv){
    if(argc!=6)return 1;
    W=atoi(argv[1]);H=W*9/16;
    setup();ifstream f("platz.dat");Item q;string c;
    while(f>>q.name>>c){
        q.color=stoi(c,nullptr,16);
        for(float &u:q.pos)f>>u;
        for(float &u:q.size)f>>u;
        for(int j=0;j<3;j++)for(int i=0;i<3;i++)f>>q.R[i*4+j];
        q.R[15]=1;park.push_back(q);
    }
    P l=luaL_newstate();luaL_openlibs(l);
    lua_pushcclosure(l,start,0);lua_setglobal(l,"start");
    lua_pushcclosure(l,part,0);lua_setglobal(l,"teil");
    auto run=[&](string s){
        if(luaL_loadstring(l,s.c_str())||lua_pcallk(l,0,0,0,0,nullptr)){
            cerr<<lua_tolstring(l,-1,nullptr);exit(1);
        }
    };
    run("film=dofile('src/shared/Level/KirmesFilm.luau'); bauen=dofile('src/client/FilmKirmes/Buehne.luau')");
    int scene=atoi(argv[2]);
    if(scene>=2)run("bauen=dofile('src/client/FilmKirmes/Runde.luau')");
    for(int i=atoi(argv[3]);i<atoi(argv[4]);i+=atoi(argv[5])){
        string frame=scene>=2?"z=film.rundenbild("+to_string(scene-1)+","+to_string(i)+"/24,2,1,true":
            "z=film.bild("+to_string(i)+"/24,2,1,"+(scene?"true":"false");
        run(frame+
            ");k=z.kamera;o=k.ort;b=k.blick;start(z.nr,z.t,z.blende,z.augen,z.licht,z.farbe,z.lampe or 0,o[1],o[2],o[3],b[1],b[2],b[3],k.winkel,z.neigung);bauen(z,teil)");
        output();
    }
}
