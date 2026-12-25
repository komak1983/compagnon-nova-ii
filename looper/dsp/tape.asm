; A tape echo for the Nova II's effects chips (DSP563xx), inside Novation's delay. Called at P:$731, once per part and per sample.
; In: a = what goes into the delay line (the sound and what comes back), x1 and y1 = the left and right echoes just read,
; r1 = r2 = where to write, n1 and n2 = the two lengths. x0 must come back as it was. b, y0, r0-r3 and n1-n3 are free after.
; X:$3C = how much of the highs is left each time, Y:$38-3B = the waver (tapelfo.asm), X:$508 and $509 (+$99 per part) = softened sound, lows.
move r4,r3
move #>$3de,n3
; the tape saturates: x - x³/4 (the line runs close to full scale)
move a,y0
mpy y0,y0,b x0,r0
tfr y0,a
move b,x0
mpy -y0,x0,b (r3)+n3
asr #$2,b,b
; and loses its highs
add b,a x:(r3),b
sub b,a x:$3c,x0
asr a
nop
move a,y0
mac x0,y0,b
mac x0,y0,b
move #>$018a00,x0
move b,x:(r3)+
; and its lows, under 80 Hz, or they pile up from one echo to the next and cover the rest
move x:(r3),a
sub a,b
nop
move b,x:(r1) b,y0
mac x0,y0,a n1,b
; it wavers: both echoes are read a little beside their place, one early when the other is late.
; Not if one is very short: it would be read before it is written
move n2,x0
cmp x0,b (r1)+n1
move y:$38,n1
tgt x0,b
lsr #$7,b
move (r2)+n2
move a,x:(r3)
move y:$3a,n2
jeq out
move (r1)-n1
move x:(r1)-,y0
tfr y0,b y:$39,x0
mac -y0,x0,b x:(r1),y0
mac y0,x0,b (r2)-n2
move x:(r2)-,y0
tfr y0,b b,x1
move y:$3b,x0
mac -y0,x0,b x:(r2),y0
mac y0,x0,b
nop
move b,y1
out:
move r0,x0
tfr x1,a
rts
