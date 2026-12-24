#!/usr/bin/env python3
"""The start-up picture, l<(-.-)>i, drawn dot by dot over the display's two lines -> looper/logo.s
The display has 18 rows: 8 for each line, and 2 between them that no character reaches."""
import os
W,H=132,18;G=[[0]*W for _ in range(H)]
def dot(x,y):
    for a in(0,1):
        for b in(0,1):
            if 0<=int(x)+a<W and 0<=int(y)+b<H: G[int(y)+b][int(x)+a]=1
def line(x0,y0,x1,y1):
    n=int(max(abs(x1-x0),abs(y1-y0),1)*2)
    for i in range(n+1): dot(x0+(x1-x0)*i/n+.01,y0+(y1-y0)*i/n+.01)
def path(*p):
    for a,b in zip(p,p[1:]): line(*a,*b)
L=[lambda x:line(x+4,0,x+4,16),                                     # l
   lambda x:path((x+9,2),(x+1,8),(x+9,14)),                         # <
   lambda x:path((x+9,0),(x+5,3),(x+3,6),(x+3,10),(x+5,13),(x+9,16)), # (
   lambda x:line(x+1,6,x+8,6),                                      # -
   lambda x:(line(x+4,12,x+5,12),line(x+4,13,x+5,13)),              # .
   lambda x:line(x+1,6,x+8,6),
   lambda x:path((x+1,0),(x+5,3),(x+7,6),(x+7,10),(x+5,13),(x+1,16)), # )
   lambda x:path((x+1,2),(x+9,8),(x+1,14)),                         # >
   lambda x:(line(x+4,5,x+4,16),line(x+4,0,x+4,1))]                 # i
for i,f in enumerate(L): f(12+12*i-2)
cells={bytes(8):0x20};chars=[];text=[]
for top in(0,10):
    for c in range(20):
        b=bytes(sum(G[top+r][6*c+k]<<(5-k) for k in range(6)) for r in range(8))
        if b not in cells: chars.append(b);cells[b]=len(chars)
        text.append(cells[b])
assert len(chars)<=31,len(chars)
chars+=[bytes(8)]*(31-len(chars))
o='; made by source/make_logo.py: codes of the two lines, then the 31 characters\nlogo_txt:\n'
for l in(0,20): o+='\t.byte\t'+','.join(map(str,text[l:l+20]))+'\n'
o+='\t.balign\t4\nlogo_chr:\n'+''.join('\t.byte\t'+','.join(map(str,b))+'\n' for b in chars)
open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'../looper/logo.s'),'w').write(o)
if __name__=='__main__':
    print(sum(any(b) for b in chars),'characters')
    for y in range(H): print(''.join('#' if v and y not in(8,9) else '.' for v in G[y][:120]))
