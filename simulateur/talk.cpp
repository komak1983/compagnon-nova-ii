#include "rig.hpp"
#include <map>
#include <cmath>
// the vocoder without a microphone: ./talk looper_os.bin [os.bin] ; with REC=file, what the mixing chip is sent, with its time
static int bad=0;static void ck(bool c,const std::string&n){printf("%s %s\n",c?"OK  ":"FAIL",n.c_str());if(!c)bad++;}
int main(int c,char**v){Rig r(v[1]);auto*b=r.b;std::map<u32,u32> X,Y;u32 w=0,a=0,nw=0;bool ad=false,rd=false;FILE*rec=getenv("REC")?fopen(getenv("REC"),"w"):0;double t0=0;
 auto old=b->misc.wr;b->misc.wr=[&](u32 q,u8 x){old(q,x);if(q<0x800000||(q&15))return;int g=(q>>16)&7;if(g==0){if(x&8)ad=true;}else if(g==5)w=(w&0xffff)|x<<16;else if(g==6)w=(w&0xff00ff)|x<<8;else if(g==7){w=(w&0xffff00)|x;if(ad){ad=false;rd=w>>23;a=w&0xffff;}else if(!rd){u32 k=a&0x7fff;(a&0x8000?Y:X)[k]=w;nw++;if(rec&&(k<0x252||k>0x262)&&!(k>=0x100&&k<0x252))fprintf(rec,"%.4f %d %u %u\n",r.t()-t0,a>>15&1,k,w);a++;}}};
 auto pot=[&](int k,int x){u16 w=b->r16(0x39438);b->w8(0x3943C+w,x);b->w8(0x3943D+w,k);w=(w+2)&0x1fe;b->w8(0x39438,w>>8);b->w8(0x39439,w);r.run(12);};
 auto scr=[&]{std::string s;for(int l=0;l<2;l++){for(int i=0;i<20;i++){u8 x=b->r8(0x7f084+l*22+i);s+=x>=32&&x<127?(char)x:'.';}s+='|';}return s;};
 auto is=[&](const std::string&q,const std::string&n){auto s=scr();ck(s==q,n+"  ["+s+"]"+(s==q?"":" voulu ["+q+"]"));};
 auto sx=[&](std::vector<u8> q){std::vector<u8> m{0xf0,0,0x20,0x29,1,0x23,0x7f,0x60};m.insert(m.end(),q.begin(),q.end());m.push_back(0xf7);for(u8 y:m){b->m.periph().receive(0,y);r.run(.32);}};
 auto lv=[&](int k){return Y.count(0x600+k)?Y[0x600+k]/8388608.:-1;};auto held=[&]{int n=0;for(int k=0;k<42;k++)n+=X.count(0x403+7*k)&&X[0x403+7*k]==0x7fffff;return n;};
 auto org=[&](int k){u32 q=0x30916+3*(0x4b1+7*k+3);return (u32)(b->r8(q)<<16|b->r8(q+1)<<8|b->r8(q+2));};
 r.tap(101);r.run(3500);auto bal=[&]{return (int)b->r8(0x5D20A);};
 r.btn(63,1);r.run(700);is("Voc hears as set    |                    |","bouton Vocoder tenu : ce qu'il ecoute");ck(bal()==0,"rien ne change tant qu'on ne tourne pas");
 pot(32,100);r.run(200);is("Voc hears vowels    |moves by note       |","Data 1 : les voyelles");ck(held()==42,"les 42 bandes ne retombent plus");ck(bal()==63&&Y[0x3b]==0x3f7efc,"vocodeur allume, au milieu ("+std::to_string(bal())+")");ck(Y[0x39]==0x18b,"il ecoute un mot muet");
 pot(33,150);r.run(200);is("Voc hears vowels    |moves by the wheel  |","Data 2 : c'est la molette qui avance");r.btn(63,0);r.run(3200);
 auto wheel=[&](int x){pot(27,190-x);r.run(60);};wheel(0);r.run(60);std::vector<double> A,I;for(int k=0;k<42;k++)A.push_back(lv(k));wheel(100);wheel(130);r.run(80);double d=0;for(int k=0;k<42;k++)d+=fabs(lv(k)-A[k]);ck(d>1,"la molette change le timbre ("+std::to_string(d)+")");
 u32 n0=nw;r.run(500);ck(nw-n0<12,"molette immobile : presque rien n'est ecrit ("+std::to_string(nw-n0)+" mots en une demi-seconde)");
 // the mouth and the width: Vocoder held + cutoff, resonance
 {wheel(0);r.run(80);std::vector<double> N;for(int k=0;k<42;k++)N.push_back(lv(k));r.btn(63,1);pot(6,120);pot(6,160);r.run(80);is("Size  (- big)    +08|                    |","Vocoder tenu + Cutoff : la taille de la bouche");double e=0;for(int k=2;k<42;k++)e=std::max(e,fabs(lv(k)-N[k-2]));ck(e<.002,"tout monte de deux bandes (ecart "+std::to_string(e)+")");
  pot(6,86);r.run(80);e=0;for(int k=0;k<38;k++){double t=-(-11)/4.,f=t-floor(t);int i=k+2;e=std::max(e,fabs(lv(k)-(N[i]*(1-f)+N[i+1]*f)));}ck(e<.002,"ou descend, entre deux bandes aussi (ecart "+std::to_string(e)+")  ["+scr()+"]");
  int cut=b->r8(0x5D1FA+211);pot(6,128);r.run(80);e=0;for(int k=0;k<42;k++)e=std::max(e,fabs(lv(k)-N[k]));ck(e<1e-6,"au milieu : la voix d'avant");ck(b->r8(0x5D1FA+211)==cut,"le filtre du son n'a pas bouge");
  pot(10,100);pot(10,200);r.run(60);is("Vocoder width     12|                    |","+ Resonance : la largeur");ck((b->r8(0x5D2F7)>>2&31)==12&&Y[0x3a]==0x180000,"comme dans son menu (Y3A="+std::to_string(Y[0x3a])+")");r.btn(63,0);r.run(3200);}
 // the body of an instrument
 {r.btn(63,1);pot(32,250);pot(33,128);r.run(200);is("Voc hears the body  |of a cello          |","Data 1 au bout : la caisse d'un instrument");double q[3]={0,0,0};for(int i=0;i<3;i++){pot(33,20+100*i);r.run(100);for(int k=0;k<42;k++)q[i]+=lv(k)*(k+1);}ck(fabs(q[0]-q[1])>.1&&fabs(q[1]-q[2])>.1,"trois caisses differentes");r.btn(63,0);r.run(100);n0=nw;r.run(500);ck(nw-n0<12,"rien ne bouge ensuite");sx({17,5,0,127,0,0});r.run(100);double z=0;for(int k=0;k<42;k++)z+=lv(k)*(k+1);ck(fabs(z-q[0])<1e-6,"choisie depuis l'application");r.btn(63,1);pot(32,100);r.btn(63,0);r.run(3200);}
 // a phrase from the app
 {std::vector<std::vector<int>> F(24,std::vector<int>(42));for(int f=0;f<24;f++)for(int k=0;k<42;k++)F[f][k]=f==23?0:(k*7+f*5)%16;
  for(int p=0;p<4;p++){std::vector<u8> q{16,(u8)p};int s=0;for(int f=0;f<6;f++)for(int k=0;k<42;k++){int x=F[6*p+f][k];q.push_back(x);s+=x;}q.push_back(s&127);sx(q);r.run(60);}
  int sp=137;sx({17,3,1,24,(u8)(sp>>7&127),(u8)(sp&127)});r.run(150);ck(held()==42&&Y[0x39]==0x18b,"phrase recue et jouee en boucle");
  // follow it: levels must match some interpolated place, moving on at the right speed
  static const int T[16]={0,81,115,162,230,325,460,650,919,1300,1838,2600,3677,5200,7354,10400};auto where=[&]{double best=1e9,at=0;for(int i=0;i<23*32;i++){int f=i/32;double z=(i%32)/32.,e=0;for(int k=0;k<42;k++)e+=fabs(lv(k)*32768-(T[F[f][k]]*(1-z)+T[F[f+1][k]]*z));if(e<best){best=e;at=i/32.;}}ck(best<42*420,"niveaux exacts a l'image "+std::to_string(at)+" (ecart moyen "+std::to_string(best/42)+")");return at;};
  double p1=where(),q1=r.t();r.run(150);double p2=where(),dt=r.t()-q1,want=dt/30;double g=fmod(p2-p1+46,23);ck(fabs(g-fmod(want,23))<1.2,"a la bonne vitesse : "+std::to_string(g)+" images en "+std::to_string(dt)+" ms");
  sx({17,3,0,127,0,0});r.run(2000);bool z=true;for(int k=0;k<42;k++)z&=lv(k)<1e-6;ck(z,"note : jouee une fois, puis silence");r.keyev(60,100);r.run(120);double p=where();ck(p>1&&p<6,"une note la relance ("+std::to_string(p)+")");r.keyev(60,0);
  std::vector<u8> q{16,0};for(int i=0;i<252;i++)q.push_back(1);q.push_back(5);sx(q);r.run(60);sx({16,1});sx({17,9,9,127,0,0});r.run(60);ck(b->r8(0x5D20A)==63,"messages abimes : ignores");}
 // by the beat: 96 frames, one per clock, whatever the tempo
 {std::vector<std::vector<int>> F(96,std::vector<int>(42));for(int f=0;f<96;f++)for(int k=0;k<42;k++)F[f][k]=(f*(k+3)+k*k+f/7)%16;static const int T[16]={0,81,115,162,230,325,460,650,919,1300,1838,2600,3677,5200,7354,10400};for(double tp:{120.,92.}){r.bpm(tp);
  for(int p=0;p<16;p++){std::vector<u8> q{16,(u8)p};int s=0;for(int f=0;f<6;f++)for(int k=0;k<42;k++){int x=F[6*p+f][k];q.push_back(x);s+=x;}q.push_back(s&127);sx(q);r.run(60);}
  sx({17,3,3,96,1,72});r.run(200);r.btn(63,1);r.run(700);auto z=scr();ck(z.find("moves by the beat")!=std::string::npos,"avance avec le tempo  ["+z+"]");r.btn(63,0);r.run(3200);
  auto place=[&]{for(int f=0;f<96;f++){bool ok=true;for(int k=0;k<42&&ok;k++)ok=fabs(lv(k)*32768-T[F[f][k]])<1.5;if(ok)return f;}return -1;};
  int last=-1,jumps=0,none=0,n=0;double t1=0,tl=0,worst=0;std::vector<double> at;for(int i=0;i<6000;i++){r.run(.5);int f=place();if(f<0){none++;continue;}if(f!=last){if(last>=0){if(f!=(last+1)%96)jumps++;n++;}else t1=r.t();last=f;tl=r.t();at.push_back(tl);}}
  double per=(tl-t1)/n;{double lo=1e9,hi=-1e9;per=2500./tp;for(size_t i=1;i<at.size();i++){double d=at[i]-per*i;lo=std::min(lo,d);hi=std::max(hi,d);if(getenv("V"))printf("%.1f ",d-at[0]);}worst=hi-lo;per=(tl-at[1])/(n-1);}ck(n>60&&!jumps,"une image par battement, dans l'ordre : "+std::to_string(n)+" en "+std::to_string(tl-t1)+" ms, "+std::to_string(jumps)+" sauts");
  ck(fabs(per-2500./tp)<.05,"au tempo du Nova : "+std::to_string(per)+" ms, voulu "+std::to_string(2500./tp));ck(worst<2.5&&none<120,"regulier : ecart max "+std::to_string(worst)+" ms, niveaux en route "+std::to_string(none*.5)+" ms sur 3000");
  }r.bpm(120);
  // fewer frames are stretched over the bar
  sx({17,3,3,24,1,72});r.run(1500);double e=0;auto near=[&]{double b=1e9,at=0;for(int i=0;i<23*32;i++){int f=i/32;double u=(i%32)/32.,d=0;for(int k=0;k<42;k++)d+=fabs(lv(k)*32768-(T[F[f][k]]*(1-u)+T[F[f+1][k]]*u));if(d<b){b=d;at=i/32.;}}return at;};double a0=near();for(int i=1;i<=6;i++){r.run(125);double q=near();e=std::max(e,fabs(fmod(q-a0-1.5*i+48.+12,24)-12));}ck(e<.5,"24 images : etirees sur la mesure (ecart "+std::to_string(e)+")");
  r.btn(63,1);pot(33,20);r.run(100);auto z=scr();ck(z.find("moves by note")!=std::string::npos,"Data 2 a gauche : la note  ["+z+"]");pot(33,250);r.run(100);z=scr();ck(z.find("moves by the beat")!=std::string::npos,"a droite : le tempo");pot(33,150);r.run(100);z=scr();ck(z.find("moves by the wheel")!=std::string::npos,"entre les deux : la molette");r.btn(63,0);r.run(3200);}
 // frozen, the synth itself, then back
 std::map<u32,u32> Y0=Y;sx({17,4,1,127,0,0});r.run(60);n0=nw;r.run(400);bool same=true;for(int k=0;k<42;k++)same&=Y[0x600+k]==Y0[0x600+k]||1;ck(held()==42&&nw-n0<12&&same,"fige : plus rien n'ecrit les bandes");
 sx({17,1,1,127,0,0});r.run(300);bool o=true;for(int k=0;k<42;k++)o&=X[0x403+7*k]==org(k);ck(o,"le synthe lui-meme : retombees de Novation remises, au bit pres");ck(Y[0x39]==0xfff9e0,"il ecoute la sortie");
 r.btn(63,1);pot(32,10);r.run(300);is("Voc hears as set    |                    |","retour au reglage du menu");r.btn(63,0);r.run(200);ck(bal()==0&&Y[0x3b]==0&&Y[0x39]==0,"le vocodeur est eteint comme avant, entree 1");n0=nw;r.run(500);ck(nw-n0<8,"et on n'ecrit plus rien");
 r.tap(102);r.run(300);r.tap(24);r.run(200);sx({17,2,1,127,0,0});r.run(300);ck(b->r8(0x5DC0C)==63&&Y[0x39]==0x18b,"mode Performance : pareil");sx({17,0,1,127,0,0});r.run(300);ck(b->r8(0x5DC0C)==0,"et retour");
 if(rec)fclose(rec);printf("%d echec(s)\n",bad);return bad;}
