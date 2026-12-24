; The comb filter of the Nova II's effects chips (DSP563xx), turned into a string. Jumped to from P:$5AC, back at P:$5CC.
; It uses the comb's two delay lines and its places in memory. Each turn loses some highs, as on a real string, and less
; goes in, because a tuned comb rings much louder than a chance one.
; In: y0 and y1 = left and right, x0 = the gate, r2 = the line (n2 to the other one), r4 = what comes back, r5 = length, step and
; strength of the left one, then the right one, r7 = where the result goes.
; X:$43 = highs kept each turn (0 = Novation's comb, to the bit), X:$44 = how much goes in.
move x:>$43,a
tst a
jne string
move r2,y:(r4)+
move y:(r5)+,x1
jmp $5ae
string:
move r2,y:(r4)+
move x:>$44,x1
mpy x0,x1,b
move a,x:$36
move y1,x:$37
move b,x:$38
; left: what goes in, plus what comes back
move x:$38,x0
mpy y0,x0,a y:(r5)+,b
move y:(r5)+,x1
move y:(r5)+,y1
move y:(r4),y0
mac y0,y1,a
; the length glides to its new value
move b,y0
add x1,b
move r2,r1
move b,y:(r5-$3)
; whole samples, then what is left over
tfr y0,b
asr #$c,b,b
nop
move b1,n1
tfr y0,b
and #>$fff,b
asl #$b,b,b
move (r1)+n1
move b,x1
move x:(r1)-,y1
move x:(r1),b
mac x1,y1,b
move x:(r1),y1
mac -x1,y1,b
move a,x:(r2)+n2
move a,y:(r7)+
; some highs are lost
move y:(r4),a
sub a,b x:$36,x1
nop
move b,y0
mac x1,y0,a
nop
move a,y:(r4)+
; right: what goes in, plus what comes back
move x:$37,y0
move x:$38,x0
mpy y0,x0,a y:(r5)+,b
move y:(r5)+,x1
move y:(r5)+,y1
move y:(r4),y0
mac y0,y1,a
; the length glides to its new value
move b,y0
add x1,b
move r2,r1
move b,y:(r5-$3)
; whole samples, then what is left over
tfr y0,b
asr #$c,b,b
nop
move b1,n1
tfr y0,b
and #>$fff,b
asl #$b,b,b
move (r1)+n1
move b,x1
move x:(r1)-,y1
move x:(r1),b
mac x1,y1,b
move x:(r1),y1
mac -x1,y1,b
move a,x:(r2)+n2
move a,y:(r7)+
; some highs are lost
move y:(r4),a
sub a,b x:$36,x1
nop
move b,y0
mac x1,y0,a
nop
move a,y:(r4)+
jmp $5cc
