// the real update path: official OS in ROM and flash, MUTE held at power-up, new file received over MIDI
#include "rig.hpp"
int main(int c,char**v){auto img=slurp(v[1]);auto mid=slurp(v[2]);int corrupt=c>3?atoi(v[3]):0;auto*b=new Board(img);b->user(2);
 b->keys[3]=0x7f;b->ms(1500);printf("ecran: %s\n",b->lcds().c_str());b->keys[3]=0xff;
 std::vector<std::vector<u8>> m;for(size_t i=0;i+9<mid.size();){static const u8 H[]={0,0x20,0x29,1,0x23,0x7f};if(!memcmp(&mid[i],H,6)){size_t j=i;while(mid[j]!=0xf7)j++;m.emplace_back(mid.begin()+i,mid.begin()+j+1);i=j;}else i++;}
 printf("%zu messages\n",m.size());if(corrupt)m[500][100]^=1;u64 w0=b->flash.writes;int k=0;
 for(auto&x:m){b->m.periph().receive(0,0xf0);b->run(5120);for(u8 y:x){b->m.periph().receive(0,y);b->run(5120);}b->ms(20);if(++k==500||(corrupt&&k==503)){printf("ecran a %d: %s | flash touchee: %d\n",k,b->lcds().c_str(),b->flash.writes!=w0);}}
 for(int i=0;i<40&&!b->remapped;i++)b->ms(500);b->ms(8000);printf("fin: %s | octets flash ecrits %llu fault %d\n",b->lcds().c_str(),(unsigned long long)(b->flash.writes-w0),b->m.cpu().faulted());
 if(c>4){auto ref=slurp(v[4]);printf("flash = image looper: %d\n",!memcmp(ref.data(),b->flash.d.data(),ref.size()));
  auto*q=new Board(img);q->flash.d=b->flash.d;q->ms(700);for(int i=0;i<60;i++){q->ms(20);std::string s=q->lcds();if(s.find("O/S")!=std::string::npos){printf("redemarrage: %s\n",s.c_str());break;}}
  // damaged flash: falls back to the ROM copy
  auto*z=new Board(img);z->flash.d=b->flash.d;z->flash.d[0x20000]^=1;for(int i=0;i<300;i++){z->ms(20);std::string s=z->lcds();if(s.find("2.0")!=std::string::npos){printf("flash abimee: %s\n",s.c_str());break;}}}}
