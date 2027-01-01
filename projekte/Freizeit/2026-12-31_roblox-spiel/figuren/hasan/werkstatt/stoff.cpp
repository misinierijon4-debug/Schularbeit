#include <cmath>
#include <cstdio>
#include <algorithm>
using namespace std;
unsigned int pigment[]={
0x981427,0x4a0c18,0xc43125,0x250d18,0x171722,0x282534,0x110d14,0x43313a,
0xe7a74e,0x885529,0xffdd87,0xb37438,0xe5c696,0xb38464,0x412222,0x28110e,
0x301c18,0x170f12,0x503024,0x150e10,0xf2d8b8,0xad2725,0x150b0b,0xead4a9,
0x08060b,0x3d5854,0x867770,0x80533a,0x983329,0x163234,0xffae39,0xfffacc};
double noise(int x,int y){unsigned int a=(unsigned)x*1597334677u+(unsigned)y*3812015801u;a^=a>>15;a*=2246822519u;a^=a>>13;return a*2.3283064e-10;}
double n(double x,double y,double k,double r=1){
 x=x/k;y=y/(k*r);int i=floor(x),j=floor(y);x-=i;y-=j;x=x*x*(3.-2*x);y=y*y*(3.-2*y);
 return (noise(i,j)*(1-x)+noise(i+1,j)*x)*(1-y)+(noise(i,j+1)*(1-x)+noise(i+1,j+1)*x)*y;
}
int main(){int W=2048,H=2048;printf("P6\n%d %d\n255\n",W,H);
for(int y=0;y<H;y++)for(int x=0;x<W;x++){
 int j=x/256+y/512*8;unsigned c=pigment[j];double u=x%256,v=y%512;
 double grain=noise(x,y), f=n(x,y,27)*.44+n(x,y,11)*.23+n(x,y,58)*.23+n(x,y,2)*.1;
 double a=.55+.78*f+(grain-.5)*.23;
 if(j<8){
 a+=.076*cos((x+y)*2.)+.064*sin((x-y)*2.23)+.11*sin(u*.21+f*11.);
 a*=.77+.23*sin(3.14159*u/256);
 if(f<.34)a*=max(.19,1.-(.34-f)*3.1);
 if(v>461+f*30)a*=.5+f*.44;
 }else if(j<12){a=.49+f*.87+.13*cos(6.28*(v/512.+.32))+.24*(grain-.5);if(f<.36)a*=.5;}
 else if(j<24||j==27){
  double l=sin((u+n(x,y,22,3)*19+sin(v*.033)*1.5)*.93);
  a+=.081*l+.09*sin(l*7)+.20*(n(x,y,2,7)-.5);
  if(f<.31)a*=.62;
 }else if(j>29)a=1;
 for(int k=2;k>=0;k--)putchar(clamp((int)(a*((c>>(8*k))&255)),0,255));
}}
