#include "rig.hpp"
#include "../looper/sym.h"
#include <algorithm>
// the arpeggiator menu: every page and setting, one mode per part, Program mode, and the ways out
static int bad=0;static void ck(bool c,const std::string&n){printf("%s %s\n",c?"OK  ":"FAIL",n.c_str());if(!c)bad++;}
struct T:Rig{T(const char*f):Rig(f){static const u8 D[]={0x4C,0,0x56,0x4B,0x7A,0x51,1,0,0x4F,0,0x49,0x5D,4,0};for(int p=0;p<7;p++)for(int i=0;i<14;i++)b->w8(0x5CB46+0x11E*p+240+i,D[i]);}
 void ev(int k,int x){u16 w=b->r16(0x39438);b->w8(0x3943C+w,x);b->w8(0x3943D+w,k);w=(w+2)&0x1fe;b->w8(0x39438,w>>8);b->w8(0x39439,w);run(12);}
 // a real turn: the knob passes through the places between
 int at[2]={128,128};void turn(int k,int x){int&a=at[k];while(a!=x){int d=std::clamp(x-a,-9,9);a+=d;ev(32+k,a);}run(200);}
 std::string l(int n){auto x=l1(n);for(int i=0;i<9;i++){run(2);auto y=l1(n);if(y==x)break;x=y;}return x;} // not in the middle of a drawing
 std::string l1(int n){std::string s;for(int i=0;i<20;i++){u8 x=b->r8(0x7f084+n*22+i);s+=x>=32&&x<127?(char)x:x>0&&x<7?' ':'.';}return s;}
 std::string scr(){return l(0)+"|"+l(1);}
 u8 A(int p,int o){return b->r8(0x5CB46+0x11E*p+o);} bool on(int p){return b->r8(0x5C708+0x2C*p)>>4&1;}
 bool led(int k){return b->r8(0x39700+k/8)>>(k%8)&1;}
 int len(int p){return b->r16(S_length+2*p);} int mut(int p){return b->r8(S_muted+p);}
 void rec(int p){combo(p);note(60,200,300);note(64,200,300);note(67,200,300);note(72,200,200);combo(p);run(100);}
};
int main(int c,char**v){const char*f=v[1];
 {T r(f);r.tap(24);r.run(200);auto before=r.scr();r.tap(81);r.run(200);printf("   %s\n",r.scr().c_str());
  ck(r.scr()=="Part 1           OFF|1- 2- 3- 4- 5- 6-   ","page 1");ck(r.led(81)&&!r.led(87)&&!r.led(127),"bouton Menu allume, pas d'autre page en OFF");
  r.ev(32,250);r.run(200);ck(!r.on(0)&&r.l(0)=="Part 1           OFF","un bouton Data qui se signale une fois ne change rien");r.at[0]=250;
  r.turn(0,120);ck(r.on(0)&&r.l(0)=="Part 1           ARP"&&r.l(1).substr(0,5)=="1A 2-","ARP : l'arpegiateur s'allume");ck(r.led(90),"LED On de l'arpegiateur");ck(r.led(87),"Page suivante allumee");
  r.out.clear();r.keyev(60,100);r.keyev(64,100);r.run(1000);r.keyev(60,0x80);r.keyev(64,0x80);r.run(300);int n=0;for(auto&e:r.out)n+=e.vel>0;ck(n>=7,"il joue ("+std::to_string(n)+" notes en 1 s)");
  auto next=[&]{r.tap(87);r.run(200);r.at[0]=r.at[1]=128;};
  struct S{int k,x;const char*shown;int off;int val;};
  auto tryv=[&](std::initializer_list<S> q){for(auto&s:q){int st=r.at[s.k];if(std::abs(st-s.x)<16){r.turn(s.k,s.x>128?s.x-40:s.x+40);}r.turn(s.k,s.x);auto L=r.l(s.k);if(L.substr(0,8)=="Pattern ")L.replace(8,8,8,' ');/* the drawing: vu.cpp */int g=s.off<0?-1:r.A(0,s.off);bool ok=L==s.shown&&(s.off<0||g==s.val);ck(ok,"["+L+"]"+(ok?"":" attendu ["+std::string(s.shown)+"] octet "+std::to_string(g)));}};
  next();printf("   %s\n",r.scr().c_str());tryv({{0,90,"Style          Chord",240,0x4D},{0,160,"Style         User U",240,0x4E},{0,250,"Style         User V",240,0x4F},{0,5,"Style         Single",240,0x4C},{1,25,"Pattern          012",241,12},{1,254,"Pattern          127",241,127},{1,2,"Pattern          001",241,1}});
  next();printf("   %s\n",r.scr().c_str());tryv({{0,25,"Step length     1/16",252,4},{0,49,"Step length      1/8",252,7},{0,3,"Step length    1/32T",252,1},{0,250,"Step length   8 bar.",252,34},{0,25,"Step length     1/16",252,4},{1,20,"Restart     Each key",243,0x4A},{1,220,"Restart        Never",243,0x4B}});
  next();printf("   %s\n",r.scr().c_str());tryv({{0,220,"Latch           Once",248,0x50},{0,20,"Latch        Forever",248,0x4F},{1,75,"Timing       On beat",245,0x52},{1,125,"Timing       Relaxed",245,0x53},{1,180,"Timing On beat, lock",245,0x54},{1,250,"Timing Relaxed, lock",245,0x55},{1,5,"Timing          Free",245,0x51}});
  next();printf("   %s\n",r.scr().c_str());tryv({{0,250,"Note order    Played",244,0x7E},{0,120,"Note order      Down",244,0x7C},{0,250,"Note order    Played",244,0x7E},{1,90,"Velocity        Full",242,0x57},{1,150,"Velocity        Half",242,0x58},{1,250,"Velocity     Pattern",242,0x59},{1,5,"Velocity      Played",242,0x56}});
  next();printf("   %s\n",r.scr().c_str());tryv({{0,220,"Fill in           On",244,0x7F},{0,20,"Fill in          Off",244,0x7E},{1,220,"Transpose zone    On",251,0x5C},{1,20,"Transpose zone   Off",251,0x5D}});
  next();printf("   %s\n",r.scr().c_str());tryv({{0,120,"Notes to Nova + MIDI",249,0x40},{0,250,"Notes to        MIDI",249,0x20},{0,20,"Notes to        Nova",249,0},{1,35,"MIDI channel       2",-1,0},{1,250,"MIDI channel      16",-1,0},{1,3,"MIDI channel   Input",-1,0}});
  next();printf("   %s\n",r.scr().c_str());tryv({{0,220,"Constant pitch    On",209,0x20},{0,20,"Constant pitch   Off",209,0},{1,220,"Output ranging   Off",209,0x40},{1,20,"Output ranging    On",209,0}});
  ck(!r.led(87)&&r.led(127),"derniere page : seule Page precedente est allumee");next();ck(r.l(0).substr(0,8)=="Constant","on reste sur la derniere page");
  for(int i=0;i<7;i++){r.tap(127);r.run(50);}r.run(200);ck(r.l(0)=="Part 1           ARP","retour a la page 1");
  r.tap(26);r.run(300);ck(r.l(0)=="Part 3           OFF","changer de part : le menu suit");r.tap(24);r.run(300);
  r.tap(81);r.run(300);ck(r.scr()==before,"Menu referme : l'ecran d'origine revient");ck(!r.led(81)&&!r.led(127),"LED eteintes");}
 {T r(f);r.tap(24);r.run(100);r.tap(81);r.run(200);r.at[0]=128;r.turn(0,250);ck(r.l(0)=="Part 1          LOOP","LOOP sans boucle");r.tap(87);r.run(200);printf("   %s\n",r.scr().c_str());ck(r.scr()=="Empty               |Latch + Part 1 = rec","boucle vide : le geste est explique");
  r.combo(0);r.run(200);printf("   %s\n",r.scr().c_str());ck(r.l(0)=="Loop    WAITING NOTE","attend la premiere note");r.note(60,200,300);ck(r.l(0)=="Loop       RECORDING","enregistre");r.note(64,200,300);r.note(67,200,300);r.note(72,200,250);r.combo(0);r.run(200);printf("   %s\n",r.scr().c_str());ck(r.scr()=="Loop 1 bar   PLAYING|Quantise        1/16","elle tourne");
  r.at[1]=128;r.turn(1,240);ck(r.l(1)=="Quantise         1/8","calage 1/8");r.turn(1,10);ck(r.l(1)=="Quantise         Off","calage Off");r.turn(1,120);
  r.combo(0);r.run(200);ck(r.l(0)=="Loop 1 bar     LAYER","couche");r.combo(0);r.run(100);
  r.tap(127);r.run(200);r.at[0]=250;r.turn(0,120);ck(r.on(0)&&r.mut(0)&&r.len(0)&&r.l(1).substr(0,2)=="1A","LOOP > ARP : la boucle se tait, gardee ("+r.scr()+" mut "+std::to_string(r.mut(0))+" on "+std::to_string(r.on(0))+" st "+std::to_string(r.b->r8(S_state))+")");
  r.turn(0,10);ck(!r.on(0)&&r.mut(0)&&r.l(1).substr(0,2)=="1x","ARP > OFF : ["+r.l(1)+"]");r.turn(0,250);ck(!r.on(0)&&!r.mut(0)&&r.l(1).substr(0,2)=="1L","OFF > LOOP : la boucle revient");
  r.tap(90);r.run(300);ck(r.on(0)&&r.mut(0),"bouton On de l'arpegiateur : la boucle se tait ("+r.scr()+" mut "+std::to_string(r.mut(0))+" on "+std::to_string(r.on(0))+")");r.btn(91,1);r.tap(31);r.btn(91,0);r.run(300);ck(!r.on(0)&&!r.mut(0)&&!r.led(90),"Latch + MUTE : la boucle revient, l'arpege s'arrete");
  r.tap(25);r.tap(90);r.run(300);ck(r.on(1)&&!r.mut(0),"arpege sur la part 2, boucle sur la 1");ck(r.l(1).substr(0,5)=="1L 2A","l'ecran montre les deux : ["+r.l(1)+"]");
  r.btn(91,1);r.run(500);printf("   %s\n",r.scr().c_str());ck(r.l(0).substr(0,15)=="Part 2 Quantise"&&r.l(1).substr(0,5)=="1L 2A","page rapide de Latch");r.btn(91,0);r.run(300);
  r.combo(1);r.run(200);ck(!r.on(1),"enregistrer une boucle coupe l'arpege de la part");}
 {T r(f);r.tap(101);r.run(400);auto before=r.scr();r.tap(81);r.run(200);printf("   %s\n",r.scr().c_str());ck(r.scr()=="Program          OFF|Loops in Performance","mode Program");r.turn(0,250);ck(r.l(0)=="Program          ARP"&&r.A(6,250)==0x48,"ARP en Program");r.tap(87);r.run(200);r.at[0]=128;r.turn(0,90);ck(r.l(0)=="Style          Chord"&&r.A(6,240)==0x4D,"style en Program");
  r.tap(127);r.run(100);r.at[0]=250;r.turn(0,5);ck(r.A(6,250)==0x49,"OFF en Program");r.tap(81);r.run(200);ck(r.scr()==before,"referme");}
 for(int k:{36,32,126}){T r(f);r.tap(24);r.run(200);T q(f);(void)q;auto before=r.scr();r.tap(81);r.run(200);r.tap(k);r.run(700);printf("   %d: %s\n",k,r.scr().c_str());ck(r.scr().substr(0,5)==(k==36?"Kbd t":k==32?"Kbd a":"Assig"),"bouton "+std::to_string(k)+" : la page d'origine s'ouvre");r.tap(k);r.run(200);printf("      %s\n",r.scr().c_str());if(r.scr()!=before){r.tap(81);r.run(300);printf("      %s\n",r.scr().c_str());}ck(r.scr()==before,"et se referme");r.tap(81);r.run(200);ck(r.l(0)=="Part 1           OFF","notre menu se rouvre");}
 {T r(f);r.tap(24);r.run(200);r.tap(81);r.run(200);r.tap(112);r.run(300);ck(r.l(0).substr(0,6)=="Filter","un autre menu prend l'ecran : ["+r.l(0)+"]");r.tap(81);r.run(200);ck(r.l(0)=="Part 1           OFF","par-dessus un autre menu");r.tap(81);r.run(200);ck(r.l(0).substr(0,6)=="Filter","il revient");}
 {T r(f);r.tap(24);r.run(200);u32 a=0x5DC39;r.b->w8(a,r.b->r8(a)|0x40);r.b->w8(a+1,0x4C);r.tap(81);r.run(100);r.at[0]=200;r.turn(0,120);r.tap(87);r.run(200);r.at[0]=128;r.turn(0,90);r.turn(1,40);ck(r.b->r8(a+1)==0x4D&&r.b->r8(a+2)==20&&r.A(0,240)==0x4C,"pattern propre a la part : c'est lui qui change ("+r.scr()+")");}
 // what is chosen is what is heard, with the sound's pattern and with the part's own
 for(int own:{0,1}){T r(f);r.tap(24);r.run(200);u32 a=0x5DC39;if(own){r.tap(33);r.run(100);r.tap(87);r.run(80);r.tap(87);r.run(80);r.ev(33,130);r.ev(33,10);r.ev(33,250);r.run(100);r.tap(33);r.run(100);r.b->w8(a+1,0x4C);}r.tap(81);r.run(100);r.at[0]=200;r.turn(0,120);
  auto play=[&]{r.out.clear();r.keyev(60,100);r.run(4);r.keyev(64,100);r.run(4);r.keyev(67,100);r.run(1500);for(int k:{60,64,67})r.keyev(k,0x80);r.run(400);int n=0,two=0;double l=-99;for(auto&e:r.out)if(e.vel&&e.t-r.out[0].t>200){n++;if(e.t-l<6)two++;l=e.t;}return std::pair<int,int>(n,two);};
  auto x=play();r.tap(87);r.run(200);r.at[0]=200;r.turn(0,90);auto y=play();printf("   %s flags %02X own %02X %02X sound %02X\n",r.scr().c_str(),r.b->r8(a),r.b->r8(a+1),r.b->r8(a+2),r.A(0,240));r.at[0]=200;r.turn(0,5);auto z=play();printf("   notes, dont ensemble : %d/%d  %d/%d  %d/%d\n",x.first,x.second,y.first,y.second,z.first,z.second);ck(x.second==0&&y.second>=y.first/2&&z.second==0,own?"accord entendu, pattern de la part":"accord entendu, pattern du son");
  r.tap(87);r.run(200);r.at[0]=200;r.turn(0,49);auto w=play();ck(w.first<z.first*0.7,"1/8 : deux fois moins de notes ("+std::to_string(w.first)+" contre "+std::to_string(z.first)+")");}
 printf("%d echec(s)\n",bad);return bad;}
