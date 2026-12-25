/* a voice as the vocoder's 42 bands: 96 frames at most, 16 steps of 3 dB. Pure, no page: also run by the tests */
const VOICE=(()=>{const N=42,F=[...Array(N)].map((_,k)=>k<32?2536*1.1447**(k-31):3104*1.1465**(k-32));
 const BW=F.map((f,k)=>f*.15);
 function fft(re,im){const n=re.length;for(let i=1,j=0;i<n;i++){let b=n>>1;for(;j&b;b>>=1)j^=b;j^=b;if(i<j){[re[i],re[j]]=[re[j],re[i]];[im[i],im[j]]=[im[j],im[i]]}}
  for(let L=2;L<=n;L<<=1){const a=-2*Math.PI/L,wr=Math.cos(a),wi=Math.sin(a);for(let i=0;i<n;i+=L){let r=1,q=0;for(let j=i;j<i+L/2;j++){const k=j+L/2,x=re[k]*r-im[k]*q,y=re[k]*q+im[k]*r;re[k]=re[j]-x;im[k]=im[j]-y;re[j]+=x;im[j]+=y;const t=r*wr-q*wi;q=r*wi+q*wr;r=t}}}}
 /* samples, rate -> {frames, ms, levels: frames x 42} ; silence at both ends goes, the whole is stretched over the frames there are */
 function analyse(x,sr,max=95,bar=false){let pk=0;for(const v of x)pk=Math.max(pk,Math.abs(v));if(pk<1e-3)return null;const th=pk*.03;let a=0,b=x.length-1;while(Math.abs(x[a])<th)a++;while(Math.abs(x[b])<th)b--;a=Math.max(0,a-sr*.01|0);b=Math.min(x.length,b+sr*.04|0);if(bar){a=0;b=x.length}const len=(b-a)/sr,ms=bar?len*1000/96:Math.min(60,Math.max(20,len*1000/max)),n=bar?96:Math.min(max,Math.ceil(len*1000/ms));
  const W=2**Math.round(Math.log2(sr*.036)),w=[...Array(W)].map((_,i)=>.5-.5*Math.cos(2*Math.PI*i/W)),E=[];let top=0;
  for(let f=0;f<n;f++){const c=a+(f+.5)*ms/1000*sr|0,re=new Float64Array(W),im=new Float64Array(W);for(let i=0;i<W;i++){const s=x[c-W/2+i|0]||0,p=x[c-W/2+i-1|0]||0;re[i]=(s-.9*p)*w[i]}fft(re,im);
   const e=F.map((fc,k)=>{const lo=(fc-BW[k]*.6)*W/sr,hi=(fc+BW[k]*.6)*W/sr;let s=0,m=0;for(let i=Math.max(1,Math.floor(lo));i<=Math.ceil(hi)&&i<W/2;i++){const g=Math.max(0,Math.min(1,Math.min(i-lo,hi-i)+.5));s+=(re[i]**2+im[i]**2)*g;m+=g}return Math.sqrt(s/Math.max(m,.5))});E.push(e);for(const v of e)top=Math.max(top,v)}
  /* the loudest moments fill the scale; quiet consonants are lifted a little */
  const L=[];for(const e of E){const m=Math.max(...e),lift=Math.min(2.8,(top/Math.max(m,top*.02))**.35);L.push(e.map(v=>{const d=20*Math.log10(Math.max(v*lift/top,1e-6));return Math.max(0,Math.min(15,Math.round(15+(d+1)/3)))}))}
  if(!bar)L.push(Array(N).fill(0));return{frames:L.length,ms,levels:L}}
 /* one bar of 4/4, 96 frames, one per clock: drums made of their spectrum, and a filter that jumps at each sixteenth */
 const dB=(f,c,oct)=>-3*((Math.log2(f/c)/oct)**2),HIT={
  k:(f,t)=>Math.max(dB(f,52+110*Math.exp(-t/1.1),.42)-1.5*t,t<1?-9-6*Math.abs(Math.log2(f/2500)):-99),
  s:(f,t)=>Math.max(dB(f,210,.35)-5-4.5*t,(f>900?-1.5*Math.abs(Math.log2(f/3500)):-14)-2-3.6*t),
  h:(f,t)=>(f>5000?-5:-5-14*Math.log2(5000/f))-9*t,
  o:(f,t)=>(f>5000?-5:-5-14*Math.log2(5000/f))-2.1*t,
  c:(f,t)=>dB(f,1300,.7)-3-(t%1.5<1&&t<4?0:7)-3*Math.max(0,t-3)};
 const levels=g=>Array.from({length:96},(_,i)=>F.map(f=>Math.max(0,Math.min(15,Math.round(15+g(f,i)/3)))));
 /* rows: a letter of HIT, sixteen steps; a digit is how loud, 9 = full. The end of the bar rings on into its start */
 function drums(rows){return levels((f,i)=>{let e=-99;for(const[k,r]of Object.entries(rows))for(let q=0;q<16;q++){const v=+r[q]||0;if(!v)continue;const t=(i-6*q+96)%96;e=Math.max(e,HIT[k](f,t)-(9-v)*2.5)}return e})}
 /* notes: for each step where the filter opens, in Hz, 0 = it goes on closing */
 function dance(notes,fall=3,oct=.33){return levels((f,i)=>{let q=i/6|0,t=i%6,n=0;while(!notes[q]&&n<16){q=(q+15)%16;t+=6;n++}return Math.max(Math.max(dB(f,notes[q],oct),dB(f,notes[q]*2.7,oct*.8)-7)-fall*t,f<140?-18:-99)})}
 /* one step drawn by hand: the filter opens at band k, the lowest band = silence */
 function put(L,q,k){for(let t=0;t<6;t++)L[6*q+t]=F.map((f,b)=>k?Math.max(f<140?L[6*q+t][b]:0,Math.min(15,Math.round(15+(Math.max(dB(f,F[k],.33),dB(f,F[k]*2.7,.27)-7)-2.5*t)/3))):0)}
 const BARS=[
  ['Batterie : tout droit',()=>drums({k:'9000900090009000',s:'0000900000009000',h:'0060006000600060'})],
  ['Batterie : syncopée',()=>drums({k:'9000000500900000',s:'0000900300009002',h:'7050704070507040',o:'0000000000000060'})],
  ['Batterie : lente et lourde',()=>drums({k:'9000000000960000',s:'0000000090000000',h:'6000600060006033',c:'0000000080000000'})],
  ['Filtre qui danse',()=>dance([300,1200,500,2400,300,900,3600,600,300,1800,500,1200,4500,700,2400,900])],
  ['Filtre qui rebondit',()=>dance([400,0,0,1600,0,0,800,0,3200,0,0,1200,0,0,2400,0],2)],
  ['Filtre qui monte',()=>dance(Array.from({length:16},(_,i)=>250*2**(i*.29)),4)],
  ['Une mesure vide, à dessiner',()=>levels(()=>-99)]].map(([n,f])=>({n,get:()=>({frames:96,ms:125/6,bar:true,levels:f()})}));
 /* the messages for the Nova: pieces of six frames, then how to play them */
 function messages(v,src=3,way=0){const out=[],T=v.levels;for(let p=0;p*6<T.length;p++){const q=[];for(let f=0;f<6;f++)q.push(...(T[6*p+f]||Array(N).fill(0)));out.push([0x60,16,p,...q,q.reduce((a,b)=>a+b,0)&127])}const s=Math.round(4096/v.ms);out.push([0x60,17,src,way,T.length,s>>7&127,s&127]);return out}
 return{N,F,analyse,messages,BARS,put}})();
if(typeof module!=='undefined')module.exports=VOICE;
