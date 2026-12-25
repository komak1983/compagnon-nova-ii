; The string's length, called at P:$337, once Novation has set the comb of a part. r6 = just behind its six words.
; X:$300 (parts 2 and 3: +$67) = one turn of the note of the left string, in samples x 4096, X:$301 = of the right one.
; X:$45 = how much comes back each turn. A string that rings can't change length at once, it would click: what comes back
; first fades out, in eight steps, then the length changes, then it fades in again. X:$302-303 = the lengths in place,
; X:$304-305 = how far the fades are. r0, r3, r4, r5 and r6 must stay; the rest is free after.
move r0,y:$20
move x:>$45,y1
tfr y1,b
asr #$3,b,b
nop
move b,x1
; left
move x:(r0+$1a5),b
move x:(r0+$1a7),x0
move x:(r0+$1a9),a
cmp x0,b
jeq upl
sub x1,a
jgt keepl
clr a
move b,x:(r0+$1a7)
jmp keepl
upl:
add x1,a
cmp y1,a
tgt y1,a
keepl:
nop
move a,x:(r0+$1a9)
move a,y:(r6-$4)
move x:(r0+$1a7),b
asr #$c,b,b
nop
move b1,y:(r6-$6)
move b0,b1
lsr b
nop
move b1,y:(r6-$5)
; right
move x:(r0+$1a6),b
move x:(r0+$1a8),x0
move x:(r0+$1aa),a
cmp x0,b
jeq upr
sub x1,a
jgt keepr
clr a
move b,x:(r0+$1a8)
jmp keepr
upr:
add x1,a
cmp y1,a
tgt y1,a
keepr:
nop
move a,x:(r0+$1aa)
move a,y:(r6-$1)
move x:(r0+$1a8),b
asr #$c,b,b
nop
move b1,y:(r6-$3)
move b0,b1
lsr b
nop
move b1,y:(r6-$2)
; what the string reads at each sample, put side by side for it
move r5,r1
move #>$45b,n1
move x:>$44,x0
move x:>$43,x1
move (r1)+n1
move x0,x:(r1)+
move (r1)+
move (r1)+
move x1,x:(r1)
rts
