const BUILD=require('path').resolve(__dirname,'../build');process.chdir(BUILD);
const pp=require('puppeteer-core'),{spawn}=require('child_process'),fs=require('fs');
const sleep=ms=>new Promise(r=>setTimeout(r,ms));let bad=0;const ck=(c,n)=>{console.log(c?'OK  ':'FAIL',n);if(!c)bad++};
(async()=>{
 const srv=spawn(BUILD+'/srv',[BUILD+'/looper_os.bin']);let buf='',q=[],page;
 srv.stdout.on('data',d=>{buf+=d;let i;while((i=('\n'+buf).indexOf('\n.\n'))>=0){const part=buf.slice(0,i);buf=buf.slice(i+2);const r=q.shift();r&&r(part)}});
 // '.' also ends lines of the screen text, so split on a line that is only a dot
 const raw=s=>new Promise(r=>{q.push(r);srv.stdin.write(s+'\n')});
 let drop=0;const deliver=p=>{const m=p.split('\n').filter(l=>l.startsWith('M ')).map(l=>l.slice(2)).filter(()=>!(drop&&Math.random()<drop));if(m.length)page.evaluate(a=>window.__rx(a),m).catch(()=>{})};
 const cmd=async s=>{const p=await raw(s);deliver(p);return p};
 const br=await pp.launch({executablePath:process.env.CHROME||'/usr/bin/google-chrome',headless:true,args:['--no-sandbox','--allow-file-access-from-files']});
 page=await br.newPage();await page.evaluateOnNewDocument(()=>{try{localStorage.getItem('nova2.lang')||localStorage.setItem('nova2.lang','fr')}catch(e){}});await page.setViewport({width:1100,height:850});page.on('pageerror',e=>{console.log('PAGE ERROR',e.message);bad++});page.on('console',m=>m.type()==='error'&&console.log('console',m.text()));
 const cdp=await page.createCDPSession();fs.rmSync('dl',{recursive:true,force:true});fs.mkdirSync('dl');await cdp.send('Browser.setDownloadBehavior',{behavior:'allow',downloadPath:process.cwd()+'/dl'});
 let sent=0;await page.exposeFunction('__tx',async h=>{sent++;await cmd('S '+h)});
 await page.evaluateOnNewDocument(()=>{window.__novaSpeed=60;const mk=(id,name,type)=>({id,name,type,state:'connected'});const i=mk('i1','Nova IN','input'),i2=mk('i2','Autre','input'),o=mk('o1','Autre sortie','output'),o2=mk('o2','Interface MIDI','output');o.send=()=>{};let ch=Promise.resolve();o2.send=d=>{const h=[...d].map(x=>x.toString(16).padStart(2,'0')).join('');if(window.__nofail===undefined||1)ch=ch.then(()=>window.__tx(h))};
  window.__rx=a=>{for(const h of a){const d=Uint8Array.from(h.match(/../g),x=>parseInt(x,16));i.onmidimessage&&i.onmidimessage({data:d})}};window.__idle=()=>ch;
  navigator.requestMIDIAccess=async()=>({inputs:new Map([['i2',i2],['i1',i]]),outputs:new Map([['o1',o],['o2',o2]])})});
 let run=true;(async()=>{while(run){await cmd('R 60');await sleep(q.length>3?20:2)}})();
 await page.goto('file://'+require('path').resolve(BUILD,'../index.html'));
 ck(await page.evaluate(()=>isSecureContext&&!!crypto.subtle),'contexte securise en ouvrant le fichier directement');
 const text=s=>page.$eval(s,e=>e.innerText),click=async(t,root='body')=>{const ok=await page.evaluate((t,root)=>{const b=[...document.querySelectorAll(root+' button,'+root+' label.b')].filter(x=>x.offsetParent&&x.innerText.trim()===t&&!x.disabled)[0];if(!b)return false;b.click();return true},t,root);if(!ok)throw Error('bouton introuvable: '+t+' / '+await page.evaluate(()=>document.querySelector('#dlg').open?document.querySelector('#dlg').innerText:document.querySelector('main').innerText.slice(0,300)))};
 const dlg=async(title,to=240000)=>{const t0=Date.now();while(Date.now()-t0<to){const d=await page.evaluate(()=>document.querySelector('#dlg').open?document.querySelector('#dlg').innerText:'');if(d.startsWith(title))return d;await sleep(100)}throw Error('attendu '+title+' / vu: '+await page.evaluate(()=>document.querySelector('#dlg').innerText))};
 const tab=t=>page.evaluate(t=>document.querySelector(`nav [data-t=${t}]`).click(),t),shot=n=>page.screenshot({path:`shot_${n}.png`});
 const lib=()=>page.evaluate(async()=>(await all()).map(x=>({id:x.id,name:x.name,kind:x.kind,ok:x.ok,n:x.data.length}))),data=async id=>Buffer.from(await page.evaluate(async id=>Array.from((await get(id)).data),id));
 await shot('0');
 // the page and a simulated Nova with our OS: what is drawn is what the chips are given
 const sym=Object.fromEntries(fs.readFileSync(__dirname+'/../looper/sym.h','utf8').split('\n').map(l=>l.split(' ')).filter(x=>x[2]).map(x=>[x[1].slice(2),+x[2]])),peek=async a=>+(await raw('B '+a.toString(16))).match(/B (\d+)/)[1];
 const curve=async()=>{const o=[];for(let i=0;i<252;i+=5){const v=await peek(sym.ceff+2*i)<<8|await peek(sym.ceff+2*i+1);o.push((v>32767?v-65536:v)/32768)}return o},want=()=>page.evaluate(()=>{const d=BEND.S.dose/127,o=[];for(let i=0;i<252;i+=5)o.push(BEND.S.mat[i*4]);return[o,d]});
 const idle=async()=>{for(let i=0;i<100&&await page.evaluate(()=>!!BEND.probe().going);i++)await sleep(60);await sleep(900)};
 await click('Connecter');await sleep(1500);ck((await text('#lcd')).includes('looper'),'connecte : '+(await text('#lcd')).replace('\n',' / '));await tab('bend');
 await page.click('#bmats [data-m=voix]');await click('Suivre sur le Nova');await sleep(1200);await idle();ck((await text('#binfo')).startsWith('Le Nova joue'),await text('#binfo'));ck(await peek(sym.cmat)===3&&await peek(sym.cdose)===127,'matiere Voix recue');
 let[w]=await want(),g=await curve();ck(g.every((x,i)=>Math.abs(x-w[i])<.001),'la courbe du Nova est celle de la page');
 await page.evaluate(()=>{const c=document.querySelector('#bcurve'),r=c.getBoundingClientRect(),e=(t,x,y)=>c.dispatchEvent(new PointerEvent(t,{pointerId:1,clientX:r.left+x*r.width,clientY:r.top+y*r.height,bubbles:true}));c.setPointerCapture=()=>{};e('pointerdown',.2,.2);for(let i=0;i<20;i++)e('pointermove',.2+i*.03,.2+.6*(i%2));e('pointerup',.8,.5)});
 await idle();[w]=await want();g=await curve();const d=Math.max(...g.map((x,i)=>Math.abs(x-w[i])));ck(await peek(sym.cmat)===8&&d<.001,'courbe dessinee, suivie en direct : ecart '+d.toFixed(5));
 await page.$eval('#bdose',e=>{for(let i=127;i>=50;i--){e.value=i;e.dispatchEvent(new Event('input'))}});await idle();ck(await peek(sym.cdose)===50,'dose suivie');
 await page.$eval('#bfold',e=>{e.value=60;e.dispatchEvent(new Event('input'))});await page.click('#t-bend [data-k="2"]');await idle();ck(await peek(sym.dtype)===2&&await peek(sym.dleft)===0,'pli choisi : Fold 2');
 await click('Suivre sur le Nova');await page.click('#bmats [data-m=sale]');await sleep(500);ck(await peek(sym.cmat)===8,'suivi arrete : le Nova garde sa courbe');await click('Remettre le son d’origine');await sleep(500);ck(await peek(sym.cmat)===0&&await peek(sym.dtype)===0,'son d\'origine remis');
 await tab('live');await click('Lire le son du Nova');await sleep(1500);ck((await text('#liveinfo')).startsWith('Son lu'),'le reste marche encore : son lu');
 run=false;console.log(bad+' echec(s)');await br.close();srv.kill();process.exit(bad)})().catch(async e=>{console.log('ERREUR',e.message);process.exit(1)});
