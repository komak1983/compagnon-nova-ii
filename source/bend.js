/* ---- circuit bending: the curve that draws every edge of the wave, heard in the browser ----
   Our own imitation of the Nova's oscillator, checked against the simulated voice chip (docs/couleur.md). */
function bendCore(rate){
 const N=1012,cur=new Float32Array(N),tgt=new Float32Array(N),V=[],cap=30*42050; // cap: points per second, the fastest the chip runs along the curve
 let H=64,h=64,F=0,g=1,kind=0,d=0,X=0,xd=0,wave=0,move=2,vol=.8,lfo=0,w=0,seq=null,pos=0,first=true,tour=null,settle=false,ek=0,ea=0,ep=1,eh=0,er=0,el=0,ef=false;
 const edge=(p,K,c)=>{const x=Math.min(N-2,(1-Math.abs(p))/2*K),i=x|0;return p*(c[i]+(c[i+1]-c[i])*(x-i))};
 // a voice's own curve: it goes through the tour while the note is held (3 s), and back when it is let go; settle = the other way, twice as fast
 const travel=(v,ms)=>{const M=settle?1536:3072;v.go=v.on?Math.min(M,v.go+ms):settle?v.go:Math.max(0,v.go-4*ms);const L=tour.length-1,q=(settle?3072-2*v.go:v.go)/3072*L,k=Math.min(L-1,q|0),u=q-k,a=tour[k],b=tour[k+1],c=v.c||(v.c=new Float32Array(N));for(let i=0;i<N;i++)c[i]=a[i]+(b[i]-a[i])*u;return c};
 const fold=x=>{let v=(x*g+1)/2;v-=2*Math.floor((v+1)/2);return 2*Math.abs(v)-1};
 // the Nova's own overdrive, s/(1-d(1-|s|)), whose table we make turn: kind = turns every time the bottom doubles
 const STEPS=[[1,-.7,.35,-1,.8,-.2,.6,1],[1,.25,.25,1,1,.25,.25,1]]; // both ends at 1: a quiet sound stays whole. No 0: the knob would mute the sound on its way

 const LV=.215,bent=(x,dr,k)=>{const s=x*LV,a=1-dr*(1-Math.min(1,Math.abs(s)));let u=a;while(u<.5)u*=2;return s/a*(k>3?STEPS[k-4][((u-.5)*16|0)%8]:Math.cos(4*Math.PI*k*(u-.5)))*(1-dr*(1-.176))/LV};
 const start=(n,len)=>{if(V.length>15)V.shift();V.push({n,f:440*2**((n-69)/12),p:Math.random()*2-1,e:0,on:true,t:0,go:0,len})};
 return{set(m){if(m.curve){tgt.set(m.curve);if(first){cur.set(tgt);first=false}}if(m.tour!==undefined){tour=m.tour;settle=!!m.settle}if(m.harden!=null)H=m.harden;if(m.fold!=null)F=m.fold;if(m.kind!=null)kind=m.kind;if(m.dist!=null)X=m.dist;if(m.eff!=null)ek=m.eff;if(m.effa!=null)ea=m.effa;if(m.wave!=null)wave=m.wave;if(m.move!=null)move=m.move;if(m.vol!=null)vol=m.vol;
   if(m.on!=null)start(m.on,1e9);if(m.off!=null)for(const v of V)if(v.n===m.off&&v.len===1e9)v.on=false;if(m.seq!==undefined){seq=m.seq;pos=0;for(const v of V)v.on=false}},
  render(out){const n=out.length,s=1-Math.exp(-n/rate/.03);out.fill(0);
   for(let i=0;i<N;i++)cur[i]+=(tgt[i]-cur[i])*s;h+=(H-h)*s;g+=(2**(F/127*4)-g)*s;d+=(1-((127-F)/128)**2-d)*s;xd+=(1-((127-X)/128)**2-xd)*s;lfo+=n/rate*.5;w=.5+.3*Math.sin(lfo*2.1);
   if(seq){const a=pos/rate,b=(pos+n)/rate;for(const[k,t,d]of seq.notes)if(t>=a&&t<b)start(k,d);pos+=n;if(pos/rate>=seq.length)pos=0}
   for(const v of V){const k=move===1?h*(.12+.88*Math.exp(-v.t/.35)):move===2?h*(.62-.38*Math.cos(lfo*Math.PI*2)):h,K=Math.min(61*(2**(k*127/2048+1)-1),cap/v.f),dp=2*v.f/rate;
    const a=1-Math.exp(-1/rate/.004),r=1-Math.exp(-1/rate/.09);if(v.t>v.len)v.on=false;v.t+=n/rate;const c=tour?travel(v,n/rate*1000):cur;
    for(let i=0;i<n;i++){v.p+=dp;if(v.p>=1)v.p-=2;let x=edge(v.p,K,c);if(wave){let q=v.p+(wave===1?1:2*w);if(q>=1)q-=2;x=wave===1?x-edge(q,K,c):(x+edge(q,K,c))*.7}
     v.e+=v.on?(1-v.e)*a:-v.e*r;out[i]+=(kind?bent(x,d,kind):g>1.001?fold(x):x)*v.e}}
   for(let i=V.length-1;i>=0;i--)if(!V[i].on&&V[i].e<1e-4)V.splice(i,1);
   if(X||xd>.02)for(let i=0;i<n;i++)out[i]=bent(out[i]*.5,xd,kind||1)*2; // the part's distortion, on the whole chord
   if(ek&&ea)for(let i=0;i<n;i++){let x=out[i]; // our own effect, looper/dsp/effect.asm
    if(ek===1){ep+=(160-ea)**2/25600*42050/rate;if(ep>=1){ep%=1;eh=x}x=eh}
    else if(ek===2){er+=ea*ea*.2*2/rate;if(er>=1)er-=2;x*=4*er*(1-Math.abs(er))}
    else{if(el<0&&x>=0)ef=!ef;el=x;if(ef)x*=1-2*Math.min(1,ea/127)}
    out[i]=x}
   for(let i=0;i<n;i++)out[i]=Math.tanh(out[i]*.22)*vol;return V.length}}}
