#include "rig.hpp"
#include <map>
// the six meters in "1L 2A 3x 4- 5- 6-": ./vu looper_os.bin. The effects chips' peaks are played by the test
static int bad=0;static void ck(bool c,const std::string&n){printf("%s %s\n",c?"OK  ":"FAIL",n.c_str());if(!c)bad++;}
struct Chip{u32 w=0,a=0;bool addr=false;};
int main(int c,char**v){Rig r(v[1]);auto*b=r.b;Chip ch[16];std::map<u32,u32> x0;u32 peak[16][3]{},vol[16][3];for(auto&q:vol)for(auto&x:q)x=0x7f0000;int writes=0,other=0;
 auto owr=b->misc.wr;auto ord=b->misc.rd;
 b->misc.wr=[&](u32 a,u8 y){owr(a,y);if(a<0x800000)return;int s=a&15,q=(a>>16)&7;auto&k=ch[s];if(q==0){if(y&8)k.addr=true;}else if(q==5)k.w=(k.w&0xffff)|y<<16;else if(q==6)k.w=(k.w&0xff00ff)|y<<8;else if(q==7){k.w=(k.w&0xffff00)|y;if(k.addr){k.addr=false;k.a=k.w;}else{u32 A=k.a&0xffff;if(!s)x0[A]=k.w;if(s==8||s==9)for(int p=0;p<3;p++)if(A==0x80C7u+0x99*p){peak[s][p]=k.w;writes++;}k.a++;}}};
 b->misc.rd=[&](u32 a)->int{if(a>=0x800000&&(a>>16&7)>=5){int s=a&15,q=(a>>16)&7;if(!(ch[s].a>>23))return 0;static u32 w=0;if(q==5){w=0;u32 A=ch[s].a&0xffff;if(s==8||s==9)for(int p=0;p<3;p++){if(A==0x80C7u+0x99*p)w=peak[s][p];if(A==0x18Du+0x67*p)w=vol[s][p];}}return w>>(8*(7-q))&255;}return ord(a);};
 auto lcd=[&]{std::string s;for(int l=0;l<2;l++){for(int i=0;i<20;i++){u8 x=b->r8(0x7f084+22*l+i);s+=x>=32&&x<127?(char)x:x>0&&x<7?'_':'*';}s+='|';}return s;};
 auto h=[&](int p){int n=0;for(int k=0;k<2;k++)for(u32 w=x0[0x102+2*p+k];w;w&=w-1)n++;return n/4;};
 auto all=[&]{std::string s;for(int p=0;p<6;p++)s+=std::to_string(h(p))+" ";return s;};
 auto font=[&](int p){return x0[0x102+2*p]<<0;};
 r.tap(24);r.run(300);u32 f0=b->r8(0x3663C+8)<<18|b->r8(0x3663C+9)<<12|b->r8(0x3663C+10)<<6|b->r8(0x3663C+11);
 r.tap(81);r.run(300);auto s=lcd();ck(s.substr(21,18)=="1-_2-_3-_4-_5-_6-_","menu de l'arpege : un metre par part ["+s+"]");ck(all()=="1 1 1 1 1 1 ","au repos : "+all());
 int m[6];for(int p=0;p<6;p++){int cs=p<3?8:9;peak[cs][p%3]=0x7fffff>>(p);}r.run(65);auto t=all();bool g=true;for(int p=0;p<6;p++)g&=h(p)==8-p||h(p)==7-p;ck(g,"six niveaux : "+t);
 r.run(400);ck(h(0)<8&&h(0)>=1&&h(5)==1,"ils retombent : "+all());r.run(1500);ck(all()=="1 1 1 1 1 1 ","jusqu'en bas : "+all());
 vol[8][1]=0x200000;peak[8][1]=peak[8][0]=0x7fffff;r.run(65);ck(h(0)>=7&&h(1)==h(0)-2,"le volume de la part compte : "+all());vol[8][1]=0;peak[8][1]=0x7fffff;r.run(65);ck(h(1)==1,"part a zero : rien");
 r.tap(81);r.run(300);ck(lcd().find('_')==std::string::npos&&x0[0x102]==f0,"menu ferme : lettres du Nova rendues ["+lcd()+"]");int w=writes;r.run(500);ck(w==writes,"et on ne touche plus aux puces");
 // a drawing behind
 auto pot=[&](int k,int x){u16 w=b->r16(0x39438);b->w8(0x3943C+w,x);b->w8(0x3943D+w,k);w=(w+2)&0x1fe;b->w8(0x39438,w>>8);b->w8(0x39439,w);};
 pot(0,60);r.run(60);pot(0,90);r.run(200);auto cv=[&]{std::vector<u32> q;for(int i=0;i<40;i++)q.push_back(x0[0x102+i]);return q;};auto d=cv();ck(b->r8(0x7f09a)==1,"un dessin d'enveloppe");r.tap(81);r.run(300);ck(lcd()[23]=='_',"menu par-dessus");r.tap(81);r.run(200);ck(b->r8(0x7f09a)!=1||cv()==d,"le dessin revient intact ["+lcd()+"]");
 printf("%d echec(s)\n",bad);return bad;}
