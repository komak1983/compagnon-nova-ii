// the circuit bending page: runs alone, no simulator needed
const pp=require('puppeteer-core'),fs=require('fs'),path=require('path'),os=require('os');let bad=0;const ck=(c,n)=>{console.log(c?'OK  ':'FAIL',n);if(!c)bad++},sleep=ms=>new Promise(r=>setTimeout(r,ms));
(async()=>{
 const br=await pp.launch({executablePath:process.env.CHROME||'/usr/bin/google-chrome',headless:true,args:['--no-sandbox','--allow-file-access-from-files']}),page=await br.newPage(),err=[];page.on('pageerror',e=>err.push(e.message));
 const dl=fs.mkdtempSync(path.join(os.tmpdir(),'bend'));const cdp=await page.createCDPSession();await cdp.send('Browser.setDownloadBehavior',{behavior:'allow',downloadPath:dl});
 await page.evaluateOnNewDocument(()=>{try{localStorage.getItem('nova2.lang')||localStorage.setItem('nova2.lang','fr')}catch(e){}});
 await page.setViewport({width:1100,height:900});await page.goto('file://'+path.resolve(__dirname,'../index.html'));await page.click('nav [data-t=bend]');await sleep(300);
 const shot=n=>process.env.SHOTS&&page.screenshot({path:process.env.SHOTS+'/'+n+'.png',fullPage:true});await shot('bend');
 // pure engine: every material, wave and movement stays finite, bounded, audible; and returns to silence
 const r=await page.evaluate(()=>{const o=[];for(const[m,cu]of Object.entries(BEND.M))for(const wave of[0,1,2])for(const fold of[0,127])for(const harden of[0,64,127]){const c=bendCore(48000);c.set({curve:cu,harden,fold,wave,move:2,vol:1});for(const n of[24,60,64,96])c.set({on:n});let e=0,k=0,b=new Float32Array(128);for(let i=0;i<300;i++){c.render(b);for(const x of b){if(!Number.isFinite(x)||Math.abs(x)>1)k++;e+=x*x}}for(const n of[24,60,64,96])c.set({off:n});let v=1;for(let i=0;i<900;i++)v=c.render(b);if(k||e/38400<1e-4||v||b.some(x=>x))o.push([m,wave,fold,harden,k,e,v])}return o});ck(!r.length,'moteur : 144 reglages sains '+JSON.stringify(r.slice(0,4)));
 ck(await page.evaluate(()=>{let ok=true;for(let i=0;i<300;i++){const c=BEND.chance();ok=ok&&c.length===1012&&c.every(Number.isFinite)&&Math.abs(c[1011]-.822)<.02&&Math.max(...c)-Math.min(...c)>.1}return ok}),'300 tirages au hasard valables');
 const listen=()=>page.evaluate(async()=>{const{ctx,node}=BEND.probe();if(!node)return 0;const a=window.__an||(window.__an=ctx.createAnalyser());a.fftSize=8192;node.connect(a);let p=0;const b=new Float32Array(8192);for(let i=0;i<6;i++){await new Promise(r=>setTimeout(r,90));a.getFloatTimeDomainData(b);p=Math.max(p,...b.map(Math.abs))}return p});
 const has=t=>page.$eval('#t-bend',(e,t)=>e.innerText.includes(t),t),val=k=>page.evaluate(k=>BEND.S[k],k);
 await page.click('#bplay');await sleep(500);let p=await listen();ck(p>.02&&p<=1,'la phrase sonne : '+p.toFixed(3));ck(await has('Arrêter'),'le bouton devient Arrêter');
 for(const m of['origine','verre','voix','creux','rauque','sale','extreme','pliee','metal']){await page.click(`#bmats [data-m=${m}]`);if(await val('m')!==m||await page.$$eval('#bmats [aria-pressed=true]',e=>e.length)!==1)ck(false,'bouton '+m)}
 await page.click('#bplay');await sleep(900);ck(await listen()<1e-3,'arret : silence');
 // draw with the mouse
 const b=await(await page.$('#bcurve')).boundingBox();await page.mouse.move(b.x+200,b.y+40);await page.mouse.down();await page.mouse.move(b.x+500,b.y+200,{steps:3});await page.mouse.up();await sleep(200);
 ck(await page.evaluate(()=>{const a=BEND.S.mat,i=Math.round(350/document.querySelector('#bcurve').clientWidth*1011),h=document.querySelector('#bcurve').clientHeight;return BEND.S.m===''&&Math.abs(a[i]-(h/2-120)/(h/2-8))<.03&&a[0]===0}),'dessin a la souris, sans trou');
 await page.click('#bsmooth');await page.$eval('#bfold',e=>{e.value=40;e.dispatchEvent(new Event('input'))});await sleep(100);await shot('bend_dessin');
 // keyboards
 await page.$eval('#bkeys',e=>e.scrollIntoView({block:'center'}));const k=await(await page.$('#bkeys [data-n="57"]')).boundingBox();await page.mouse.move(k.x+k.width/2,k.y+k.height-8);await page.mouse.down();await sleep(150);ck(await listen()>.01&&await page.$eval('#bkeys [data-n="57"]',e=>e.classList.contains('on')),'clavier a l\'ecran');await page.mouse.up();await sleep(900);ck(await listen()<1e-3,'note relachee');
 await page.keyboard.down('d');await sleep(150);ck(await listen()>.01,'clavier de l\'ordinateur');await page.keyboard.up('d');await sleep(900);ck(await listen()<1e-3,'note relachee');
 // file there and back, then a reload
 const before=await page.evaluate(()=>JSON.stringify([Array.from(BEND.S.mat,x=>+x.toFixed(2)),BEND.S.fold]));await page.click('#bkeepc');await sleep(500);const f=fs.readdirSync(dl).filter(x=>x.endsWith('.json'));ck(f.length===1,'fichier enregistre : '+f[0]);
 await page.click('#bmats [data-m=verre]');await(await page.$('#bopen')).uploadFile(path.join(dl,f[0]));await sleep(400);const same=await page.evaluate(b=>{const[a,f]=JSON.parse(b);return f===BEND.S.fold&&a.every((x,i)=>Math.abs(x-BEND.S.mat[i])<.011)},before);ck(same,'fichier rouvert : meme courbe');
 fs.writeFileSync(path.join(dl,'x.json'),'{"nova2curve":1,"curve":[1,2]}');await(await page.$('#bopen')).uploadFile(path.join(dl,'x.json'));await sleep(300);ck(await has('n’est pas une courbe'),'mauvais fichier refuse');
 await page.reload();await sleep(300);ck(await page.evaluate(b=>{const[a,f]=JSON.parse(b);return f===BEND.S.fold&&a.every((x,i)=>Math.abs(x-BEND.S.mat[i])<.011)},before),'la courbe est retrouvee a la reouverture');
 // leaving the page stops the phrase
 await page.click('nav [data-t=bend]');await page.click('#bplay');await sleep(300);await page.click('nav [data-t=sons]');await sleep(100);ck(!await page.evaluate(()=>BEND.probe().playing),'changer d\'onglet arrete la phrase');await page.click('nav [data-t=bend]');
 // English
 await page.click('#bluck');await page.click('#blang');await sleep(300);const fr=await page.evaluate(()=>{const f=/[àâçéèêëîïôûùœ’«»]|\b(le|la|les|du|de|un|une|sur|dans|pas|et|ou|pour)\b/i,o=[];for(const e of document.querySelectorAll('#t-bend *')){for(const n of e.childNodes)if(n.nodeType===3&&f.test(n.data))o.push(n.data.trim());const a=e.getAttribute('aria-label');if(a&&f.test(a))o.push(a)}return o});ck(!fr.length,'rien en francais dans la page anglaise '+fr.join(' | '));await shot('bend_en');
 for(const w of[1440,900,390]){await page.setViewport({width:w,height:900});await sleep(250);ck(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth),'rien ne deborde en '+w)}await shot('bend_mob');
 ck(!err.length,'aucune erreur '+err.join(' | '));console.log(bad+' echec(s)');await br.close();process.exit(bad)})().catch(e=>{console.log('ERREUR',e.message);process.exit(1)});
