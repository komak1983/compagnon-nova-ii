s=open('src.html').read()
for k in('params','looper','en','strings','voices'):s=s.replace('/*%s*/'%k.upper(),open(k+'.json').read())
s=s.replace('/*VOICE*/',open('voice.js').read()).replace('/*VOCPAGE*/',open('vocpage.js').read())
s=s.replace('/*BEND*/',open('bend.js').read()).replace('/*SNOVA*/',open('sn2.js').read().replace('/*SN2*/',open('sn2.json').read()))
import glob,base64,json
s=s.replace('/*GIF*/',base64.b64encode(open('../docs/img/ecran-vivant.gif','rb').read()).decode())
for k in('vumetres','pas','patterns','niveau'):s=s.replace('/*GIF:%s*/'%k,base64.b64encode(open('../docs/img/%s.gif'%k,'rb').read()).decode())
s=s.replace('/*CLIPS*/',json.dumps({f[6:-4].replace('_',' '):base64.b64encode(open(f,'rb').read()).decode() for f in sorted(glob.glob('clips/*.mp3'))}))
open('../index.html','w').write(s);print(len(s))
