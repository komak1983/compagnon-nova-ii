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
rts
