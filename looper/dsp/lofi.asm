; Lo-fi for the Nova II's effects chips (DSP563xx): one of the three small effects of our own, called from P:$55F once per part and per sample.
; In: b = the part's sound, on its way out of the distortion table. Out: the same, changed. Free here: a, x0, x1, y0, y1, r0.
; Y:$34 = share of the samples that are taken, Y:$25-2A = what each part remembers.
; lo-fi: a new sample is taken only when the counter goes round
move y:>$40,r0
move y:$34,a
move y:$0,x1
tfr x1,a a,x0
sub x0,a
move y:(r0-$bfc),y0
add y0,a
cmp x1,a
sub x1,a ifge
move a,y:(r0-$bfc)
move y:(r0-$bf9),a
tfr b,a ifge
move a,y:(r0-$bf9)
tfr a,b
; the instruction the call replaced
move y:(r5)+,x1
rts
