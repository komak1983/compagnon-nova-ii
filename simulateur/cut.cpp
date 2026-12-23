// power cut while the OS is being written: at every page, does the machine start again by itself? (MUTE: see rescue.cpp)
#include "rig.hpp"
static std::string alive(const std::vector<u8>&img,const std::vector<u8>&fl){Board*q=new Board(img);q->flash.d=fl;
 std::string r="MORT";for(int i=0;i<60;i++){q->ms(1000);if(q->m.cpu().faulted()){r="FAULT";break;}
  q->midi_out.clear();for(u8 y:{0xf0,0x7e,0x7f,6,1,0xf7}){q->m.periph().receive(0,y);q->run(5120);}q->ms(200);auto&o=q->midi_out;for(size_t k=0;k+15<o.size();k++)if(o[k]==0xf0&&o[k+1]==0x7e&&o[k+4]==2){r=o[k+15]==0x4C?"repond: looper":"repond: officiel";i=99;break;}}
 delete q;return r;}
int main(int c,char**v){auto img=slurp(v[1]);auto mid=slurp(v[2]);auto*b=new Board(img);b->user(2);b->keys[3]=0x7f;b->ms(1500);b->keys[3]=0xff;
 std::vector<std::vector<u8>> m;for(size_t i=0;i+9<mid.size();){static const u8 H[]={0,0x20,0x29,1,0x23,0x7f};if(!memcmp(&mid[i],H,6)){size_t j=i;while(mid[j]!=0xf7)j++;m.emplace_back(mid.begin()+i,mid.begin()+j+1);i=j;}else i++;}
 if(c>3)for(int i=0x8000;i<0x6A000;i++)b->flash.d[i]^=0x5A; // an old OS different everywhere, so that every page is written
 for(auto&x:m){b->m.periph().receive(0,0xf0);b->run(5120);for(u8 y:x){b->m.periph().receive(0,y);b->run(5120);}b->ms(20);}
 std::vector<std::vector<u8>> snap;u64 w=b->flash.writes,w0=w;std::vector<u8> prev=b->flash.d;int step=c>3?atoi(v[3]):1;u64 e=b->m.now()+16000ull*60000;int pg=0;
 while(b->m.now()<e&&!b->remapped){b->step();if(b->flash.writes>=w+128){w+=128;if(pg++%step==0){snap.push_back(b->flash.d);}}}
 b->ms(500);snap.push_back(b->flash.d);printf("%zu coupures, %llu octets ecrits en tout\n",snap.size(),(unsigned long long)(b->flash.writes-w0));std::map<std::string,int> n;
 for(size_t i=0;i<snap.size();i++){n["seul   -> "+alive(img,snap[i])]++;auto er=snap[i];size_t a=(i*4096*7)%0x6C000;std::fill(er.begin()+a,er.begin()+a+4096,0xff);if(i%4==1)n["zone effacee, seul -> "+alive(img,er)]++;}
 for(int k:{0x00,0xff}){auto er=b->flash.d;std::fill(er.begin(),er.begin()+0x70000,k);n[std::string("OS entierement vide (")+(k?"FF":"00")+"), seul -> "+alive(img,er)]++;}
 for(auto&x:n)printf("%4d  %s\n",x.second,x.first.c_str());}
