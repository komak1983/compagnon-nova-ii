// the way back: MUTE held at power-up, official file sent again, starting from a damaged OS, an empty flash, and an intact OS that hangs
#include "rig.hpp"
#include <algorithm>
int main(int c,char**v){auto img=slurp(v[1]);auto mid=slurp(v[2]);
 std::vector<std::vector<u8>> m;for(size_t i=0;i+9<mid.size();){static const u8 H[]={0,0x20,0x29,1,0x23,0x7f};if(!memcmp(&mid[i],H,6)){size_t j=i;while(mid[j]!=0xf7)j++;m.emplace_back(mid.begin()+i,mid.begin()+j+1);i=j;}else i++;}
 auto ask=[](Board*q){q->midi_out.clear();for(u8 y:{0xf0,0x7e,0x7f,6,1,0xf7}){q->m.periph().receive(0,y);q->run(5120);}q->ms(200);auto&o=q->midi_out;for(size_t k=0;k+15<o.size();k++)if(o[k]==0xf0&&o[k+1]==0x7e&&o[k+4]==2)return true;return false;};
 int bad=0;for(int t=atoi(v[3]);t<=atoi(v[4]);t++){Board*src;const char*n[]={"OS abime","flash vide","OS intact qui plante"};
  if(t==2){auto hang=img;for(size_t i=0x1000;i+1<hang.size();i+=2){hang[i]=0x40;hang[i+1]=0xfe;}src=new Board(hang);}else{src=new Board(img);if(t==0)for(int i=0;i<4096;i++)src->flash.d[0x20000+i]=0xff;else std::fill(src->flash.d.begin(),src->flash.d.begin()+0x70000,0xff);}
  auto start=src->flash.d;auto*a=new Board(img);a->user(2);auto u=a->flash.d;std::copy(start.begin(),start.begin()+0x70000,u.begin());a->flash.d=u;a->ms(15000);printf("%s\n  sans rien faire : %s\n",n[t],ask(a)?"redemarre":"bloque");
  auto*b=new Board(img);b->flash.d=u;b->keys[3]=0x7f;b->ms(1500);b->keys[3]=0xff;for(auto&x:m){b->m.periph().receive(0,0xf0);b->run(5120);for(u8 y:x){b->m.periph().receive(0,y);b->run(5120);}b->ms(20);}
  for(int i=0;i<120&&!b->remapped;i++)b->ms(500);b->ms(8000);bool same=std::equal(img.begin(),img.end(),b->flash.d.begin()),al=ask(b);bad+=!(same&&al);printf("  MUTE + OS officiel : %s, %s\n",same?"OS remis a l'identique":"OS PAS REMIS",al?"redemarre":"bloque");fflush(stdout);}
 return bad;}
