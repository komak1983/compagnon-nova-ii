; The voice chips have no time to spare to look for orders (poll.asm). So the main processor uses a door that is already there: when it
; sends an address with bit 23, the chip is asked to read. Jumped to from P:$1FB, back at P:$1FC. With bit 16 as well, which Novation
; never sets, the word in X:$47F is put at that address of the program instead. x0 = what was sent, a1 = the address. r4 is free.
btst #$10,x0
move a1,r4
jcs put
jmp $1fc
put:
move x:>$47f,x0
nop
move x0,p:(r4)
nop
; the next word would go to X:$47F: harmless
move #>$47f,a
jmp $1f1
