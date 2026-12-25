; A part that makes no sound costs nothing. Jumped to from P:$538, at the start of each part's work, back at P:$539.
; The effects run for all three parts, silent or not. Here a part whose input and effects have both been silent for more than a
; second and a half (a turn of the longest echo, twice) is skipped, until something comes in: then it works again at that very sample.
; X:$524 (+$99 per part): below 0 = it is playing, else how many samples of silence are left before it may be skipped.
move x:(r4+$485),a
lua (r4+$38),r5
tst a
jmi $539
; is something coming in? Silence = under -100 dB. The audio inputs never count as silent
move y:(r2),b
abs b
move #>$50,x0
cmp x0,b
jgt loud
move y:(r5),b
lsr b
jne loud
; and one of the eight outputs of the comb, chorus, reverb and echo, each in its turn
move y:$1c,b
and #<$7,b
add #>$91,b
move r4,r3
move b1,n3
nop
nop
nop
move y:(r3+n3),b
abs b
cmp x0,b
jgt again
tst a
jeq sleep
sub #<$1,a
nop
move a1,x:(r4+$485)
jmp $539
again:
move #>$10000,x0
move x0,x:(r4+$485)
jmp $539
loud:
move #>$ffffff,x0
move x0,x:(r4+$485)
jmp $539
; on to the next part, as at the end of the work
sleep:
move (r2)+
move #$67,n0
move #$99,n4
move #$1d,r1
move r2,y:>$40
move (r0)+n0
move (r4)+n4
move #$0,n4
move x:(r1),a
move x:(r1+$8),b
jmp $77e
