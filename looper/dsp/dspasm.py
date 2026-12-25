#!/usr/bin/env python3
"""Our programs for the Nova II's audio chips (DSP563xx): *.asm -> ../chips.s, the words that build.py adds to the OS.
Needs fxasm (fxasm.cpp, linked with dsp56kEmu from github.com/dsp56300/dsp56300), its path in FXASM. chips.s is kept in the
repository, so building the looper does not need any of this. That assembler sometimes drops half of a line without a word:
every line is read back and compared, and anything it did not understand as written is refused."""
import re,subprocess,os,sys
FXASM=os.environ.get('FXASM','fxasm');HERE=os.path.dirname(os.path.abspath(__file__))
SW={'x0,x1':'x1,x0','y0,y1':'y1,y0','y1,x0':'x0,y1','x0,y0':'y0,x0','y0,x1':'x1,y0','x1,y1':'y1,x1'}
def norm(l):
    l=l.split(';')[0].strip()
    m=re.match(r'(macr?|mpyr?)(\s+)(-?)([xy][01],[xy][01])(,.*)$',l)
    if m and m[4] in SW: l=m[1]+m[2]+m[3]+SW[m[4]]+m[5]
    return re.sub(r'\s+',' ',l)
def canon(t): 
    t=re.sub(r'[\s]+',' ',t.strip().lower()).replace('>','').replace('<','').replace('+$0)',')')
    t=re.sub(r'\$([0-9a-f]+)',lambda m:'$%x'%int(m[1],16),t);return sorted(t.split(' '))
FIX={'move b,x:(r1)+n1 b,y0':'1e0900','move b,x:(r1)+n1 b,y1':'1f0900','add x1,b a,x:(r2)+n2 a,y:(r7)+':'ba6a68',
 'move x:(r1)-,x1 b,y0':'169100','move m0,m6':'0466a0','move x0,p:(r1)':'076184','move x0,p:(r4)':'076484'}
def asm(text):
    L=[norm(l) for l in text.split('\n')];L=[l for l in L if l];out=[]
    r=subprocess.run([FXASM],input='\n'.join('nop' if l in FIX else l for l in L)+'\n',capture_output=True,text=True)
    assert not r.stderr,r.stderr
    R=r.stdout.split('\n')[:-2];assert len(R)==len(L)
    for s,o in zip(L,R):
        w,rest=o.split(' ; ',1);w=w.split();dis=rest.split('<-')[0]
        if s in FIX: w=[FIX[s]]
        elif not s.startswith(('jmp','jeq')):
            assert canon(dis)==canon(s),(s,dis.strip())
        out.append((w,s))
    return out
# labels: "name:" alone on a line, "jmp name", "jeq name", "jne name" ... are short jumps
CC={'jcc':0,'jge':1,'jne':2,'jpl':3,'jcs':8,'jlt':9,'jgt':7,'jeq':10,'jmi':11}
# "x:<(r0+$a)" = the one-word form of a move with a displacement, -64 to 63, which the assembler doesn't know
REG={'x0':4,'x1':5,'y0':6,'y1':7,'a':14,'b':15}
def short(l):
    m=re.match(r'move (?:(x|y):<\(r(\d)([+-])\$(\w+)\),(\w+)|(\w+),(x|y):<\(r(\d)([+-])\$(\w+)\))$',l)
    if not m: return None
    rd=m[1] is not None;sp,r,sg,d,g=(m[1],m[2],m[3],m[4],m[5]) if rd else (m[7],m[8],m[9],m[10],m[6])
    k=int(d,16)*(1 if sg=='+' else -1);assert -64<=k<64,l;k&=127
    return '%06x'%(0x020080|(k>>1)<<11|int(r)<<8|(k&1)<<6|(sp=='y')<<5|rd<<4|REG[g])
def assemble(text,org):
    items=[];code=[]
    for l in text.split('\n'):
        l=norm(l)
        if not l: continue
        if l.endswith(':'): items.append(('label',l[:-1]));continue
        m=re.match(r'(jmp|j[a-z]{2}) >?(\$[0-9a-f]+|[a-z_]\w*)$',l)
        if m and (m[1] in('jmp','jsr') or m[1] in CC): items.append(('jump',m[1],m[2],l));continue
        items.append(('code',len(code)));code.append(l)
    S=[short(c) for c in code];C=asm('\n'.join('nop' if w else c for w,c in zip(S,code))) if code else []
    C=[([w],c) if w else q for w,c,q in zip(S,code,C)]
    pc=org;lab={}
    for it in items:
        if it[0]=='label': lab[it[1]]=pc
        else: pc+=1 if it[0]=='jump' else len(C[it[1]][0])
    out=[]
    for it in items:
        if it[0]=='jump':
            a=int(it[2][1:],16) if it[2][0]=='$' else lab[it[2]];assert a<4096
            out.append((['%06x'%(({'jmp':0x0c0000,'jsr':0x0d0000}.get(it[1]) or 0x0e0000|CC[it[1]]<<12)|a)],it[3]))
        elif it[0]=='code': out.append(C[it[1]])
    return out,lab

