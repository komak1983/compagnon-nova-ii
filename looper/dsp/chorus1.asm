; Chorus, flanger and phaser of the Nova II's effects chips (DSP563xx), opened up. Novation's own never leave the middle:
; every delay goes to both sides alike. Two calls in the slow part of the program, so nothing more per sample.
; First: P:$393, once the four waves that move the delays are ready. r4 = where they are, a = the fourth, r0 = X:$166 of the part.
; X:$3f = how wide (0 = Novation's, to the bit). a, x0, x1, y0 and y1 are free after; b must stay.
; Phaser and flanger have only one wave: the other side gets it upside down.
move a,y:(r4+n4)
move x:$3f,a
tst a
jeq out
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
