#include <map>
#include "rig.hpp"
#include "../looper/sym.h"
// the step sequencer on the keypad: ./step looper_os.bin
static int bad=0;static void ck(bool c,const std::string&n){printf("%s %s\n",c?"OK  ":"FAIL",n.c_str());if(!c)bad++;}
struct T:Rig{T(const char*f):Rig(f){}
 int len(int p){return b->r16(S_length+2*p);}int cnt(int p){return b->r16(S_count+2*p);}
 std::string scr(){std::string s;for(int l=0;l<2;l++){for(int i=0;i<20;i++){u8 x=b->r8(0x7f084+l*22+i);s+=x>=32&&x<127?(char)x:' ';}s+='|';}return s;}
 bool led(int k){return b->r8(0x39700+k/8)>>(k%8)&1;}
 std::string leds(){std::string s;for(int i=0;i<16;i++)s+=led(40+i)?'#':'.';s+=' ';for(int i=58;i<62;i++)s+=led(i)?'#':'.';return s;}
 // the lights without the running one: what stays the same for a whole turn
 std::string steady(int ms=2200){std::string a;int n[16]={},m=0;for(double e=t()+ms;t()<e;m++){run(9);for(int i=0;i<16;i++)n[i]+=led(40+i);}for(int i=0;i<16;i++)a+=n[i]*2>m?'#':'.';return a;}
 std::string ev(int p){std::string s;for(int i=0;i<cnt(p);i++){u32 a=S_events+p*2048+8*i;char t[50];sprintf(t,"%d:%d/%d ",b->r16(a),b->r8(a+4),b->r16(a+6));s+=t;}return s;}
 void pot(int k,int x){u16 w=b->r16(0x39438);b->w8(0x3943C+w,x);b->w8(0x3943D+w,k);w=(w+2)&0x1fe;b->w8(0x39438,w>>8);b->w8(0x39439,w);run(12);}
 void loopmode(){for(int x=128;x<250;x+=9)pot(32,x);run(200);}
 void st(int s){tap(s<8?40+s:48+s-8);run(60);}
};
int main(int c,char**v){T r(v[1]);auto*b=r.b;
 r.tap(24);r.run(200);std::string k0=r.leds();auto s0=r.scr();r.tap(81);r.run(200);r.loopmode();printf("   %s %s\n",r.scr().c_str(),r.leds().c_str());
 ck(r.scr().substr(0,20)=="Part 1          LOOP","part 1 en LOOP");
 auto n0=r.b->midi_out.size();
 r.st(0);ck(r.len(0)==96&&r.ev(0)=="0:60/5 ","premier pas : une mesure, un do ["+r.ev(0)+"]");printf("   %s\n",r.scr().c_str());ck(r.scr().substr(0,11)=="Step 01 C3 ","l'ecran nomme la note");
 r.st(4);r.st(8);r.st(12);auto q=r.steady();ck(q=="#...#...#...#...","quatre temps allumes : "+q);
 r.st(4);q=r.steady();ck(q=="#.......#...#..."&&r.cnt(0)==3,"un pas allume s'eteint : "+q+" ["+r.ev(0)+"]");
 // a chord held
 r.keyev(64,90);r.keyev(67,80);r.st(2);r.keyev(64,0x80);r.keyev(67,0x80);ck(r.cnt(0)==5,"accord tenu + pas : "+r.ev(0));r.run(100);r.st(3);ck(r.cnt(0)==7,"le meme accord au pas suivant, touches lachees : "+r.ev(0));printf("   %s\n",r.scr().c_str());ck(r.scr().substr(8,5)=="E3 G3","ses notes a l'ecran");
 r.st(3);ck(r.cnt(0)==5,"l'accord s'efface d'un coup");
 // long note
 r.btn(42,1);r.run(50);r.tap(45);r.btn(42,0);r.run(60);ck(r.ev(0).find("12:64/23")!=std::string::npos&&r.ev(0).find("12:67/23")!=std::string::npos,"pas 3 tenu + pas 6 : la note dure quatre pas : "+r.ev(0));
 r.run(1700);ck(r.scr().substr(0,20)=="Part 1          LOOP","l'ecran revient a la page");
 // bars
 r.tap(59);r.run(100);ck(r.len(0)==192&&r.cnt(0)==10,"bouton 90 : deux mesures, recopiees : "+r.ev(0));{auto l=r.leds();ck(l[18]=='#',"mesure 2 montree : "+l);}
 q=r.steady(4400);ck(q=="#.#.....#...#...","memes pas dans la mesure 2 : "+q);r.keyev(48,100);r.keyev(48,0x80);r.st(15);ck(r.ev(0).find("186:48/5")!=std::string::npos,"dernier pas de la mesure 2");
 r.tap(61);r.run(100);ck(r.len(0)==384&&r.cnt(0)==22,"bouton 110 : quatre mesures");r.tap(58);r.run(100);
 // what is played is what is written
 {std::vector<std::string> on;double t0=r.t();auto&cp=b->m.cpu();int n=0;std::map<int,int> h;while(r.t()<t0+8000){if(cp.pc()==0x11868&&(cp.er(6)>>8&0xff)&&(cp.er(6)>>24&0xf0)==0x90){n++;h[cp.er(6)>>16&0xff]++;}b->step();}printf("   %d notes en 8 s :",n);for(auto&[a,x]:h)printf(" %d x%d",a,x);puts("");ck(n>=20&&n<=24&&h.count(48)&&h.count(64),"les notes ecrites sont jouees");}
 // a step's own settings: held + Data 1, Data 2, any knob of the sound
 {int P=0x5CB46;auto lane=[&](int l,int t){return b->r8(S_lanes+l*384+t);};auto all=[&]{std::string s;for(int t=0;t<96;t+=6){char q[8];sprintf(q,"%02x ",lane(0,t));s+=q;}return s;};
  r.tap(26);r.run(200);r.loopmode();r.keyev(60,100);r.keyev(60,0x80);r.run(30);for(int s:{0,4,8,12})r.st(s);P+=2*0x11E;int L=2*8*384;auto ln=[&](int t){return b->r8(S_lanes+L+t);};
  r.btn(44,1);r.pot(32,60);r.pot(32,80);r.run(100);printf("   %s\n",r.scr().c_str());ck(r.ev(2).size()&&b->r8(S_events+2*2048+8+5)==40,"pas 5 tenu + Data 1 : force 40");ck(r.scr().substr(0,20)=="Step 05 v040 len083%","l'ecran le dit");r.pot(33,250);r.run(100);ck(b->r16(S_events+2*2048+8+6)==26,"+ Data 2 : longueur");r.btn(44,0);r.run(100);ck(r.cnt(2)==4,"lache : le pas reste");
  int c0=40;r.pot(6,2*c0);r.run(500);c0=b->r8(P+211);printf("   coupure du son : %d\n",c0);
  r.btn(48,1);r.run(900);for(int x=2*c0+6;x<=200;x+=6)r.pot(6,x);r.run(200);printf("   %s\n",r.scr().c_str());ck(r.scr().substr(0,13)=="Filter cutoff","pas 9 tenu + Cutoff : l'ecran montre la valeur");int v=100;for(int i=0;i<8&&ln(48)!=100&&ln(48)!=101;i++)r.run(5);v=ln(48);r.btn(48,0);r.run(200);
  auto dump=[&]{std::string s;for(int t=0;t<96;t+=6){char q[8];int x=ln(t);sprintf(q,x==255?"-- ":"%d ",x);s+=q;}return s;};
  ck(ln(48)==v&&ln(54)==0x80&&v>80,"la valeur est au pas 9, le repos au pas 10 : "+dump());ck(b->r8(S_lbase+16)==c0,"au repos : la valeur d'avant ("+std::to_string(b->r8(S_lbase+16))+")");ck(r.cnt(2)==4,"le pas garde sa note");
  // the engine really gets them, in place
  auto&cp=b->m.cpu();auto seen=[&](int ms){std::map<int,int> h;double e=r.t()+ms;u32 lp=0;while(r.t()<e){if(cp.pc()==0xC564&&lp!=0xC564){int st=cp.er(6)>>24&255,cc=cp.er(6)>>16&255,x=cp.er(6)>>8&255;if(st==0xB2)h[cc*1000+x]++;}lp=cp.pc();b->step();}return h;};
  {auto h=seen(2100);std::string s;for(auto&[k,n]:h)s+=std::to_string(k/1000)+"="+std::to_string(k%1000)+" x"+std::to_string(n)+"  ";ck(h.size()==2,"a chaque tour : la valeur puis le retour : "+s);}
  // neighbour step
  r.btn(49,1);r.run(900);r.pot(6,190);r.pot(6,60);r.pot(6,50);r.run(100);r.btn(49,0);r.run(200);ck(ln(48)==v&&ln(54)==25&&ln(60)==0x80,"le pas d'a cote a la sienne : "+dump());
  // a second knob, new rest value when the knob is turned alone
  r.pot(6,100);r.pot(6,110);r.run(100);ck(b->r8(S_lbase+16)==55,"bouton tourne seul : nouveau repos ("+std::to_string(b->r8(S_lbase+16))+")");
  r.btn(40,1);r.run(500);r.pot(10,90);r.pot(10,120);r.run(100);r.btn(40,0);r.run(100);ck(b->r16(S_lcode+32+2)&&b->r8(S_lanes+L+384)==60,"deuxieme bouton, autre piste");
  r.st(8);ck(ln(48)==0x80&&r.cnt(2)==3,"pas 9 vide : ses reglages partent avec : "+dump());
  r.tap(59);r.run(100);ck(ln(54+96)==25&&ln(60+96)==0x80,"mesure 2 : les reglages sont recopies");
  r.tap(24);r.run(300);}
 // eighths grid
 b->w8(S_qset,12);r.st(5);ck(b->r8(S_qset)==6,"cale a la croche : repasse a la double croche");
 // another part, then out
 r.tap(28);r.run(300);r.loopmode();r.st(6);ck(r.len(4)==96&&r.cnt(4)==1&&r.cnt(0)>=22,"part 5 : sa propre grille");
 r.tap(24);r.run(300);ck(r.leds()!=k0,"retour sur la part 1");
 r.tap(81);r.run(400);ck(!r.led(58)&&!r.led(59),"menu ferme : les boutons de mesure s'eteignent");int cn=r.cnt(0);r.tap(41);r.tap(49);r.run(200);ck(r.cnt(0)==cn,"le pave choisit de nouveau les sons ["+r.scr()+"]");
 // recording with keys still works on top
 r.btn(91,1);r.tap(24);r.btn(91,0);r.run(100);r.keyev(72,100);r.run(200);r.keyev(72,0x80);r.run(300);r.btn(91,1);r.tap(24);r.btn(91,0);r.run(200);ck(r.cnt(0)==cn+1,"une couche jouee par-dessus");
 // full: never beyond 256
 r.tap(81);r.run(200);{int m=0;for(int n:{36,40,43,47,50,53,57,60}){r.keyev(n,100);}for(int s=0;s<16;s++){r.st(s);}for(int k=0;k<3;k++){r.tap(59+k);r.run(80);for(int s=0;s<16;s++)r.st(s);}for(int n:{36,40,43,47,50,53,57,60})r.keyev(n,0x80);m=r.cnt(0);ck(m==256,"plein : "+std::to_string(m)+" notes, pas une de plus");}
 // swing and transpose, from their page
 {T r(v[1]);auto*b=r.b;r.tap(24);r.run(200);r.tap(81);r.run(200);r.loopmode();r.keyev(60,100);r.keyev(60,0x80);for(int s=0;s<16;s++)r.st(s);
  auto heard=[&](int ms){std::map<int,int> h;std::map<int,int> n;while(b->r16(S_pos)%96!=3)b->step();/* a whole bar, from between two steps */double t0=r.t();auto&cp=b->m.cpu();while(r.t()<t0+ms){if(cp.pc()==0x11868&&(cp.er(6)>>8&0xff)&&(cp.er(6)>>24&0xf0)==0x90){static double last=-9;if(r.t()-last>1){h[b->r16(S_pos)%12]++;n[cp.er(6)>>16&0xff]++;}last=r.t();/* an interrupt may stop on this very instruction and come back to it */}b->step();}std::string s;for(auto&[a,x]:h)s+=std::to_string(a)+"x"+std::to_string(x)+" ";s+="| ";for(auto&[a,x]:n)s+=std::to_string(a)+"x"+std::to_string(x)+" ";return s;};
  auto a=heard(2000);ck(a=="0x8 6x8 | 60x16 ","sans swing : seize notes bien droites ["+a+"]");
  r.tap(87);r.run(200);r.tap(87);r.run(200);printf("   %s\n",r.scr().c_str());ck(r.scr()=="Swing            Off|Loop transpose  None|","page Swing");
  auto turn=[&](int k,int x){for(int q:{128,100})r.pot(k,q);r.pot(k,x);r.run(100);};
  turn(32,160);ck(r.scr().substr(0,20)=="Swing        Triplet","triolet ["+r.scr()+"]");a=heard(2000);ck(a=="0x8 8x8 | 60x16 ","un pas sur deux arrive deux battements plus tard ["+a+"]");
  turn(32,250);a=heard(2000);ck(a=="0x8 9x8 | 60x16 ","Hard : trois ["+a+"]");turn(32,96);a=heard(2000);ck(a=="0x8 7x8 | 60x16 ","Light : un ["+a+"]");
  turn(33,205);ck(r.scr().substr(21,20)=="Loop transpose    +8","transpose ["+r.scr()+"]");a=heard(2000);ck(a=="0x8 7x8 | 68x16 ","la boucle monte de huit demi-tons ["+a+"]");turn(33,128);turn(32,10);a=heard(2000);ck(a=="0x8 6x8 | 60x16 ","tout revient droit ["+a+"]");}
 printf("%d echec(s)\n",bad);return bad;}
