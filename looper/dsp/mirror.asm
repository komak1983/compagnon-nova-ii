; Chorus, flanger and phaser of the Nova II's effects chips (DSP563xx): phaser and flanger have only one wave, the other side
; gets it upside down. Called at P:$393, once the four waves that move the delays are ready, before wide.asm.
; Ensemble (X:$41, elsewhere the jet's sweep, when there is no jet: X:$42 = 0): the four waves also shake a little, six times a
; second, each a quarter of a turn after the other, as in the string machines of the seventies. X:$699 = where the shake is.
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
move x:>$42,a
tst a
jne still
move x:>$41,x1
move x:>$41,a
tst a
jeq still
move x:>$699,a
add #>$8400,a
nop
move a1,x:>$699
move a1,y1
jsr shake
move y:(r4),a
add y0,a
nop
move a,y:(r4)
move y:(r4+$2),a
sub y0,a
nop
move a,y:(r4+$2)
move y1,a
add #>$400000,a
jsr shake
move y:(r4+$1),a
add y0,a
nop
move a,y:(r4+$1)
move y:(r4+$3),a
sub y0,a
nop
move a,y:(r4+$3)
still:
rts
; y0 = x1 times nearly a sine of a1: 4 p (1 - |p|)
shake:
move a1,x0
move a1,a
abs a
move y:$0,y0
sub y0,a
neg a
nop
move a,y0
mpy x0,y0,a
asl #$2,a,a
nop
move a,y0
mpy x1,y0,a
nop
move a,y0
rts
