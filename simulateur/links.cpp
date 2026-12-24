#include "rig.hpp"
// the wheel tells what it moves, a knob tells its value before the move: ./links looper_os.bin [talk]
static int bad=0;static void ck(bool c,const std::string&n){printf("%s %s\n",c?"OK  ":"FAIL",n.c_str());if(!c)bad++;}
int main(int c,char**v){Rig r(v[1]);auto*b=r.b;r.tap(24);r.run(300);const u32 S=0x5CB46;
 auto pot=[&](int k,int x){u16 w=b->r16(0x39438);b->w8(0x3943C+w,x);b->w8(0x3943D+w,k);w=(w+2)&0x1fe;b->w8(0x39438,w>>8);b->w8(0x39439,w);};
 auto wheel=[&](int x){pot(27,190-x);r.run(12);};
 auto scr=[&]{std::string s;for(int l=0;l<2;l++){for(int i=0;i<20;i++){u8 x=b->r8(0x7f084+l*22+i);s+=x>=32&&x<127?(char)x:' ';}s+='|';}return s;};
 auto is=[&](const std::string&w,const std::string&n){auto s=scr();ck(s==w,n+"  ["+s+"]"+(s==w?"":" voulu ["+w+"]"));};
 for(int o:{33,67,101,28,62,96,212,222,218,228,199,125,131,137,42,76,110,48,82,116,36,70,104,165,175,143,149,155,202,34,68,102,213,223,219,229,200,166,176,214,215,216,217,224,225,226,227})b->w8(S+o,64);
 std::string was=scr();
 wheel(40);r.run(200);is("Wheel> nothing      |                    |","un son sans rien sur la molette");
 r.run(2700);is(was,"l'ecran d'avant revient");
 for(int o:{33,67,101})b->w8(S+o,84);b->w8(S+212,96);b->w8(S+62,60);b->w8(S+213,74);
 wheel(60);r.run(200);is("Wheel>Osc vibrato+20|Wheel>O2 pitch   -04|","deux premieres liaisons");
 r.run(1500);is("Wheel>Filter freq+32|Touch>Filter freq+10|","les suivantes, puis le toucher");
 wheel(80);r.run(1500);is("Wheel>Osc vibrato+20|Wheel>O2 pitch   -04|","puis retour aux premieres");
 wheel(82);wheel(84);wheel(90);
 pot(6,100);r.run(200);{auto s=scr();ck(s.substr(0,20)=="Filter cutoff    050","tourner un bouton reprend l'ecran ["+s+"]");}
 r.run(2600);pot(6,120);r.run(15);pot(6,140);r.run(200);is("Filter cutoff    070|Wh+32 To+10  was 050|","coupure : qui la bouge, et sa valeur d'avant");
 b->w8(S+214,30);b->w8(S+216,70);r.run(2600);pot(6,160);r.run(200);is("Filter cutoff    080|E2-34 L1+06 Wh+32 ..|","quatre sources");
 b->w8(S+224,73);r.run(100);pot(10,60);r.run(200);is("Filter resonance 030|E2+09        was "+[&]{char t[8];snprintf(t,8,"%03d",0);return std::string(t);}()+"|","resonance");
 pot(10,90);r.run(200);is("Filter resonance 045|E2+09        was 000|","on garde la valeur du depart tant qu'on tourne");
 r.run(200);pot(0,60);r.run(200);is("Env 2 attack     030|             was 000|","une enveloppe");
 pot(7,60);r.run(200);{auto s=scr();ck(s.substr(21,7)=="(cents)","une ligne deja prise reste telle quelle ["+s+"]");}
 pot(4,60);r.run(200);is("Env 2 decay      030|             was 000|","apres une ligne prise");
 r.run(2500);pot(4,200);r.run(200);is("Env 2 decay      101|             was 030|","nouveau geste, nouvelle valeur d'avant");
 wheel(20);r.run(200);r.tap(25);r.run(300);{auto s=scr();ck(s.substr(0,5)!="Wheel","un bouton rend l'ecran ["+s+"]");}
 printf("%d echec(s)\n",bad);return bad;}
