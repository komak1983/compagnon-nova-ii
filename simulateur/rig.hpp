#include "board.hpp"
struct Ev{double t;int part,note,vel;};
struct Rig{Board*b;std::vector<Ev> out;std::vector<u32> tk;u32 fn_on=0x17D48,fn_off=0x17F82;bool ok=true;static inline bool logboot=false;static inline std::vector<std::pair<u32,u8>> boot; // what the audio chips are sent before the rig is ready, if asked
 Rig(const char*f){auto img=slurp(f);b=new Board(img);if(logboot){boot.clear();auto o=b->misc.wr;b->misc.wr=[o](u32 a,u8 v){o(a,v);if(logboot&&a>=0x800000)boot.push_back({a,v});};}b->user(2);b->flash.d[0xbff08]=0x69;b->ms(4500);
  for(int p=0;p<6;p++){u32 a=0x5C6FE + 0x2C*p;b->w8(a+2,p);b->w8(a+8,0);b->w8(a+9,127);b->w8(a+0xA,b->r8(a+0xA)|3);}
  b->w8(0x5DDD8,0x40);b->w8(0x5E3C1,0x40);bpm(120);b->ms(50);} // octave of the keyboard, Performance and Program
 void bpm(double v){u32 a=b->r32(0x41D96);u16 w=u16(60000.0/v/24*256+.5);b->w8(a,w>>8);b->w8(a+1,w);}
 double t(){return b->m.now()/16e6*1000;}
 // an interrupt taken right at a watched instruction shows it twice
 u32 seensp=0;void seen(Ev e){u32 sp=b->m.cpu().er(7);bool same=sp==seensp;seensp=sp;if(same&&!out.empty()){auto&l=out.back();if(e.t-l.t<.1&&l.part==e.part&&l.note==e.note&&l.vel==e.vel)return;}out.push_back(e);}
 void run(double ms){u64 e=b->m.now()+u64(ms*16000);while(b->m.now()<e){auto&c=b->m.cpu();u32 pc=c.pc();
   if(pc==fn_on)seen({t(),int(c.er(6)&255),int(c.er(6)>>8&255),int(c.er(5)&255)});
   if(pc==fn_off)seen({t(),int(c.er(6)&255),int(c.er(6)>>8&255),0});
   if(pc==0x19366)tk.push_back(c.sp());
   b->step();if(c.faulted()){printf("FAULT %06X\n",c.fault_address());exit(9);}}}
 void keyev(int k,int v){u16 w=b->r16(0x39846);b->w8(0x3984A+w,v);b->w8(0x3984B+w,k);w=(w+2)&0x1fe;b->w8(0x39846,w>>8);b->w8(0x39847,w);}
 void note(int k,double hold,double gap,int v=100){keyev(k,v);run(hold);keyev(k,0x80);run(gap);}
 void btn(int k,bool d){if(d)b->keys[k/8]&=~(1<<(k%8));else b->keys[k/8]|=(1<<(k%8));run(25);}
 void tap(int k){btn(k,1);btn(k,0);}
 void combo(int p){btn(91,1);btn(24+p,1);btn(24+p,0);btn(91,0);}
 void show(const char*n,int part=-1){printf("%s:",n);double t0=out.empty()?0:out[0].t;for(auto&e:out)if(part<0||e.part==part)printf(" [%.0f p%d n%d v%d]",e.t-t0,e.part+1,e.note,e.vel);puts("");}
};
