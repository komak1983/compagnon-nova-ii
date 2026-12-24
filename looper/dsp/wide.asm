; Wide chorus for the Nova II's effects chips (DSP563xx). In Novation's own, every delay goes to both sides alike; here each
; one goes to its side. Called at P:$40E, in the slow part of the program, once the part's delays and levels are written, so
; nothing more per sample. r6 = just behind them, r0 = X:$16E of the part. X:$3F = how wide. n0 must be $11.
; Free after: a, b, x0, x1, y0, y1, r1, r2, n1, n2.
move #$11,n0
move x:(r0-$4),y0
move y:(r6-$16),b
tst b x:$3f,x0
jne phaser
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
rts
