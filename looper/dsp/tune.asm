; The string's length, called at P:$337, once Novation has set the comb of a part. r6 = just behind its six words.
; X:$300 (parts 2 and 3: +$67) = one turn of the last note played, in samples x 4096. X:$45 = how much comes back each turn.
; r0, r3, r4, r5 and r6 must stay; the rest is free after.
move r0,y:$20
move x:>$43,a
tst a
jeq out
move x:(r0+$1a5),a
move x:>$45,x0
lua (r6-$6),r1
nop
move y:(r1)+,x1
move a,b
sub x1,b
asr #$4,b,b
nop
move b,y:(r1)+
move x0,y:(r1)+
; the right one a hair longer: they beat slowly, and the sound is wide
move a,b
asr #$9,b,b
add a,b y:(r1)+,x1
sub x1,b
asr #$4,b,b
nop
move b,y:(r1)+
move x0,y:(r1)+
out:
rts
