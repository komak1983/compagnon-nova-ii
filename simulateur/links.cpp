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
 {r.tap(102);r.run(300);r.tap(24);r.run(300);b->w8(S+207,3);b->w8(S+208,2);b->w8(S+221,90);std::vector<u32> w;auto&cp=b->m.cpu();auto look=[&](double ms){double e=r.t()+ms;while(r.t()<e){if(cp.pc()==0x2474&&(cp.er(3)>>16)==40){static double last=-9;static u32 le=0;if(r.t()-last>.3||le!=cp.er(4))w.push_back(cp.er(4));last=r.t();le=cp.er(4);/* an interrupt there shows the same place twice */}b->step();}};
  r.run(2600);pot(6,100);look(200);{bool k=true;for(int i=0;i<20;i++)k&=b->r8(0x7f09a+i)==1+i;ck(k&&!w.empty()&&w.back()!=0x36644,"filtre : dessin envoye a la puce");
   int top=0,n=0;if(!w.empty())for(int g=0;g<20;g++)for(int y=0;y<8;y++)for(int q=b->r8(w.back()+8*g+y);q;q&=q-1){n++;top+=y==1;}ck(n>=120&&n<200&&top>0,"une courbe continue, avec la bosse de la resonance ("+std::to_string(n)+" points)");}
  w.clear();r.run(1300);look(300);ck(w.size()==1&&w[0]==0x36644,"les signes du Nova reviennent avec le texte");
  w.clear();look(200);ck(w.empty(),"une seule fois");}
 {r.tap(25);r.run(300);r.tap(24);r.run(2800);auto by=[&](int o){return (int)b->r8(S+o);};auto hold=[&](int k){r.btn(k,1);r.run(40);};auto rel=[&](int k){r.btn(k,0);r.run(40);};
  b->w8(S+216,64);b->w8(S+211,50);hold(120);r.run(700);is("LFO 1 > ?           |turn a knob to link |","source tenue : l'ecran dit quoi faire");
  pot(6,100);r.run(60);pot(6,140);r.run(200);is("LFO 1 > Filter freq |amount           +20|","LFO 1 tenu + coupure : le lien se cree");ck(by(216)==84&&by(211)==50,"la quantite change, pas la coupure ("+std::to_string(by(216))+", "+std::to_string(by(211))+")");
  pot(6,20);r.run(200);ck(by(216)==24,"vers le bas : -40 ("+std::to_string(by(216)-64)+")");pot(6,255);r.run(200);ck(by(216)==127,"bute en haut");
  rel(120);pot(6,120);r.run(200);ck(by(216)==127&&by(211)==60,"relache : le bouton regle de nouveau la coupure");
  r.tap(67);r.run(50);r.tap(98);r.run(50);b->w8(S+41+34+3,64);hold(107);pot(2,80);r.run(60);pot(2,100);r.run(200);is("Env 3 > O2 width    |amount           +10|","Env 3 sur la largeur de l'oscillateur 2");ck(by(78)==74,"au bon endroit du son");rel(107);
  r.tap(71);r.run(50);r.tap(97);r.run(50);hold(104);pot(2,90);r.run(200);is("LFO 1 > this value  |no such link here   |","un lien que le Nova n'a pas : il le dit");rel(104);
  r.tap(100);r.run(50);b->w8(S+205,64);hold(104);pot(2,90);r.run(60);pot(2,60);r.run(200);is("LFO 1 > Noise soft  |amount           -15|","la couleur du bruit");rel(104);
  r.tap(2);r.run(50);b->w8(S+175,64);b->w8(S+176,64);hold(124);pot(5,100);r.run(60);pot(5,120);r.run(200);is("Wheel > LFO 2 speed |amount           +10|","la molette sur la vitesse du LFO 2");
  pot(30,200);r.run(700);is("Touch > ?           |turn a knob to link |","molette tenue + appui fort : la source devient l'appui");pot(30,0);r.run(30);pot(5,100);r.run(60);pot(5,90);r.run(200);is("Touch > LFO 2 speed |amount           -05|","l'appui sur la vitesse du LFO 2");ck(by(176)==59&&by(175)==74,"chacun a sa place");rel(124);
  hold(121);pot(5,100);r.run(200);is("LFO 2 > LFO 2 speed |no such link here   |","un LFO sur sa propre vitesse : non");rel(121);r.run(3000);{auto s=scr();ck(s.substr(0,5)!="LFO 2","puis l'ecran revient ["+s+"]");}
  hold(122);r.tap(25);r.run(100);r.tap(24);r.run(100);rel(122);int f=by(211);pot(6,70);r.run(60);pot(6,80);r.run(200);ck(by(211)!=f,"un autre bouton appuye annule : la coupure repond");}
 {r.tap(101);r.run(500);const u32 P=0x5D1FA;for(int o:{33,67,101,28,62,96,212,222,218,228,199,125,131,137,42,76,110,48,82,116,36,70,104,165,175,143,149,155,202,34,68,102,213,223,219,229,200,166,176})b->w8(P+o,64);b->w8(P+212,96);b->w8(P+213,50);r.run(100);
  wheel(20);wheel(60);r.run(200);is("Wheel>Filter freq+32|Touch>Filter freq-14|","mode Program : la molette aussi");r.run(3000);pot(30,200);r.run(900);is("Touch>Filter freq-14|                    |","et l'appui");pot(30,0);r.run(3000);
  b->w8(P+216,64);r.btn(120,1);r.run(60);pot(6,100);r.run(60);pot(6,140);r.run(200);is("LFO 1 > Filter freq |amount           +20|","et brancher sans menu");ck(b->r8(P+216)==84,"dans le son du programme");r.btn(120,0);
  r.run(3000);pot(11,40);r.run(60);pot(11,100);r.run(200);ck(b->r8(0x7f09a)==1&&b->r8(0x7f09a+11)==12&&b->r8(0x7f09a+13)=='w',"jauge avec l'ancienne valeur ["+scr()+"]");}
 {b->w8(0x5D1FA+22,0);r.run(2600);r.tap(67);r.tap(66);r.tap(98);r.run(200);auto up=[&](int x){std::vector<u8> q;auto&cp=b->m.cpu();pot(2,x);double e=r.t()+250;while(r.t()<e){if(cp.pc()==0x2474&&(cp.er(3)>>16)==40){q.clear();for(int i=0;i<160;i++)q.push_back(b->r8(cp.er(4)+i));}b->step();}int n=0;if(q.size())for(int g=0;g<20;g++)for(int z=q[8*g];z;z&=z-1)n++;return n;};
  up(60);int lo=up(40),hi=up(200);ck(lo>20&&lo<35&&hi>75&&hi<95,"largeur d'un carre dessinee : "+std::to_string(lo)+" puis "+std::to_string(hi)+" points en haut sur 120");r.run(1600);{auto s=scr();ck(s.substr(0,5)=="Width"&&s.substr(21,2)=="E2","puis ce qui la bouge ["+s+"]");}
  b->w8(0x5D1FA+22,2);pot(2,140);r.run(1600);{auto s=scr();ck(s.substr(21,10)=="Width mod.","autre onde : la ligne du Nova revient ["+s+"]");}pot(2,100);r.run(60);pot(2,120);r.run(200);{auto s=scr();ck(s.substr(21,10)=="Width mod.","entree audio : la ligne du Nova reste ["+s+"]");}b->w8(0x5D1FA+22,0);}
 {r.run(2600);r.tap(107);r.run(200);r.tap(101);const u32 P=0x5D1FA;b->w8(P+207,3);b->w8(P+208,2);pot(6,60);r.run(60);pot(6,150);r.run(2500);pot(6,160);r.run(200);auto pic=[&]{return b->r8(0x7f09a)==1&&b->r8(0x7f09a+19)==20;};ck(pic(),"filtre : sa forme");int e=b->r8(P+211);r.btn(111,1);r.run(300);ck(b->r8(P+211)!=e&&scr().substr(21,5)=="E2-64","Compare tenu : la ligne du son d'origine ["+scr()+"]");r.run(500);r.btn(111,0);r.run(300);ck(b->r8(P+211)==e&&pic(),"relache : celle du son modifie ["+scr()+"]");}
 printf("%d echec(s)\n",bad);return bad;}