# plate reverb: sizes for one kind, in the order plate.asm reads them (X:$660...), then how much shimmer, then a fixed decay or 0.
# The lengths were found by a search (150 000 tries): the tail had to repeat itself as little as noise does, get dense early, and
# have no bumps in its colour. First ones, after Dattorro's article: repetition 0.21; these: 0.12; noise: 0.07.
PLATE=[0.654, 120, 93, 377, 0.6786, 205, 1247, 0.6635, 3497, 2405, 0.45, 4935, 1272, 3033, 2400, 9517, 23999, 8783, 2074, 17288, 25038, 2052, 17464, 8684]
ROOM=[0.6898, 142, 176, 366, 0.7522, 66, 803, 0.7328, 2380, 718, 0.45, 2322, 653, 1756, 1437, 3187, 7733, 7711, 1901, 1879, 1773, 6308, 1568, 6101]
def sizes(v,mod,decay=0,rate=.7,R=41667.,gain=.6,shimmer=0):
    f=lambda x:int(x*8388607);g1,d0,d1,d2,g2,d3,A0,g3,A1,A2,g4,A3,B0,B1,B2,B3,*T=v
    o=[f(g1),d0,d1,d2,f(g2),d3,A0,int(2*rate/R*8388608),mod,f(g3),A1,A2,f(g4),A3,B0,f(g3),B1,B2,f(g4),B3,0,f(gain),*T]
    end=d0+d1+d2+d3+A0+A1+A2+A3+B0+B1+B2+B3;assert end<31200 and max(T)<end and len(T)==8
    return o+[f(shimmer),f(decay)]
KINDS={'plate':sizes(PLATE,12,gain=.98),'room':sizes(ROOM,14,gain=.75),'endless':sizes(PLATE,24,.985,gain=.52),'shimmer':sizes(PLATE,16,gain=.98,shimmer=.7)}
LOOP=0x65C-0x600 # words of Novation's oscillator loop, copied at power-up behind the first two of strloop.asm
def main():
    src=lambda n:open(os.path.join(HERE,n+'.asm'),encoding='utf8').read();out=['; made from dsp/*.asm by dsp/dspasm.py, do not edit','	.balign 2','; sent to the chips at power-up, never read again: the loops are kept over it afterwards (build.py)','	.section .once,"ax"'];eq={}
    for label,org,names in(('fxcode',0x78B,('poll','lofi','ring','ringlfo','sub','tape','tapelfo','plate','platelfo','mirror','wide','jet','string','tune')),('lpcode',0x7BD,('loop',)),('stcode',0x75A,('strloop','strhost','strosc','strnote','strslow'))):
        out.append(label+':');pc=org
        for n in names:
            t=src(n).replace('$WIDE','$%x'%eq.get('P_WIDE',0)).replace('$GATE','$%x'%eq.get('HOOK_GATE',0))
            if n=='strloop': t=t.replace('$TAIL','$0')
            code,lab=assemble(t,pc);
            if n=='strloop': loop=len(out)+3;pc+=LOOP # the loop comes from the OS (my_send)
            eq.update({k.upper():v for k,v in lab.items() if k.startswith('hook')});eq['P_'+n.upper()]=pc;out.append(f'; {n}.asm at P:${pc:X}')
            for w,t in code: out.append('	.byte	'+','.join('0x'+x[i:i+2] for x in w for i in(0,2,4))+'	; '+t)
            if n=='loop': eq['P_RIGHT']=pc+sum(len(w) for w,t in code)//2
            pc+=sum(len(w) for w,t in code)
        if label=='stcode': j='0c%04x'%eq['HOOK_TAIL'];out[loop-1]=out[loop-1].replace('0x0c,0x00,0x00','0x0c,0x'+j[2:4]+',0x'+j[4:]);assert '0x'+j[4:] in out[loop-1],out[loop-1]
        eq[{'fxcode':'FXWORDS','lpcode':'LPWORDS','stcode':'STWORDS'}[label]]=pc-org
    out.append('	.previous')
    out.append('plates:	; '+', '.join(KINDS));out+=['	.byte	'+','.join(f'{b}' for v in k for b in v.to_bytes(3,'big')) for k in KINDS.values()]
    out+=['	.balign 2']+[f'	.equ {k}, {v}' for k,v in eq.items()]+[''];open(os.path.join(HERE,'../chips.s'),'w',encoding='utf8').write('\n'.join(out));print(eq)
if __name__=='__main__': main()
