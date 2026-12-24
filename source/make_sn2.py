"""sn2.json, what the page needs to change the owner's Supernova II OS 2.0: the changed bytes and our code only.
usage: make_sn2.py keyboard_official.bin keyboard_ours.bin rack_official.bin rack_ours.bin   (after looper/build_sn2.py)"""
import sys,json,hashlib,base64,os
H=os.path.dirname(os.path.abspath(__file__));R={}
for k,dev,o,n in(('k',0x22,sys.argv[1],sys.argv[2]),('r',0x24,sys.argv[3],sys.argv[4])):
    o,n=open(o,'rb').read(),bytearray(open(n,'rb').read());S={l.split()[1][2:]:int(l.split()[2],16) for l in open(H+'/../looper/sym_sn2%s.h'%k)}
    n[S['omode']]=1      # there is no page for it on this synth: string and tube are ready from the start, and cost nothing before a sound asks
    e=[];i=0
    while i<len(o):
        j=i
        while j<len(o) and o[j]!=n[j]: j+=1
        if j>i: e.append([i,n[i:j].hex()])
        i=max(j,i+1)
    R[k]=dict(dev=dev,size=len(n),sha=hashlib.sha256(o).hexdigest(),shaNew=hashlib.sha256(n).hexdigest(),edits=e,add=base64.b64encode(n[len(o):]).decode(),at=dict(ftype=S['ftype']));print(k,len(e),'edits',len(n)-len(o),'added')
json.dump(R,open(H+'/sn2.json','w'),separators=(',',':'))
