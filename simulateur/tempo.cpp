#include "rig.hpp"
#include <cmath>
#include <algorithm>
// the clock while knobs are turned: ./tempo looper_os.bin [os.bin, to compare]. The official OS draws the display at each step, 8 ms, and the clock waits
// (with 36 voices one beat may come 1.4 ms off at rest, depending on when it starts; 0.9 for the official OS)
static int bad=0;static void ck(bool c,const std::string&n){printf("%s %s\n",c?"OK  ":"FAIL",n.c_str());if(!c)bad++;}
struct M{double worst=0,mean=0;size_t n=0;bool shown=false;std::string scr;};
static M turn(const char*f,int every,int knobs,int first=6){Rig r(f);auto*b=r.b;r.tap(24);r.run(300);for(int n:{48,55,60,64})r.keyev(n,100);r.run(300);
 auto pot=[&](int k,int x){u16 w=b->r16(0x39438);b->w8(0x3943C+w,x);b->w8(0x3943D+w,k);w=(w+2)&0x1fe;b->w8(0x39438,w>>8);b->w8(0x39439,w);};auto scr=[&]{std::string s;for(int i=0;i<42;i++){u8 x=b->r8(0x7f084+i);s+=x>=32&&x<127?(char)x:' ';}return s;};
 std::vector<double> t;double nx=r.t();int x=20,d=2;const int K[]={first,10,0,1,4,5,8,11};u64 e=b->m.now()+16000*4000;
 while(b->m.now()<e){if(every&&r.t()>=nx){for(int k=0;k<knobs;k++)pot(K[k],x);x+=d;if(x>240||x<10)d=-d;nx+=every;}if(b->m.cpu().pc()==0x19366)t.push_back(r.t());b->step();}
 M m;std::vector<double> g;for(size_t i=2;i<t.size();i++)if(t[i]-t[i-1]>.05)g.push_back(t[i]-t[i-1]);m.n=g.size();if(g.empty()){m.worst=9999;return m;}for(double q:g)m.worst=std::max(m.worst,fabs(q-20.833));m.mean=(t.back()-t[1])/g.size();
 // at rest, the display must show the last value: same text as after a slow turn to the same place
 r.run(400);pot(6,200);r.run(300);std::string a=scr();pot(6,100);r.run(12);for(int v=102;v<=200;v+=2){pot(6,v);r.run(9);}r.run(250);m.scr=scr();m.shown=m.scr==a;return m;}
int main(int c,char**v){struct{int e,k;double lim;int f;} T[]={{0,0,1.6},{60,1,4.5},{30,1,4.5},{14,1,4.5},{8,1,6.6},{20,2,8.},{14,1,7.5,1000},{600,1,6.5,1000}};
 for(auto&q:T){M m=turn(v[1],q.e,q.k,q.f==1000?0:6);char s[200];snprintf(s,200,"%d bouton(s), un cran toutes les %d ms : ecart max %.1f ms, tempo %.3f, ecran %s%s",q.k,q.e,m.worst,m.mean,m.shown?"a jour":"FAUX",q.f?", enveloppe dessinee et barre qui avance":"");ck(m.worst<q.lim&&fabs(m.mean-20.833)<.01+m.worst/std::max<size_t>(m.n,1)&&m.shown,s);if(c>2){M o=turn(v[2],q.e,q.k);printf("     OS officiel : ecart max %.1f ms, %zu battements\n",o.worst,o.n);}}
 printf("%d echec(s)\n",bad);return bad;}
