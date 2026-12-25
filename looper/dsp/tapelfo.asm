; The tape's waver, for the three parts, every other sample (Y:$1C counts them, up to 16): a slow round one, 0.8 Hz, as when a reel isn't quite centred, and a small
; quick one, 6 Hz. X:$3B = how far, in samples, X:$691 and $698 = where they are.
; Out: Y:$38 and $3A = whole samples for the left and the right echo, one early when the other is late, Y:$39 and $3B = what is left over.
jclr #$0,y:$1c,done
move x:>$691,a
add #>$280,a
move y:$0,b
move a1,x:>$691
; p (1 - |p|): four times that is nearly a sine
move a1,x0
move a1,a
abs a
sub a,b
nop
move b,y0
mpy x0,y0,a
move #>$7ae148,x1
move a,y0
mpy x1,y0,a
asl a
move y:$0,b
move a,y1
move x:>$698,a
add #>$1304,a
nop
move a1,x:>$698
move a1,x0
move a1,a
abs a
sub a,b
nop
move b,y0
mpy x0,y0,a
move #>$0a3d71,x1
move a,y0
mpy x1,y0,a
add y1,a
move x:$3b,y0
move a,x1
move #$40,b
add x1,b
move #$40,a
sub x1,a
move b,x0
mpy x0,y0,b
move a,x1
mpy x1,y0,a
move b1,y:$38
move b0,b1
move a1,y:$3a
move a0,a1
lsr b
lsr a
move b1,y:$39
move a1,y:$3b
done:
rts
