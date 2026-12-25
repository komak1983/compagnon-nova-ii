#include "board.hpp"
#include <set>
#include <cmath>
#ifdef RACK
#include "../looper/sym_sn2r.h"
#define DEV 0x24
#define PART 0x654C2
#define BPM 0x3ADDE
#define POTQ 0x335AA
#define SND 0x6590A
#define SND2 0x673E4
#else
#include "../looper/sym_sn2k.h"
#define DEV 0x22
#define PART 0x6E23E
#define BPM 0x43B5A
#define POTQ 0x3A1C8
#define SND 0x6E686
#define SND2 0x70160
#endif
// Supernova II with the string, the tube and the filters: ./sn2k ours.bin official.bin strings.raw (374 bytes a sound)
static int bad=0;static void ck(bool c,const std::string&n){printf("%s %s\n",c?"OK  ":"FAIL",n.c_str());if(!c)bad++;}
static std::vector<u8> sl(const char*f){FILE*p=fopen(f,"rb");std::vector<u8> v;int c;while((c=fgetc(p))!=EOF)v.push_back(c);fclose(p);return v;}
struct S{Board b;struct C{u32 w=0,a=0;bool addr=false,rd=false,known=false;std::map<u32,u32> x,y,p;} ch[16];std::map<int,std::vector<u32>> up;u64 words=0;
 S(const std::vector<u8>&i,int mode=2):b(i){auto o=b.misc.wr;b.misc.wr=[this,o](u32 a,u8 v){o(a,v);if(a<0x800000)return;int s=a&15,r=(a>>16)&7;auto&c=ch[s];if(r==0){if(v&8)c.addr=true;}else if(r==5)c.w=(c.w&0xffff)|v<<16;else if(r==6)c.w=(c.w&0xff00ff)|v<<8;else if(r==7){c.w=(c.w&0xffff00)|v;words++;if(up[s].size()<6000)up[s].push_back(c.w);if(c.addr){c.addr=false;c.rd=c.w>>23;c.a=c.w&0xffff;c.known=true;if((c.w>>16)==0x81)c.p[c.w&0x7fff]=c.x[0x47f];}else if(c.known&&!c.rd){(c.a&0x8000?c.y:c.x)[c.a&0x7fff]=c.w;c.a++;}}};b.user(mode);b.flash.d[0xbff08]=0x69;b.ms(5000);for(int p=0;p<8;p++){u32 a=PART+0x2C*p;b.w8(a+2,p);b.w8(a+8,0);b.w8(a+9,127);b.w8(a+0xA,b.r8(a+0xA)|3);}u32 q=b.r8(BPM)<<24|b.r8(BPM+1)<<16|b.r8(BPM+2)<<8|b.r8(BPM+3);b.w8(q,5333>>8);b.w8(q+1,5333&255);b.ms(50);} // 120 BPM: 20.8 ms a tick
 // a sound into the first voices' part: channel 2, because the global channel takes the first
 void put(const u8*d){for(int i=0;i<286;i++)b.w8(SND+0x11E + i,d[i]);for(int i=0;i<88;i++)b.w8(SND2+88+i,d[286+i]);b.ms(100);}
 void tx(std::vector<u8> q,double gap=.32){for(u8 v:q){b.m.periph().receive(0,v);b.run(u64(gap*16000));}}
 void sx(std::vector<u8> q){std::vector<u8> m{0xf0,0,0x20,0x29,1,DEV,0x7f};m.insert(m.end(),q.begin(),q.end());m.push_back(0xf7);tx(m);b.ms(30);}
 void note(int n,int c=1){tx({(u8)(0x90|c),(u8)n,100});b.ms(80);tx({(u8)(0x90|c),(u8)n,0});b.ms(120);}
 bool fault(){return b.m.cpu().faulted();}};
