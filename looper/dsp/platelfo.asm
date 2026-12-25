; The plate's slow triangle, once per sample for the three parts: one of its lengths goes up while the other goes down.
; X:$667 = speed, X:$668 = how far, X:$690 = where it is. Out: X:$37 and $39 = whole samples, X:$38 and $3A = what is left over.
move x:>$690,a
move x:>$667,x0
add x0,a
nop
move a1,x:>$690
move a1,a
abs a
move y:$0,b
move x:>$668,y0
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
; Shimmer (X:$33 = how much): two heads 2048 samples apart run through 4096 samples. X:$697 = where, $692 and $694 = how far
; back each one reads, $693 and $695 = their levels, $696 = what is left as it was
move x:<$33,y0
move y0,b
tst b
jeq done
move x:>$697,a
add #>$ffffff,a
and #>$000fff,a
nop
move a1,x:>$697
move a1,x:>$692
move a1,b
eor #>$000800,b
nop
move b1,x:>$694
asl #$c,a,a
nop
move a1,a
abs a
nop
move a,x0
mpy x0,y0,a
tfr y0,b
sub a,b a,x:>$693
move b,x:>$695
move y:$0,b
sub y0,b
nop
move b,x:>$696
done:
rts
