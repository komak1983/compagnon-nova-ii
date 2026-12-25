#!/usr/bin/env python3
"""Adds the looper to an official Nova II Keyboard OS 2.0 MIDI file supplied by its owner."""
import sys,subprocess,hashlib,os
B=os.environ.get('H8','h8300-elf-');BASE=0x6BF40
def unpack(mid):
    d=open(mid,'rb').read();i=0;pk={}
    H=bytes([0,0x20,0x29,1,0x23,0x7f,0x7e])
    while (i:=d.find(H,i))>=0:
        k=d[i+12]|d[i+13]<<7;v=0
        for j,x in enumerate(d[i+16:i+528]): v|=x<<(7*j)
        pk[k]=v.to_bytes(448,'little');i+=528
    o=bytearray(b''.join(pk[k] for k in range(len(pk))))
    o[0::2],o[1::2]=o[1::2],o[0::2]
    return o
def mkmid(ref,img,out):
    """Same container as the official file: one header, one packet per 448 bytes, one trailer."""
    s7=lambda v,n:bytes((v>>(7*i))&127 for i in range(n))
    vlq=lambda v:bytes(([0x80|(v>>14&127)] if v>>14 else [])+([0x80|(v>>7&127)] if v>>7 else [])+[v&127])
    H=bytes([0,0x20,0x29,1,0x23,0x7f]);V=bytes([0,0x28,0x64])
    w=[int.from_bytes(img[i:i+2],'big') for i in range(0,len(img),2)];n=len(img)//448
    m=[H+b'\x7f'+V+s7(0,2)+s7(n,2)+s7(len(img),5)+bytes(10)+b'\xf7']
    for k in range(n):
        d=w[k*224:(k+1)*224];raw=b''.join(x.to_bytes(2,'little') for x in d)
        m.append(H+b'\x7e'+V+s7(0,2)+s7(k,2)+s7(32,2)+s7(int.from_bytes(raw,'little'),512)+s7(sum(d),5)+bytes(5)+b'\xf7')
    m.append(H+b'\x7d'+V+s7(0,2)+s7(sum(w)&0xffffffff,5)+bytes(10)+b'\xf7')
    r=open(ref,'rb').read();p=22;tr=b'';dt=[796]+[221]*(len(m)-2)+[222]
    head=r[:r.index(bytes([0xf0]))]           # tempo and title of the official file
    head=head[22:head.rindex(b'\xc0')+1] if b'\xc0' in head else head[22:]
    body=head+b''.join(vlq(t)+b'\xf0'+vlq(len(x))+x for t,x in zip(dt,m))+b'\x00\xff\x2f\x00'
    open(out,'wb').write(r[:18]+len(body).to_bytes(4,'big')+body)
