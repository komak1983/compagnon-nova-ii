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
# an operation with moves beside it: the assembler knows each half but rarely the two together. The move's half is the word's
# upper 16 bits, the operation's the lower 8; the whole is read back from the word and compared, like everything else
OPS={'mac','mpy','add','sub','asr','asl','tfr','abs','neg','clr','tst','cmp','cmpm','macr','lsr','lsl','and','or','eor','not','rnd'}
A5={'x0':4,'x1':5,'y0':6,'y1':7,'a0':8,'b0':9,'a2':10,'b2':11,'a1':12,'b1':13,'a':14,'b':15,**{f'{c}{i}':b+i for c,b in(('r',16),('n',24)) for i in range(8)}}
def ea(t):
    m=re.fullmatch(r'\(r(\d)\)(\+n\1|-n\1|\+|-|)|\(r(\d)\+n\3\)',t);assert m,t
    return (5<<3|int(m[3])) if m[3] else ({'-n':0,'+n':1,'-':2,'+':3,'':4}[re.sub(r'\d','',m[2])]<<3|int(m[1]))
def moves(M):
    """the 16 upper bits of one or two parallel moves"""
    if not M: return 0x2000
    if len(M)==1:
        t=M[0];m=re.fullmatch(r'\((r\d)\)(\+n\d|-n\d|\+|-)',t)
        if m: return 0x2040|ea(t)
        s,d=t.rsplit(',',1)
        if s[0]=='#': return 0x2000|A5[d]<<8|int(s.replace('#','').replace('$',''),16)
        if s in A5 and d in A5: return 0x2000|A5[s]<<5|A5[d]
        rd=':' in s;mem,reg=(s,A5[d]) if rd else (d,A5[s]);sp,x=mem.split(':');k=(sp=='y')<<3|reg&7
        x=re.sub('^<','',x);w=0x4000|(reg>>3)<<12|(k&8)<<8|(reg&7)<<8|rd<<7
        if x[0]=='$': v=int(x[1:],16);assert v<64;return w|v
        if x[0]=='>': return w|0x70,int(x[2:],16)
        return w|0x40|ea(x)
    a,b=M
    if re.fullmatch('[ab],y[01]',b):                     # x memory, and an accumulator into y0 or y1
        s,d=a.rsplit(',',1);rd=s[:2]=='x:';mem,reg=(s,d) if rd else (d,s)
        return 0x1000|{'x0':0,'x1':1,'a':2,'b':3}[reg]<<10|(b[0]=='b')<<9|(b[3]=='1')<<8|rd<<7|ea(mem[2:])
    X,Y={'x0':0,'x1':1,'a':2,'b':3},{'y0':0,'y1':1,'a':2,'b':3}   # x and y memory: 1wmm eeff WrrM MRRR
    s,d=a.rsplit(',',1);rx=s[:2]=='x:';ma,ra=(s,d) if rx else (d,s);s,d=b.rsplit(',',1);ry=s[:2]=='y:';mb,rb=(s,d) if ry else (d,s)
    e,f=ea(ma[2:]),ea(mb[2:]);assert (e^f)&4,M;g={4:0,1:1,2:2,3:3}
    return 0x8000|ry<<14|g[f>>3]<<12|X[ra]<<10|Y[rb]<<8|rx<<7|(f&3)<<5|g[e>>3]<<3|e&7
def par(l):
    p=l.split(' ');M=p[2:] if p[0] in OPS else p[1:] if p[0]=='move' else None
    if M is None or (p[0]=='move' and len(M)<2) or not M or M[0].startswith('if'): return None
    return moves(M),' '.join(p[:2]) if p[0] in OPS else None
def asm(text):
    L=[norm(l) for l in text.split('\n')];L=[l for l in L if l];out=[]
    P=[None if l in FIX else par(l) for l in L];run=lambda T:subprocess.run([FXASM],input='\n'.join(T)+'\n',capture_output=True,text=True)
    r=run(['nop' if l in FIX else p[1] or 'nop' if p else l for l,p in zip(L,P)])
    assert not r.stderr,r.stderr
    R=r.stdout.split('\n')[:-2];assert len(R)==len(L)
    W=run([('=%04x%02x'%(p[0],int(o[:6],16)&255) if type(p[0])is int else '=%04x%02x %06x'%(p[0][0],int(o[:6],16)&255,p[0][1])) if p else 'nop' for p,o in zip(P,R)]).stdout.split('\n')[:-2];R=[w if p else o for p,w,o in zip(P,W,R)]
    for s,o in zip(L,R):
        w,rest=o.split(' ; ',1);w=w.split();dis=rest.split('<-')[0]
        if s in FIX: w=[FIX[s]]
        elif not s.startswith(('jmp','jeq','jset','jclr')):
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
        m=re.match(r'(jset|jclr) (\S+),([a-z_]\w*)$',l)
        if m and not l.endswith(']'): items.append(('bit',len(code),m[3]));code.append(f'{m[1]} {m[2]},$0');continue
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
        elif it[0]=='bit': w,c=C[it[1]];out.append(([w[0],'%06x'%lab[it[2]]],c[:-2]+it[2]))
        elif it[0]=='code': out.append(C[it[1]])
    return out,lab

