// writes shapes.s: the curves of source/bend.js for the synth, every 4th point, signed 16 bits
const fs=require('fs'),path=require('path');
const BEND=new Function(fs.readFileSync(path.join(__dirname,'../source/bend.js'),'utf8')+';return BEND')();
let s='; made by shapes.js from source/bend.js, do not edit\n\t.balign 4\nshapes:\n';
for(const k of['metal','verre','voix','creux','rauque','sale','extreme']){const a=[];for(let i=0;i<254;i++)a.push(Math.max(-32767,Math.min(32767,Math.round(BEND.M[k][Math.min(1011,i*4)]*32768))));
 s+=`; ${k}\n`;for(let i=0;i<254;i+=16)s+='\t.word\t'+a.slice(i,i+16).join(',')+'\n'}
s+='; the shapes that Bloom goes through, its last one twice\ntour:\t.long\t'+[...BEND.TOUR,BEND.TOUR[3]].map(k=>'shapes+'+508*['metal','verre','voix','creux','rauque','sale','extreme'].indexOf(k)).join(',')+'\n';
s+='; one turn of cosine: how the overdrive folds\nturn:\n';for(let i=0;i<512;i+=16)s+='\t.word\t'+Array.from({length:16},(_,k)=>Math.round(32767*Math.cos((i+k)*Math.PI/256))).join(',')+'\n';
fs.writeFileSync(path.join(__dirname,'shapes.s'),s);
// the table a Nova starts with; the page can send another in its place
let t='; made by shapes.js from source/bend.js, do not edit\n\t.balign 4\nwaves:\t\t\t; vowels, 8 waves of 127 points\n';for(const w of BEND.table(BEND.TABLES.voyelles()))for(let i=0;i<127;i+=16)t+='\t.word\t'+w.slice(i,i+16).map(x=>Math.round(x*32768)).join(',')+'\n';
fs.writeFileSync(path.join(__dirname,'waves.s'),t);
