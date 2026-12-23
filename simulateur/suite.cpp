#include "rig.hpp"
#include "../looper/sym.h"
#include <cmath>
#include <algorithm>
int bad=0;void ck(bool c,const std::string&n){printf("%s %s\n",c?"OK  ":"FAIL",n.c_str());if(!c)bad++;}
// every note-on has its note-off, per part
bool balanced(const std::vector<Ev>&o){std::map<int,int> m;for(auto&e:o){int k=e.part*128+e.note;if(e.vel)m[k]++;else m[k]--;}for(auto&[k,n]:m)if(n>0){printf("   part %d note %d reste %d\n",k/128+1,k%128,n);for(auto&e:o)if(e.part*128+e.note==k)printf(" %.2f:%d",e.t,e.vel);puts("");return false;}return true;}
std::vector<Ev> ons(const std::vector<Ev>&o,int p){std::vector<Ev> r;for(auto&e:o)if(e.part==p&&e.vel)r.push_back(e);return r;}
int main(int c,char**v){const char*f=v[1];
 {Rig r(f);auto*b=r.b; // six parts chained
  int mel[6][4]={{36,36,43,36},{60,64,67,72},{48,50,52,53},{72,71,69,67},{55,57,59,60},{84,83,81,79}};
  r.combo(0);for(int n:mel[0])r.note(n,250,250);
  for(int p=1;p<6;p++){r.combo(p);r.run(100);double lag=fmod(b->r16(S_pos)%24,24);r.run((24-lag)*20.833);for(int n:mel[p])r.note(n,250,250);}
  r.combo(5);r.run(3000);r.out.clear();r.run(8000);bool all=true,per=true;
  for(int p=0;p<6;p++){auto o=ons(r.out,p);int L=b->r16(S_length+2*p);if(!L||o.size()<4){all=false;printf("   part %d len %d n %zu\n",p+1,L,o.size());continue;}
   double P=L*20.8333;size_t k=b->r16(S_count+2*p);for(size_t i=0;i+k<o.size();i++)if(o[i].note!=o[i+k].note||fabs(o[i+k].t-o[i].t-P)>3)per=false;}
  ck(all,"6 parts bouclent ensemble");ck(per,"chaque boucle se repete a la bonne duree (ecart < 3 ms)");
  // position LEDs
  int step=b->r16(S_pos)/6;r.run(130);step=b->r16(S_pos)/6;ck(b->r8(0x39705)==(1<<(step>>3))&&b->r8(0x39706)==(1<<(step&7)),"LED du pave = pas en cours");
  r.btn(91,1);r.btn(26,1);r.run(1200);r.btn(26,0);r.btn(91,0);r.out.clear();r.run(4500);ck(ons(r.out,2).empty()&&!ons(r.out,1).empty(),"effacer une part laisse tourner les autres");
  r.btn(91,1);r.btn(31,1);r.run(1200);r.btn(31,0);r.btn(91,0);r.out.clear();r.run(3000);ck(ons(r.out,0).empty()&&ons(r.out,5).empty(),"Latch+MUTE arrete tout");
  ck(b->r8(0x39705)==0x01&&b->r8(0x39706)==0x01,"LED du pave rendues a l'OS");}
 for(double late:{-60.,0.,70.,150.}){Rig r(f);auto*b=r.b;r.combo(0);r.btn(91,1);b->ms(1);double t0=r.t();for(int n:{60,62,64,65})r.note(n,200,300);
  double left=2000+late-(r.t()-t0);if(left>0)r.run(left);
  if(late<0){/* stop slightly early: shorten the last gap */}
  r.btn(24,1);r.btn(24,0);r.btn(91,0);size_t s=r.out.size();r.run(6000);auto o=ons(r.out,0);bool ok=b->r16(S_length)==96;double mx=0;
  for(size_t i=4;i+1<o.size();i++)mx=std::max(mx,fabs(o[i+1].t-o[i].t-500));
  double first=o.size()>4?o[4].t-o[0].t:0;ck(ok&&mx<(late>50?late+45:25),"arret a "+std::to_string(int(late))+" ms : 1 mesure, reprise a "+std::to_string(int(first))+" ms");r.btn(91,1);r.btn(24,1);r.run(1200);r.btn(24,0);r.btn(91,0);r.run(100);ck(balanced(r.out),"   aucune note bloquee apres effacement");}
 {Rig r(f);auto*b=r.b;r.combo(0);for(int i=0;i<16;i++)r.note(48+i,300,200);r.run(400);ck(b->r8(S_state)==0&&b->r16(S_length)==384,"fermeture automatique a 4 mesures");
  auto n0=r.out.size();r.run(8000);auto o=ons(std::vector<Ev>(r.out.begin()+n0,r.out.end()),0);ck(o.size()==16,"16 notes par tour ("+std::to_string(o.size())+")");}
 {Rig r(f);auto*b=r.b;r.combo(1);for(int k=0;k<2;k++){for(int n:{60,64,67})r.keyev(n,90);r.run(700);for(int n:{60,64,67})r.keyev(n,0x80);r.run(300);}r.combo(1);r.out.clear();r.run(2000);auto o=ons(r.out,1);ck(o.size()==6,"accords de 3 notes ("+std::to_string(o.size())+" notes par tour)");}
 {Rig r(f);auto*b=r.b;r.combo(0);for(int i=0;i<4;i++)r.note(60,400,100);r.combo(0);r.run(300);r.tap(102);r.run(200);int m=b->r8(0x5c6c4);if(m==2){b->w8(0x5c6c4,1);}r.run(600);r.out.clear();r.run(3000);ck(ons(r.out,0).empty(),"quitter le mode Performance fait taire les boucles");b->w8(0x5c6c4,2);}
 {Rig r(f);auto*b=r.b; // external clock
  b->w8(0x3a688,0x6a);auto clk=[&](int n){for(int i=0;i<n;i++){b->m.periph().receive(0,0xF8);r.run(25);}};b->m.periph().receive(0,0xFA);r.run(5);clk(24);
  r.combo(0);clk(2);for(int i=0;i<4;i++){r.keyev(60+i,100);clk(12);r.keyev(60+i,0x80);clk(12);}r.combo(0);r.out.clear();clk(96);auto o=ons(r.out,0);ck(o.size()==4&&fabs(o[1].t-o[0].t-600)<30,"horloge MIDI externe a 100 BPM ("+std::to_string(o.size())+" notes)");
  // stop the clock while a note sounds
  for(int i=0;i<96&&!b->r16(S_active+2);i++)clk(1);b->m.periph().receive(0,0xFC);r.run(600);bool act=false;for(int i=0;i<16;i++)act|=b->r16(S_active+4*i+2)!=0;ck(!act&&balanced(r.out),"horloge coupee : aucune note ne reste tenue");}
 printf("%d echec(s)\n",bad);return bad;}
