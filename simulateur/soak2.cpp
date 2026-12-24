#include "rig.hpp"
#include "../looper/sym.h"
#include <set>
#include <algorithm>
#include <random>
int main(int c,char**v){int argc_seed=c>3?atoi(v[3]):5;auto lo=slurp(v[1]);Rig r(v[1]);auto*b=r.b;auto&cp=b->m.cpu();
 auto pot=[&](int k,int x){u16 w=b->r16(0x39438);b->w8(0x3943C+w,x);b->w8(0x3943D+w,k);w=(w+2)&0x1fe;b->w8(0x39438,w>>8);b->w8(0x39439,w);};
 u32 end=S_bssend;std::vector<u8> code(b->m.bus().mem()+0x6bf40,b->m.bus().mem()+S_state);for(u32 x=end;x<0x7f000;x++)b->w8(x,0xA5);
 // six loops of 4 bars, dense notes, 8 knobs each
 int kn[]={0,1,4,5,8,10,11,6};double bpm=140;r.bpm(bpm);r.run(argc_seed*1.7); // another seed, other coincidences: the worst delay goes from 85 to 530 ms, with or without circuit bending
 
 for(int p=0;p<6;p++){r.btn(91,1);r.run(80);r.btn(24+p,1);r.run(120);r.btn(24+p,0);r.btn(91,0);double t0=r.t();int i=0;while(b->r8(S_state)!=0&&r.t()-t0<9000){int n=36+(i*7)%48;r.keyev(n,100);r.keyev(n+5,90);for(int k:kn)pot(k,(i*5+k*9)%250);r.run(45);r.keyev(n,0x80);r.keyev(n+5,0x80);r.run(20);i++;}r.run(100);}
 for(int p=0;p<6;p++){int u=0;for(int i=0;i<8;i++)u+=b->r16(S_lcode+16*p+2*i)!=0;printf("part %d: %d mesures, %d notes, %d boutons\n",p+1,b->r16(S_length+2*p)/96,b->r16(S_count+2*p),u);}
 std::vector<u64> per;u64 last=0,lag=0,tm=0,t0=0,ts=0,n=0;int qmax=0;u64 e=b->m.now()+16000ull*20000;while(b->m.now()<e){u32 pc=cp.pc();if(pc==S_my_tick)t0=b->m.now();if(pc==0x1936A&&t0){u64 d=b->m.now()-t0;tm=std::max(tm,d);ts+=d;n++;t0=0;qmax=std::max(qmax,[&]{int n=0;for(int i=0;i<48;i++)n+=b->r8(S_pendv+i)<128;return n*4;}());}u32 L=b->r32(0x39816)-b->r32(0x600f0);if(L<100000)lag=std::max<u64>(lag,L);b->step();if(cp.faulted()){printf("FAULT %06X\n",cp.fault_address());return 1;}}
 r.run(100);printf("pleine charge 20 s: horloge looper moy %.1f ms max %.1f ms (top toutes les %.1f ms), retard max %llu ms, file max %d/48\n",ts/16000./n,tm/16000.,60000/bpm/24,(unsigned long long)lag,qmax/4);
printf("  ecran pendant la charge: ");r.btn(91,1);r.run(500);for(int i=0;i<44;i++)putchar(b->r8(0x7f084+i));puts("");r.btn(91,0);
 std::mt19937 g(argc_seed);std::set<int> held;e=b->m.now()+16000000ull*60*atoi(v[2]);u64 nx=0;u32 sp=0xffffff;
 while(b->m.now()<e){if(b->m.now()>=nx){int k=g()%100;if(k<50){int q=36+g()%48;if(held.count(q)){r.keyev(q,0x80);held.erase(q);}else if(held.size()<8){r.keyev(q,1+g()%127);held.insert(q);}}else if(k<70)pot(g()%34,g()%256);else if(k<71)b->w8(0x5c6c4,1+(g()%4!=0));else if(k<80){int bt=24+g()%6;b->keys[bt/8]^=1<<(bt%8);}else if(k<86)b->keys[11]^=8;else if(k<89){int bt=(int[]){31,30,90,43,50,81,81,87,87,87,127,36,32,126}[g()%14];b->keys[bt/8]^=1<<(bt%8);}nx=b->m.now()+(5+g()%120)*16000ull;}
  b->step();if(cp.sp()>0x70000)sp=std::min(sp,cp.sp());if(cp.faulted()){printf("FAULT %06X\n",cp.fault_address());return 1;}}
 bool g1=std::equal(code.begin(),code.end(),b->m.bus().mem()+0x6bf40),g2=true;for(u32 x=end;x<0x7f000;x++)g2&=b->r8(x)==0xA5;printf("hasard %s min: aucun plantage, code intact %d, memoire autour intacte %d, pile min %06X, libre %u octets\n",v[2],g1,g2,sp,0x7f000-end);}
