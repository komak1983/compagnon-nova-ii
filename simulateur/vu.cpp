#include <algorithm>
#include <vector>
#include "rig.hpp"
#include <map>
// the six meters in "1L 2A 3x 4- 5- 6-", the arpeggiator's patterns, the output level: ./vu looper_os.bin. The chips' peaks are played by the test
static int bad=0;static void ck(bool c,const std::string&n){printf("%s %s\n",c?"OK  ":"FAIL",n.c_str());if(!c)bad++;}
struct Chip{u32 w=0,a=0;bool addr=false;};
int main(int c,char**v){Rig r(v[1]);auto*b=r.b;Chip ch[16];std::map<u32,u32> x0;u32 peak[16][3]{},vol[16][3];for(auto&q:vol)for(auto&x:q)x=0x7f0000;int writes=0,other=0,nfont=0,nout=0;u32 main_[2]{};
 auto owr=b->misc.wr;auto ord=b->misc.rd;
 b->misc.wr=[&](u32 a,u8 y){owr(a,y);if(a<0x800000)return;int s=a&15,q=(a>>16)&7;auto&k=ch[s];if(q==0){if(y&8)k.addr=true;}else if(q==5)k.w=(k.w&0xffff)|y<<16;else if(q==6)k.w=(k.w&0xff00ff)|y<<8;else if(q==7){k.w=(k.w&0xffff00)|y;if(k.addr){k.addr=false;k.a=k.w;}else{u32 A=k.a&0xffff;if(!s){x0[A]=k.w;if(A>=0x102&&A<0x112)nfont++;if(A>=0x116&&A<0x12a)nout++;if(A==0x87F5||A==0x87F6)main_[A-0x87F5]=k.w;}if(s==8||s==9)for(int p=0;p<3;p++)if(A==0x80C7u+0x99*p){peak[s][p]=k.w;writes++;}k.a++;}}};
 b->misc.rd=[&](u32 a)->int{if(a>=0x800000&&(a>>16&7)>=5){int s=a&15,q=(a>>16)&7;if(!(ch[s].a>>23))return 0;static u32 w=0;if(q==5){w=0;u32 A=ch[s].a&0xffff;if(!s&&(A==0x87F5||A==0x87F6))w=main_[A-0x87F5];if(s==8||s==9)for(int p=0;p<3;p++){if(A==0x80C7u+0x99*p)w=peak[s][p];if(A==0x18Du+0x67*p)w=vol[s][p];}}return w>>(8*(7-q))&255;}return ord(a);};
 auto lcd=[&]{std::string s;for(int l=0;l<2;l++){for(int i=0;i<20;i++){u8 x=b->r8(0x7f084+22*l+i);s+=x>=32&&x<127?(char)x:x>0&&x<7?'_':'*';}s+='|';}return s;};
 auto h=[&](int p){int n=0;for(int k=0;k<2;k++)for(u32 w=x0[0x102+2*p+k];w;w&=w-1)n++;return n/4;};
 auto all=[&]{std::string s;for(int p=0;p<6;p++)s+=std::to_string(h(p))+" ";return s;};
 auto font=[&](int p){return x0[0x102+2*p]<<0;};
 r.tap(24);r.run(300);u32 f0=b->r8(0x3663C+8)<<18|b->r8(0x3663C+9)<<12|b->r8(0x3663C+10)<<6|b->r8(0x3663C+11);
 r.tap(81);r.run(300);auto s=lcd();ck(s.substr(21,18)=="1-_2-_3-_4-_5-_6-_","menu de l'arpege : un metre par part ["+s+"]");ck(all()=="1 1 1 1 1 1 ","au repos : "+all());
 int m[6];for(int p=0;p<6;p++){int cs=p<3?8:9;peak[cs][p%3]=0x7fffff>>(p);}r.run(65);auto t=all();bool g=true;for(int p=0;p<6;p++)g&=h(p)==8-p||h(p)==7-p;ck(g,"six niveaux : "+t);
 r.run(400);ck(h(0)<8&&h(0)>=1&&h(5)==1,"ils retombent : "+all());r.run(1500);ck(all()=="1 1 1 1 1 1 ","jusqu'en bas : "+all());
 vol[8][1]=0x200000;peak[8][1]=peak[8][0]=0x7fffff;r.run(65);ck(h(0)>=7&&h(1)==h(0)-2,"le volume de la part compte : "+all());vol[8][1]=0;peak[8][1]=0x7fffff;r.run(65);ck(h(1)==1,"part a zero : rien");
 r.tap(81);r.run(300);ck(lcd().find('_')==std::string::npos,"menu ferme ["+lcd()+"]");r.tap(100);r.run(400);ck(x0[0x102]==f0,"une autre page : lettres du Nova rendues ["+lcd()+"]");r.tap(24);r.run(300);int w=writes;r.run(500);ck(w==writes,"et on ne touche plus aux puces");
 // a drawing behind
 auto pot=[&](int k,int x){u16 w=b->r16(0x39438);b->w8(0x3943C+w,x);b->w8(0x3943D+w,k);w=(w+2)&0x1fe;b->w8(0x39438,w>>8);b->w8(0x39439,w);};
 pot(0,60);r.run(60);pot(0,90);r.run(200);auto cv=[&]{std::vector<u32> q;for(int i=0;i<40;i++)q.push_back(x0[0x102+i]);return q;};auto d=cv();ck(b->r8(0x7f09a)==1,"un dessin d'enveloppe");r.tap(81);r.run(300);ck(lcd()[23]=='_',"menu par-dessus");r.tap(81);r.run(200);ck(b->r8(0x7f09a)!=1||cv()==d,"le dessin revient intact ["+lcd()+"]");
 // the arpeggiator's pattern, beside its number
 {auto dots=[&]{std::string o;for(int y=0;y<8;y++){for(int k=0;k<8;k++){u32 w=x0[0x102+2*k+y/4];int row=(w>>(18-6*(y%4)))&63;for(int q=5;q>=0;q--)o+=row>>q&1?'#':'.';}o+='\n';}return o;};
  r.tap(24);r.run(200);r.tap(81);r.run(200);for(int x:{20,60,100,128})pot(32,x),r.run(30);r.run(200);r.tap(87);r.run(300);for(int x:{40,90,20})pot(32,x),r.run(30);
  auto patt=[&](int p){pot(33,p*2+1>128?20:220);r.run(20);pot(33,p*2+1);r.run(150);};patt(0);auto z=lcd();printf("   [%s]\n",z.c_str());ck(z.substr(21,20)=="Pattern Up       000","le premier a un nom");
  patt(2);ck(lcd().substr(21,20)=="Pattern Up+down  002","Up+down ["+lcd()+"]");
  patt(11);z=lcd();auto D=dots();printf("   [%s]\n%s",z.c_str(),D.c_str());ck(b->r8(0x7f084+22+8)==1&&b->r8(0x7f084+22+15)==8,"huit signes a nous");
  // what the picture should be, from the OS's own table
  auto want=[&](u32 a,bool one){std::vector<std::string> g(8,std::string(48,'.'));int n=std::min<int>(16,b->r8(a+one)),y=-1;for(int i=0;i<n;i++){int v=b->r8(a+3+2*i),k=(signed char)b->r8(a+2+2*i);auto put=[&](int x){g[y][x]=g[y+1][x]='#';};if(!v){y=-1;continue;}if(v==128){if(y<0)continue;put(3*i-1);}else y=one?8-2*std::min(k,4):std::clamp(3-(k>>2),0,6);put(3*i);put(3*i+1);}std::string o;for(auto&l:g)o+=l+"\n";return o;};
  ck(D==want(0x423a2,true),"pattern 011 : ses notes, bien dessinees");patt(60);ck(dots()==want(0x423a2+130*49,true),"pattern 060");
  for(int x:{60,90})pot(32,x),r.run(30);r.run(200);for(int p:{0,41,100,117}){patt(p);bool ok=dots()==want(0x4a052+130*p,false);ck(ok,"accord, pattern "+std::to_string(p)+"  ["+lcd()+"]");if(p==41||!ok)printf("%s",dots().c_str());}
  int w=nfont;r.run(600);ck(nfont==w,"image fixe : rien n'est renvoye");r.tap(127);r.run(300);z=lcd();ck(z[23]=='_'&&all()=="1 1 1 1 1 1 ","page 1 : les vumetres reprennent leurs signes ["+z+"] "+all());r.tap(87);r.run(300);ck(dots()==want(0x4a052+130*117,false),"et retour au dessin");r.tap(81);r.run(300);r.tap(100);r.run(400);ck(x0[0x102]==f0,"une autre page : lettres rendues");}
 // the level of the main outputs, on the sound's page
 {auto bar=[&](int side){int n=0;for(int k=0;k<9;k++){u32 w=x0[0x116+2*k+side];int row=side?(w>>18)&63:(w>>18)&63;for(;row;row&=row-1)n++;}return n;};auto lamp=[&]{return (x0[0x116+18]>>18&63)==0x1F;};auto on=[&]{for(int i=0;i<10;i++)if(b->r8(0x7f084+22+i)!=11+i)return false;return true;};
  auto rows=[&]{std::string o;for(int y=0;y<8;y++){for(int k=0;k<10;k++){u32 w=x0[0x116+2*k+y/4];int row=(w>>(18-6*(y%4)))&63;for(int q=5;q>=0;q--)o+=row>>q&1?'#':'.';}o+='\n';}return o;};
  r.tap(100);r.run(400);r.tap(24);r.run(400);ck(on(),"page du son : dix signes a nous ["+lcd()+"]");ck(bar(0)==0&&bar(1)==0&&!lamp(),"silence : rien");int n0=nout;r.run(500);ck(nout==n0,"silence : rien n'est renvoye");
  bool ok=true;std::string t;for(int k=0;k<9;k++){main_[0]=0x7f0000>>k;main_[1]=0x400000>>k;for(int q=0;q<100&&(main_[0]||main_[1]);q++)r.run(1);r.run(2);int a=bar(0),d=bar(1);t+=std::to_string(a)+"/"+std::to_string(d)+" ";ok&=a<=54-6*k&&a>=52-6*k&&d<=49-6*k&&d>=47-6*k;r.run(1800);}ck(ok,"six dB, un signe : "+t);
  main_[0]=0x400000;main_[1]=0x100000;for(int q=0;q<100&&(main_[0]||main_[1]);q++)r.run(1);r.run(2);printf("%s",rows().c_str());int a=bar(0),d=bar(1);ck(a==49&&d>=35&&d<=37,"-6 et -18 dB : "+std::to_string(a)+" et "+std::to_string(d)+" points");r.run(200);ck(bar(0)<a&&bar(0)>a-14&&main_[0]==0,"elle redescend : "+std::to_string(bar(0)));
  main_[1]=0x7fffff;for(int q=0;q<100&&main_[1];q++)r.run(1);r.run(2);ck(lamp()&&bar(1)==54,"tout en haut : le temoin s'allume");r.run(500);ck(lamp(),"il reste une seconde");r.run(900);ck(!lamp(),"puis s'eteint");
  r.tap(100);r.run(400);ck(!on(),"une autre page : plus rien ["+lcd()+"]");bool same=true;for(int g=1;g<=20;g++)for(int k=0;k<2;k++){u32 w=0;for(int y=0;y<4;y++)w=w<<6|(b->r8(0x3663C+8*g+4*k+y)&63);same&=x0[0x100+2*g+k]==w;}ck(same,"tous les signes du Nova rendus");n0=nout;main_[0]=0x7fffff;r.run(300);ck(nout==n0&&main_[0],"et on ne touche plus a la puce");
  r.tap(24);r.run(300);pot(0,60);r.run(60);pot(0,90);r.run(200);ck(b->r8(0x7f09a)==1,"un dessin d'enveloppe prend la ligne ["+lcd()+"]");r.tap(101);r.run(500);ck(on(),"en mode Program aussi ["+lcd()+"]");}
 printf("%d echec(s)\n",bad);return bad;}
