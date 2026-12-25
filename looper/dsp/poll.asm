; The switchboard, called once per sample from P:$530 of the Nova II's effects chips (DSP563xx). The main processor chooses which
; of our programs run: it sends a word of program in X:$46, then its address in X:$47, and we put it there. With nothing
; chosen, the program is Novation's own, word for word, but for this call. Free here: a, b, x0, x1, y0, y1, r1, r2.
move m0,m6
move x:>$47,a
tst a
jeq hook_a
move a1,r1
move x:>$46,x0
move x0,p:(r1)
clr a
nop
move a,x:>$47
; four empty places: the slow movements of the tape, the plate and the ring, and the silent parts
hook_a:
nop
hook_b:
nop
hook_c:
nop
hook_d:
nop
rts
