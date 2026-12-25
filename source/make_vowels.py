#!/usr/bin/env python3
"""Five vowels as the levels of the vocoder's 42 bands, made from textbook formants -> looper/vowels.s. Also used by the tests."""
import os,math
F=[2536*1.1447**(k-31) if k<32 else 3104*1.1465**(k-32) for k in range(42)] # centre of each band, measured
V={'A':(730,1190,2550,3400),'E':(430,2050,2600,3500),'I':(270,2290,3010,3600),'O':(450,820,2500,3300),'U':(310,750,2300,3200)}
G=(0,-5,-12,-18);B=(90,110,170,250)
def frame(fm):
    db=[]
    for f in F:
        e=sum(10**(g/10)/(1+((f-c)/(b*1.3))**2) for c,g,b in zip(fm,G,B));db.append(10*math.log10(e+1e-6)-(9 if f<120 else 0))
    m=max(db);return [max(0,min(15,round(15+(x-m)/3))) for x in db]
# bodies of instruments, drawn from their usual resonances with a few made-up bumps; not measured on real ones
BODY={'guitar':'34455ceffcbdffcabdd98dbbcaacadcbdd98554121','cello':'222339bba9bdddb99acabadbefdefcfca743300000','violin':'33333888889999bc9addf9abbcccdefeeeba876242'}
pack=lambda f:bytes(f[2*i]<<4|f[2*i+1] for i in range(21))
if __name__=='__main__':
    o='; made by source/make_vowels.py: a, e, i, o, ou, 42 levels of 3 dB each\nvowels:\n'
    for n,fm in V.items(): o+='\t.byte\t'+','.join(map(str,pack(frame(fm))))+'\t; '+n+'\n'
    o+='bodies:\n'+''.join('\t.byte\t'+','.join(map(str,pack([int(c,16) for c in h])))+'\t; '+n+'\n' for n,h in BODY.items())
    open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'../looper/vowels.s'),'w').write(o)
    for n,fm in V.items(): print(n,''.join('%x'%x for x in frame(fm)))
