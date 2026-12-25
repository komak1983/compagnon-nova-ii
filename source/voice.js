/* a voice as the vocoder's 42 bands: 96 frames at most, 16 steps of 3 dB. Pure, no page: also run by the tests */
const VOICE=(()=>{const N=42,F=[...Array(N)].map((_,k)=>k<32?2536*1.1447**(k-31):3104*1.1465**(k-32));
 const BW=F.map((f,k)=>f*.15);
 function fft(re,im){const n=re.length;for(let i=1,j=0;i<n;i++){let b=n>>1;for(;j&b;b>>=1)j^=b;j^=b;if(i<j){[re[i],re[j]]=[re[j],re[i]];[im[i],im[j]]=[im[j],im[i]]}}
  for(let L=2;L<=n;L<<=1){const a=-2*Math.PI/L,wr=Math.cos(a),wi=Math.sin(a);for(let i=0;i<n;i+=L){let r=1,q=0;for(let j=i;j<i+L/2;j++){const k=j+L/2,x=re[k]*r-im[k]*q,y=re[k]*q+im[k]*r;re[k]=re[j]-x;im[k]=im[j]-y;re[j]+=x;im[j]+=y;const t=r*wr-q*wi;q=r*wi+q*wr;r=t}}}}
 /* samples, rate -> {frames, ms, levels: frames x 42} ; silence at both ends goes, the whole is stretched over the frames there are */
 function analyse(x,sr,max=95){let pk=0;for(const v of x)pk=Math.max(pk,Math.abs(v));if(pk<1e-3)return null;const th=pk*.03;let a=0,b=x.length-1;while(Math.abs(x[a])<th)a++;while(Math.abs(x[b])<th)b--;a=Math.max(0,a-sr*.01|0);b=Math.min(x.length,b+sr*.04|0);const len=(b-a)/sr,ms=Math.min(60,Math.max(20,len*1000/max)),n=Math.min(max,Math.ceil(len*1000/ms));
  const W=2**Math.round(Math.log2(sr*.036)),w=[...Array(W)].map((_,i)=>.5-.5*Math.cos(2*Math.PI*i/W)),E=[];let top=0;
  for(let f=0;f<n;f++){const c=a+(f+.5)*ms/1000*sr|0,re=new Float64Array(W),im=new Float64Array(W);for(let i=0;i<W;i++){const s=x[c-W/2+i|0]||0,p=x[c-W/2+i-1|0]||0;re[i]=(s-.9*p)*w[i]}fft(re,im);
   const e=F.map((fc,k)=>{const lo=(fc-BW[k]*.6)*W/sr,hi=(fc+BW[k]*.6)*W/sr;let s=0,m=0;for(let i=Math.max(1,Math.floor(lo));i<=Math.ceil(hi)&&i<W/2;i++){const g=Math.max(0,Math.min(1,Math.min(i-lo,hi-i)+.5));s+=(re[i]**2+im[i]**2)*g;m+=g}return Math.sqrt(s/Math.max(m,.5))});E.push(e);for(const v of e)top=Math.max(top,v)}
  /* the loudest moments fill the scale; quiet consonants are lifted a little */
  const L=[];for(const e of E){const m=Math.max(...e),lift=Math.min(2.8,(top/Math.max(m,top*.02))**.35);L.push(e.map(v=>{const d=20*Math.log10(Math.max(v*lift/top,1e-6));return Math.max(0,Math.min(15,Math.round(15+(d+1)/3)))}))}
  L.push(Array(N).fill(0));return{frames:L.length,ms,levels:L}}
 /* the messages for the Nova: pieces of six frames, then how to play them */
 function messages(v,src=3,way=0){const out=[],T=v.levels;for(let p=0;p*6<T.length;p++){const q=[];for(let f=0;f<6;f++)q.push(...(T[6*p+f]||Array(N).fill(0)));out.push([0x60,16,p,...q,q.reduce((a,b)=>a+b,0)&127])}const s=Math.round(4096/v.ms);out.push([0x60,17,src,way,T.length,s>>7&127,s&127]);return out}
 return{N,F,analyse,messages}})();
if(typeof module!=='undefined')module.exports=VOICE;
