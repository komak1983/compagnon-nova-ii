#!/usr/bin/env python3
"""Adds the string, the tube and the filters to an official Supernova II OS 2.0 file supplied by its owner.
usage: build_sn2.py k|r official.mid out.bin     (keyboard or rack). Only ever run in a simulator."""
import sys,subprocess,os,re,hashlib
B=os.environ.get('H8','h8300-elf-');H=os.path.dirname(os.path.abspath(__file__))
# where the same things are in each OS, found by lining their code up with the Nova II's
M={'k':dict(dev=0x22,name='Supernova II keyboard',sha='',OS_GETBTN=0x9A56,OS_SYXDONE=0x21052,OS_SENDSYX=0x304C0,OS_DSPADDR=0x49A0,OS_DSPWORD=0x4A52,OS_DSPNEXT=0x4AC2,OS_DSPSEND=0x482E,
  OS_FILT1=0x64B4,OS_FILT2=0x6564,SYX=0x721D4,SYXOUT=0x723D4,VOICES=0x3A994,CHIPS=0x30FC8,VPROG=0x32870,OS_GETPOT=0x9BD0,OS_LCD=0xA09A,OS_TICK=0x199BA,MSNOW=0x3A636,
  hooks=dict(pot=(0x244C6,'5e009bd0'),tick=(0x199B6,'01006df0'),lcd=(0xA09A,'6df401006df1'),event=(0x24664,'5e009a56'),sysex=(0x1F86A,'580017e4'),filt=(0x4024,'5c000a2a'),filt2=(0x64AE,'19995c00e60e'),send=(0x238A,'5c0024a0')),ident=0x43B7E,osver=0x30B61),
 'r':dict(dev=0x24,name='Supernova II rack',sha='',OS_GETBTN=0x926C,OS_SYXDONE=0x1CB4A,OS_SENDSYX=0x29B8E,OS_DSPADDR=0x41B6,OS_DSPWORD=0x4268,OS_DSPNEXT=0x42D8,OS_DSPSEND=0x4044,
  OS_FILT1=0x5CCA,OS_FILT2=0x5D7A,SYX=0x68EB4,SYXOUT=0x690B4,VOICES=0x339F0,CHIPS=0x2A4CC,VPROG=0x2BD74,OS_GETPOT=0x93E6,OS_LCD=0x98AC,OS_TICK=0x15CDC,MSNOW=0x339A0,
  hooks=dict(pot=(0x1FF60,'5e0093e6'),tick=(0x15CD8,'01006df0'),lcd=(0x98AC,'6df401006df1'),event=(0x200D2,'5e00926c'),sysex=(0x1B362,'580017e4'),filt=(0x383A,'5c000a2a'),filt2=(0x5CC4,'19995c00e60e'),send=(0x1BA0,'5c0024a0')),ident=0x3AE02,osver=0x2A1EF)}
def unpack(mid,dev):
    d=open(mid,'rb').read();i=d.find(bytes([0,0x20,0x29,1,dev,0x7f,0x7f]));pk={};T=bytes([0,0x20,0x29,1,dev,0x7f,0x7e])
    assert i>=0,'not an OS file for this synth'
    while (i:=d.find(T,i))>=0:
        k=d[i+12]|d[i+13]<<7;v=0
        for j,x in enumerate(d[i+16:i+528]): v|=x<<(7*j)
        pk[k]=v.to_bytes(448,'little');i+=528
    o=bytearray(b''.join(pk[k] for k in range(len(pk))));o[0::2],o[1::2]=o[1::2],o[0::2];return o
