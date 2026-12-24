; The comb filter of the Nova II's effects chips (DSP563xx), turned into a string. Jumped to from P:$5AC, back at P:$5CC.
; It uses the comb's two delay lines and its places in memory. Each turn loses some highs, as on a real string, and less
; goes in, because a tuned comb rings much louder than a chance one.
; In: y0 and y1 = left and right, x0 = the gate, r2 = the line (n2 to the other one), r4 = what comes back, r7 = where the result
; goes, r5 = length, left over and strength of the left one, then the right one (tune.asm).
; X:$50A-50B (+$99 per part) = what is below 26 Hz. X:$43 = highs kept each turn, X:$44 = how much goes in.
move r2,y:(r4)+
; nothing below 26 Hz: a string would hold it like a note
move x:(r5+$42c),b
tfr y0,a
sub b,a
nop
move a,y0
asr #$8,a,a
add a,b
tfr y1,a
move b,x:(r5+$42c)
move x:(r5+$42d),b
nop
sub b,a
nop
move a,y1
asr #$8,a,a
add a,b
nop
move b,x:(r5+$42d)
move x:>$44,x1
mpy x0,x1,b
move y1,x:$36
nop
move b,x0
; left
mpy x0,y0,a y:(r4),y1
move y:(r5)+,n1
move y:(r5)+,x1
move y:(r5)+,y0
mac y0,y1,a r2,r1
nop
move (r1)+n1
move x:(r1)-,y0
move x:(r1),b
mac x1,y0,b x:(r1),y0
mac -x1,y0,b
move a,x:(r2)+n2
move a,y:(r7)+
; some highs are lost: old + kept x (new - old)
tfr y1,a x:>$43,x1
mac -x1,y1,a
nop
move b,y0
mac x1,y0,a
nop
move a,y:(r4)+
; right
move x:$36,y0
mpy x0,y0,a y:(r4),y1
move y:(r5)+,n1
move y:(r5)+,x1
move y:(r5)+,y0
mac y0,y1,a r2,r1
nop
move (r1)+n1
move x:(r1)-,y0
move x:(r1),b
mac x1,y0,b x:(r1),y0
mac -x1,y0,b
move a,x:(r2)+n2
move a,y:(r7)+
; some highs are lost: old + kept x (new - old)
tfr y1,a x:>$43,x1
mac -x1,y1,a
nop
move b,y0
mac x1,y0,a
nop
move a,y:(r4)+
jmp $5cc
