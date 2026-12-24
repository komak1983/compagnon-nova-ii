; Sub-octave for the Nova II's effects chips (DSP563xx): one of the three small effects of our own, called from P:$55F once per part and per sample.
; In: b = the part's sound, on its way out of the distortion table. Out: the same, changed. Free here: a, x0, x1, y0, y1, r0.
; Y:$37 = amount, Y:$2E-33 = what each part remembers. Every second wave is turned upside down.
move y:>$40,r0
move y:$37,y1
move y:(r0-$bf3),a
nop
move b,y:(r0-$bf3)
tst b
clr a ifmi
tst a
move y:(r0-$bf0),a
not a ifmi
nop
move a1,y:(r0-$bf0)
move a1,a
move b,x0
tst a
mac -x0,y1,b ifmi
mac -x0,y1,b ifmi
; the instruction the call replaced
move y:(r5)+,x1
rts
