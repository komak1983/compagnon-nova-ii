; A tape echo for the Nova II's effects chips (DSP563xx), inside Novation's delay. Called at P:$731, once per part and per sample.
; In: a = what goes into the delay line (the sound and what comes back), x1 and y1 = the left and right echoes just read,
; r1 = r2 = where to write, n1 and n2 = the two lengths. x0 must come back as it was. b, y0, r0, r1, r2, n1 and n2 are free after.
; X:$3C = how much of the highs is left each time, Y:$38-3B = the waver (tapelfo.asm), X:$508 and $509 (+$99 per part) = softened sound, lows.
move x0,y:$3c
move y1,y:$3d
; the tape saturates: x - x³/4 (the line runs close to full scale)
move a,y0
mpy y0,y0,b
tfr y0,a b,x0
mpy -y0,x0,b
asr #$2,b,b
add a,b x:$3c,x0
; and loses its highs
move x:(r4+$3de),y1
tfr y1,a b,y0
mac -y1,x0,a
mac y0,x0,a
nop
move a,x:(r4+$3de)
; and its lows, under 80 Hz, or they pile up from one echo to the next and cover the rest
move x:(r4+$3df),b
move #>$018a00,x0
sub b,a
nop
move a,y0
mac x0,y0,b
move a,x:(r1)
move b,x:(r4+$3df)
; it wavers: both echoes are read a little beside their place, one early when the other is late.
; Not a very short one: it would be read before it is written
move y:$3d,y1
move n1,b
cmp #>$80,b
jlt right
move (r1)+n1
move y:$38,n1
move y:$39,x0
nop
move (r1)-n1
move x:(r1)-,y0
tfr y0,a
mac -y0,x0,a x:(r1),y0
mac y0,x0,a
nop
move a,x1
right:
move n2,b
cmp #>$80,b
jlt out
move (r2)+n2
move y:$3a,n2
move y:$3b,x0
nop
move (r2)-n2
move x:(r2)-,y0
tfr y0,b
mac -y0,x0,b x:(r2),y0
mac y0,x0,b
nop
move b,y1
out:
move y:$3c,x0
tfr x1,a
rts