def main(mid,out,s='looper.s'):
    o=unpack(mid)
    assert hashlib.sha256(o).hexdigest()==REF,'not the expected OS 2.0'
    run=lambda *a:subprocess.run(a,check=True,capture_output=True,text=True)
    try:
        run(B+'as','-o','looper.o',s)
        link=lambda *x:run(B+'ld','-mh8300helf','-Ttext=%#x'%BASE,'-e','my_tick','--defsym','_start=%#x'%BASE,*x,'-o','looper.elf','looper.o')
        # what .bss holds lies over .once, the chips' programs, which are sent at power-up and never read again: 4 KB more
        link();once=[l for l in subprocess.run([B+'nm','looper.elf'],capture_output=True,text=True).stdout.splitlines() if l.endswith(' fxcode')][0]
        link('--no-check-sections','-Tbss=%#x'%((int(once.split()[0],16)+255)&~255))
    except subprocess.CalledProcessError as e: print(e.stderr);sys.exit(1)
    run(B+'objcopy','-O','binary','looper.elf','looper.bin')
    sym={l.split()[2]:int(l.split()[0],16) for l in run(B+'nm','looper.elf').stdout.splitlines()}
    code=open('looper.bin','rb').read()
    new=o+code; new+=bytes(-len(new)%448)
    def patch(a,old,b):
        assert new[a:a+len(old)]==old,hex(a); new[a:a+len(b)]=b
    a3=lambda x:x.to_bytes(3,'big')
    patch(0x14DC2,bytes.fromhex('5e00a2e2'),b'\x5e'+a3(sym['my_getkey']))
    patch(0x2424E,bytes.fromhex('5e0099a6'),b'\x5e'+a3(sym['my_event']))
    patch(0x19366,bytes.fromhex('01006df0'),b'\x5a'+a3(sym['my_tick']))
    patch(0x119E6,bytes.fromhex('6df26df3'),b'\x5a'+a3(sym['my_knob']))
    patch(0x15842,bytes.fromhex('5e00b6d2'),b'\x5e'+a3(sym['my_wheel']))
    patch(0x157DE,bytes.fromhex('5e00b6d2'),b'\x5e'+a3(sym['my_wheel']))  # the same in Program mode
    patch(0x240B0,bytes.fromhex('5e009b20'),b'\x5e'+a3(sym['my_pot']))
    patch(0x9FEA,bytes.fromhex('6df401006df1'),b'\x5a'+a3(sym['my_lcd'])+b'\x00\x00')
    patch(0x1F200,bytes.fromhex('5800175a'),b'\x5a'+a3(sym['my_sysex']))
    patch(0x17D48,bytes.fromhex('01006df0'),b'\x5a'+a3(sym['my_note']))
    patch(0x3F64,bytes.fromhex('5c000a32'),b'\x5e'+a3(sym['my_filt']))
    patch(0x63F6,bytes.fromhex('19995c00e60e'),b'\x5a'+a3(sym['my_filt2'])+b'\x00\x00')
    # the chips' programs: longer by ours (my_send), and one instruction becomes a call to it
    P={l.split()[1][:-1]:int(l.split()[2]) for l in open('chips.s') if '.equ' in l} # made by dsp/dspasm.py
    call=lambda a,jump=False:((0x0C0000 if jump else 0x0D0000)|a).to_bytes(3,'big');FX=0x33674;MIX=0x30916
    patch(0x22CA,bytes.fromhex('5c0024a8'),b'\x5e'+a3(sym['my_send']))
    patch(0x3366F,bytes.fromhex('078b'),(0x78B+P['FXWORDS']).to_bytes(2,'big'))
    patch(FX+3*0x530,bytes.fromhex('0466a0'),call(P['P_POLL']))          # once per sample; the rest is put in place by bend.s, on demand
    patch(0x32055,bytes.fromhex('075a'),(0x75A+P['STWORDS']).to_bytes(2,'big'))
    patch(0x3205A+3*0x1FB,bytes.fromhex('219400'),call(P['P_STRHOST'],True)) # the voice chips: only the door through which the string is put in place
    patch(0x30911,bytes.fromhex('07bd'),(0x7BD+P['LPWORDS']).to_bytes(2,'big'))
    patch(MIX+3*0x24B,bytes.fromhex('560800'),call(P['P_LOOP']))         # the audio inputs, left then right
    patch(MIX+3*0x278,bytes.fromhex('560900'),call(P['P_RIGHT']))
    assert 0x7BD+P['LPWORDS']<=0x800 and 0x78B+P['FXWORDS']<=0xC00 and 0x75A+P['STWORDS']<=0xC00       # DSP56303 (kept below 2K) and DSP56362 (3K of program)
    patch(0x30379,b'O/S version',b'Looper O/S ')
    new[0x41DC4]=0x4C  # last byte of the MIDI identity reply: 'L' tells the companion app the looper is running
    # identity reply above
    n=len(new)//448
    new[0x104:0x108]=len(new).to_bytes(4,'big');new[0x108:0x10a]=n.to_bytes(2,'big')
    assert len(new)+4<=0x7F000 and sym['bssend']<0x7EE00,'memory full' # the OS's own display buffers start at 0x7F000; nothing writes below (soak2 checks it)
    print('memory used up to %#x'%sym['bssend'])
    open(out,'wb').write(new)
    with open('sym.h','w') as f:
        for k,v in sym.items():
            if k.isidentifier(): f.write('#define S_%s 0x%X\n'%(k,v))
    if len(sys.argv)>3: mkmid(mid,new,sys.argv[3])
    print('image',len(o),'->',len(new),'code+data',len(code),'packets',n)
REF=''
if __name__=='__main__':
    REF=open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'ref.sha')).read().strip()
    main(*sys.argv[1:3])
