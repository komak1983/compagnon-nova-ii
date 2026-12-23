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
 // put a valid, varied content in the Nova by importing a file and restoring it
 await (await page.$('#fimp')).uploadFile(__dirname+'/sane.syx');await sleep(1500);let L=await lib();ck(L.length===1&&L[0].ok,'fichier .syx importe et reconnu complet');
 await click('Remettre…');let d=await dlg('Remettre dans le Nova');await shot('restore');await click('Remettre','#dlg').catch(()=>{});console.log('   ',d.split('\n')[2]);
 d=await dlg('Envoi terminé');await page.evaluate(()=>window.__idle());await click('Vérifier','#dlg');d=await dlg('Tout est bien écrit');ck(/identiques/.test(d),d.split('\n').slice(0,3).join(' '));await click('OK','#dlg');
 await click('Tout sauvegarder');d=await dlg('Sauvegarde terminée');ck(true,'sauvegarde complete');await click('OK','#dlg');L=await lib();const mine=L.find(x=>x.name.startsWith('Sauvegarde'));
 const strip=b=>{b=Buffer.from(b);for(let i=0;i<b.length;i++)if(b[i]===0xf0)b[i+6]=0;return b};ck(strip(await data(mine.id)).equals(strip(fs.readFileSync(__dirname+'/sane.syx'))),'copie identique octet par octet au contenu du Nova');
 await sleep(800);const f=fs.readdirSync('dl');ck(f.length===1&&fs.readFileSync('dl/'+f[0]).length===L.find(x=>x.id===mine.id).n,'fichier telecharge : '+f[0]);
 // lossy interface
 drop=.01;await click('Tout sauvegarder');d=await dlg('Sauvegarde incomplète');ck(/manque \d+/.test(d),'cable qui perd des messages : signale ('+d.split('\n')[2]+')');drop=0;await click('OK','#dlg');
 // write protection
 await click('Voir les sons');await dlg('');await sleep(300);await shot('browse');await click('Fermer','#dlg');
 // current sound and live values
 await cmd('K 101');await sleep(300);await tab('live');await click('Lire le son du Nova');for(let t=0;t<80&&!(await text('#liveinfo')).startsWith('Son lu');t++)await sleep(100);ck((await text('#liveinfo')).startsWith('Son lu'),'lecture du son en cours');

 await page.setViewport({width:1440,height:900});await sleep(200);await page.screenshot({path:'shot_live.png',fullPage:true});
 ck(await page.evaluate(()=>PARAMS.P.every((_,i)=>used.has(i))&&PARAMS.O.every((_,i)=>used.has('o'+i))&&rowsOf.length===PARAMS.P.length+PARAMS.O.length+10),'tous les reglages sont sur la facade, une seule fois');
 const setv=(n,g,v)=>page.evaluate((n,g,v)=>{const b=rowsOf.find(x=>x.n===n&&x.g===g).el.querySelector('input');b.focus();b.value=v;b.dispatchEvent(new Event('change'));b.blur()},n,g,v),val=(n,g)=>page.evaluate((n,g)=>rowsOf.find(x=>x.n===n&&x.g===g).get(),n,g);
 const T=[['Fréquence de coupure','Filtre',73],['Résonance < Env 2','Filtre',-21],['Attack','Enveloppe 2',55],['Pente du sustain','Enveloppe 3',12],['Arrondi (slew)','LFO 2',99],['Octave','Oscillateur 1',1],['Demi-tons','Oscillateur 3',-7],['Durée réverbe','Effets (part)',88]];
 for(const[n,g,v]of T)await setv(n,g,v);await page.evaluate(()=>{rowsOf.find(x=>x.g==='Filtre'&&x.n==='Type').put(6);rowsOf.find(x=>x.g==='LFO 2'&&x.n==='Forme').put(3)});await sleep(1500);await page.evaluate(()=>window.__idle());await click('Lire le son du Nova');await sleep(1500);
 let ok=0;for(const[n,g,v]of T){const r=await val(n,g);if(r===v)ok++;else console.log('    ',n,v,'->',r)}ck(ok===T.length,`${ok}/${T.length} valeurs tapees, retrouvees dans le Nova`);ck(await val('Type','Filtre')===6&&await val('Forme','LFO 2')===3,'boutons lumineux relus');
 const res=await page.evaluate(async()=>{const w=[];for(const x of rowsOf.filter(x=>x.i!=null)){const sg=PARAMS.P[x.i][5]?64:0,v=Math.round(20+90*Math.random())-sg;x.put(v);w.push([x,v+sg])}while(pend.size)await new Promise(r=>setTimeout(r,20));await new Promise(r=>setTimeout(r,300));await window.__idle();await new Promise(r=>setTimeout(r,900));const s=await readSound();let k=0,bad=[];for(const[x,v]of w){const g=s.d[PARAMS.P[x.i][4]];if(g===v)k++;else bad.push([x.g,x.n,v,g])}return{n:w.length,k,bad}});ck(res.k===res.n,`${res.k}/${res.n} reglages ecrits puis relus, effets compris`);if(res.bad.length)console.log('   ',JSON.stringify(res.bad));
 const sw=await page.evaluate(async()=>{const L=rowsOf.filter(x=>x.pick||x.n==='Plage du pitch bend'),bad=[];for(const f of[1,0]){for(const x of L)x.put(x.pick?(x.n==='Unisson'?(f?5:0):(x.g.endsWith('2')?1-f:f)):f?7:-5);const w=L.map(x=>x.get());while(pend.size)await new Promise(r=>setTimeout(r,20));await new Promise(r=>setTimeout(r,300));await window.__idle();await new Promise(r=>setTimeout(r,600));const s=await readSound();L.forEach((x,i)=>{x.set(s.d);if(x.get()!==w[i])bad.push([x.g,x.n,w[i],x.get()])})}return{n:L.length,bad}});ck(!sw.bad.length&&sw.n===13,'reglages repris de l\'editeur Max : '+sw.n+' '+JSON.stringify(sw.bad));
 await page.evaluate(()=>rowsOf.find(x=>x.n==='Unisson').put(7));await sleep(2500);await page.evaluate(()=>window.__idle());await sleep(1500);{const u=await val('Unisson','Jeu et voix');ck(u===5,'unisson trop grand refuse par le Nova : l\'ecran montre la vraie valeur ('+u+')')}
 // mouse on a knob, a matrix cell and a fader
 for(const[n,g,sel]of[['Fréquence de coupure','Filtre','.d'],['Pitch < LFO 1','Oscillateur 2',null],['Decay','Enveloppe 1','.t']]){await setv(n,g,0);const h=await page.evaluateHandle((n,g,sel)=>{const e=rowsOf.find(x=>x.n===n&&x.g===g).el;e.scrollIntoView({block:'center'});return sel?e.querySelector(sel):e},n,g,sel);await sleep(100);const b=await h.boundingBox();await page.mouse.move(b.x+b.width/2,b.y+b.height/2);await page.mouse.down();await page.mouse.move(b.x+b.width/2,b.y+b.height/2-40,{steps:6});await page.mouse.up();const a=await val(n,g);ck(a>15,'souris sur '+n+' : 0 > '+a);}
 // real knobs
 await sleep(500);await page.evaluate(()=>window.__idle());await cmd('T 6 180');await cmd('R 80');await sleep(300);ck(await page.evaluate(async()=>(await readSound()).d[211])===await val('Fréquence de coupure','Filtre')&&await val('Fréquence de coupure','Filtre')>80,'le vrai bouton du Nova fait bouger l\'ecran : '+await val('Fréquence de coupure','Filtre'));
 await click('Revenir au son lu');await sleep(1500);await page.evaluate(()=>window.__idle());ck(await page.evaluate(async()=>{const s=await readSound();return s.d.filter((x,i)=>x!==cur.d[i]).length})===0,'revenir au son lu : son d\'origine retabli');
 await page.evaluate(()=>{$('#q').value='sustain';$('#q').oninput({target:$('#q')})});await sleep(400);await page.screenshot({path:'shot_live2.png',fullPage:true});await page.evaluate(()=>{$('#q').value='';$('#q').oninput({target:$('#q')})});
 await page.setViewport({width:390,height:844});await sleep(300);ck(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth),'ni en 390');await page.screenshot({path:'shot_mob.png',fullPage:true});await page.setViewport({width:1440,height:900});await sleep(200);
 ck(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth),'rien ne deborde en 1440');await page.setViewport({width:900,height:900});await sleep(200);ck(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth),'ni en 900');await page.setViewport({width:1100,height:850});
 // store a sound in a slot
 await click('Ranger dans le Nova…');await dlg('Ranger dans le Nova');await page.evaluate(()=>{const d=$('#dlg');d.querySelector('select').value=7;d.querySelector('input').value=42});await click('Ranger ici','#dlg');await sleep(1200);ck((await text('#lcd')).includes('C042'),'son range en C042');
 // firmware
 await tab('fw');const h=await page.$('#fwlist input[type=file]');await h.uploadFile(BUILD+'/n2kos2.mid');d=await dlg('OS officiel reconnu',20000);ck(true,'n2kos2.mid reconnu');await click('OK','#dlg');await sleep(300);await shot('fw');
 const rebuilt=Buffer.from(await page.evaluate(async()=>{const o=(await get('os-official')).data;return Array.from(join(osMessages(o)))}));const mid=fs.readFileSync(BUILD+'/n2kos2.mid');const orig=Buffer.from(await page.evaluate(a=>Array.from(join(messages(Uint8Array.from(a)))),[...mid]));ck(rebuilt.equals(orig),'fichier OS reconstruit identique a celui de Novation ('+rebuilt.length+' octets)');
 ck(await page.evaluate(()=>[...document.querySelectorAll('#fwlist button')].pop().disabled),'looper bloque tant que l\'OS officiel n\'est pas passe');
 const flash=async(btn,key=31)=>{await cmd('P '+key);await page.evaluate(i=>[...document.querySelectorAll('#fwlist .item')][i].querySelector('button').click(),btn);await dlg('Installer');await page.evaluate(()=>document.querySelectorAll('#dlg input[type=checkbox]').forEach(x=>x.checked=true));if(btn===0)await shot('flash');await click('Envoyer','#dlg')};
 await page.evaluate(()=>[...document.querySelectorAll('#fwlist .item')][0].querySelector('button').click());await dlg('Installer');await click('Envoyer','#dlg');await dlg('Pas encore');ck(true,'cases non cochees : envoi refuse');await click('OK','#dlg');
 // aborted send leaves the flash alone
 await flash(0);await sleep(4000);await click('Arrêter','#dlg');await dlg('Envoi arrêté');await click('OK','#dlg');await page.evaluate(()=>window.__idle());ck((await cmd('F')).includes('F 1'),'envoi arrete : OS du Nova intact');await cmd('P -1');
 for(const[i,want]of[[0,'OS 2.0 officiel'],[1,'OS 2.0 + looper'],[0,'OS 2.0 officiel']]){await flash(i);await dlg('Le Nova a redémarré',300000);await page.evaluate(()=>window.__idle());for(let t=0;t<60;t++)await cmd('R 500');await click('Oui, vérifier','#dlg');d=await dlg('OS installé',30000);ck(d.includes(want),'installation de '+want+' : '+d.split('\n')[2]+' flash '+(await cmd('F')).match(/F \d+/));await click('OK','#dlg');await sleep(300)}
 // sounds survived all that
 await tab('sons');await click('Tout sauvegarder');await dlg('Sauvegarde terminée');await click('OK','#dlg');L=await lib();const lastb=L.filter(x=>x.name.startsWith('Sauvegarde')).pop();const A=strip(await data(mine.id)),B=strip(await data(lastb.id));let df=0;const sp=b=>{const o=[];let i=0;while(i<b.length){const j=b.indexOf(0xf7,i);o.push(b.slice(i,j+1).toString('hex'));i=j+1}return o};const a=sp(A),b2=sp(B);const dk=[];a.forEach((m,i)=>{if(m!==b2[i]){df++;dk.push(m.slice(14,20))}});ck(df<=3,`apres trois changements d'OS : ${df} messages differents (${dk}) = son range en C042`);
 // export the ROM OS
 await tab('help');await click('Attendre l’OS du Nova');await sleep(500);await cmd('P 30');d=await dlg('OS officiel reconnu',300000);ck(true,'copie de l\'OS recu du Nova : complete et verifiee');await click('OK','#dlg');await shot('help');
 await tab('sons');await sleep(300);await shot('sons');await page.setViewport({width:390,height:800});await shot('mob');
 run=false;console.log(bad+' echec(s)');await br.close();srv.kill();process.exit(bad)})().catch(async e=>{console.log('ERREUR',e.message);process.exit(1)});
