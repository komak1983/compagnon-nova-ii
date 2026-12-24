; Ring modulation for the Nova II's effects chips (DSP563xx): one of the three small effects of our own, called from P:$55F once per
; part and per sample. In: b = the part's sound, on its way out of the distortion table. Out: the same, multiplied by Y:$3E
; (ringlfo.asm). Free here: a, x0, x1, y0, y1, r0.
move b,y0
move y:$3e,x0
mpy x0,y0,b
; the instruction the call replaced
move y:(r5)+,x1
rts
