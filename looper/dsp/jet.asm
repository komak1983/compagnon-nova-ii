; Jet flanger for the Nova II's effects chips (DSP563xx): one delay per side that comes down to nothing, left up when right is
; down. Called at P:$40E like wide.asm, which it calls for the phaser. X:$41 = how far it sweeps, X:$42 = its level, below 0 = upside down.
; r4 = just behind the four waves that move the delays.
move y:(r6-$16),b
tst b #$11,n0
jne $WIDE
move x:(r0-$8),b
asl #$d,b,b
move x:>$41,x1
move b,x0
mpy x1,x0,b
move y:(r4-$4),x0
move b,y1
; place = ((1 + wave) / 2) squared, so that it lingers near zero
tfr x0,b
lua (r6-$14),r1
asr b
add #>$400000,b
nop
move b,y0
mpy y0,y0,b
nop
move b,y0
mpy y0,y1,a
add #>$2000,a
move y:(r1),b
sub b,a
asr #$4,a,a
nop
move a,y:(r1+$1)
tfr x0,b
lua (r6-$a),r1
neg b
asr b
add #>$400000,b
nop
move b,y0
mpy y0,y0,b
nop
move b,y0
mpy y0,y1,a
add #>$2000,a
move y:(r1),b
sub b,a
asr #$4,a,a
nop
move a,y:(r1+$1)
move x:>$42,a
clr b
move a,y:(r6-$e)
move b,y:(r6-$d)
move b,y:(r6-$c)
move b,y:(r6-$b)
move b,y:(r6-$4)
move a,y:(r6-$3)
move b,y:(r6-$2)
move b,y:(r6-$1)
rts
