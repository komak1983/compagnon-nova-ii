; Wide chorus for the Nova II's effects chips (DSP563xx). In Novation's own, every delay goes to both sides alike; here each
; one goes to its side. Called at P:$40E, in the slow part of the program, once the part's delays and levels are written, so
; nothing more per sample. r6 = just behind them, r0 = X:$16E of the part. X:$3F = how wide. n0 must be $11.
; The phaser gets another sweep. Novation's goes in a straight line from 50 Hz to the top: for half of the turn its notches
; are too low or too high to be heard. Here they go by octaves around 1.5 kHz, and the depth says how far, up to 200 Hz and 7 kHz.
; Free after: a, b, x0, x1, y0, y1, r1, r2, n1, n2. r4 = just behind the four waves that move the delays.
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
tfr y0,a
mac y0,x0,a
jmp cross
phaser:
; place = (0.6 - 0.6 x depth x wave) cubed, 1 = the top; Novation wants place - 1, and half its square
move #>$4ccccd,x1
move x:<(r0-$8),y1
mpy x1,y1,b y:$0,y1
nop
move b,x1
move y:<(r4-$4),x0
jsr place
move a,y:(r6-$14)
move b,y:(r6-$13)
move y:<(r4-$2),x0
jsr place
move a,y:(r6-$a)
move b,y:(r6-$9)
move x:(r0-$4),y0
move x:$3f,x0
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
; x0 = wave, x1 = 0.6 x depth, y1 = 1: a = place - 1, b = half its square
place:
move #>$4ccccd,a
mac -x0,x1,a
nop
move a,x0
mpy x0,x0,a
nop
move a,y0
mpy x0,y0,a
sub y1,a
nop
move a,x0
mpy x0,x0,b
asr b
rts
