s=open('src.html').read()
for k in('params','looper','en','strings'):s=s.replace('/*%s*/'%k.upper(),open(k+'.json').read())
s=s.replace('/*BEND*/',open('bend.js').read())
open('../index.html','w').write(s);print(len(s))
