; At P:$75A of the voice chips: Novation's oscillator, once or twice (x1), for a voice whose oscillator 3 is a string (strosc.asm).
; The 92 words of the loop, P:$600 to $65B, are not here: my_send takes them in the OS and sends them between these two lines.
do x1,>$7b8
jmp $TAIL
