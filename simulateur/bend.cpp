#include "rig.hpp"
#include "../looper/sym.h"
#include <cmath>
#include <cstring>
#include <algorithm>
// colour of the oscillators: MIDI messages, what reaches the voice chips, the page behind Harden, notes and tempo while it is written
static int bad=0;static void ck(bool c,const std::string&n){printf("%s %s\n",c?"OK  ":"FAIL",n.c_str());if(!c)bad++;}
struct T:Rig{
 struct Chip{u32 w=0,a=0;bool addr=false,rd=false,known=false;std::map<u32,u32> y,x;} ch[16];u64 words=0,stray=0;
 std::function<void(u32,u8)> old;
 T(const char*f):Rig(f){old=b->misc.wr;b->misc.wr=[&](u32 a,u8 v){old(a,v);if(a<0x800000)return;int s=a&15,r=(a>>16)&7;auto&c=ch[s];
   if(r==0){if(v&8)c.addr=true;}
   else if(r==5)c.w=(c.w&0xffff)|v<<16;else if(r==6)c.w=(c.w&0xff00ff)|v<<8;
   else if(r==7){c.w=(c.w&0xffff00)|v;if(c.addr){c.addr=false;c.rd=c.w>>23;c.a=c.w&0xffff;c.known=true;}else if(c.known&&!c.rd){u32 q=c.a&0x7fff;if(c.a&0x8000)c.y[q]=c.w;else c.x[q]=c.w;c.a++;words++;if(q>=0x800&&q<0xC00&&(s<1||s>6))stray++;}}};}
 void sx(std::vector<u8> q,int gap=5120){std::vector<u8> m{0xf0,0,0x20,0x29,1,0x23,0x7f,0x60};m.insert(m.end(),q.begin(),q.end());m.push_back(0xf7);for(u8 y:m){b->m.periph().receive(0,y);run(gap/16000.0);}}
 void curve(const std::vector<int>&p){for(int h=0;h<2;h++){std::vector<u8> q{(u8)h};int s=0;for(int i=0;i<127;i++){int v=(p[h*127+i]>>2)+8192;q.push_back(v>>7);q.push_back(v&127);s+=(v>>7)+(v&127);}q.push_back(s&127);sx(q);}}
 double at(int c,int i){auto it=ch[c].y.find(0x800+i);if(it==ch[c].y.end())return 99;int v=it->second;if(v>>23)v-=1<<24;return v/8388608.0;}
 double org(int i){int v=b->r8(0x3591c+3*i)<<16|b->r8(0x3591d+3*i)<<8|b->r8(0x3591e + 3*i);if(v>>23)v-=1<<24;return v/8388608.0;}
 int s16(u32 a){return (int16_t)b->r16(a);}
 double shape(int m,int i){int k=std::min(i/4,252),j=std::min(k+1,252);double f=(i%4)/4.0;u32 a=m==8?S_cuser:S_shapes+(m-1)*508;return(s16(a+2*k)*(1-f)+s16(a+2*j)*f)/32768;}
 double worst(int m,double d){double e=0;for(int c=1;c<7;c++)for(int i=0;i<1009;i++){int k=std::min(i/4,252),j=std::min(k+1,252);double f=(i%4)/4.0,o=org(4*k)*(1-f)+org(4*j)*f;e=std::max(e,std::fabs(at(c,i)-(o+(shape(m,i)-o)*d)));}return e;}
 bool original(){for(int c=1;c<7;c++)for(int i=0;i<1024;i++)if(at(c,i)!=org(i))return false;return true;}
 void ev(int k,int x){u16 w=b->r16(0x39438);b->w8(0x3943C+w,x);b->w8(0x3943D+w,k);w=(w+2)&0x1fe;b->w8(0x39438,w>>8);b->w8(0x39439,w);run(12);}
 int pos[2]={128,128};void turn(int k,int x){int&a=pos[k];while(a!=x){a+=std::clamp(x-a,-9,9);ev(32+k,a);}run(300);}
 std::string l(int n){std::string s;for(int i=0;i<20;i++){u8 x=b->r8(0x7f084+n*22+i);s+=x>=32&&x<127?(char)x:'.';}return s;}
 bool led(int k){return b->r8(0x39700+k/8)>>(k%8)&1;}
};
int main(int c,char**v){const char*f=v[1];auto str=[](double x){char s[40];snprintf(s,40,"%.5f",x);return std::string(s);};
 {T r(f);r.tap(24);r.run(500);u64 w0=r.words;r.run(1000);ck(r.b->r8(S_cmat)==0,"couleur d'origine a l'allumage");bool any=false;for(int k=1;k<7;k++)any|=r.ch[k].y.count(0x800);ck(!any,"rien n'est ecrit tant qu'on ne demande rien ("+std::to_string(r.words-w0)+" mots)");
  for(int m=1;m<8;m++){double t=r.t();r.sx({2,(u8)m,127});r.run(20);while(r.b->r8(S_cleft)||r.b->r8(S_cdirty)){r.run(5);if(r.t()-t>3000)break;}double d=r.t()-t;double e=r.worst(m,1);ck(e<2e-4,"matiere "+std::to_string(m)+" : ecart "+str(e)+", "+std::to_string(int(d))+" ms");}
  r.sx({2,3,64});r.run(700);ck(r.worst(3,0.5)<2e-4,"dose a moitie : ecart "+str(r.worst(3,.5)));
  r.sx({2,3,0});r.run(700);ck(r.original(),"dose 0 : la courbe de Novation, au bit pres");r.sx({2,3,127});r.run(700);r.sx({2,0,127});r.run(700);ck(r.original(),"Original : la courbe de Novation, au bit pres");
  std::vector<int> p;for(int i=0;i<254;i++)p.push_back(int(30000*sin(i*.13)*exp(-i/200.))&~3);r.curve(p);r.run(700);double e=r.worst(8,1);bool same=true;for(int i=0;i<254;i++)same&=r.s16(S_cuser+2*i)==p[i];ck(same&&e<2e-4&&r.b->r8(S_cmat)==8,"courbe recue par MIDI : ecart "+str(e));
  auto g=r.b->r8(S_cuser+20);std::vector<u8> q{0};for(int i=0;i<254;i++)q.push_back(5);q.push_back(0);r.sx(q);r.run(50);ck(r.b->r8(S_cuser+20)==g,"message abime : ignore");r.sx({2,11,127});r.sx({7});r.sx({0,1,2});r.run(100);ck(r.b->r8(S_cmat)==8,"messages faux : ignores");
  r.b->midi_out.clear();r.sx({3});r.run(200);std::string h;for(u8 x:r.b->midi_out){char s[4];snprintf(s,4,"%02X ",x);h+=s;}ck(h.find("F0 00 20 29 01 23 7F 60 03 08 7F 00 00 7F 00 7F 00 F7")!=std::string::npos,"reponse a la question : "+h);
  {int fx=0;auto dr=[&](int i){auto&y=r.ch[fx?8+i%2:1+i%6].y;auto it=y.find(0x600+i);int v=it==y.end()?0x7fffff:it->second;if(v>>23)v-=1<<24;return v/8388608.0;};auto od=[&](int i){u32 a=0x3531c+3*i;return(r.b->r8(a)<<16|r.b->r8(a+1)<<8|r.b->r8(a+2))/8388608.0;};
   const double lv[2][8]={{1,-.7,.35,-1,.8,-.2,.6,1},{1,.25,.25,1,1,.25,.25,1}};auto go=[&](int n,int a){r.sx({(u8)(fx?5:4),(u8)n,(u8)a});r.run(500);double e=0,A=a==127?1:a/128.;for(int i=0;i<512;i++)e=std::max(e,std::fabs(dr(i)-od(i)*(1-A*(1-(n>3?lv[n-4][i>>6]:cos(2*M_PI*n*i/512))))));return e;};
   for(int n:{1,2,3,4,5}){double e=go(n,127);ck(e<2e-4,"pliage "+std::to_string(n)+" : ecart "+str(e));}double e=go(2,50);ck(e<2e-4,"pliage 2 dose 50 : ecart "+str(e));ck(go(0,127)<1e-9,"Normal : la table de Novation, au bit pres");go(3,127);r.sx({2,0,127});r.run(700);ck(r.original(),"courbe et pliage ne se marchent pas dessus");
   u64 v0=0;for(int k=1;k<7;k++)v0+=r.ch[k].y[0x600+k];fx=1;for(int n:{1,2,3,4,5}){double e=go(n,127);ck(e<2e-4,"distorsion pliee "+std::to_string(n)+" : ecart "+str(e));}ck(go(2,50)<2e-4,"distorsion, dose 50");ck(go(0,127)<1e-9,"distorsion Normal : au bit pres");u64 v1=0;for(int k=1;k<7;k++)v1+=r.ch[k].y[0x600+k];ck(v0==v1,"la distorsion ne touche pas aux voix");}
  {auto way=[&](int ch,double q){double e=0;int g=std::min(2,(int)(q/1024));double u=q/1024-g;for(int i=0;i<1009;i+=4){int k=i/4;double A=r.s16(r.b->r32(S_tour+4*g)+2*k)/32768.,B=r.s16(r.b->r32(S_tour+4*g+4)+2*k)/32768.;e=std::max(e,std::fabs(r.at(ch,i)-(A+(B-A)*u)));}return e;};
   auto where=[&](int ch){double b=9;int w=0;for(int q=0;q<=3072;q+=16){double e=way(ch,q);if(e<b)b=e,w=q;}return w;};auto W=[&](int ch){return std::to_string(where(ch));};
   r.sx({2,9,127});r.run(900);ck(way(1,0)<.001&&way(6,0)<.001,"Bloom : au repos, le debut du voyage");u64 w=r.words;r.run(500);ck(r.words-w<200,"au repos, rien ne s'ecrit");
   r.keyev(60,100);r.run(1000);int a=where(1);ck(std::abs(a-950)<130,"note tenue 1 s : "+std::to_string(a)+" sur 3072");ck(way(2,0)<.001,"les autres puces attendent");r.run(2600);ck(way(1,3072)<.001,"tenue 3,6 s : au bout");w=r.words;r.run(400);ck(r.words-w<400,"arrive au bout, plus rien ne s'ecrit");r.keyev(60,0x80);r.run(400);a=where(1);ck(a>1100&&a<2000,"lachee 0,4 s : elle revient ("+std::to_string(a)+")");r.run(700);ck(way(1,0)<.001,"lachee 1,1 s : au debut");
   for(int n:{60,64,67,71,74})r.keyev(n,100);r.run(1500);ck(std::abs(where(1)-1450)<200&&std::abs(where(2)-1450)<200&&way(3,0)<.001,"cinq notes : deux puces voyagent, "+W(1)+" et "+W(2));r.keyev(74,0x80);r.run(700);ck(way(2,0)<.001&&where(1)>1900,"une lachee : sa puce seule revient");r.keyev(76,100);r.run(120);ck(where(2)<200,"nouvelle note : du debut");for(int n:{60,64,67,71,76})r.keyev(n,0x80);
   r.sx({4,2,127});r.keyev(50,100);r.run(1000);ck(!r.b->r8(S_dleft)&&!r.b->r8(S_ddirty),"le pliage passe pendant ce temps");r.sx({4,0,127});r.keyev(50,0x80);r.run(600);
   r.sx({2,10,127});r.run(900);ck(way(1,3072)<.001,"Settle : part du plus sauvage");r.keyev(60,100);r.run(800);a=where(1);ck(std::abs(a-1550)<260,"a mi-chemin apres 0,8 s : "+std::to_string(a));r.run(1000);ck(way(1,0)<.001,"calme apres 1,8 s");r.keyev(60,0x80);r.run(700);ck(way(1,0)<.001,"lachee : elle reste calme");r.run(1200);ck(way(1,3072)<.001,"puis se tient prete");
   r.sx({2,9,0});r.run(900);ck(r.original(),"dose 0 : la courbe de Novation");r.keyev(60,100);r.run(500);r.keyev(60,0x80);r.run(300);ck(r.original(),"et les notes n'y changent rien");r.sx({2,10,127});r.run(300);r.sx({2,0,127});r.run(900);ck(r.original(),"Original arrete tout");}
  ck(!r.stray,"seules les puces de voix sont touchees");}
 // notes and tempo while the curve changes all the time
 {auto play=[&](bool busy,std::vector<Ev>&o,double&slow){T r(f);r.tap(24);r.run(200);r.out.clear();double t0=r.t();int k=0;slow=0;for(int i=0;i<40;i++){if(busy&&i%2==0)r.sx({2,(u8)(1+k++%7),127},16*0+5120);else r.run(3.84);double a=r.t();r.keyev(48+i%24,100);size_t n=r.out.size();while(r.out.size()==n&&r.t()-a<100)r.run(.25);slow=std::max(slow,r.t()-a);r.run(60);r.keyev(48+i%24,0x80);r.run(40);}for(auto&x:r.out)if(o.empty()||x.t-o.back().t>.5||x.note!=o.back().note||x.vel!=o.back().vel)o.push_back(x);(void)t0;/* an interrupt right at the watched instruction shows it twice */};
  std::vector<Ev> a,b;double sa,sb;play(false,a,sa);play(true,b,sb);bool same=a.size()==b.size();for(size_t i=0;same&&i<a.size();i++)same=a[i].note==b[i].note&&a[i].vel==b[i].vel&&a[i].part==b[i].part;ck(same&&a.size()==80,"40 notes : les memes pendant l'ecriture ("+std::to_string(a.size())+")");ck(sb<sa+3,"retard au pire d'une note : "+str(sa)+" ms, pendant l'ecriture "+str(sb)+" ms");}
 // the notes' own words must reach the chips intact
 {auto play=[&](bool busy){T r(f);r.tap(24);r.run(200);if(busy)r.sx({2,1,127});r.run(3);for(int n:{60,64,67,71}){r.keyev(n,100);r.run(23);}r.run(900);for(int n:{60,64,67,71})r.keyev(n,0x80);r.run(900);std::vector<std::map<u32,u32>> o;for(int k=1;k<7;k++){auto y=r.ch[k].y;for(auto i=y.begin();i!=y.end();)if(i->first>=0x800&&i->first<0xC00)i=y.erase(i);else ++i;o.push_back(y);o.push_back(r.ch[k].x);}return o;};
  auto a=play(false),b=play(true);int d=0,n=0;for(size_t i=0;i<a.size();i++){n+=a[i].size();for(auto&[k,x]:a[i])if(!b[i].count(k)||b[i][k]!=x)d++;if(a[i].size()!=b[i].size())d+=1000;}ck(n>300&&d<=2,"reglages des voix identiques dans les puces : "+std::to_string(n)+" mots, "+std::to_string(d)+" differents");}
 // the Notch filter, on the next note
 {T r(f);r.tap(24);r.run(200);auto note=[&](int type){r.b->w8(0x5CB46+207,type);for(auto&k:r.ch)k.x.clear();r.keyev(60,100);r.run(60);r.keyev(60,0x80);r.run(60);std::vector<int> o;for(int k=1;k<7&&o.empty();k++)for(int v=0;v<4;v++)if(r.ch[k].x.count(0xCD+0x10E*v)){for(int i=0;i<9;i++){int w=r.ch[k].x[0xCD+0x10E*v+i];if(w>>23)w-=1<<24;o.push_back(i?w>>8:w);}break;}return o;};
  auto n0=note(9),l0=note(3);r.sx({6,2});r.run(20);auto n1=note(9),l1=note(3);std::vector<int> want;for(int i=0;i<9;i++)want.push_back(r.s16(S_filters+18+2*i));auto sh=[](std::vector<int>&v){std::string s;for(int x:v)s+=std::to_string(x)+" ";return s;};
  ck(n1==want,"Notch devient Vowel : "+sh(n1));ck(l0==l1&&l0.size()==9,"les autres filtres ne changent pas : "+sh(l1));r.sx({6,0});r.run(20);auto n2=note(9);ck(n2==n0&&n0[0]==3&&n0[3]==16384&&n0[8]==16384,"Normal : le Notch de Novation : "+sh(n2));}
 // the page
 for(int mode:{0,1}){T r(f);r.tap(mode?101:24);r.run(300);r.tap(112);r.run(300);std::string flt=r.l(0);bool n0=r.led(87),p0=r.led(127);r.tap(112);r.run(200);r.tap(100);r.run(400);ck(r.l(0).substr(0,12)=="Harden level",std::string(mode?"Program":"Performance")+" : page Harden");ck(r.led(87),"Page suivante allumee");
  r.tap(87);r.run(300);printf("   %s|%s\n",r.l(0).c_str(),r.l(1).c_str());ck(r.l(0)=="Colour (all)Original"&&r.l(1)=="Amount           127","page Couleur");ck(r.led(87)&&r.led(127),"les deux boutons Page allumes");
  const char*N[]={"Original","Metal","Glass","Voice","Hollow","Hoarse","Dirty","Extreme","User","Bloom","Settle"};bool ok=true;for(int i=0;i<11;i++){r.turn(0,(i*256+128)/11);std::string w=N[i];ok&=r.l(0).substr(20-w.size())==w&&r.b->r8(S_cmat)==i;}ck(ok,"les onze choix");
  r.turn(0,58);r.turn(1,64);r.run(500);ck(r.l(1)=="Amount           032"&&r.worst(2,32/128.)<2e-4,"dose au bouton : "+r.l(1)+" ecart "+str(r.worst(2,.25)));
  r.sx({2,4,90});r.run(400);ck(r.l(0)=="Colour (all)  Hollow"&&r.l(1)=="Amount           090","un message MIDI met l'ecran a jour");
  r.tap(87);r.run(300);ck(r.l(0)=="Overdrive all Normal"&&r.l(1)=="Amount           127"&&r.led(87)&&r.led(127),"page Overdrive : ["+r.l(0)+"]");r.pos[0]=r.pos[1]=128;bool o2=true;const char*F[]={"Normal","Fold 1","Fold 2","Fold 3","Broken","Holes"};for(int i:{0,1,2,3,4,5}){r.turn(0,(i*256+128)/6);o2&=r.l(0).substr(20-strlen(F[i]))==F[i]&&r.b->r8(S_dtype)==i;}ck(o2,"les six choix");r.turn(1,64);ck(r.b->r8(S_damt)==32,"dose du pliage");r.tap(87);r.run(200);ck(r.l(0)=="Distortion allNormal","page Distortion : ["+r.l(0)+"]");r.pos[0]=r.pos[1]=128;r.turn(0,64);r.turn(1,80);ck(r.l(0)=="Distortion allFold 1"&&r.b->r8(S_xamt)==40,"distorsion au bouton");
  r.tap(87);r.run(200);ck(r.l(0)=="Notch filter  Normal"&&r.l(1)=="From the   next note"&&!r.led(87),"page Filtre : ["+r.l(0)+"|"+r.l(1)+"]");r.pos[0]=r.pos[1]=128;r.turn(0,220);r.turn(1,20);ck(r.l(0)=="Notch filter  Phaser"&&r.b->r8(S_ftype)==3,"filtre au bouton");r.tap(87);r.run(200);ck(r.l(0).substr(0,5)=="Notch","derniere page : on reste");r.tap(127);r.run(100);r.tap(127);r.run(100);r.tap(127);r.run(200);ck(r.l(0).substr(0,6)=="Colour"&&r.led(87),"retour a Couleur");r.tap(127);r.run(400);ck(r.l(0).substr(0,12)=="Harden level","Page precedente : retour a Harden");ck(r.led(87)&&!r.led(127),"voyants de la page Harden");
  r.tap(87);r.run(200);r.tap(100);r.run(400);ck(r.l(0).substr(0,12)=="Harden level","bouton Harden : retour aussi ["+r.l(0)+"]");r.tap(87);r.run(200);r.tap(112);r.run(400);ck(r.l(0)==flt,"un autre bouton ouvre sa page ["+r.l(0)+"]");ck(r.led(87)==n0&&r.led(127)==p0,"et ses voyants de page sont justes");
  r.tap(100);r.run(300);r.tap(103);r.run(400);ck(!r.led(87),"plus de voyant Page en quittant Harden");}
 printf("%d echec(s)\n",bad);return bad;}
