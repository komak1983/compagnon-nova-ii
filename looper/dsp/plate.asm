; A plate reverb for the Nova II's effects chips (DSP563xx), in place of Novation's when it is chosen: after Jon Dattorro's
; "Effect Design" (1997), with sizes of our own. Jumped to from P:$68B, once per part and per sample, back to P:$71F.
; Written so that the chip never waits: a register that serves as an address is loaded four instructions before it is used, and
; every delay is read by r2, which runs one delay ahead of r1, which writes. "=" = what the table in X memory holds there, in the
; order it is read (dspasm.py works it out). X:$510 (+$99 per part) = what each part remembers: input softened, end of the second
; half, then decay and highs kept, copied as often as they are read (platelfo.asm), and the two softened highs in between.
; X:$34, $38, $39, $3A = places of the two delays that move, X:$35 and $37 = between two samples. X:$33 = shimmer.
move #>$3f9,n4
move #>$TABLE,r0
move r2,r1
move y:(r6)+,y0
lua (r4)+n4,r3
move x:(r0)+,n2 ;= d0+d1
move x:(r0)+,n1 ;= d0
move x:(r0)+,x1 y:(r6)+,b ;= g1
; what goes in is softened first (4.6 kHz), so that nothing hisses or pings
add y0,b x:(r3),x0
asr b (r2)+n2
add x0,b x:(r0)+,n2 ;= d2
asr b x:(r1+n1),x0
move b,x:(r3)+
; the sound is spread out by four all-passes
mac -x0,x1,b x:(r2)+n2,y1
move x:(r0)+,n2 ;= d3
tfr x0,b b,x:(r1)+n1 b,y0
mac y0,x1,b x:(r0)+,n1 ;= d1
mac -y1,x1,b x:(r2)+n2,x0
move x:$34,n2
tfr y1,b b,x:(r1)+n1 b,y0
mac y0,x1,b x:(r0)+,n1 ;= d2
move x:(r0)+,x1 ;= g2
mac -x0,x1,b x:(r2)+n2,y1
move x:$38,n2
tfr x0,b b,x:(r1)+n1 b,y0
mac y0,x1,b x:(r0)+,n1 ;= d3
mac -y1,x1,b x:(r2)-,x0
move (r7)+
tfr y1,b b,x:(r1)+n1 b,y0
mac y0,x1,b x:$35,x1
; first half: what comes in, and the end of the other half, into an all-pass whose length moves
mpy x0,x1,a x:(r2)+n2,y0
move x:(r0)+,n1 ;= A0
move b,x:$36
move x:$37,y1
mac y0,y1,a x:(r3)+,x0
move x:(r3)+,y1
mac x0,y1,b x:(r0)+,x1 a,y0 ;= g3
mac y0,x1,b x:(r0)+,n2 ;= A2
move x:(r3)+,y1
tfr a,b b,x:(r1)+n1 b,y0
mac -y0,x1,b x:(r0)+,n1 ;= A1
; a long delay, its highs softened
move x:(r3)+,x1
move x:(r3),x0
tfr x0,a x:(r2)+n2,y0
mac -x0,y1,a x:(r0)+,n2 ;= A3
mac y0,y1,a b,x:(r1)+n1
move x:(r0)+,n1 ;= A2
move a,x:(r3)+ a,y0
; an all-pass, another delay
mpy y0,x1,b x:(r2)+n2,x0
move x:(r0)+,x1 ;= g4
mac -x0,x1,b x:$39,n2
move x:(r3)+,y1
tfr x0,b b,x:(r1)+n1 b,y0
mac y0,x1,b x:(r0)+,n1 ;= A3
move x:(r2)+n2,x0
move x:$3a,n2
move x:$37,x1
move b,x:(r1)+n1
; second half: the same, with what comes in and the end of the first
move x:$36,b
mac x0,y1,b x:(r2)-,x0
mpy x0,x1,a x:(r2)+n2,y0
move x:$35,y1
mac y0,y1,a x:(r0)+,n1 ;= B0
move x:(r0)+,n2 ;= B2
move x:(r0)+,x1 a,y0 ;= g3
mac y0,x1,b x:(r3)+,y1
tfr a,b b,x:(r1)+n1 b,y0
mac -y0,x1,b x:(r0)+,n1 ;= B1
move x:(r3)+,x1
move x:(r3),x0
tfr x0,a x:(r2)+n2,y0
mac -x0,y1,a x:(r0)+,n2 ;= B3
mac y0,y1,a b,x:(r1)+n1
move x:(r0)+,n1 ;= B2
move a,x:(r3)+ a,y0
mpy y0,x1,b x:(r2)+n2,x0
move x:(r0)+,n2 ;= T4-P12
move x:(r0)+,x1 ;= g4
mac -x0,x1,b (r7)+
move (r5)+
tfr x0,b b,x:(r1)+n1 b,y0
mac y0,x1,b x:$3d,n1
move x:(r2)+n2,y1
move x:(r0)+,n2 ;= T5-T4
lua (r4+$11),r4
move b,x:(r1)+n1
jset #$0,x:$33,shim
; left and right listen at different places
taps:
move x:(r0)+,n1 ;= T1-T0
move y1,x:<(r3-$9)
move x:(r2)+n2,b
move x:(r0)+,n2 ;= T6-T5
move x:(r1)+n1,a
move x:(r0)+,n1 ;= T2-T1
move x:(r0)+,y1 ;= gain
move x:(r2)+n2,x0
add x0,b x:(r0)+,n2 ;= T7-T6
move x:(r1)+n1,x0
add x0,a x:(r0)+,n1 ;= T3-T2
move x:(r2)+n2,x0
add x0,b x:(r1)+n1,x0
add x0,a x:(r1),x0
sub x0,a x:(r2),x0
sub x0,b
move a,x0
mpy x0,y1,a b,x0
mpy x0,y1,b #$0,n4
move a,y:(r7)+
move b,y:(r7)+
jmp $71f
; Shimmer: part of what goes round again is read by two heads that run twice as fast, an octave up, one fading while the other
; comes in. r1 goes from one head to the other, then to the first place of the left side; the rest of the table follows
shim:
move #>$DYN,r0
move x:(r0)+,n1
move x:(r0)+,x1
mpy y1,x1,a x:(r0)+,x1
move x:(r1)+n1,y0
move x:(r0)+,n1
mac y0,x1,a x:(r0)+,x1
move x:(r1)+n1,y0
mac y0,x1,a
move a,y1
jmp taps