const BEND=(()=>{const N=1012,L=.822,E=(i,t)=>Math.exp(-i/t),C=(i,p)=>Math.cos(2*Math.PI*(i-24)/p),clip=x=>Math.max(-.98,Math.min(.98,x));
 const R=[.08,.78,.44,.72,.98,.54,.5,.07,.27,.5,.68,.8,.38,.07,.29,.91,.21,.45,.93,.02,.6,.95,.23];
 const make=(f,free)=>Float32Array.from({length:N},(_,i)=>clip(Math.min(1,i/(free?16:24))*(free?f(i):L+f(i)*Math.max(0,Math.min(1,(952-i)/250)))));
 const M={origine:Float32Array.from({length:N},(_,i)=>clip(L*(1-Math.cos(Math.PI*i/30)*E(i,18)))),
  metal:make(i=>.16-.31*(1-C(i,250))*E(i,500)-.16*(1-E(i,500))),verre:make(i=>-.375*(1-C(i,92))*E(i,700)+.1*E(i,300)),
  voix:make(i=>-.225*(1-C(i,330))*E(i,650)-.25*(1-C(i,118))*E(i,420)+.1*E(i,300)),creux:make(i=>-1.5*Math.exp(-(((i-330)/130)**2))),
  rauque:make(i=>-1.1*(((i+146)%170)/170)*E(i,900)),sale:make(i=>-R[Math.min(i/45|0,22)]*E(i,700)),extreme:make(i=>.05+.55*C(i,330)+.4*C(i,97),true)};
 const chance=(r=Math.random)=>{const k=1+(r()*3|0),a=Array.from({length:k},()=>[50*2**(r()*3.2),(.15+.6*r())/k**.6,250+900*r()]),teeth=r()<.25?60+r()*200:0,steps=r()<.25?25+r()*90:0;
  return make(i=>{const j=steps?Math.floor(i/steps)*steps+24:i;let y=.1*E(j,300);for(const[p,d,t]of a)y-=d*(1-C(j,p))*E(j,t);if(teeth)y-=.6*((j%teeth)/teeth)*E(j,700);return y})};
 const TOUR=['metal','voix','verre','extreme']; // what a held note goes through
 // wavetable: at Harden 50 the chip reads 494 points in half a wave and plays p x curve, so the curve can be any whole wave made of sines.
 // A table = 8 waves of 127 points (one in four, as the synth gets them). What follows the 494th point is never read at Harden 50.
 const HALF=494,P=Float64Array.from({length:127},(_,i)=>Math.max(1e-6,1-i*4/HALF));
 const wave=a=>Array.from(P,p=>{let w=0;for(let k=0;k<a.length;k++)if(a[k])w+=a[k]*Math.sin((k+1)*Math.PI*p);return w/p});
 // the ear does not hear the sign of a harmonic, but some signs give a much louder wave: keep the best draw
 const table=frames=>{let seed=7,best=null;const rnd=()=>(seed=seed*16807%2147483647)/2147483647,H=Math.max(...frames.map(f=>f.length));
  for(let t=0;t<120;t++){const g=Array.from({length:H},(_,k)=>t===0?1:t===1?(k%2?-1:1):rnd()<.5?-1:1),W=frames.map(f=>wave(f.map((x,k)=>x*g[k]))),L=W.map(w=>{const m=Math.max(...w.map(Math.abs),1e-9);return Math.sqrt(w.reduce((s,x,i)=>s+(x*P[i])**2,0)/124)/m}),low=Math.min(...L);
   if(!best||low>best.low)best={low,W,L}}
  return best.W.map((w,i)=>{const m=Math.max(...w.map(Math.abs),1e-9),clip=k=>w.map((x,j)=>j?Math.round(Math.max(-.97,Math.min(.97,x*k))*8192)/8192:0),level=c=>Math.sqrt(c.reduce((s,x,i)=>s+(x*P[i])**2,0)/124);
   let k=.97/m*Math.min(1,.36/best.L[i]);for(let q=0;q<12&&level(clip(k))<.27;q++)k*=1.1;return clip(k)})}; // a weak wave is pushed up to three times, its middle flattens a little
 const at=(T,pos)=>{const q=Math.max(0,Math.min(6.9999,pos/127*7)),k=q|0,u=q-k;return T[k].map((x,i)=>x+(T[k+1][i]-x)*u)};
 const full=w=>Float32Array.from({length:N},(_,i)=>{const j=Math.min(125,i>>2),u=Math.min(1,(i-j*4)/4);return w[j]+(w[j+1]-w[j])*u});
 const F8=f=>Array.from({length:8},(_,i)=>Array.from({length:32},(_,k)=>f(i/7,k+1)));
 const vowels=[[5,9,21],[4,14,20],[3,17,24],[4,7,20],[3,6,19]]; // where the harmonics stand out: a, e, i, o, u
 const TABLES={voyelles:()=>F8((t,k)=>{const v=t*4,j=Math.min(3,v|0),u=v-j;let s=.25/k;for(let q=0;q<3;q++){const c=vowels[j][q]+(vowels[j+1][q]-vowels[j][q])*u;s+=[1,.6,.3][q]*Math.exp(-(((k-c)/1.3)**2))}return s}),
  ouverture:()=>F8((t,k)=>Math.exp(-(k-1)*(3.2*(1-t)**2+.03))/k**.7),
  orgue:()=>F8((t,k)=>[1,2,3,4,5,6,8,10].reduce((s,h,i)=>s+(k===h?Math.max(0,1-Math.abs(i/7-t)*1.6)+(i<2?.5:0):0),0)),
  sirene:()=>F8((t,k)=>(k===1?.5:0)+Math.exp(-(((k-1-t*13)/1.1)**2))),
  cloches:()=>F8((t,k)=>[[1,.8],[4,1],[7,.8],[9,.7],[11,.6],[14,.5]].reduce((s,[h,a],i)=>s+(k===h?a*(.5+.5*Math.cos(6.3*(t*(1+i*.4)+i*.27))):0),k===1?.2:0))};
 const luck=(r=Math.random)=>{const a=Array.from({length:3},()=>Array.from({length:32},(_,k)=>r()<.35+.6/(k+1)?r()/(k+1)**(.2+r()*.6):0));return F8((t,k)=>{const j=t<.5?0:1,u=t*2-j;return a[j][k-1]*(1-u)+a[j+1][k-1]*u+(k===1?.3:0)})};
 // a sound file: waves of 2048 points if it is cut that way, a single wave if it is short, else a real sound: its harmonics at eight moments
 const fromWaves=(x,size)=>{const n=Math.floor(x.length/size);return Array.from({length:8},(_,i)=>{const o=Math.round(i/7*(n-1))*size;return Array.from({length:32},(_,k)=>{let s=0,c=0;for(let j=0;j<size;j++){const w=2*Math.PI*(k+1)*j/size;s+=x[o+j]*Math.sin(w);c+=x[o+j]*Math.cos(w)}return Math.hypot(s,c)/size})})};
 // pitch of a piece: how much it looks like itself a little later. 0 when it has none
 const pitch=(x,o,rate)=>{const W=Math.round(rate*.03),lo=Math.floor(rate/900),hi=Math.ceil(rate/55),r=new Float64Array(hi+2);if(o+W+hi+2>x.length)o=Math.max(0,x.length-W-hi-2);let top=0;
  for(let L=lo;L<=hi+1;L++){let a=0,b=1e-12,c=1e-12;for(let i=0;i<W;i++){const p=x[o+i]||0,q=x[o+i+L]||0;a+=p*q;b+=p*p;c+=q*q}r[L]=a/Math.sqrt(b*c);top=Math.max(top,r[L])}
  if(top<.6)return 0;for(let L=lo+1;L<=hi;L++)if(r[L]>top*.93&&r[L]>=r[L-1]&&r[L]>=r[L+1]){const d=r[L-1]-2*r[L]+r[L+1];return rate/(L+(d?(r[L-1]-r[L+1])/(2*d):0))}return 0};
 const fromVoice=(x,rate)=>{const B=Math.round(rate*.01),n=Math.floor(x.length/B),lev=Array.from({length:n},(_,i)=>{let s=0;for(let j=0;j<B;j++)s+=x[i*B+j]**2;return Math.sqrt(s/B)}),m=Math.max(...lev);let a=0,b=n-1;while(a<n-1&&lev[a]<m*.12)a++;while(b>a&&lev[b]<m*.12)b--;
  const at=Array.from({length:8},(_,i)=>Math.round((a+(b-a)*(.04+.92*i/7))*B)),f=at.map(o=>pitch(x,o,rate)),known=f.filter(v=>v).sort((p,q)=>p-q),mid=known.length>1?known[known.length>>1]:110;
  return{pitched:known.length>3,frames:at.map((o,i)=>{const f0=f[i]&&f[i]>mid*.6&&f[i]<mid*1.7?f[i]:mid,L=Math.round(rate/f0*5),q=Math.max(0,Math.min(x.length-L,o-(L>>1)));
   return Array.from({length:32},(_,k)=>{const w=2*Math.PI*f0*(k+1)/rate;if(f0*(k+1)>rate*.45)return 0;let s=0,c=0;for(let j=0;j<L&&q+j<x.length;j++){const v=x[q+j]*(.5-.5*Math.cos(2*Math.PI*j/L));s+=v*Math.sin(w*j);c+=v*Math.cos(w*j)}return Math.hypot(s,c)/L})})}};
 const fromSound=(x,rate=44100)=>x.length>=4096&&x.length%2048===0&&x.length<=2048*256?{waves:true,frames:fromWaves(x,2048)}:x.length<=2048?{waves:true,frames:fromWaves(x,x.length)}:fromVoice(x,rate);
 return{N,M,chance,TOUR,TABLES,table,at,full,luck,fromSound}})();