# plate reverb: sizes for one kind, in the order plate.asm reads them (X:$660...), then how much shimmer, then a fixed decay or 0.
# The lengths were found by a search (150 000 tries): the tail had to repeat itself as little as noise does, get dense early, and
# have no bumps in its colour. First ones, after Dattorro's article: repetition 0.21; these: 0.12; noise: 0.07.
PLATE=[0.654, 120, 93, 377, 0.6786, 205, 1247, 0.6635, 3497, 2405, 0.45, 4935, 1272, 3033, 2400, 9517, 23999, 8783, 2074, 17288, 25038, 2052, 17464, 8684]
ROOM=[0.6898, 142, 176, 366, 0.7522, 66, 803, 0.7328, 2380, 718, 0.45, 2322, 653, 1756, 1437, 3187, 7733, 7711, 1901, 1879, 1773, 6308, 1568, 6101]
PLT=0x6A0 # X memory: five words that platelfo.asm works out, the left side's end of the table again, the constants, the table
def reads():
    L=re.findall(r';= *(\S+)',open(os.path.join(HERE,'plate.asm'),encoding='utf8').read());return L,L[L.index('T1-T0'):]
def plate_at():
    L,E=reads();return {'$DYN':'$%x'%PLT,**{'$DYN%d'%i:'$%x'%(PLT+i) for i in range(1,5)},'$CONST':'$%x'%(PLT+5+len(E)),'$SHIMT0':'$%x'%(PLT+5+len(E)+6),'$TABLE':'$%x'%(PLT+5+len(E)+7)}
def sizes(v,mod,decay=0,rate=.7,R=41667.,gain=.6,shimmer=0):
    f=lambda x:int(x*8388607);g1,d0,d1,d2,g2,d3,A0,g3,A1,A2,g4,A3,B0,B1,B2,B3,*T=v
    P11=d0+d1+d2+d3+A0+A1+A2+A3+B0+B1+B2;P12=P11+B3;assert P12<31200 and max(T)<P12 and len(T)==8
    N=dict(d0=d0,d1=d1,d2=d2,d3=d3,A0=A0,A1=A1,A2=A2,A3=A3,B0=B0,B1=B1,B2=B2,B3=B3,P12=P12,g1=f(g1),g2=f(g2),g3=f(g3),g4=f(g4),gain=f(gain),**{'T%d'%i:t for i,t in enumerate(T)})
    L,E=reads();ev=lambda e:eval(e,{},N)&0xffffff
    return [ev(e) for e in E]+[4*int(2*rate/R*8388608),mod,A0,A1+1,B0+1,B1,(T[0]-P11)&0xffffff]+[ev(e) for e in L]+[f(shimmer)|(shimmer>0),f(decay)]
KINDS={'plate':sizes(PLATE,12,gain=.98),'room':sizes(ROOM,14,gain=.75),'endless':sizes(PLATE,24,.985,gain=.52),'shimmer':sizes(PLATE,16,gain=.98,shimmer=.7)}
LOOP=0x65C-0x600 # words of Novation's oscillator loop, copied at power-up behind the first two of strloop.asm
def fill(t):
    for k,v in sorted(plate_at().items(),reverse=True): t=t.replace(k,v)
    return t
def main():
    src=lambda n:open(os.path.join(HERE,n+'.asm'),encoding='utf8').read();out=['; made from dsp/*.asm by dsp/dspasm.py, do not edit','	.balign 2','; sent to the chips at power-up, never read again: the loops are kept over it afterwards (build.py)','	.section .once,"ax"'];eq={}
    for label,org,names in(('fxcode',0x78B,('poll','lofi','ring','ringlfo','sub','tape','tapelfo','plate','platelfo','mirror','wide','jet','string','tune','gate','doze')),('lpcode',0x7BD,('loop',)),('stcode',0x75A,('strloop','strhost','strosc','strnote','strslow'))):
        out.append(label+':');pc=org
        for n in names:
            t=fill(src(n)).replace('$WIDE','$%x'%eq.get('P_WIDE',0)).replace('$GATE','$%x'%eq.get('HOOK_GATE',0))
            if n=='strloop': t=t.replace('$TAIL','$0')
            code,lab=assemble(t,pc);
            if n=='strloop': loop=len(out)+3;pc+=LOOP # the loop comes from the OS (my_send)
            eq.update({k.upper():v for k,v in lab.items() if k.startswith('hook')});eq['P_'+n.upper()]=pc;out.append(f'; {n}.asm at P:${pc:X}')
            for w,t in code: out.append('	.byte	'+','.join('0x'+x[i:i+2] for x in w for i in(0,2,4))+'	; '+t)
            if n=='loop': eq['P_RIGHT']=eq.pop('HOOK_RIGHT')
            pc+=sum(len(w) for w,t in code)
        if label=='stcode': j='0c%04x'%eq['HOOK_TAIL'];out[loop-1]=out[loop-1].replace('0x0c,0x00,0x00','0x0c,0x'+j[2:4]+',0x'+j[4:]);assert '0x'+j[4:] in out[loop-1],out[loop-1]
        eq[{'fxcode':'FXWORDS','lpcode':'LPWORDS','stcode':'STWORDS'}[label]]=pc-org
    out.append('	.previous')
    n=len(KINDS['plate'])-2;size=dict(PLDATA=PLT+5,PLWORDS=n,PLSHIM=3*n,PLDECAY=3*n+3,PLBYTES=3*n+6,PLMOD=3*len(reads()[1])+5)
    open(os.path.join(HERE,'../plates.s'),'w').write('; made from dsp/plate.asm by dsp/dspasm.py: the size of a reverb\'s table, where some of it lies (bytes)\n'+''.join(f'\t.equ {k}, {v}\n' for k,v in size.items()))
    out.append('plates:	; '+', '.join(KINDS));out+=['	.byte	'+','.join(f'{b}' for v in k for b in v.to_bytes(3,'big')) for k in KINDS.values()]
    out+=['	.balign 2']+[f'	.equ {k}, {v}' for k,v in eq.items()]+[''];open(os.path.join(HERE,'../chips.s'),'w',encoding='utf8').write('\n'.join(out));print(eq)
if __name__=='__main__': main()
