#!/usr/bin/env python3
"""Which controller or NRPN sets each modulation amount of a sound -> looper/ctl.s (from params.json)"""
import json,os
R=os.path.dirname(os.path.abspath(__file__));P=json.load(open(R+'/params.json'))['P']
L=sorted((x[4],x[3] if x[2]<0 else 0x80|x[3]) for x in P if x[5] and 0<x[4]<256 and x[2] in(-1,0) and ('<' in x[1] or '>' in x[1] or x[1] in('Molette','Aftertouch')))
o='; made by source/make_ctl.py: byte of the sound, then its controller (or 0x80 + NRPN)\nc_ctl:\n'+''.join('\t.byte\t%d,%d\n'%a for a in L)+'\t.byte\t0,0\n\t.balign\t4\n'
open(R+'/../looper/ctl.s','w').write(o);print(len(L),'amounts')
