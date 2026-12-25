; Called once per sample from poll.asm; one part in its turn, every 16 samples, when Novation's slow work is light: playing until now, is it silent? Then gate.asm
; starts counting. Free here: a, b, x0, x1, y0, y1, r1, r2.
jclr #$1,y:$1c,done
jclr #$0,y:$1c,done
move y:$1c,a
lsr #$2,a
move y:>$40,r1
move a1,n1
move a1,x0
move #>$99,y0
mpy x0,y0,a
asr a
move #>$524,r2
move a0,n2
move y:(r1+n1),b
abs b
move #>$50,x0
move x:(r2+n2),a
tst a
jpl done
cmp x0,b
jgt done
move #>$10000,x0
move x0,x:(r2+n2)
done:
rts
