#include "board.hpp"
static std::vector<u8> sl(const char*f){FILE*p=fopen(f,"rb");std::vector<u8> v;int c;while((c=fgetc(p))!=EOF)v.push_back(c);fclose(p);return v;}
// a Supernova II takes our OS by MIDI, Part 8 held at power-up: ./updsn official.bin messages.syx key(15 keyboard, 79 rack) [corrupt]
int main(int c,char**v){auto img=sl(v[1]),m=sl(v[2]);int key=atoi(v[3]);bool cor=c>4;Board b(img);b.user(2);b.keys[key/8]&=~(1<<(key%8));b.ms(2500);b.keys[key/8]|=1<<(key%8);u64 w0=b.flash.writes;size_t n=0;int k=0;if(cor)m[300000]^=1;std::string mid;
 for(u8 y:m){b.m.periph().receive(0,y);b.run(5120);if(y==0xF7){b.ms(20);if(++k==500)mid=b.lcds();}}
 printf("a 500 paquets [%s]\n",mid.substr(0,60).c_str());for(int i=0;i<60&&!b.remapped;i++)b.ms(500);b.ms(6000);
 // the image the messages hold
 u32 sz=b.flash.d[0x104]<<24|b.flash.d[0x105]<<16|b.flash.d[0x106]<<8|b.flash.d[0x107];printf("ecrit %llu octets, taille %x, plante %d\n",(unsigned long long)(b.flash.writes-w0),sz,b.m.cpu().faulted());
 b.midi_out.clear();Board q(img);q.flash.d=b.flash.d;q.ms(5500);for(u8 x:{0xf0,0x7e,0x7f,6,1,0xf7}){q.m.periph().receive(0,x);q.ms(1);}q.ms(300);bool ours=q.midi_out.size()==17&&q.midi_out[15]==0x53;printf("apres rallumage : [%s] %s\n",q.lcds().substr(0,60).c_str(),ours?"notre OS repond":"OS officiel");
 bool good=cor?!ours&&b.flash.writes==w0:ours;puts(good?"OK":"FAIL");return !good;}
