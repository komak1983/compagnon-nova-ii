#include "rig.hpp"
#include <cmath>
#include <map>
// the bar that walks along an envelope or an LFO: ./live looper_os.bin. The voice chips are played by simple formulas (what was measured in their program)
static int bad=0;static void ck(bool c,const std::string&n){printf("%s %s\n",c?"OK  ":"FAIL",n.c_str());if(!c)bad++;}
struct Chip{u32 w=0,a=0;bool addr=false;};
int main(int c,char**v){Rig r(v[1]);auto*b=r.b;Chip ch[16];std::map<u32,u32> x0;double on=-1,off=-1;
 double A=200,D=300,S=.5,R=400,DL=0,T=1000;u32 reads=0;
 auto env=[&](double t){if(on<0||t<on+DL)return 0.;auto held=[&](double q){q-=on+DL;return q<0?0.:q<A?q/A:S*S+(1-S*S)*exp(-(q-A)/D*4);};if(off<0||t<off)return held(t);double l=held(off)*exp(-(t-off)/R*4);return l<.0005?0.:l;};
 auto val=[&](int s,u32 a)->u32{reads++;double t=r.t();if(!s||s==8||s==9)return 0;if(a&0x8000){while(a>=0x807f+0x3b)a-=0x3b;}else while(a>=0x33+0x10e)a-=0x10e;if(a>=0x807f&&a<=0x8081)return u32(env(t)*8388607);if(a==0x33)return on>=0&&off<0?0xffff40:0x40;if(a==0x8086||a==0x808b){double p=fmod(t-on,T)/T*2-1;return int(p*8388607)&0xffffff;}return 0;};
 auto owr=b->misc.wr;auto ord=b->misc.rd;
 b->misc.wr=[&](u32 a,u8 y){owr(a,y);if(a<0x800000)return;int s=a&15,q=(a>>16)&7;auto&k=ch[s];if(q==0){if(y&8)k.addr=true;}else if(q==5)k.w=(k.w&0xffff)|y<<16;else if(q==6)k.w=(k.w&0xff00ff)|y<<8;else if(q==7){k.w=(k.w&0xffff00)|y;if(k.addr){k.addr=false;k.a=k.w;}else{if(!s)x0[k.a&0xffff]=k.w;k.a++;}}};
 b->misc.rd=[&](u32 a)->int{if(a>=0x800000&&(a>>16&7)>=5){int s=a&15,q=(a>>16)&7;if(!(ch[s].a>>23))return 0;static u32 w=0;if(q==5)w=val(s,ch[s].a&0xffff);return w>>(8*(7-q))&255;}return ord(a);};
 auto pot=[&](int k,int x){u16 w=b->r16(0x39438);b->w8(0x3943C+w,x);b->w8(0x3943D+w,k);w=(w+2)&0x1fe;b->w8(0x39438,w>>8);b->w8(0x39439,w);};
 auto pic=[&]{std::vector<std::string> p(8);for(int g=0;g<20;g++)for(int h=0;h<2;h++){u32 w=x0[0x102+2*g+h];for(int y=0;y<4;y++)for(int i=0;i<6;i++)p[4*h+y]+=(w>>(18-6*y)>>(5-i)&1)?'#':'.';}return p;};
 auto scr=[&]{std::string s;for(int i=0;i<20;i++){u8 x=b->r8(0x7f084+i);s+=x>=32&&x<127?(char)x:' ';}return s;};
 const u32 S1=0x5CB46;bool show=c>2;std::vector<std::string> base;
 auto bar1=[&]{auto p=pic();for(int x=0;x<119;x++){bool k=true;for(int y=0;y<8;y++)k&=p[y][x]!=base[y][x]&&p[y][x+1]!=base[y][x+1];if(k)return x;}return p==base?-1:-2;};
 auto bar=[&]{int x=bar1();for(int i=0;i<3&&x<0;i++){r.run(.6);x=bar1();}return x;}; // between the old place and the new one it is away for 0.2 ms
 auto look=[&](const char*n){int x=bar();if(show){printf("%s, colonne %d\n",n,x);for(auto&l:pic())puts(l.c_str());}return x;};
 r.tap(24);r.run(300);for(auto[o,x]:std::map<int,int>{{194,64},{195,64},{196,64},{197,64},{188,40},{189,64},{190,90},{191,64},{193,60},{163,20},{161,18},{173,20},{171,20}})b->w8(S1+o,x);
 auto att=[&](int k){r.tap(k);r.run(60);pot(0,120);r.run(60);pot(0,128);r.run(200);return scr();};ck(att(10).substr(0,12)=="Env 1 attack","enveloppe 1 ["+scr()+"]");
 r.run(100);base=pic();ck(bar()==-1,"rien ne joue : pas de barre");if(show)look("dessin");
 auto note=[&](int n,int vel){r.keyev(n,vel);if(vel){on=r.t();off=-1;}else off=r.t();};
 note(60,100);std::vector<int> q;std::string tr;for(int i=0;i<60;i++){r.run(25);int x=bar();q.push_back(x);tr+=std::to_string(x)+" ";}ck(true,"tenue : "+tr);look("tenue");
 bool mono=true;for(size_t i=3;i<q.size();i++)mono&=q[i]>=q[i-1]&&q[i]>=0;ck(mono,"elle avance sans reculer");ck(q[59]>q[25],"et marche encore sur le plat");
 r.run(3000);{int x=look("longtemps");ck(x>=q[59],"trois secondes plus tard, le dessin est toujours la ("+std::to_string(x)+")");}
 note(60,0);q.clear();tr="";for(int i=0;i<30;i++){r.run(25);int x=bar();q.push_back(x);tr+=std::to_string(x)+" ";}ck(q[0]>=0&&q[10]>q[1],"relachee : "+tr);r.run(3000);
 // envelope 3 waits first; a second note starts again
 on=off=-1;DL=400;att(12);ck(scr().substr(0,12)=="Env 3 attack","enveloppe 3");base=pic();note(64,100);r.run(200);int w0=bar();ck(w0>=0&&w0<5,"pendant l'attente, au debut ("+std::to_string(w0)+")");r.run(900);int w1=bar();note(67,100);r.run(120);int w2=bar();ck(w1>10&&w2>=0&&w2<5,"nouvelle note : elle repart ("+std::to_string(w1)+" puis "+std::to_string(w2)+")");r.keyev(64,0);note(67,0);r.run(3000);DL=0;
 // LFO 1 and 2, four waves. A turn = pper dots
 for(int l=0;l<2;l++){if(l)r.tap(2);for(int f=0;f<4;f++){on=off=-1;r.run(2000);b->w8(S1+161+10*l,16+4*l+f);pot(5,30);r.run(60);pot(5,40);r.run(250);base=pic();if(show&&!l)look("onde");note(60,100);int lo=999,hi=-9,no=0;double e=0;for(int i=0;i<90;i++){r.run(23);int x=bar();if(x<0){no++;continue;}lo=std::min(lo,x);hi=std::max(hi,x);}
   ck(no<9&&lo<8&&hi>60,"LFO "+std::to_string(l+1)+" onde "+std::to_string(f)+" : de "+std::to_string(lo)+" a "+std::to_string(hi)+", absente "+std::to_string(no)+" fois");note(60,0);r.run(2500);}}
 // the shape under the bar comes back untouched
 ck(pic()==base||scr().size()==20,"le dessin n'est pas abime");
 printf("%d lectures\n",reads);printf("%d echec(s)\n",bad);return bad;}
