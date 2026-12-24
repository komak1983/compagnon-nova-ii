; Chorus, flanger and phaser of the Nova II's effects chips (DSP563xx): phaser and flanger have only one wave, the other side
; gets it upside down. Called at P:$393, once the four waves that move the delays are ready, before wide.asm.
; r4 = where they are, a = the fourth, r0 = X:$166 of the part. a, x0, x1, y0 and y1 are free after; b must stay.
move a,y:(r4+n4)
move x:(r0+$6),a
tst a
jne out
move y:(r4),a
move a,y:(r4+$3)
neg a
nop
move a,y:(r4+$1)
move a,y:(r4+$2)
out:
rts
