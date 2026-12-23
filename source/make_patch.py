"""looper.json, what the page needs to turn the owner's OS 2.0 into the looper OS: the changed bytes and our code only.
usage: make_patch.py official.bin looper_os.bin"""
import sys,json,hashlib,base64,os
o,n=(open(f,'rb').read() for f in sys.argv[1:3]);e=[];i=0
while i<len(o):
    j=i
    while j<len(o) and o[j]!=n[j]: j+=1
    if j>i: e.append([i,n[i:j].hex()])
    i=max(j,i+1)
json.dump(dict(size=len(n),sha=hashlib.sha256(o).hexdigest(),shaNew=hashlib.sha256(n).hexdigest(),edits=e,add=base64.b64encode(n[len(o):]).decode()),
 open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'looper.json'),'w'),separators=(',',':'))
print(len(e),'edits,',len(n)-len(o),'bytes added')
