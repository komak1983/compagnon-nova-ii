#!/usr/bin/env python3
"""The assembler cuts a short jump that goes too far, without a word. Here every jump of the assembled code is compared with the
same code where all of them are long: each must land on the same line."""
import re,subprocess,os,sys,tempfile,shutil
B=os.environ.get('H8','h8300-elf-');D=os.path.dirname(os.path.abspath(__file__))
BR=re.compile(r'^((?:\w+:)?\s*)(bra|brn|bhi|bls|bcc|bcs|bne|beq|bvc|bvs|bpl|bmi|bge|blt|bgt|ble|bsr)(\s+)([\w.]+)(\s*(;.*)?)$')
WHERE={}
def lines(src,long_):
    t=tempfile.mkdtemp()
    for f in os.listdir(D):
        if f.endswith('.s'):
            s=open(D+'/'+f).read()
            if long_: s='\n'.join(BR.sub(r'\1\2\3\4:16\5',l) for l in s.split('\n'))
            # a mark before each jump: its rank, kept as a symbol
            open(t+'/'+f,'w').write(s)
    out=[];n=0
    def mark(f):
        nonlocal n
        L=open(t+'/'+f).read().split('\n')
        inside=False
        for i,l in enumerate(L):
            if re.match(r'\s*\.(macro|irp|rept)\b',l): inside=True
            if re.match(r'\s*\.end[mr]\b',l): inside=False
            if inside: continue
            m=re.match(r'^((?:\w+:)?\s*)(bra|bhi|bls|bcc|bcs|bne|beq|bpl|bmi|bge|blt|bgt|ble|bsr)\s',l)
            if not m: continue
            if ':' in m.group(1): L[i]=m.group(1)+'\nJJ%d:\t'%n+l[len(m.group(1)):]
            else: L[i]='JJ%d:%s'%(n,l)
            WHERE[n]=(f,i+1,l.strip());n+=1
        open(t+'/'+f,'w').write('\n'.join(L))
    for f in sorted(os.listdir(t)):
        if f.endswith('.s') and not f.startswith('sn2'): mark(f)
    r=subprocess.run([B+'as','-o','x.o',src],cwd=t,capture_output=True,text=True)
    if r.returncode: print(r.stderr[:600]);sys.exit(1)
    subprocess.run([B+'ld','-mh8300helf','-Ttext=0x6BF40','-e','my_tick','--defsym','_start=0x6BF40','-o','x.elf','x.o'],cwd=t,check=True,capture_output=True)
    subprocess.run([B+'objcopy','-O','binary','x.elf','x.bin'],cwd=t,check=True);c=open(t+'/x.bin','rb').read()
    S=[(int(l.split()[0],16),l.split()[2]) for l in subprocess.run([B+'nm','-n','x.elf'],cwd=t,capture_output=True,text=True).stdout.splitlines() if len(l.split())==3]
    J={k:a for a,k in S if re.match(r'JJ\d+$',k)};names=sorted((a,k) for a,k in S if a>=0x6BF40 and not re.match(r'JJ',k));shutil.rmtree(t)
    import bisect
    A=[a for a,_ in names];JA=sorted((a,int(k[2:])) for k,a in J.items());JX=[a for a,_ in JA];T={}
    for k,a in J.items():
        o=a-0x6BF40;op=c[o]
        if 0x40<=op<=0x4f or op==0x55: d=c[o+1];tg=a+2+(d-256 if d>127 else d)
        else: d=c[o+2]<<8|c[o+3];tg=a+4+(d-65536 if d>32767 else d)
        i=bisect.bisect_left(JX,tg);T[int(k[2:])]=JA[i][1] if i<len(JA) else -1   # the first jump at or after the landing place
    return T
a,b=lines(sys.argv[1] if len(sys.argv)>1 else 'looper.s',0),lines(sys.argv[1] if len(sys.argv)>1 else 'looper.s',1)
bad=[k for k in a if a[k]!=b.get(k)];print(len(a),'jumps,',len(bad),'cut short');[print('  %s line %d: %s'%WHERE[k]) for k in bad];sys.exit(bool(bad))
