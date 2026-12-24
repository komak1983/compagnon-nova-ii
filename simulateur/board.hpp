#pragma once
#include "cpu/h8300h/machine.hpp"
#include "cpu/h8300h/disasm.hpp"
#include "cpu/h8300h/adc.hpp"
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <map>
#include <string>
#include <vector>
#include <functional>
using namespace h8300h;
struct Log:emu::Device{std::map<u32,u64> r,w;std::function<int(u32)> rd;std::function<void(u32,u8)> wr;u8 dflt=0;
 u8 read8(u32 a)override{r[a]++;if(rd){int v=rd(a);if(v>=0)return v;}return dflt;}
 void write8(u32 a,u8 v)override{w[a]++;if(wr)wr(a,v);} };
// flash pages are written as plain bytes after the unlock sequence
struct Flash:emu::Device{std::vector<u8> d;int st=0;int n=0;u64 writes=0;Flash():d(0x100000,0xff){}
 u8 read8(u32 a)override{return d[a&0xfffff];}
 void write8(u32 a,u8 v)override{u32 o=a&0xfffff,l=o&0x7fff;
  if(n){d[o]=v;n--;writes++;return;}
  if(st==0&&l==0x5555&&v==0xAA)st=1;else if(st==1&&l==0x2AAA&&v==0x55)st=2;else if(st==2&&l==0x5555&&v==0xA0){st=0;n=256;}else st=0;}};
struct Board{
 Machine m;Log misc,ports;Flash flash;std::vector<u8> rom;bool remapped=false,pend=false;
 Adc adc{m,[this](unsigned c)->int{return 512;}};
 unsigned chips=getenv("NOVA_CHIPS")?strtoul(getenv("NOVA_CHIPS"),0,16):0x37F; // sound chips fitted, by address: 0 mixing, 1-6 and F down to A voices (4 each), 8-9 effects. NOVA_CHIPS=E37F or FF71: 36 voices
 u8 keys[17];u8 icr[32]{},ivr[16]{};u8 enc[2]{};u64 dspw=0;u8 p[256]{};std::vector<u8> midi_out;
 Board(const std::vector<u8>&img){memset(keys,0xff,sizeof keys);
  rom=img;rom.resize(0x100000,0xff);
  auto&mem=m.bus();
  m.bus().set_unmapped_device(&misc);m.map_rom(0,0x100000);memcpy(mem.mem(),rom.data(),0x100000);
  m.map_ram(0x200000,0x80000);
  m.map_device(0x300000,0x100000,&misc);
  m.map_device(0x400000,0x100000,&flash);
  m.map_rom(0x600000,0x100000);memcpy(mem.mem()+0x600000,rom.data(),0x100000);
  misc.wr=[this](u32 a,u8 v){if(a>=0x800000&&((a>>16)&7)==0)icr[a&15]=v;if(a>=0x800000){dspw++;if(((a>>16)&7)==3)ivr[a&15]=v;}if((a&~1u)==0x320000&&!remapped)pend=true;};
  misc.rd=[this](u32 a)->int{ if(a>=0x800000){u8 r=(a>>16)&7;if(!(chips>>(a&15)&1))return 0;if(r==3)return ivr[a&15];if(r==2)return 0x07|((icr[a&15]&8)?0x10:0);return 0;}
    if((a&~1u)==0x3E0000)return 0x01; if((a&~1u)==0x300000)return enc[(a&1)]; return 0;};
  ports.dflt=0xff;
  // port registers left to the board: C0-DF
  m.map_register(0xFFFFC0,0x20,&ports);
  m.map_register(Adc::kBase,Adc::kSize,&adc);
  ports.wr=[this](u32 a,u8 v){p[a&0xff]=v;};
  ports.rd=[this](u32 a)->int{u8 r=a&0xff;if(r==0xD3){return keysel();}return p[r];};
  m.periph().set_tx_hook(0,[this](u8 b){midi_out.push_back(b);});
  // OS image and its trailing word sum, as the update routine leaves them
  u32 sum=0;for(size_t i=0;i<img.size();i+=2)sum+=img[i]<<8|img[i+1];
  memcpy(flash.d.data(),img.data(),img.size());for(int i=0;i<4;i++)flash.d[img.size()+i]=sum>>(24-8*i);
  p[0xD7]=0xff;m.reset();adc.reset();}
 int keysel(){u8 s=p[0xD6];if(p[0xD1]==0&&!(s&0x40)){return keys[s&15];}return 0xff;}
 void step(){m.step();if(pend&&!remapped)remap();}
 void run(u64 st){u64 e=m.now()+st;while(!remapped&&m.now()<e)step();if(m.now()<e)m.run(e-m.now());}
 void remap(){remapped=true;auto&b=m.bus();
  m.map_ram(0,0x80000);memcpy(b.mem(),b.mem()+0x200000,0x80000);m.cpu().invalidate_all();
  // the high alias keeps pointing at the same chip
  m.map_device(0x200000,0x80000,&alias);alias.b=&b;alias.c=&m.cpu();}
 struct Alias:emu::Device{Bus*b;Cpu*c;u8 read8(u32 a)override{return b->mem()[a&0x7ffff];}void write8(u32 a,u8 v)override{a&=0x7ffff;b->write8(a,v);}}alias;
 // blank user memory with sane global settings, Performance mode by default
 void user(int mode=2){memset(flash.d.data()+0x80000,0,0x80000);u8*g=flash.d.data()+0xbff00;g[0]=0x28;g[0x0c]=mode;g[7]=0x3c;}
 void press(int k,int hold=40,int after=40){keys[k/8]&=~(1<<(k%8));ms(hold);keys[k/8]|=(1<<(k%8));ms(after);}
 void down(int k){keys[k/8]&=~(1<<(k%8));ms(30);} void up(int k){keys[k/8]|=(1<<(k%8));ms(30);}
 std::string lcds(){std::string s;for(u32 a=0x7f000;a<0x7f0a0;a++){u8 x=r8(a);if((a-0x7f000)%0x50<40)s+=(x>=32&&x<127?(char)x:'.');}return s;}
 void lcd(){for(int l=0;l<2;l++){for(u32 a=0x7f000+l*0x48-0;a<0x7f000+l*0x48+40;a++){u8 x=r8(a);putchar(x>=32&&x<127?x:'.');}puts("|");}}
 std::string leds(){std::string s;for(int i=0;i<128;i++)if(r8(0x39700+i/8)>>(i%8)&1)s+=std::to_string(i)+" ";return s;}
 void ms(int n){run(u64(n)*16000);}
 void midi(std::initializer_list<u8> l){for(u8 x:l){m.periph().receive(0,x);ms(1);}}
 u8 r8(u32 a){return m.bus().mem()[a];} u16 r16(u32 a){return r8(a)<<8|r8(a+1);} u32 r32(u32 a){return (u32)r16(a)<<16|r16(a+2);}
 void w8(u32 a,u8 v){m.bus().write8(a,v);}
};
inline std::vector<u8> slurp(const char*f){FILE*h=fopen(f,"rb");std::vector<u8> v;int c;while((c=fgetc(h))!=EOF)v.push_back(c);fclose(h);return v;}
