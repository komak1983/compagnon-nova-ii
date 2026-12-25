; The comb filter of the Nova II's effects chips (DSP563xx), turned into a string. Jumped to from P:$5AC, back at P:$5CC.
; It uses the comb's two delay lines and its places in memory. Each turn loses some highs, as on a real string, and less
; goes in, because a tuned comb rings much louder than a chance one.
; In: y0 and y1 = left and right, x0 = the gate, r2 = the line (n2 to the other one), r4 = what comes back, r7 = where the result
; goes, r5 = length, left over and strength of the left one, then the right one (tune.asm).
; X:$520... (+$99 per part) = how much goes in, what is below 26 Hz on each side, highs kept each turn.
; Both sides are worked out one across the other, so that the chip never waits.
move #>$442,n3
move r5,r3
move y:(r5)+,n1
move r2,y:(r4)+
move r2,r1
move (r3)+n3
; nothing below 26 Hz goes in: a string would hold it like a note
tfr y0,a x:(r3)+,x1
mpy x0,x1,b x:(r3)+,x1
sub x1,a (r1)+n1
move b,x0
move a,y0
asr #$8,a,a
add x1,a x:(r3)-,x1
tfr y1,b
sub x1,b a,x:(r3)+
; left
mpy x0,y0,a
move b,y1
asr #$8,b,b
add x1,b y:(r4),y0
move y:(r5)+,x1
move b,x:(r3)+
mpy x0,y1,b y:(r5)+,y1
mac y0,y1,a x:(r1)-,x0
move x:(r1),y1
move a,x:(r2)+n2 a,y:(r7)+
tfr y1,a y:(r5)+,n1
mac x0,x1,a r2,r1
mac -y1,x1,a x:(r3),x1
; some highs are lost: old + kept x (new - old)
move y:(r5)+,x0
tfr y0,a a,y1
mac -y0,x1,a (r1)+n1
mac y1,x1,a y:(r5)+,y1
nop
move a,y:(r4)+
; right
move y:(r4),y0
mac y0,y1,b x:(r1)-,y1
move x:(r1),a
mac y1,x0,a b,x:(r2)+n2 b,y:(r7)+
move x:(r1),y1
mac -y1,x0,a
nop
tfr y0,a a,y1
mac -y0,x1,a
mac y1,x1,a
nop
move a,y:(r4)+
jmp $5cc
