; A plate reverb for the Nova II's effects chips (DSP563xx), in place of Novation's when it is chosen: after Jon Dattorro's
; "Effect Design" (1997), with sizes of our own. Jumped to from P:$68B, once per part and per sample, back to P:$71F.
; X:$660... = sizes and gains, sent by the main processor. X:$37-3A = the two lengths that move (platelfo.asm). X:$33 = shimmer.
; X:$34-36 and X:$3D = notes for the time of a pass, X:$500 (+$99 per part) = what each part remembers.
move (r7)+
move (r7)+
move (r5)+
move #>$3e9,n4
move x:(r0+$1f),x0
move x:$3e,b
tst b
tfr x0,b ifeq
move b,x:$34
lua (r4)+n4,r3
; highs kept at each turn: the more the sound asks to damp them, the fewer. It was the wrong way round once
move x:(r0+$22),x0
move #>$6ccccd,b
sub x0,b
nop
move b,x:$35
move y:(r6)+,y0
move y:(r6)+,b
add y0,b #>$660,r0
asr b r2,r1
move r2,x:$3d
; what goes in is softened first (4.6 kHz), so that nothing hisses or pings
move x:<(r3+$4),a
sub a,b
asr b
add a,b
nop
move b,x:<(r3+$4)
; the sound is spread out by four all-passes
move x:(r0)+,x1
move x:(r0)+,n1
nop
move x:(r1+n1),x0
mac -x0,x1,b
move b,x:(r1)+n1 b,y0
tfr x0,b x:(r0)+,n1
mac y0,x1,b
move x:(r1+n1),x0
mac -x0,x1,b
move b,x:(r1)+n1 b,y0
tfr x0,b x:(r0)+,n1
mac y0,x1,b
move x:(r0)+,x1
move x:(r1+n1),x0
mac -x0,x1,b
move b,x:(r1)+n1 b,y0
tfr x0,b x:(r0)+,n1
mac y0,x1,b
move x:(r1+n1),x0
mac -x0,x1,b
move b,x:(r1)+n1 b,y0
tfr x0,b x:(r0)+,n1
mac y0,x1,b
move b,x:$36
move x:(r0)+,x0
move x:(r0)+,y0
; first half: what comes in, and the end of the other half
move x:$36,b
move x:(r3)+,x0
move x:$34,y1
mac x0,y1,b
; an all-pass whose length moves
lua (r1)+n1,r2
move x:$37,n2
move x:$38,x1
move (r2)-n2
move x:(r2)-,x0
tfr x0,a x:(r2),y0
mac -x0,x1,a
mac y0,x1,a x:(r0)+,x1
move a,x0
mac x0,x1,b
move b,x:(r1)+n1 b,y0
tfr x0,b x:(r0)+,n1
mac -y0,x1,b
; a long delay, its highs softened
move x:$35,x1
move x:(r1+n1),y0
move b,x:(r1)+n1
move x:(r3),x0
tfr x0,a x:(r0)+,n1
mac -x0,x1,a
mac y0,x1,a x:(r0)+,x1
move a,x0
move x0,x:(r3)+
mpy x0,y1,b
; an all-pass, another delay
move x:(r1+n1),x0
mac -x0,x1,b
move b,x:(r1)+n1 b,y0
tfr x0,b x:(r0)+,n1
mac y0,x1,b
move x:(r1+n1),y0
move b,x:(r1)+n1
move x:(r0)+,n1
; second half: what comes in, and the end of the other half
move x:$36,b
move y0,x0
move x:$34,y1
mac x0,y1,b
; an all-pass whose length moves
lua (r1)+n1,r2
move x:$39,n2
move x:$3a,x1
move (r2)-n2
move x:(r2)-,x0
tfr x0,a x:(r2),y0
mac -x0,x1,a
mac y0,x1,a x:(r0)+,x1
move a,x0
mac x0,x1,b
move b,x:(r1)+n1 b,y0
tfr x0,b x:(r0)+,n1
mac -y0,x1,b
; a long delay, its highs softened
move x:$35,x1
move x:(r1+n1),y0
move b,x:(r1)+n1
move x:(r3),x0
tfr x0,a x:(r0)+,n1
mac -x0,x1,a
mac y0,x1,a x:(r0)+,x1
move a,x0
move x0,x:(r3)+
mpy x0,y1,b
; an all-pass, another delay
move x:(r1+n1),x0
mac -x0,x1,b
move b,x:(r1)+n1 b,y0
tfr x0,b x:(r0)+,n1
mac y0,x1,b
move x:(r1+n1),y0
move r1,r2
move b,x:(r1)+n1
; Shimmer: part of what goes round again is read by two heads that run twice as fast, an octave up, one fading while the
; other comes in (platelfo.asm)
move x:<$33,b
tst b
jeq plain
move x:>$692,n2
move x:>$693,x1
move x:(r2+n2),y1
mpy y1,x1,a
move x:>$694,n2
move x:>$695,x1
move x:(r2+n2),y1
mac y1,x1,a
move x:>$696,x1
mac x1,y0,a
nop
move a,y0
plain:
move (r3)-
move (r3)-
move (r3)-
move y0,x:(r3)
move x:(r0)+,n1
; left and right listen at different places
move x:$3d,r2
move x:(r0)+,y1
clr a x:(r0)+,n2
nop
move x:(r2+n2),x0
add x0,a x:(r0)+,n2
move x:(r2+n2),x0
add x0,a x:(r0)+,n2
move x:(r2+n2),x0
add x0,a x:(r0)+,n2
move x:(r2+n2),x0
sub x0,a
move a,x0
mpy x0,y1,a
move a,y:(r7)+
clr a x:(r0)+,n2
nop
move x:(r2+n2),x0
add x0,a x:(r0)+,n2
move x:(r2+n2),x0
add x0,a x:(r0)+,n2
move x:(r2+n2),x0
add x0,a x:(r0)+,n2
move x:(r2+n2),x0
sub x0,a
move a,x0
mpy x0,y1,a
lua (r4+$11),r4
move a,y:(r7)+
move #$0,n4
jmp $71f
