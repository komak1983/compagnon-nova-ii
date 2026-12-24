; A plate reverb for the Nova II's effects chips (DSP563xx), in place of Novation's when it is chosen: after Jon Dattorro's
; "Effect Design" (1997), with sizes of our own. Jumped to from P:$68B, once per part and per sample, back to P:$71F.
; X:$33 = 0: Novation's reverb goes on as if nothing had happened. X:$660... = sizes and gains, sent by the main processor.
; X:$34-3D = notes for the time of a pass, X:$620 + 16 per part = what each part remembers.
move x:$33,a
tst a (r7)+
jeq $68c
move (r7)+
move (r5)+
move y:>$40,a
asl #$4,a,a
move x:(r0+$1f),x0
add #>$ff4410,a
move x:$3e,b
tst b
tfr x0,b ifeq
move b,x:$34
move x:(r0+$22),b
add #>$1a0000,b
move a1,r3
move b,x:$35
move y:(r6)+,y0
move y:(r6)+,b
add y0,b #>$660,r0
asr b r2,r1
move r2,x:$3d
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
; a slow triangle moves two of the lengths, one up while the other goes down
move x:(r3),a
move x:(r0)+,x0
add x0,a x:(r0)+,y0
nop
move a1,x:(r3)+
move a1,a
abs a
move y:$0,b
sub a,b a,x0
mpy x0,y0,a b,x1
mpy x1,y0,b
move a1,x:$37
move a0,a1
move b1,x:$39
move b0,b1
lsr a
lsr b
move a1,x:$38
move b1,x:$3a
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
move b,x:(r1)+n1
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
