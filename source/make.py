s=open('src.html').read();s=s.replace('/*PARAMS*/',open('params.json').read()).replace('/*LOOPER*/',open('looper.json').read())
open('../index.html','w').write(s);print(len(s))