int main(int c,char**v){auto our=sl(v[1]),off=sl(v[2]),snd=sl(v[3]);S r(our),o(off);auto img=[&](u32 a){return (u32)(our[a]<<16|our[a+1]<<8|our[a+2]);};auto org=[&](u32 a){return (u32)(off[a]<<16|off[a+1]<<8|off[a+2]);};
 ck(!r.fault()&&r.b.lcds()==o.b.lcds(),"demarre comme l'officiel : ["+r.b.lcds().substr(0,60)+"]");
 // power-up: Novation's words, one of them the door, then ours
 for(int s=0;s<10;s++)if(s!=7){auto&q=r.up[s];auto&w=o.up[s];if(s>=1&&s<7){size_t i=0;while(i+2<q.size()&&!(q[i]==0x75a+S_STWORDS&&q[i+2]==0x0a8224))i++;bool k=i+2<q.size();for(int j=0;k&&j<0x75a;j++)k=q[i+2+j]==(j==0x1fb?0x0c0000u+S_P_STRHOST:org(S_VPROG+6+3*j));for(int j=0;k&&j<S_STWORDS;j++)k=q[i+2+0x75a+j]==(j<2?img(S_stcode+3*j):j<94?org(S_VPROG+6+3*(0x600+j-2)):img(S_stcode+3*(j-92)));ck(k,"puce de voix "+std::to_string(s)+" : programme d'origine, puis nos "+std::to_string(S_STWORDS)+" mots");}
  else{size_t n=std::min<size_t>(2000,std::min(q.size(),w.size()));ck(n>1900&&std::equal(q.begin(),q.begin()+n,w.begin()),"puce "+std::to_string(s)+" : rien de change");}}
 auto ask=[&](S&t,std::vector<u8> m){t.b.midi_out.clear();t.tx(m);t.b.ms(200);return t.b.midi_out;};auto id=ask(r,{0xf0,0x7e,0x7f,6,1,0xf7});ck(id.size()==17&&id[10]==DEV&&id[15]==0x53&&id[12]==0x28,"identite : machine "+std::to_string(DEV)+", version 2.0, S");
 auto a=ask(r,{0xf0,0,0x20,0x29,1,DEV,0x7f,0x60,3,0xf7});ck(a.size()==14&&a[7]==0x60&&a[8]==3,"repond a l'application");
 auto in=[&](int k){auto&p=r.ch[k].p;return p.count(0x31a)&&p[0x31a]==0x0c0000u+S_HOOK_GATE&&p[0x5fd]==0x0c0000u+S_P_STRSLOW&&p[0x299]==0x0d0000u+S_P_STRNOTE;};auto none=[&]{for(int k=1;k<7;k++)if(r.ch[k].p.count(0x31a))return false;return true;};
 for(int k=0;k<4;k++)r.note(50+k);ck(none(),"son ordinaire, mode eteint : rien dans les puces");r.sx({0x60,14,1});for(int k=0;k<4;k++)r.note(50+k);ck(none(),"mode allume, son ordinaire : rien non plus");
 int n=snd.size()/374;auto load=[&](S&t,int i){t.put(&snd[374*i]);};
 for(int i:{0,n-1}){load(r,i);r.note(60);bool k=true;for(int s=1;s<7;s++)k&=in(s);ck(k,i?"son a tube : en place dans les six puces":"son a corde : en place dans les six puces");
  int f=0;for(int s=1;s<7;s++)for(int j=0;j<4;j++){u32 q=0x480+0x10e*j;f+=r.ch[s].x[q]==(u32[]){0x800,0xb00,0x1000,0x1300}[j]&&r.ch[s].x[q+7]==0x180000&&r.ch[s].x[q+8]==0x4000&&r.ch[s].x.count(q+15);}ck(f==24,"une ligne prete par voix");
  r.sx({0x60,14,0});r.b.ms(100);bool z=true;for(int s=1;s<7;s++)for(int w:{0x31a,0x5fd,0x299})z&=r.ch[s].p[w]==org(S_VPROG+6+3*w);ck(z,"eteint : les mots de Novation reviennent");r.sx({0x60,14,1});}
 // what a voice is given for a note, official and ours, the same sound
 load(o,0);auto voice=[&](S&t){std::map<std::pair<int,int>,u32> m;for(int s=1;s<7;s++){for(auto&[a,w]:t.ch[s].x)if(a>=0x33&&a<0x46b)m[{s,a}]=w;}return m;};
 r.sx({0x60,14,0});load(r,0);for(S*t:{&r,&o}){for(int s=1;s<7;s++)t->ch[s].x.clear();for(int k=0;k<6;k++)t->note(48+3*k);t->b.ms(300);}auto A=voice(r),B=voice(o);int same=0;for(auto&[k,w]:B)same+=A.count(k)&&A[k]==w;printf("   reglages de voix : %d sur %zu pareils\n",same,B.size());ck(B.size()>200&&A.size()==B.size()&&same>B.size()*.93,"une note regle les voix comme l'officiel");
 // the filter
 {S t(our);load(t,0);auto fl=[&](int k){t.sx({0x60,6,(u8)k});for(int s=1;s<7;s++)t.ch[s].x.clear();t.note(60);std::vector<int> z;for(int s=1;s<7&&z.empty();s++)for(int j=0;j<4&&z.empty();j++)if(t.ch[s].x.count(0xCD+0x10e*j))for(int i=0;i<9;i++)z.push_back(t.ch[s].x[0xCD+0x10e*j+i]>>8);return z;};
  auto q=fl(0),w=fl(2);ck(q.size()==9&&q==w,"filtre passe-bas : jamais touche");std::vector<u8> d(snd.begin(),snd.begin()+374);d[207]=9;std::copy(d.begin(),d.end(),snd.begin());load(t,0);auto x=fl(0),y=fl(2);printf("   Notch :");for(int i:x)printf(" %d",i);printf("\n   Vowel :");for(int i:y)printf(" %d",i);puts("");ck(x!=y&&y.size()==9&&y[2]==29491,"Notch devient Vowel");}
 r.sx({0x60,14,1});load(r,0);for(int k=0;k<60&&!r.fault();k++){r.b.press((k*7)%136,20,20);r.note(40+k%40,1+k%7);}ck(!r.fault(),"touches et notes en vrac : tient bon");
 {S t(our,1);auto p=snd.begin();std::vector<u8> x{0,9},y{0x1e,9};x.insert(x.end(),p,p+286);y.insert(y.end(),p+286,p+374);t.sx(x);t.b.ms(100);t.sx(y);t.b.ms(300);ck(t.b.lcds().substr(0,12)=="String Nylon","son recu par MIDI, comme sur le Nova II : ["+t.b.lcds().substr(0,20)+"]");}
 // the clock while a knob turns, official and ours
 {auto turn=[&](S&t,int every){load(t,0);auto w16=[&](u32 a){return t.b.m.bus().mem()[a]<<8|t.b.m.bus().mem()[a+1];};auto pot=[&](int k,int x){u16 w=w16(POTQ);t.b.w8(POTQ+4+w,x);t.b.w8(POTQ+5+w,k);w=(w+2)&0x1fe;t.b.w8(POTQ,w>>8);t.b.w8(POTQ+1,w);};
   for(int n:{48,55,60,64})t.tx({0x91,(u8)n,100});t.b.ms(300);std::vector<double> q;int x=20,d=2;double nx=0;u64 s=t.b.m.now(),e=s+16000*3000;while(t.b.m.now()<e){double T=(t.b.m.now()-s)/16000.;if(every&&T>=nx){pot(6,x);x+=d;if(x>240||x<10)d=-d;nx+=every;}if(t.b.m.cpu().pc()==S_OS_TICK-4)q.push_back(T);t.b.step();}double w=0;for(size_t i=1;i<q.size();i++)if(q[i]-q[i-1]>.05)w=std::max(w,fabs(q[i]-q[i-1]-20.83));for(int n:{48,55,60,64})t.tx({0x91,(u8)n,0});t.b.ms(200);return std::make_pair(q.size(),w);};
  for(int every:{0,30,8}){S x(our),y(off);auto a=turn(x,every),b=turn(y,every);printf("   un cran toutes les %d ms : ecart %.1f ms (%zu battements), officiel %.1f ms (%zu)\n",every,a.second,a.first,b.second,b.first);ck(a.first>=143&&a.second<7.5,"horloge stable");}}
 printf("%d echec(s)\n",bad);return bad;}
