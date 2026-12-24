; The ring's wave, once per sample for the three parts: 1 - amount + amount x sine, or nearly, the sine being 4p(1-|p|).
; Y:$35 = speed, Y:$36 = amount, Y:$2B = where it is. Out: Y:$3E.
move y:$2b,a
move y:$35,x0
add x0,a y:$0,x1
nop
move a1,y:$2b
move a1,a
move a,y0
abs a y:$36,y1
sub x1,a
nop
move a,x0
mpy x0,y0,a
asl #$2,a,a
nop
move a,x0
; the sine, less one, times the amount, plus one
mpy x0,y1,b
sub y1,b
add x1,b
nop
move b,y:$3e
rts