if(typeof document!=='undefined'){
 const N=BEND.N,cv=$('#bcurve'),wv=$('#bwave'),DEF=()=>({m:'origine',mat:BEND.M.origine.slice(),dose:127,harden:64,fold:0,kind:0,dist:0,eff:0,effa:64,loop:0,loopa:32,rev:0,reva:64,echo:0,echoa:64,cho:0,choa:127,comb:0,comba:90,osc:0,filt:0,tab:null,tabn:'',pos:0,ride:0,wave:0,move:2,vol:80}),S=DEF();let ctx=null,node=null,playing=false,told2='',msgs=0;
 const say=t=>$('#binfo').textContent=tr(told2=t),q3=a=>Array.from(a,x=>Math.round(x*1000)/1000);
 const dosed=m=>{const d=S.dose/127,o=BEND.M.origine;return m.map((x,i)=>o[i]+(x-o[i])*d)},curve=()=>dosed(S.mat);
 const MOVE={ouvre:9,calme:10},ends=m=>BEND.M[BEND.TOUR[m==='calme'?3:0]],isT=()=>S.m==='table',shape=()=>({curve:curve(),tour:isT()&&S.ride?S.tab.map(BEND.full):MOVE[S.m]?BEND.TOUR.map(k=>dosed(BEND.M[k])):null,settle:S.m==='calme'||isT()&&S.ride===2});
 const setPos=()=>{S.mat=BEND.full(BEND.at(S.tab,S.ride===1?0:S.ride===2?127:S.pos))},setTab=(f,name)=>{S.tab=f;S.tabn=name;S.m='table';S.dose=127;S.fold=0;S.harden=50;S.move=0;setPos();post({harden:50,fold:0,move:0})};
 const post=m=>{if(node){node.port.postMessage(m);msgs++}};
 const wake=async()=>{if(node){if(ctx.state!=='running')await ctx.resume();return true}if(ctx)return false;
  try{ctx=new AudioContext();const src=`${bendCore}\nregisterProcessor('bend',class extends AudioWorkletProcessor{constructor(){super();this.c=bendCore(sampleRate);this.port.onmessage=e=>this.c.set(e.data)}process(_,o){this.c.render(o[0][0]);for(let k=1;k<o[0].length;k++)o[0][k].set(o[0][0]);return true}})`;
   try{await ctx.audioWorklet.addModule('data:text/javascript;charset=utf-8,'+encodeURIComponent(src)); // a blob is refused when the page is opened as a file
     node=new AudioWorkletNode(ctx,'bend',{numberOfInputs:0,outputChannelCount:[2]})}
   catch(e){const c=bendCore(ctx.sampleRate),b=new Float32Array(128);node=ctx.createScriptProcessor(1024,0,2);node.port={postMessage:m=>c.set(m)}; // older way, for browsers that refuse worklets
     node.onaudioprocess=e=>{const l=e.outputBuffer.getChannelData(0);for(let i=0;i<1024;i+=128){c.render(b);l.set(b,i)}e.outputBuffer.getChannelData(1).set(l)}}
   node.connect(ctx.destination);
   post({...shape(),harden:S.harden,fold:S.fold,kind:S.kind,dist:S.dist,eff:S.eff,effa:S.effa,wave:S.wave,move:S.move,vol:S.vol/100});await ctx.resume();return true}catch(e){ctx=null;say('Le son ne marche pas dans ce navigateur. Essaie avec Chrome ou Edge.');return false}};
 const plot=(c,f)=>{const r=devicePixelRatio||1,W=c.clientWidth,H=c.clientHeight;if(!W)return;c.width=W*r;c.height=H*r;const x=c.getContext('2d');x.scale(r,r);x.lineJoin='round';f(x,W,H)};
 const line=(x,W,H,a,st,w,dash=[])=>{x.beginPath();x.strokeStyle=st;x.lineWidth=w;x.setLineDash(dash);const n=a.length;for(let i=0;i<n;i++){const X=i/(n-1)*W,Y=H/2-a[i]*(H/2-8);i?x.lineTo(X,Y):x.moveTo(X,Y)}x.stroke();x.setLineDash([])};
 const paint=()=>{const k=curve();plot(cv,(x,W,H)=>{x.strokeStyle='#1a240833';x.beginPath();x.moveTo(0,H/2);x.lineTo(W,H/2);x.stroke();line(x,W,H,BEND.M.origine,'#1a240877',1.5,[5,5]);if(MOVE[S.m])line(x,W,H,dosed(ends(S.m==='calme'?'ouvre':'calme')),'#1a240866',2);line(x,W,H,k,'#1a2408',3)});
  plot(wv,(x,W,H)=>{const c=bendCore(48000);c.set({curve:k,harden:S.harden,fold:S.fold,kind:S.kind,dist:S.dist,eff:S.eff,effa:S.effa,wave:S.wave,move:0,vol:1,on:45});const b=new Float32Array(128),a=[];for(let i=0;i<120;i++){c.render(b);if(i>111)a.push(...b)}
   let m=0,z=1;for(const v of a)m=Math.max(m,Math.abs(v));while(z<430&&!(a[z-1]-a[z]>m*.35))z++;line(x,W,H,a.slice(z,z+436).map(v=>v/(m||1)*.92),'#1a2408',2)})};
 let wait=0;const later=()=>{if(!wait)wait=requestAnimationFrame(()=>{wait=0;paint();post(shape());if(onNova)toNova()})};
 // to the synth, with our OS only: message 60, 0 and 1 = half a curve each, 2 = colour and amount, 3 = where are you?
 const ORDER=['origine','metal','verre','voix','creux','rauque','sale','extreme'];let onNova=false,dirty=false,going=null,lastCurve='',lastTab='';
 const halves=m=>{const p=Array.from({length:254},(_,i)=>Math.max(0,Math.min(16383,Math.round(m[Math.min(N-1,i*4)]*8192)+8192)));return[0,1].map(h=>{const d=p.slice(h*127,h*127+127).flatMap(v=>[v>>7,v&127]);return sx(0x60,h,...d,d.reduce((a,x)=>a+x,0)&127)})};
 const askNova=async()=>{let r=null;const f=(d,i)=>{if(i===inp&&isNova(d)&&d[7]===0x60&&d[8]===3)r={m:d[9],dose:d[10],busy:d[11]}};hear.add(f);out.send(sx(0x60,3));for(let t=0;t<15&&!r;t++)await sleep(60);hear.delete(f);return r};
 const toNova=()=>{dirty=true;return going||=(async()=>{try{while(dirty&&onNova&&nova&&!busy){dirty=false;if(isT()){const k=S.tabn+JSON.stringify(S.tab);if(k!==lastTab){lastTab=k;for(let i=0;i<8;i++){const d=S.tab[i].flatMap(v=>{const q=Math.max(0,Math.min(16383,Math.round(v*8192)+8192));return[q>>7,q&127]});out.send(sx(0x60,8,i,...d,d.reduce((a,x)=>a+x,0)&127));await sleep(95)}}}
    const m=isT()?11+S.ride:S.m==='pliee'?0:MOVE[S.m]?MOVE[S.m]:ORDER.indexOf(S.m),dose=isT()&&!S.ride?S.pos:S.dose;
    if(m<0){const h=halves(S.mat),k=h.map(x=>x.join()).join();if(k!==lastCurve){lastCurve=k;for(const x of h){out.send(x);await sleep(90)}}}
    out.send(sx(0x60,2,m<0?8:m,dose));out.send(sx(0x60,4,S.fold?S.kind:0,127));out.send(sx(0x60,5,S.dist?S.kind||1:0,127));out.send(sx(0x60,7,S.eff,S.effa));out.send(sx(0x60,9,S.loop,S.loopa));out.send(sx(0x60,10,S.rev,S.reva));out.send(sx(0x60,11,S.echo,S.echoa));out.send(sx(0x60,12,S.cho,S.choa));out.send(sx(0x60,13,S.comb,S.comba));out.send(sx(0x60,6,S.filt));await sleep(40)}}finally{going=null;if(onNova&&(!nova||busy))follow(false)}})()};
 /* the same settings, written in the OS file as those the synth starts with. Not the loop: it could howl at power-up */
 const word=v=>{const q=Math.max(0,Math.min(16383,Math.round(v*8192)+8192)),w=(q<<2&0xFFFF)^0x8000;return[w>>8,w&255]};
 BEND.boot=()=>{const b=[],txt=[],put=(k,...v)=>b.push([k,v]),on=(name,sel)=>{const e=document.querySelector(sel);txt.push([name,e?e.textContent.trim():''])};
  const m=isT()?11+S.ride:S.m==='pliee'?0:MOVE[S.m]?MOVE[S.m]:ORDER.indexOf(S.m),n=m<0?8:m,dose=isT()&&!S.ride?S.pos:S.dose;
  if(n&&(dose||n>10)){put('cmat',n);put('cdose',dose);put('cdirty',1);if(n===8)put('cuser',...Array.from({length:254},(_,i)=>word(S.mat[Math.min(N-1,i*4)])).flat());if(isT()){put('waves',...S.tab.flatMap(w=>w.flatMap(word)));txt.push(['Table d’ondes',S.tabn?document.querySelector(`#btabs [data-t="${S.tabn}"]`)?.textContent.trim()||'':''])}else S.m?on('Couleur',`#bmats [data-m="${S.m}"]`):txt.push(['Couleur','la tienne'])}
  if(S.fold&&S.kind){put('dtype',S.kind);put('damt',127);put('ddirty',1);on('Overdrive',`#t-bend [data-k="${S.kind}"]`)}
  if(S.dist){put('xtype',S.kind||1);put('xamt',127);put('xdirty',1);on('Distorsion pliée',`#t-bend [data-k="${S.kind||1}"]`)}
  for(const[v,a,k,ka,kd,name,sel]of[[S.eff,S.effa,'etype','eamt','edirty','Notre effet','e'],[S.rev,S.reva,'rtype','ramt','rdirty','Réverbe','rv'],[S.echo,S.echoa,'tkind','tamt','tdirty','Écho','ec'],[S.cho,S.choa,'htype','hamt','hdirty','Chorus','ch'],[S.comb,S.comba,'stype','samt','sdirty','Peigne','cb']])if(v){put(k,v);put(ka,a);put(kd,1);on(name,`[data-${sel}="${v}"]`)}
  if(S.filt){put('ftype',S.filt);on('Filtre Notch',`#t-fx [data-f="${S.filt}"]`)}
  if(S.osc){put('omode',1);txt.push(['Corde et tube','Allumés'])}
  return{b,txt}};
 const follow=v=>{onNova=v;lastCurve='';lastTab='';$('#bnova').setAttribute('aria-pressed',v)};
 const show=()=>{document.querySelectorAll('#btabs [data-t]').forEach(b=>b.setAttribute('aria-pressed',isT()&&b.dataset.t===S.tabn));document.querySelectorAll('#t-bend [data-r]').forEach(b=>b.setAttribute('aria-pressed',+b.dataset.r===S.ride));$('#bpos').disabled=!isT()||S.ride>0;document.querySelectorAll('#t-fx [data-rv]').forEach(b=>b.setAttribute('aria-pressed',+b.dataset.rv===S.rev));document.querySelectorAll('#t-fx [data-ec]').forEach(b=>b.setAttribute('aria-pressed',+b.dataset.ec===S.echo));document.querySelectorAll('#t-fx [data-ch]').forEach(b=>b.setAttribute('aria-pressed',+b.dataset.ch===S.cho));document.querySelectorAll('#t-fx [data-cb]').forEach(b=>b.setAttribute('aria-pressed',+b.dataset.cb===S.comb));document.querySelectorAll('#t-bend [data-l]').forEach(b=>b.setAttribute('aria-pressed',+b.dataset.l===S.loop));document.querySelectorAll('#t-bend [data-e]').forEach(b=>b.setAttribute('aria-pressed',+b.dataset.e===S.eff));document.querySelectorAll('#t-fx [data-f]').forEach(b=>b.setAttribute('aria-pressed',+b.dataset.f===S.filt));document.querySelectorAll('#bmats [data-m]').forEach(b=>b.setAttribute('aria-pressed',b.dataset.m===S.m));document.querySelectorAll('#t-bend [data-w]').forEach(b=>b.setAttribute('aria-pressed',+b.dataset.w===S.wave));document.querySelectorAll('#t-bend [data-v]').forEach(b=>b.setAttribute('aria-pressed',+b.dataset.v===S.move));document.querySelectorAll('#t-bend [data-k]').forEach(b=>b.setAttribute('aria-pressed',+b.dataset.k===S.kind));
  for(const k of['dose','harden','fold','dist','effa','loopa','reva','echoa','choa','comba','pos','vol']){$('#b'+k).value=S[k];const o=$('#b'+k+'v');if(o)o.textContent=S[k]}pref.set('bend',JSON.stringify({...S,mat:S.m?null:q3(S.mat)}));later()};
 const pick=m=>{S.m=m;S.fold=0;S.dose=127;if(m==='pliee'){S.mat=BEND.M.origine.slice();S.fold=72;S.harden=110}else S.mat=(BEND.M[m]||ends(m)).slice();post({fold:S.fold,harden:S.harden});show()};
 document.querySelectorAll('#bmats [data-m]').forEach(b=>b.onclick=()=>{pick(b.dataset.m);say(m2[b.dataset.m])});
 const m2={origine:'Le son du Nova tel qu’il est.',metal:'Une résonance discrète, assez proche de l’origine.',verre:'Une résonance plus haute, plus marquée.',voix:'Deux résonances qui bougent ensemble.',creux:'Une grosse bosse dans les bas-médiums.',rauque:'De petites dents dans le front : des aigus râpeux.',sale:'Des marches au hasard.',extreme:'De grandes vagues qui ne se calment jamais.',ouvre:'Simple au départ. Tiens la note : le son s’ouvre en trois secondes, et se referme quand tu lâches.',calme:'Sauvage à l’attaque, puis le son se calme en une seconde et demie.',pliee:'L’onde se replie sur elle-même. Le réglage Pliage fait tout le travail.'};
 $('#bluck').onclick=()=>{S.m='';S.mat=BEND.chance();S.dose=127;S.fold=Math.random()<.3?20+Math.random()*70|0:0;post({fold:S.fold});show();say('Tirage au hasard. S’il te plaît, enregistre-le : il ne reviendra pas.')};
 $('#bsmooth').onclick=()=>{const a=S.mat,o=a.slice();for(let i=1;i<N-1;i++){let s=0,n=0;for(let j=i-12;j<=Math.min(N-1,i+12);j++){s+=j<0?-a[-j]:a[j];n++}o[i]=s/n}S.mat=o;S.m='';show();say('Courbe adoucie.')};
 $('#bnova').onclick=async()=>{if(onNova){follow(false);return say('Le Nova garde cette courbe. Il ne suit plus les changements.')}
  const r=await askNova();if(!r)return say('Ce Nova ne sait pas recevoir de courbe : il lui faut l’OS modifié, version avec la couleur.');follow(true);await toNova();if(onNova)say(S.kind?'Le Nova joue cette courbe et ce pli. Tourne son bouton Overdrive pour plier.':'Le Nova joue cette courbe et suit tes changements. Harden et Overdrive se règlent sur sa façade.')};
 // everything back to where it was: the page, and the synth if it is there
 const reset=()=>{const vol=S.vol;Object.assign(S,DEF(),{vol});follow(false);if(playing)stop();post({...shape(),harden:S.harden,fold:0,kind:0,dist:0,eff:0,effa:S.effa,wave:0,move:0});
  if(nova&&out&&!busy){for(const m of[[2,0,127],[4,0,127],[5,0,127],[6,0],[7,0,0],[9,0,0],[10,0,64],[11,0,64],[14,0,0],[12,0,127],[13,0,90]])out.send(sx(0x60,...m));strung(0)}
  show();say(nova?'Tout est revenu par défaut, ici et dans le Nova.':'Tout est revenu par défaut.')};
 $('#bnovab').onclick=$('#bdef').onclick=reset;
 for(const k of['dose','harden','fold','dist','effa','loopa','reva','echoa','choa','comba','pos','vol'])$('#b'+k).oninput=e=>{S[k]=+e.target.value;if(k==='pos'){if(isT())setPos()}else if(k!=='dose')post({[k]:k==='vol'?S.vol/100:S[k]});show()};
 document.querySelectorAll('#t-bend [data-w]').forEach(b=>b.onclick=()=>{S.wave=+b.dataset.w;post({wave:S.wave});show()});document.querySelectorAll('#t-bend [data-v]').forEach(b=>b.onclick=()=>{S.move=+b.dataset.v;post({move:S.move});show()});
 document.querySelectorAll('#t-bend [data-k]').forEach(b=>b.onclick=()=>{S.kind=+b.dataset.k;post({kind:S.kind});if(!S.fold)say('Monte le réglage Pliage pour l’entendre.');show()});
 document.querySelectorAll('#t-bend [data-e]').forEach(b=>b.onclick=()=>{S.eff=+b.dataset.e;post({eff:S.eff});show()});
 // the effects: each choice goes to the synth at once, no need to follow
 const FX={ch:['cho','choa',12],rv:['rev','reva',10],ec:['echo','echoa',11],cb:['comb','comba',13],f:['filt','',6]},fxout=k=>{if(!nova||!out||busy)return false;const[t,a,op]=FX[k];pend.set('fx'+k,()=>out.send(sx(0x60,op,S[t],S[a]||0)));pump();return nova.os==='OS 2.0 + looper'};let told4='';const fxsay=t=>$('#fxinfo').textContent=tr(told4=t);
 for(const k in FX){document.querySelectorAll(`#t-fx [data-${k}]`).forEach(b=>b.onclick=()=>{S[FX[k][0]]=+b.dataset[k];const ok=fxout(k);show();fxsay(ok?k==='f'?'Dans le Nova. Le filtre Notch change à la prochaine note.':'Dans le Nova.':nova?'Ce Nova a l’OS officiel : il lui faut l’OS modifié pour changer d’effet.':'Choix retenu. Sans Nova connecté, écoute l’extrait.');if(on&&on.replace(/\d/,'')===k)clip(k+S[FX[k][0]]);else lit()});if(FX[k][1])$('#b'+FX[k][1]).addEventListener('input',()=>fxout(k))}
 $('#fxdef').onclick=()=>{const d=DEF();for(const k in FX){S[FX[k][0]]=d[FX[k][0]];if(FX[k][1])S[FX[k][1]]=d[FX[k][1]];fxout(k)}quiet();show();fxsay('Les effets d’origine sont revenus.')};
 /* short recordings of the simulated synth, to hear a choice without a Nova */
 const player=new Audio();let on='';const sel=k=>S[{ch:'cho',cb:'comb',rv:'rev',ec:'echo',f:'filt'}[k]],lit=()=>{const mark=(b,k)=>b.firstChild.data=tr(on&&on===k?'■ Arrêter':'▶ Écouter');document.querySelectorAll('[data-clip]').forEach(b=>mark(b,b.dataset.clip));document.querySelectorAll('[data-ck]').forEach(b=>mark(b,b.dataset.ck+sel(b.dataset.ck)))},
  quiet=()=>{player.pause();on='';lit()},clip=k=>{if(on===k)return quiet();if(playing)stop();on=k;player.src='data:audio/mpeg;base64,'+CLIPS[k];player.play().catch(e=>{if(e.name!=='AbortError')quiet()});lit()};
 player.onended=quiet;document.querySelectorAll('[data-ck]').forEach(b=>b.onclick=()=>clip(b.dataset.ck+sel(b.dataset.ck)));BEND.quiet=quiet;still.push(()=>lit());
 /* the string in place of oscillator 3: a mode of the Nova, and a few sounds of our own for it */
 let told3='';const sings=t=>$('#bstrinfo').textContent=tr(told3=t),strung=v=>{S.osc=v;pref.set('bend',JSON.stringify({...S,mat:S.m?null:q3(S.mat)}));document.querySelectorAll('#bstring [data-os]').forEach(b=>b.setAttribute('aria-pressed',+b.dataset.os===v))},string=async v=>{if(!nova||!await askNova()){sings('Il faut l’OS modifié, dans sa version avec la corde et le tube.');return false}out.send(sx(0x60,14,v,0));strung(v);return true};
 document.querySelectorAll('#bstring [data-os]').forEach(b=>b.onclick=async()=>{const v=+b.dataset.os;if(await string(v))sings(v?'Allumés. Ils s’entendent dans les sons faits pour eux.':'Éteints. L’oscillateur 3 est redevenu normal.')});
 still.push(()=>$('#bstrinfo').textContent=tr(told3));still.push(()=>$('#fxinfo').textContent=tr(told4));const strs=STRINGS.map(x=>{const d=Uint8Array.from(atob(x.d),c=>c.charCodeAt(0));return{...x,m:[sx(0,9,...d.slice(0,286)),sx(0x1E,9,...d.slice(286))]}});BEND.strs=strs;
 const rows=()=>$('#bstrs').replaceChildren(el('table',{},...strs.map(x=>el('tr',{},el('td',{},x.n),el('td',{},x.fr),el('td',{},el('div',{class:'row'},el('button',{class:'b alt','data-clip':x.n,onclick:()=>clip(x.n)},'▶ Écouter'),el('button',{class:'b alt','data-need':'',disabled:!nova||busy,onclick:async()=>{if(!await string(1))return;for(const m of x.m){out.send(m);await sleep(170)}lcd('À l’écoute sur le Nova\n'+x.n);sings('Le Nova joue ce son. Rien n’est écrit.')}},'Envoyer au Nova'),el('button',{class:'b alt','data-need':'',disabled:!nova||busy,onclick:()=>store(...x.m,x.n)},'Ranger…')))))));still.push(rows);rows();
 document.querySelectorAll('#t-bend [data-l]').forEach(b=>b.onclick=()=>{S.loop=+b.dataset.l;show();say(!S.loop?'Boucle coupée.':onNova?'La boucle est fermée. Monte doucement : elle peut hurler d’un coup.':'Cette boucle existe seulement dans le Nova, quand il suit.')});
 // wavetables
 const told={voyelles:'De A à OU, en passant par É, I et O.',ouverture:'D’une onde ronde à une onde brillante, comme un filtre qui s’ouvre.',orgue:'Les tirettes d’un orgue, du grave à l’aigu.',sirene:'Un harmonique qui grimpe tout seul au-dessus de la note.',cloches:'Des harmoniques éloignés, qui vont et viennent.'};
 document.querySelectorAll('#btabs [data-t]').forEach(b=>b.onclick=()=>{setTab(BEND.table(BEND.TABLES[b.dataset.t]()),b.dataset.t);show();say(told[b.dataset.t])});
 $('#btluck').onclick=()=>{setTab(BEND.table(BEND.luck()),'');show();say('Une table au hasard. S’il te plaît, enregistre-la : elle ne reviendra pas.')};
 document.querySelectorAll('#t-bend [data-r]').forEach(b=>b.onclick=()=>{S.ride=+b.dataset.r;if(isT())setPos();else say('Choisis d’abord une table.');show()});
 $('#btopen').onchange=async e=>{const f=e.target.files[0];e.target.value='';if(!f)return;try{if(f.size>3e7)throw 0;const d=new Uint8Array(await f.arrayBuffer());let x,rate;
  try{({x,rate}=readWav(d))}catch(_){const c=new OfflineAudioContext(1,1,44100),b=await c.decodeAudioData(d.buffer.slice(0));x=Float64Array.from(b.getChannelData(0));rate=b.sampleRate} // mp3 and others: the browser reads them
  const cut=x.length>rate*6;if(cut)x=x.slice(0,Math.round(rate*6));if(x.length<16)throw 0;const a=BEND.fromSound(x,rate);if(!a.frames.some(w=>w.some(v=>v>1e-5)))throw 0;const own=S.m!=='table';setTab(BEND.table(a.frames),'');if(!a.waves&&own&&!S.ride){S.ride=1;setPos()}show();
  say(a.waves?'Table ouverte. Harden est à 50 : c’est là que l’onde est juste.':!a.pitched?'Ce son n’a pas de hauteur claire : j’en ai gardé la couleur, pas les notes.':cut?'J’ai pris les six premières secondes. Tiens une note : elle refait le chemin du son.':'Ton son est devenu une table. Tiens une note : elle refait le chemin du son.')}catch(_){say('Je n’arrive pas à lire ce fichier. Essaie un petit .wav ou .mp3.')}};
 const readWav=d=>{const v=new DataView(d.buffer,d.byteOffset,d.length),id=o=>String.fromCharCode(...d.slice(o,o+4));if(id(0)!=='RIFF'||id(8)!=='WAVE')throw 0;let o=12,F=null;while(o+8<=d.length){const n=v.getUint32(o+4,true),b=o+8;if(id(o)==='fmt '){F={k:v.getUint16(b,true),c:v.getUint16(b+2,true),r:v.getUint32(b+4,true),w:v.getUint16(b+14,true)/8};if(F.k===0xFFFE)F.k=v.getUint16(b+24,true)}
   else if(id(o)==='data'&&F&&F.c&&F.w){const N=Math.floor(Math.min(n,d.length-b)/(F.w*F.c)),x=new Float64Array(N);for(let i=0;i<N;i++){const q=b+i*F.w*F.c;x[i]=F.k===3?(F.w===8?v.getFloat64(q,true):v.getFloat32(q,true)):F.w===1?(d[q]-128)/128:F.w===2?v.getInt16(q,true)/32768:F.w===3?(v.getUint16(q,true)|v.getInt8(q+2)<<16)/8388608:v.getInt32(q,true)/2147483648;if(!Number.isFinite(x[i]))throw 0}if(!(F.r>3000))throw 0;return{x,rate:F.r}}o=b+n+(n&1)}throw 0};
 // draw on the curve
 let last=null;const at=e=>{const r=cv.getBoundingClientRect();return[Math.max(1,Math.min(N-1,Math.round((e.clientX-r.left)/r.width*(N-1)))),Math.max(-.98,Math.min(.98,(r.height/2-(e.clientY-r.top))/(r.height/2-8)))]};
 const ink=p=>{const[a,b]=last[0]<p[0]?[last,p]:[p,last];for(let i=a[0];i<=b[0];i++)S.mat[i]=(b[0]===a[0]?p[1]:a[1]+(b[1]-a[1])*(i-a[0])/(b[0]-a[0]))*Math.min(1,i/12);last=p;later()};
 cv.onpointerdown=e=>{cv.setPointerCapture(e.pointerId);S.mat=curve();S.dose=127;S.m='';last=at(e);ink(last);show();say('Ta courbe à toi. Le trait pointillé est l’origine.')};cv.onpointermove=e=>{if(last)for(const x of e.getCoalescedEvents?.().length?e.getCoalescedEvents():[e])ink(at(x))};cv.onpointerup=cv.onpointercancel=()=>{if(last){last=null;show()}};
 // phrase, keyboard
 const T=60/104,seq={length:T*16,notes:[]};[33,45,33,57,45,33,60,52,29,41,29,53,41,48,45,36].forEach((n,i)=>seq.notes.push([n,i*T/2,T*.42],[n,(i+16)*T/2,T*.42]));[[57,60,64],[53,57,60],[57,60,64],[55,59,62]].forEach((c,i)=>c.forEach(n=>seq.notes.push([n,i*4*T,3.8*T])));
 const stop=()=>{playing=false;post({seq:null});$('#bplay').firstChild.data=tr('Jouer une phrase')};
 $('#bplay').onclick=async()=>{if(playing)return stop();if(await wake()){playing=true;post({seq});$('#bplay').firstChild.data=tr('Arrêter')}};still.push(()=>$('#bplay').firstChild.data=tr(playing?'Arrêter':'Jouer une phrase'),()=>say(told2),()=>cv.setAttribute('aria-label',tr('Courbe à dessiner à la souris')),()=>wv.setAttribute('aria-label',tr('Forme de l’onde obtenue')),()=>$('#bkeys').setAttribute('aria-label',tr('Clavier')));
 const held=new Map(),keyEl=n=>$(`#bkeys [data-n="${n}"]`),down=async(id,n)=>{if(held.has(id))return;held.set(id,n);keyEl(n)?.classList.add('on');if(await wake()&&held.get(id)===n)post({on:n})},up=id=>{const n=held.get(id);if(n==null)return;held.delete(id);keyEl(n)?.classList.remove('on');post({off:n})};
 for(let n=36,w=0;n<=72;n++){const b=[1,3,6,8,10].includes(n%12),k=el('i',{'data-n':n,class:b?'bk':'','style':`left:${(b?w-.32:w)/22*100}%;width:${(b?.64:1)/22*100}%`});if(!b)w++;$('#bkeys').append(k)}
 $('#bkeys').onpointerdown=e=>{const n=e.target.dataset.n;if(n){e.preventDefault();$('#bkeys').setPointerCapture(e.pointerId);down('p'+e.pointerId,+n)}};
 $('#bkeys').onpointermove=e=>{const id='p'+e.pointerId;if(!held.has(id))return;const n=+document.elementFromPoint(e.clientX,e.clientY)?.dataset?.n;if(n&&n!==held.get(id)){up(id);down(id,n)}};$('#bkeys').onpointerup=$('#bkeys').onpointercancel=e=>up('p'+e.pointerId);
 const KEYS=['KeyA','KeyW','KeyS','KeyE','KeyD','KeyF','KeyT','KeyG','KeyY','KeyH','KeyU','KeyJ','KeyK'];
 addEventListener('keydown',e=>{const i=KEYS.indexOf(e.code);if(i<0||e.repeat||e.metaKey||e.ctrlKey||e.altKey||$('#t-bend').hidden||$('#dlg').open)return;down(e.code,48+i)});addEventListener('keyup',e=>up(e.code));addEventListener('blur',()=>{for(const id of[...held.keys()])up(id)});
 // files
 $('#bkeepc').onclick=()=>{download('NovaII_courbe_'+fstamp(new Date())+'.json',JSON.stringify({nova2curve:1,curve:q3(curve()),harden:S.harden,fold:S.fold,kind:S.kind,dist:S.dist,eff:S.eff,effa:S.effa,wave:S.wave,move:S.move,filt:S.filt,...(MOVE[S.m]?{follow:S.m,dose:S.dose}:{}),...(isT()?{table:S.tab,pos:S.pos,ride:S.ride}:{})}));say('Courbe enregistrée dans tes Téléchargements.')};
 const goodTab=t=>Array.isArray(t)&&t.length===8&&t.every(w=>Array.isArray(w)&&w.length===127&&w.every(x=>Number.isFinite(x)&&Math.abs(x)<=1));
 $('#bopen').onchange=async e=>{const f=e.target.files[0];e.target.value='';if(!f)return;try{const o=JSON.parse(await f.text()),lim=(v,m,d)=>Number.isFinite(v)?Math.max(0,Math.min(m,Math.round(v))):d;if(o.nova2curve!==1||!Array.isArray(o.curve)||o.curve.length!==N||!o.curve.every(Number.isFinite))throw 0;
  Object.assign(S,{m:'',mat:Float32Array.from(o.curve,x=>Math.max(-.98,Math.min(.98,x))),dose:127,harden:lim(o.harden,127,64),fold:lim(o.fold,127,0),kind:lim(o.kind,5,0),dist:lim(o.dist,127,0),eff:lim(o.eff,3,0),effa:lim(o.effa,127,64),filt:lim(o.filt,3,0),wave:lim(o.wave,2,0),move:lim(o.move,2,0)});if(MOVE.hasOwnProperty(o.follow)){S.m=o.follow;S.mat=ends(o.follow).slice();S.dose=lim(o.dose,127,127)}if(goodTab(o.table)){S.m='table';S.tab=o.table;S.tabn='';S.pos=lim(o.pos,127,0);S.ride=lim(o.ride,2,0);setPos()}post({harden:S.harden,fold:S.fold,kind:S.kind,dist:S.dist,eff:S.eff,effa:S.effa,wave:S.wave,move:S.move});show();say('Courbe ouverte.')}catch(_){say('Ce fichier n’est pas une courbe du Compagnon.')}};
 try{const o=JSON.parse(pref.get('bend')||'null');if(o){for(const k of['dose','harden','fold','kind','dist','eff','effa','filt','rev','reva','echo','echoa','cho','choa','comb','comba','osc','pos','ride','wave','move','vol'])if(Number.isFinite(o[k]))S[k]=o[k];if(goodTab(o.tab))S.tab=o.tab;S.tabn=typeof o.tabn==='string'?o.tabn:'';if(o.m==='table'){if(S.tab){S.m='table';setPos()}}else if(o.m&&(BEND.M[o.m]||o.m==='pliee'||MOVE[o.m])){S.m=o.m;S.mat=(BEND.M[o.m]||(MOVE[o.m]?ends(o.m):BEND.M.origine)).slice()}else if(Array.isArray(o.mat)&&o.mat.length===N){S.m='';S.mat=Float32Array.from(o.mat)}}}catch(_){}
 new ResizeObserver(later).observe(cv);show();if(S.m)say(m2[S.m]);BEND.S=S;BEND.stop=stop;BEND.halves=halves;BEND.probe=()=>({onNova,going,ctx,node,msgs,playing});
}
