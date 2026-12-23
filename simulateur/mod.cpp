#include "rig.hpp"
#include "../looper/sym.h"
#include <algorithm>
// realistic: six 1- or 2-bar loops at 120, two knobs moving on each of three parts; and heavier
// a second argument also rewrites the oscillators' curve without a pause
int main(int c,char**v){for(int nk:{0,1,2,4,8}){Rig r(v[1]);auto*b=r.b;auto&cp=b->m.cpu();
 auto pot=[&](int k,int x){u16 w=b->r16(0x39438);b->w8(0x3943C+w,x);b->w8(0x3943D+w,k);w=(w+2)&0x1fe;b->w8(0x39438,w>>8);b->w8(0x39439,w);};
 int kn[]={6,10,0,1,4,5,8,11};for(int p=0;p<6;p++){r.combo(p);for(int i=0;i<8;i++){r.keyev(40+p*5+i,100);for(int s=0;s<5;s++){for(int k=0;k<nk;k++)pot(kn[k],(i*5+s)*6+k);r.run(44);}r.keyev(40+p*5+i,0x80);r.run(28);}r.combo(p);r.run(30);}
 if(c>2&&atoi(v[2])==2){b->w8(S_cmat,9);b->w8(S_cdose,127);b->w8(S_cdirty,1);}int L=0;for(int p=0;p<6;p++)L+=b->r16(S_length+2*p)>0;u64 last=0,mxg=0,mng=1e9,lag=0;std::vector<u64> d;u64 e=b->m.now()+16000ull*8000;while(b->m.now()<e){if(c>2&&atoi(v[2])==1&&!b->r8(S_cleft)&&!b->r8(S_cdirty)&&!b->r8(S_xleft)){b->w8(S_cmat,1+b->m.now()/16000/400%7);b->w8(S_cdirty,1);b->w8(S_dtype,b->m.now()/16000/300%4);b->w8(S_ddirty,1);b->w8(S_xtype,b->m.now()/16000/500%4);b->w8(S_xdirty,1);}if(cp.pc()==S_my_tick&&b->m.now()-last>16){u64 t=b->m.now();if(last)d.push_back(t-last);last=t;}u32 l=b->r32(0x39816)-b->r32(0x600f0);if(l<100000)lag=std::max<u64>(lag,l);b->step();}
 std::sort(d.begin(),d.end());printf("%d boutons/part x6 (%d boucles): top d'horloge %.1f a %.1f ms, 98%% sous %.1f (ideal 20.8), retard max %llu ms\n",nk,L,d[0]/16000.,d.back()/16000.,d[d.size()*98/100]/16000.,(unsigned long long)lag);}}
