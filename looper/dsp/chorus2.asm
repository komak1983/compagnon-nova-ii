; Chorus, second call: P:$40E, once the part's delays and levels are written. r6 = just behind them, r0 = X:$16e of the part.
; X:$3f = how wide (0 = Novation's), X:$41 = jet: how far the flanger sweeps (0 = no jet), X:$42 = its level, below 0 = upside down.
; Free after: a, b, x0, x1, y0, y1, r1, r2, n1, n2. n0 must be $11.
move #$11,n0
move x:$3f,x0
move x0,a
tst a
jeq out
move x:(r0-$4),y0
move y:(r6-$16),b
tst b
jne phaser
move x:>$41,a
tst a
jne jet
move x:(r0-$2),b
tst b
jne four
; flanger: two delays on each side, half the level each
tfr y0,a
asr a
nop
move a,y0
phaser:
tfr y0,a
mac y0,x0,a
jmp cross
; quad and ensemble: four different ones, so a little more level
four:
mpy y0,x0,a
asr a
add y0,a
cross:
tfr y0,b
mac -y0,x0,b
lua (r6-$e),r1
nop
write:
move a,y:(r1)+
move b,y:(r1)+
move b,y:(r1)+
move a,y:(r1)+
lua (r6-$4),r1
nop
move b,y:(r1)+
move a,y:(r1)+
move a,y:(r1)+
move b,y:(r1)+
out:
rts
; jet: one delay per side that comes down to nothing, left up when right is down
jet:
move a,x1
move x:(r0-$8),b
asl #$d,b,b
nop
move b,x0
mpy x1,x0,b
nop
move b,y1
move y:(r4-$4),b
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
move y:(r4-$4),b
neg b
lua (r6-$a),r1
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
lua (r6-$e),r1
nop
move a,y:(r1)+
move b,y:(r1)+
move b,y:(r1)+
move b,y:(r1)+
lua (r6-$4),r1
nop
move b,y:(r1)+
move a,y:(r1)+
move b,y:(r1)+
move b,y:(r1)+
rts
