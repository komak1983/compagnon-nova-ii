; A tape echo for the Nova II's effects chips (DSP563xx), inside Novation's delay. Called at P:$731, once per part and per sample.
; In: a = what goes into the delay line (the sound and what comes back), x1 and y1 = the left and right echoes just read,
; r1 = where to write, n1 and n2 = the two lengths. x0 must come back as it was. b, y0, r0, r1, r2, n1 and n2 are free after.
; X:$3b = how far the tape wavers, in samples (0 = Novation's delay, to the bit), $3c = how much of the highs is left each time.
; X:$624 + 16 per part = softened sound, $625 + 16 per part = the waver.
move x:$3b,b
tst b
jne tape
tfr x1,a a,x:(r1)
rts
tape:
move x0,x:$36
move x1,x:$37
move y1,x:$38
move n1,x:$39
move n2,x:$3a
move y:>$40,b
asl #$4,b,b
add #>$ff4414,b
move b1,r0
move a,y0
; the tape saturates: x - x³/4 (the line runs close to full scale)
mpy y0,y0,b
tfr y0,a b,x0
mpy -y0,x0,b x:(r0),y1
asr #$2,b,b
add a,b x:$3c,x0
; and loses its highs
tfr y1,a b,y0
mac -y1,x0,a
mac y0,x0,a
nop
move a,x:(r0)+
move a,x:(r1)
; it wavers: both echoes are read a little beside their place, one early when the other is late
move x:(r0),a
add #>$140,a
move x:$3b,y0
move a1,x:(r0)
move a1,a
abs a
move y:$0,b
sub a,b a,x0
mpy x0,y0,a b,x0
mpy x0,y0,b (r2)+n2
move (r1)+n1
move a1,n1
move b1,n2
move a0,a1
move b0,b1
lsr a (r1)-n1
lsr b (r2)-n2
move b,x1
move x:(r2)-,y1
tfr y1,b a,x0
mac -y1,x1,b x:(r2),y0
mac y0,x1,b x:(r1)-,y1
tfr y1,a x:(r1),y0
mac -y1,x0,a x:$37,x1
mac y0,x0,a b,y1
; not a very short one: it would be read before it is written
move x:$39,b
cmp #>$80,b
tfr x1,a iflt
move x:$3a,b
cmp #>$80,b
move y1,b
move x:$38,y1
tfr y1,b iflt
move a,x1
move x:$36,x0
move b,y1
rts
