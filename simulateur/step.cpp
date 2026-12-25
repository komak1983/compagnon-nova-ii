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
 // eighths grid
 b->w8(S_qset,12);r.st(5);ck(b->r8(S_qset)==6,"cale a la croche : repasse a la double croche");
 // another part, then out
 r.tap(26);r.run(300);r.loopmode();r.st(6);ck(r.len(2)==96&&r.cnt(2)==1&&r.cnt(0)>=22,"part 3 : sa propre grille");
 r.tap(24);r.run(300);ck(r.leds()!=k0,"retour sur la part 1");
 r.tap(81);r.run(400);ck(!r.led(58)&&!r.led(59),"menu ferme : les boutons de mesure s'eteignent");int cn=r.cnt(0);r.tap(41);r.tap(49);r.run(200);ck(r.cnt(0)==cn,"le pave choisit de nouveau les sons ["+r.scr()+"]");
 // recording with keys still works on top
 r.btn(91,1);r.tap(24);r.btn(91,0);r.run(100);r.keyev(72,100);r.run(200);r.keyev(72,0x80);r.run(300);r.btn(91,1);r.tap(24);r.btn(91,0);r.run(200);ck(r.cnt(0)==cn+1,"une couche jouee par-dessus");
 // full: never beyond 256
 r.tap(81);r.run(200);{int m=0;for(int n:{36,40,43,47,50,53,57,60}){r.keyev(n,100);}for(int s=0;s<16;s++){r.st(s);}for(int k=0;k<3;k++){r.tap(59+k);r.run(80);for(int s=0;s<16;s++)r.st(s);}for(int n:{36,40,43,47,50,53,57,60})r.keyev(n,0x80);m=r.cnt(0);ck(m==256,"plein : "+std::to_string(m)+" notes, pas une de plus");}
 printf("%d echec(s)\n",bad);return bad;}
