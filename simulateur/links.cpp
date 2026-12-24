#include "rig.hpp"
// the wheel tells what it moves, a knob tells its value before the move: ./links looper_os.bin [talk]
static int bad=0;static void ck(bool c,const std::string&n){printf("%s %s\n",c?"OK  ":"FAIL",n.c_str());if(!c)bad++;}
int main(int c,char**v){Rig r(v[1]);auto*b=r.b;
 {r.run(250);auto on=[&]{return b->r8(0x7f084+2)!=32&&b->r8(0x7f084+2)<32&&b->r8(0x7f09a+2)<32;};ck(on(),"le logo a l'allumage");r.run(3500);ck(!on(),"puis l'ecran normal");}
 r.tap(24);r.run(300);const u32 S=0x5CB46;
 auto pot=[&](int k,int x){u16 w=b->r16(0x39438);b->w8(0x3943C+w,x);b->w8(0x3943D+w,k);w=(w+2)&0x1fe;b->w8(0x39438,w>>8);b->w8(0x39439,w);};
 auto wheel=[&](int x){pot(27,190-x);r.run(12);};
 auto scr=[&]{std::string s;for(int l=0;l<2;l++){for(int i=0;i<20;i++){u8 x=b->r8(0x7f084+l*22+i);s+=x>=32&&x<127?(char)x:' ';}s+='|';}return s;};
 auto pic=[&](const std::string&n){bool k=true;for(int i=0;i<20;i++)k&=b->r8(0x7f09a+i)==1+i;ck(k,n+" : dessin");r.run(1500);};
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
 r.run(200);pot(0,60);r.run(200);pic("Env 2");is("Env 2 attack     030|             was 000|","une enveloppe");
 pot(7,60);r.run(200);{auto s=scr();ck(s.substr(21,7)=="(cents)","une ligne deja prise reste telle quelle ["+s+"]");}
 pot(4,60);r.run(200);pic("Env 2");is("Env 2 decay      030|             was 000|","apres une ligne prise");
 r.run(2500);pot(4,200);r.run(200);pic("Env 2");is("Env 2 decay      101|             was 030|","nouveau geste, nouvelle valeur d'avant");
 wheel(20);r.run(200);r.tap(25);r.run(300);{auto s=scr();ck(s.substr(0,5)!="Wheel","un bouton rend l'ecran ["+s+"]");}
 r.tap(24);r.run(300);
 for(int o:{29,63,97,214,224,126,132,138,43,77,111,49,83,117,37,71,105,144,150,156,203,164})for(int i=0;i<4;i++)if(o!=164||i==0)b->w8(S+o+i,64);b->w8(S+174,64);
 b->w8(S+214,30);for(int o:{29,63,97})b->w8(S+o,71);b->w8(S+163+2,64);b->w8(S+166,64);b->w8(S+164,80);
 r.run(2600);pot(4,60);r.run(200);pic("Env 2");{auto s=scr();ck(s.substr(0,11)=="Env 2 decay"&&s.substr(34,3)=="was","enveloppe 2, d'abord sa valeur d'avant ["+s+"]");}
 r.run(1500);is("Env 2 decay      030|moves Filter freq-34|","puis ce qu'elle bouge");r.run(1500);is("Env 2 decay      030|moves Osc pitch  +07|","la suite");
 r.run(1500);pic("et on revient au debut");{auto s=scr();ck(s.substr(34,3)=="was","puis la valeur ["+s+"]");}
 pot(5,60);r.run(200);pic("LFO 1");{auto s=scr();ck(s.substr(0,11)=="LFO 1 speed"&&s.substr(21,6)=="E3+16 ","vitesse du LFO 1 : ce qui la bouge ["+s+"]");}
 r.run(1500);is("LFO 1 speed      030|moves nothing       |","et ce que le LFO bouge");
 b->w8(S+215,70);b->w8(S+216,71);r.run(2600);pot(6,60);r.run(200);is("Filter cutoff    030|E2-34 E3+06 L1+07 ..|","coupure, quatre sources");r.run(1500);is("Filter cutoff    030|Wh+32 To+10         |","les suivantes");
 r.run(25000);{auto s=scr();ck(s.substr(21,3)=="E2-","au bout d'un moment l'ecran se pose ["+s+"]");}
 r.tap(25);r.run(3000);{auto s=scr();ck(s.substr(0,6)!="Filter","changer de page l'arrete ["+s+"]");}r.tap(24);r.run(300);
 for(int o:{33,67,101})b->w8(S+o,84);b->w8(S+212,96);b->w8(S+62,60);was=scr();{for(int o:{34,68,102})b->w8(S+o,64);b->w8(S+213,74);auto w=scr();auto touch=[&](int x){pot(30,x);r.run(12);};
  touch(200);r.run(300);touch(0);r.run(500);is(w,"un appui bref en jouant ne change pas l'ecran");
  touch(200);r.run(3500);is("Touch>Filter freq+10|                    |","touches tenues enfoncees : ce que fait l'appui, tant qu'il dure");
  touch(0);r.run(2900);is(w,"relachees : l'ecran d'avant revient");
  b->w8(S+213,64);touch(200);r.run(900);is("Touch> nothing      |                    |","un son ou l'appui ne fait rien");
  wheel(100);wheel(110);r.run(300);is("Wheel>Osc vibrato+20|Wheel>O2 pitch   -04|","la molette prend la place");touch(0);}
 {b->w8(S+207,3);b->w8(S+208,2);b->w8(S+221,90);std::vector<u32> w;auto&cp=b->m.cpu();auto look=[&](double ms){double e=r.t()+ms;while(r.t()<e){if(cp.pc()==0x2474&&(cp.er(3)>>16)==62)w.push_back(cp.er(4));b->step();}};
  r.run(2600);pot(6,100);look(200);{bool k=true;for(int i=0;i<20;i++)k&=b->r8(0x7f09a+i)==1+i;ck(k&&!w.empty()&&w.back()!=0x36644,"filtre : dessin envoye a la puce");
   int top=0,n=0;if(!w.empty())for(int g=0;g<20;g++)for(int y=0;y<8;y++)for(int q=b->r8(w.back()+8*g+y);q;q&=q-1){n++;top+=y==1;}ck(n>=120&&n<200&&top>0,"une courbe continue, avec la bosse de la resonance ("+std::to_string(n)+" points)");}
  w.clear();r.run(1300);look(300);ck(w.size()==1&&w[0]==0x36644,"les signes du Nova reviennent avec le texte");
  w.clear();look(200);ck(w.empty(),"une seule fois");}
 printf("%d echec(s)\n",bad);return bad;}
