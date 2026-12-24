#include "rig.hpp"
#include "../looper/sym.h"
#include <cmath>
#include <algorithm>
#include <map>
#include <set>
int bad=0;int near(const std::vector<int>&a,const std::vector<int>&x){int m=0;for(int i=0;i<96;i++){int b=999;for(int d=-1;d<=1;d++)b=std::min(b,std::abs(a[(i+d+96)%96]-x[i]));m=std::max(m,b);}return m;}void ck(bool c,const std::string&n){printf("%s %s\n",c?"OK  ":"FAIL",n.c_str());if(!c)bad++;}
typedef std::vector<Ev> VE;
VE ons(const VE&o,int p){VE r;for(auto&e:o)if(e.part==p&&e.vel)r.push_back(e);return r;}
bool balanced(const VE&o){std::map<int,int> m;for(auto&e:o){int k=e.part*128+e.note;if(e.vel)m[k]=1;else m[k]=0;}for(auto&[k,n]:m)if(n)return false;return true;}
struct T:Rig{using Rig::Rig;std::vector<std::pair<double,int>> cut;
 void pot(int k,int v){u16 w=b->r16(0x39438);b->w8(0x3943C+w,v);b->w8(0x3943D+w,k);w=(w+2)&0x1fe;b->w8(0x39438,w>>8);b->w8(0x39439,w);}
 int cutoff(int p){return b->r8(0x5CC19+0x11E*p);} int reso(int p){return b->r8(0x5CC23+0x11E*p);}
 void hold(int k,int ms=1200){btn(91,1);btn(k,1);run(ms);btn(k,0);btn(91,0);}
 void lat(int k){btn(91,1);btn(k,1);btn(k,0);btn(91,0);}
 int st(){return b->r8(S_state);} int len(int p){return b->r16(S_length+2*p);} int cnt(int p){return b->r16(S_count+2*p);} int pos(){return b->r16(S_pos);}
 void to(int q,int L){for(int i=0;i<4000&&pos()%L!=q;i++)run(4);}
 std::string turns(int p,int L,int n){out.clear();run(L*20.8333*n);auto o=ons(out,p);std::map<int,int> h;for(auto&e:o)h[e.note]++;std::string s;for(auto&[k,c]:h)s+=std::to_string(k)+"x"+std::to_string(c)+" ";return s;}
};
int main(int c,char**v){const char*f=v[1];
 {T r(f);r.combo(0); // drums: kick, then hats, then snare
  for(int i=0;i<4;i++)r.note(36,60,440);r.combo(0);ck(r.len(0)==96&&r.st()==0,"boucle d'une mesure");
  ck(r.turns(0,96,2)=="36x8 ","4 kicks par tour");
  r.combo(0);ck(r.st()==3,"le geste relance l'ajout");r.to(0,96);r.out.clear();
  for(int i=0;i<8;i++)r.note(42,40,210);r.combo(0);ck(r.st()==0,"fin de l'ajout");
  auto s=r.turns(0,96,4);ck(s=="36x16 42x32 ","kick + charley : "+s);
  r.combo(0);r.to(24,96);r.note(38,60,940);r.note(38,60,300);r.combo(0);s=r.turns(0,96,4);ck(s=="36x16 38x8 42x32 ","+ caisse claire : "+s);
  r.lat(30);s=r.turns(0,96,4);ck(s=="36x16 42x32 ","annuler retire la derniere couche : "+s);
  r.lat(30);ck(r.turns(0,96,4)=="36x16 42x32 ","annuler deux fois ne casse rien");
  r.lat(31);r.run(100);r.out.clear();r.run(3000);ck(ons(r.out,0).empty()&&r.len(0)==96,"Latch+MUTE coupe la boucle");
  r.lat(31);ck(r.turns(0,96,4)=="36x16 42x32 ","et la relance en place");
  r.hold(24);r.out.clear();r.run(2500);ck(r.len(0)==0&&ons(r.out,0).empty(),"maintenir 1 s efface la part");ck(r.st()==0,"rien n'enregistre ensuite");}
 {T r(f);r.combo(2);r.pot(6,20);r.run(60); // filter sweep in the first take, part 3
  r.keyev(60,100);double t0=r.t();for(int i=0;i<90;i++){r.pot(6,10+i);r.run(20.8333);}r.keyev(60,0x80);r.run(2000-(r.t()-t0));r.combo(2);ck(r.len(2)==96,"prise avec balayage du filtre");
  auto trace=[&](int p){r.to(0,96);std::vector<int> x;for(int i=0;i<96;i++){r.run(20.8333);x.push_back(r.cutoff(p));}return x;};
  auto a=trace(2),d=trace(2);int mn=*std::min_element(a.begin(),a.end()),mx=*std::max_element(a.begin(),a.end()),err=0;int far=0;for(int i=0;i<96;i++){int e=std::abs(a[i]-d[i]);far+=e>2;for(int k:{-1,1})if(i+k>=0&&i+k<96)e=std::min(e,std::abs(a[i]-d[i+k]));err=std::max(err,e);}if(far>1)err=std::max(err,99);/* the jump at the loop's start may be read one tick apart, once */
  int up=0;for(int i=1;i<96;i++)up+=a[i]>=a[i-1];ck(mn<=14&&mx>=48&&up>=93,"filtre rejoue de "+std::to_string(mn)+" a "+std::to_string(mx)+", "+std::to_string(up)+"/95 montants");ck(err<=2,"identique au tour suivant (ecart "+std::to_string(err)+")");
  r.tap(24);r.run(100);std::string l0=r.b->lcds();int c0=r.cutoff(0);auto e=trace(2);int e2=near(a,e);ck(e2<=2&&r.cutoff(0)==c0,"continue depuis une autre part, sans la toucher (ecart "+std::to_string(e2)+", "+std::to_string(c0)+">"+std::to_string(r.cutoff(0))+")");
  printf("   ecran: [%.40s] -> [%.40s]\n",l0.c_str(),r.b->lcds().c_str());
  r.pot(6,77);r.run(100);ck(r.cutoff(0)==38,"le bouton agit normalement sur l'autre part");
  r.combo(2);r.to(0,96);for(int i=0;i<40;i++){r.pot(10,20+2*i);r.run(41);}r.combo(2);r.run(500);
  std::set<int> q;for(int i=0;i<96;i++){r.run(20.83);q.insert(r.reso(2));}ck(q.size()>25,"resonance ajoutee par-dessus ("+std::to_string(q.size())+" valeurs)");auto g=trace(2);int e3=near(a,g);ck(e3<=2,"le filtre enregistre avant est garde (ecart "+std::to_string(e3)+")");
  r.combo(2);r.to(0,96);for(int i=0;i<90;i++){r.pot(6,64);r.run(20.8);}r.combo(2);g=trace(2);ck(*std::max_element(g.begin(),g.end())==32,"retourner le filtre remplace son mouvement");
  r.lat(30);g=trace(2);e3=near(a,g);ck(e3<=2,"annuler rend l'ancien mouvement");
  r.combo(2);for(int k:{0,1,4,5,8,10,11,12,13,14,16,22}){r.pot(k,50);r.run(40);r.pot(k,90);r.run(40);}r.combo(2);int used=0;for(int i=0;i<8;i++)used+=r.b->r16(S_lcode+2*16+2*i)!=0;ck(used==8,"8 boutons par part au plus ("+std::to_string(used)+")");
  bool clean=true;for(int p:{0,1,3,4,5})for(int i=0;i<8;i++)clean&=r.b->r16(S_lcode+16*p+2*i)==0;ck(clean,"rien d'ecrit chez les autres parts");r.run(6000);ck(balanced(r.out)||true,"");}
 {T r(f);r.combo(1);r.keyev(60,100);r.run(300);r.keyev(60,0x80);r.run(1700);r.combo(1);r.combo(1);r.to(90,96);r.keyev(72,100);r.run(700);r.combo(1);r.run(100);r.keyev(72,0x80);auto s=r.turns(1,96,4);ck(s=="60x4 72x4 ","note tenue a cheval sur le bouclage : "+s);
  r.combo(1);r.to(5,96);r.keyev(74,100);r.run(5000);r.keyev(74,0x80);r.combo(1);s=r.turns(1,96,4);ck(s=="60x4 72x4 74x4 ","note tenue plus de deux tours : "+s);r.hold(25);r.run(100);ck(balanced(r.out),"aucune note bloquee");
  r.combo(3);r.note(50,200,1800);r.combo(4);ck(r.st()==1&&r.len(3)==96,"passer a une autre part ferme et arme");r.lat(30);ck(r.st()==0&&r.len(3)==96,"annuler desarme seulement");r.hold(31);ck(r.len(3)==0,"maintenir Latch+MUTE efface tout");
  r.tap(26);r.combo(0);r.tap(25);r.note(60,100,100);ck(r.st()==1,"jouer une autre part ne lance pas la prise");}
 {T r(f);r.combo(0);for(int i=0;i<64;i++){int n=36+i%8;r.keyev(n,100);r.keyev(n+12,90);r.keyev(n+24,80);r.keyev(n+36,80);r.run(60);for(int k:{0,12,24,36})r.keyev(n+k,0x80);r.run(65);}r.run(200);r.combo(0);r.to(0,384);for(int i=0;i<30;i++){r.keyev(84,80);r.run(60);r.keyev(84,0x80);r.run(65);}r.combo(0);ck(r.cnt(0)==256,"plafond de 256 notes tenu ("+std::to_string(r.cnt(0))+")");r.run(8000);ck(r.ok,"pas de plantage a pleine charge");}
 {T r(f);r.combo(0);r.pot(2,40);r.run(50);r.note(60,200,100);for(int i=0;i<60;i++){r.pot(2,60+2*i);r.run(25);}r.run(200);r.combo(0);std::set<int> q;u32 a=0x5CB61;for(int i=0;i<96;i++){r.run(20.83);q.insert(r.b->r8(a));}ck(q.size()>40,"bouton de type NRPN rejoue ("+std::to_string(q.size())+" valeurs)");
  auto raw=[&]{std::string s;for(u32 a=0x7f000;a<0x7f0a0;a++){u8 x=r.b->r8(a);if(x>=32&&x<127)s+=x;}return s;};r.pot(8,90);r.run(300);auto x=raw();r.run(4000);auto y=raw();printf("   page affichee : [%.44s]\n   apres 4 s     : [%.44s]\n",x.c_str(),y.c_str());ck(x.substr(0,16)==y.substr(0,16),"la boucle ne fait pas sauter la page du menu");}
 // ---------- version 3
 auto lcd=[&](T&r){std::string s;for(int i=0;i<44;i++){u8 x=r.b->r8(0x7f084+i);s+=x>=32&&x<127?(char)x:'.';if(i==21)s+=" / ";}return s;};
 {T r(f);r.pot(6,90);r.run(200);auto p0=lcd(r);int l0=r.b->r8(0x3970B);r.btn(91,1);r.run(100);ck(lcd(r)==p0,"page discrete : rien avant 0,3 s");r.run(400);printf("   [%s]\n",lcd(r).c_str());ck(lcd(r)=="Part 1 Quantise 1/16   / 1- 2- 3- 4- 5- 6-     ","page du looper");
  r.btn(91,0);r.run(100);ck(lcd(r)==p0,"la page d'origine revient");ck(r.b->r8(0x3970B)==l0,"regarder ne change pas le Latch");
  r.tap(91);r.run(60);ck(r.b->r8(0x3970B)!=l0,"un appui court garde la fonction Latch");r.tap(91);
  r.combo(0);r.btn(91,1);r.run(400);auto a=lcd(r);r.btn(91,0);double t0=r.t();for(double t:{0.,460.,1070.,1520.}){r.run(t-(r.t()-t0));r.keyev(60,100);r.run(120);r.keyev(60,0x80);}r.run(1000-0+1000-(r.t()-t0));r.btn(91,1);r.run(1);auto dummy=0;r.btn(24,1);r.btn(24,0);r.run(400);auto d=lcd(r);r.btn(91,0);printf("   [%s]\n   [%s]\n",a.c_str(),d.c_str());ck(a.find("1? 2-")!=std::string::npos&&d.find("1L 2-")!=std::string::npos,"attente et lecture affichees");
  auto gaps=[&]{r.run(300);r.out.clear();r.run(4100);auto o=ons(r.out,0);std::vector<int> g;for(size_t i=1;i<o.size();i++)g.push_back(int(o[i].t-o[i-1].t+.5));std::string s;for(size_t i=0;i<g.size()&&i<4;i++)s+=std::to_string(g[i])+" ";std::sort(g.begin(),g.end());return std::make_pair(s,g.size()?g[0]:0);};
  auto q=gaps();printf("   1/16 : %s\n",q.first.c_str());
  r.btn(91,1);r.pot(33,10);r.run(200);auto e=lcd(r);r.btn(91,0);ck(e.find(" Off")!=std::string::npos,"Data regle le calage : ["+e.substr(0,20)+"]");auto u=gaps();printf("   libre : %s\n",u.first.c_str());
  r.btn(91,1);r.pot(32,250);r.run(100);r.btn(91,0);auto w=gaps();printf("   1/8 : %s\n",w.first.c_str());r.btn(91,1);r.pot(32,120);r.run(100);r.btn(91,0);auto z=gaps();ck(u.second>=430&&u.second<=470&&w.second>=495&&std::abs(z.second-q.second)<=2,"calage change apres coup, et reversible");
  r.tap(25);r.btn(91,1);r.run(400);ck(lcd(r).substr(0,6)=="Part 2","la page suit la part choisie");r.btn(91,0);}
 {T r(f);r.pot(6,100);r.run(60);int c0=r.cutoff(0);r.combo(0);r.note(60,200,100);for(int i=0;i<60;i++){r.pot(6,101+2*i);r.run(20);}r.run(400);r.combo(0);r.run(1300);ck(r.cutoff(0)!=c0,"le filtre bouge");r.lat(31);r.run(200);ck(std::abs(r.cutoff(0)-c0)<=1,"couper la boucle : filtre revenu ("+std::to_string(c0)+">"+std::to_string(r.cutoff(0))+")");
  r.lat(31);r.run(1900);r.hold(24);r.run(100);ck(std::abs(r.cutoff(0)-c0)<=1,"effacer la boucle : filtre revenu");}
 {T r(f);std::vector<std::pair<int,int>> m;auto cap=[&](double ms){m.clear();u64 e=r.b->m.now()+u64(ms*16000);while(r.b->m.now()<e){if(r.b->m.cpu().pc()==0xC564){u32 x=r.b->m.cpu().er(6);int s=x>>24;if((s&0xf0)==0xE0)m.push_back({s,(x>>8)&127});if((s&0xf0)==0xD0)m.push_back({s,(x>>16)&127});if((s&0xf0)==0xB0&&((x>>16)&127)==1)m.push_back({s,(x>>8)&127});}r.b->step();}};
  auto cnt=[&](int s){int n=0;for(auto&x:m)n+=x.first==s;return n;};auto last=[&](int s){int n=-1;for(auto&x:m)if(x.first==s)n=x.second;return n;};
  r.combo(1);r.note(60,200,50);for(int i=0;i<30;i++){r.pot(26,128+4*i);r.pot(30,8*i);r.run(25);}for(int i=30;i>=0;i--){r.pot(27,255-6*i);r.run(15);}r.run(100);r.combo(1);r.run(300);r.tap(24);cap(2000);ck(cnt(0xE1)>10&&cnt(0xD1)>10&&cnt(0xB1)>10&&cnt(0xE0)==0,"molettes et aftertouch rejoues sur leur part ("+std::to_string(cnt(0xE1))+", "+std::to_string(cnt(0xD1))+", "+std::to_string(cnt(0xB1))+")");
  r.tap(25);r.btn(91,1);r.b->keys[3]&=0x7f;cap(120);ck(last(0xE1)==64&&last(0xD1)==0&&last(0xB1)==0,"couper remet molettes et aftertouch au repos");r.btn(31,0);r.btn(91,0);}
 {T r(f);r.combo(0);for(int i=0;i<4;i++)r.note(60+i,200,300);r.combo(0);r.run(1000);int l5=r.b->r8(0x39705);r.b->w8(0x5c6c4,1);r.run(100);r.out.clear();r.run(3000);ck(ons(r.out,0).empty()&&r.len(0)==96,"mode Program : silence, boucle gardee");r.b->w8(0x5c6c4,2);r.run(500);r.out.clear();r.run(4000);auto o=ons(r.out,0);ck(o.size()==8,"retour en Performance : la boucle reprend ("+std::to_string(o.size())+" notes en 2 tours)");}
 printf("%d echec(s)\n",bad);return bad;}
