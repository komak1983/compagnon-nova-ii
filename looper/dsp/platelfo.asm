; The plate's slow movements (plate.asm), called once per sample for the three parts. Most of it runs one sample in four, when
; the slow part of Novation's program has the least to do; nobody can hear steps that small.
; X:$CONST... = speed x 4, how far, A0, A1+1, B0+1, B1, where the left side starts listening, the same when there is shimmer.
jclr #$0,x:$33,tri
; Shimmer (X:$33 = how much, bit 0 = on): two heads 2048 samples apart run through 4096 samples. X:$3D = how far back the first
; one reads; X:$DYN = from the first to the second, X:$DYN+3 = from the second to the left side's first place
move x:$3d,a
add #>$fff,a
and #>$fff,a
nop
move a1,x:$3d
move a1,x0
eor #>$800,a
nop
move a1,b
sub x0,b x:>$SHIMT0,x0
sub x0,a
move b,x:>$DYN
neg a
nop
move a,x:>$DYN3
tri:
jset #$0,y:$1c,done
jset #$1,y:$1c,done
; one length goes up while the other goes down
move x:>$690,a
move #>$CONST,r1
move y:$0,y1
nop
nop
move x:(r1)+,x0
add x0,a x:(r1)+,y0
nop
move a1,x:>$690
move a1,a
abs a
nop
move a,x0
mpy x0,y0,a x:(r1)+,b
move a1,x0
move a0,a1
lsr a
sub x0,b
move a1,x:$37
tfr y1,a a1,x1
sub x1,a b,x:$34
move x:(r1)+,b
add x0,b a,x:$35
move x:(r1)+,a
move b,x:$38
sub y0,a
add x0,a x:(r1)+,b
add y0,b a,x:$39
sub x0,b x:(r1)+,x1
nop
move b,x:$3a
; the shimmer's two levels, and what is left as it was
jclr #$0,x:$33,off
; the heads jump when their level is exactly nothing: that place must come round on this very sample
move x:$3d,b
and #>$ffc,b
move x:$33,y0
move b1,x:$3d
asl #$c,b,b
nop
move b1,b
abs b
nop
move b,x0
mpy x0,y0,a y0,b
move y:$0,x1
sub a,b a,x:>$DYN2
move b,x:>$DYN4
tfr x1,a
sub y0,a
nop
move a,x:>$DYN1
jmp parts
off:
move x1,x:$3d
; each part in its turn: how long, how dark. The more the sound asks to damp the highs, the fewer are kept
parts:
move y:$1c,a
tst a
jne one
move #>$16e,r1
move #>$512,r2
move r1,x:>$693
move r2,x:>$694
done:
rts
one:
move x:>$694,b
tst b
jeq done
move x:>$693,r1
move b,r2
move #$67,n1
move #$99,n2
move x:$3e,b
tst b x:(r1),x0
tfr x0,b ifeq
move x:<(r1+$3),x0
move #>$6ccccd,a
sub x0,a b,x:(r2)+
move (r1)+n1
move a,x:(r2)+
move b,x:(r2)+
move (r2)+
move b,x:(r2)+
move a,x:(r2)+
move b,x:(r2)
lua (r2-$6),r2
move r1,x:>$693
nop
nop
move (r2)+n2
move r2,x:>$694
rts
