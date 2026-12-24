; The tape's waver, once per sample for the three parts. X:$3B = how far, in samples, X:$691 = where it is.
; Out: Y:$38 and $3A = whole samples for the left and the right echo, Y:$39 and $3B = what is left over.
move x:>$691,a
add #>$140,a
nop
move a1,x:>$691
move a1,a
abs a
move y:$0,b
move x:$3b,y0
sub a,b a,x0
mpy x0,y0,a b,x1
mpy x1,y0,b
move a1,y:$38
move a0,a1
move b1,y:$3a
move b0,b1
lsr a
lsr b
move a1,y:$39
move b1,y:$3b
rts
