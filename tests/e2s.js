const BUILD=require('path').resolve(__dirname,'../build');process.chdir(BUILD);
const pp=require('puppeteer-core'),{spawn}=require('child_process'),fs=require('fs');
const sleep=ms=>new Promise(r=>setTimeout(r,ms));let bad=0;const ck=(c,n)=>{console.log(c?'OK  ':'FAIL',n);if(!c)bad++};
(async()=>{
 const srv=spawn(BUILD+'/srv',[BUILD+'/os.bin',BUILD+'/looper_os.bin']);let buf='',q=[],page;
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
 await click('Connecter');await sleep(1500);ck((await text('#lcd')).includes('OS 2.0 officiel'),'connexion et reconnaissance : '+(await text('#lcd')).replace('\n',' / '));
 await (await page.$('#fimp')).uploadFile(__dirname+'/sane.syx');await sleep(1500);let d;
 // export the ROM OS
 await tab('help');await click('Attendre l’OS du Nova');await sleep(500);await cmd('P 30');d=await dlg('OS officiel reconnu',300000);ck(true,'copie de l\'OS recu du Nova : complete et verifiee');await click('OK','#dlg');await shot('help');
 await tab('sons');await sleep(300);await shot('sons');await page.setViewport({width:390,height:800});await shot('mob');
 run=false;console.log(bad+' echec(s)');await br.close();srv.kill();process.exit(bad)})().catch(async e=>{console.log('ERREUR',e.message);process.exit(1)});