def cut(s,a,b): i=s.index('\n'+a)+1;return s[i:s.index(b,i)]+'\n'
def main(kind,mid,out):
    m=M[kind];o=unpack(mid,m['dev']);base=len(o);h=hashlib.sha256(o).hexdigest();ref=open(os.path.join(H,'ref_sn2.sha')).read().split()
    assert h in ref,'not the expected OS 2.0: '+h
    bend=open(os.path.join(H,'bend.s')).read();chips=open(os.path.join(H,'chips.s')).read()
    eq=''.join('	.equ %s,%#x\n'%(k,v) for k,v in m.items() if k.isupper())+'	.equ VCHIP,%#x\n	.equ DSPCUR,0x27F8C6\n	.equ SN2,1\n	.equ JSR,0x0D0000\n	.equ JMP,0x0C0000\n'%(m['CHIPS']+300)
    src=eq+open(os.path.join(H,'sn2.s')).read()
    parts=[('os_push:','; a word of program'),('pword:','\n; '),('	.macro READY','	.macro WORD'),('aim:','; r4l * 64'),('sendn:','\n; '),('my_filt:','\n; ---- the page')]
    loop=open(os.path.join(H,'looper.s')).read()
    src+=cut(loop,'	.equ LCDMS','	push.w	r4')+'	push.w	r4\n	push.l	er1\n	push.l	er0\n	jmp	@(OS_LCD+10):24\n'+cut(loop,'lcd_late:','my_event:')
    for a,b in parts: src+=cut(bend,a,b)
    src+=''.join(l+'\n' for l in chips.split('\n') if '.equ' in l)
    i=chips.index('stcode:');src+=''.join(l+'\n' for l in chips[i:].split('\n') if '.equ' not in l and '.previous' not in l)+'	.balign 4\n'
    src+=cut(bend,'	.macro PWORD','\nturns:')+cut(bend,'filters:','\ni_xt:')
    src+='inpot:	.byte 0\nlcdlate:	.byte 0\nticked:	.byte 0\n	.balign 4\nlcdlast:	.long 0\nVOFFS:	.byte 0\nomode:	.byte 0\noseen:	.byte 0\nohave:	.byte 0\nftype:	.byte 0\n	.balign 4\nbssend:\n'
    open(os.path.join(H,'sn2_all.s'),'w').write(src)
    run=lambda *a:subprocess.run(a,check=True,capture_output=True,text=True,cwd=H)
    try: run(B+'as','-o','sn2.o','sn2_all.s');run(B+'ld','-mh8300helf','-Ttext=%#x'%base,'-e','_start','-o','sn2.elf','sn2.o')
    except subprocess.CalledProcessError as e: print(e.stderr);sys.exit(1)
    run(B+'objcopy','-O','binary','sn2.elf','sn2.bin');sym={l.split()[2]:int(l.split()[0],16) for l in run(B+'nm','sn2.elf').stdout.splitlines()}
    code=open(os.path.join(H,'sn2.bin'),'rb').read();new=o+code;new+=bytes(-len(new)%448)
    a3=lambda x:x.to_bytes(3,'big')
    def patch(a,old,b): assert new[a:a+len(old)]==old,(hex(a),new[a:a+8].hex());new[a:a+len(b)]=b
    P={k:v for k,v in sym.items() if k.startswith('P_')};hk=m['hooks']
    def hook(n,op,to,pad=b''): a,old=hk[n];patch(a,bytes.fromhex(old),bytes([op])+a3(sym[to])+pad)
    hook('pot',0x5e,'sn_pot');hook('tick',0x5a,'sn_tick');hook('lcd',0x5a,'my_lcd',b'\0\0');hook('event',0x5e,'sn_event');hook('sysex',0x5a,'sn_sysex');hook('filt',0x5e,'my_filt');hook('filt2',0x5a,'my_filt2',b'\0\0');hook('send',0x5e,'sn_send')
    V=m['VPROG'];patch(V+1,bytes.fromhex('075a'),(0x75A+sym['STWORDS']).to_bytes(2,'big'));patch(V+6+3*0x1FB,bytes.fromhex('219400'),(0x0C0000|sym['P_STRHOST']).to_bytes(3,'big'))
    i=m['ident'];assert new[i-5:i+3]==bytes.fromhex('f07e00060200 2029'.replace(' ','')),new[i-5:i+3].hex()
    new[i+10]=0x53       # the identity reply ends with an S: strings
    new[0x104:0x108]=len(new).to_bytes(4,'big');new[0x108:0x10a]=(len(new)//448).to_bytes(2,'big')
    assert len(new)+4<=0x7F000,'memory full'
    open(out,'wb').write(new);print(m['name'],'image',hex(base),'->',hex(len(new)),'ours',len(code),'free',0x7F000-len(new))
    with open(os.path.join(H,'sym_sn2%s.h'%kind),'w') as f: f.writelines('#define S_%s 0x%X\n'%(k,v) for k,v in sym.items() if k.isidentifier())
if __name__=='__main__': main(*sys.argv[1:4])
