// simulated Nova on stdin/stdout: "S <hex>" receive, "R <ms>" run, "P <key|-1>" power cycle holding a key, "K <key>" tap, "L" screen, "B <addr>" byte, "F a|b" compare flash
#include "rig.hpp"
#include <iostream>
#include <sstream>
#include <random>
int main(int c,char**v){auto os=slurp(v[1]);Board*b=nullptr;std::vector<u8> fl;
 auto power=[&](int k){auto*n=new Board(os);if(b){n->flash.d=b->flash.d;delete b;}else{n->user(2);if(c>2){auto t=slurp(v[2]);(void)t;}n->flash.d[0xbff08]=0x69;n->flash.d[0xbff06]=0x0F;for(int i=0x20;i<0x26;i++)n->flash.d[0xbff00+i]=0xFF;}b=n;if(k>=0)b->keys[k/8]&=~(1<<(k%8));b->ms(k==30?1500:1000);if(k>=0)b->keys[k/8]=0xff;if(k<0)b->ms(4000);};
 power(-1);std::string l;auto flush=[&]{std::string o;static std::vector<u8> hold;static int st=0;static std::vector<u8> sh;for(u8 y:b->midi_out){if(y>=0xF8)continue;if(y>=0x80){st=y<0xF0?y:0;sh.clear();}else if(st){sh.push_back(y);size_t need=(st&0xE0)==0xC0?1:2;if(sh.size()==need){char q[4];sprintf(q,"%02x",st);o+="M ";o+=q;for(u8 z:sh){sprintf(q,"%02x",z);o+=q;}o+="\n";sh.clear();}continue;}if(y<0xF0&&y>=0x80)continue;if(y==0xF0)hold.clear();hold.push_back(y);if(y==0xF7&&hold[0]==0xF0){char q[4];o+="M ";for(u8 z:hold){sprintf(q,"%02x",z);o+=q;}o+="\n";hold.clear();}}b->midi_out.clear();std::cout<<o;};
 while(std::getline(std::cin,l)){std::istringstream s(l);char op;s>>op;if(op=='S'){std::string h;s>>h;for(size_t i=0;i+1<h.size();i+=2){b->m.periph().receive(0,(u8)std::stoi(h.substr(i,2),nullptr,16));b->run(5120);}b->ms(h.size()>200?70:3);}
  else if(op=='R'){int n;s>>n;b->ms(n);}else if(op=='P'){int k;s>>k;power(k);}else if(op=='K'){int k;s>>k;b->press(k,60,60);}
  else if(op=='L'){std::string o;u32 base=b->remapped?0x7f000:0x27f000;for(int y=0;y<2;y++){for(int i=0;i<21;i++){u8 x=b->m.bus().mem()[base+y*0x40+i];o+=x>=32&&x<127?(char)x:'.';}o+="|";}std::cout<<"L "<<o<<"\n";}
  else if(op=='B'){std::string a;s>>a;std::cout<<"B "<<(int)b->r8(std::stoul(a,nullptr,16))<<"\n";}
  else if(op=='F'){auto lo=slurp(v[2]);std::cout<<"F "<<(!memcmp(b->flash.d.data(),os.data(),os.size()))<<(!memcmp(b->flash.d.data(),lo.data(),lo.size()))<<"\n";}
  else if(op=='T'){int k,x;s>>k>>x;u16 w=b->r16(0x39438);b->w8(0x3943C+w,x);b->w8(0x3943D+w,k);w=(w+2)&0x1fe;b->w8(0x39438,w>>8);b->w8(0x39439,w);b->ms(30);}
  else if(op=='E'){for(u32 a=0x80000;a<0xbd000;a++)b->flash.d[a]=0;}
  flush();std::cout<<"."<<std::endl;}}
