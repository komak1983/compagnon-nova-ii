; The settings of the string (strosc.asm). Jumped to from P:$5FD of the voice chips, when Novation has just worked out the settings of
; one voice (each one every fourth sample), back at P:$5FE. There isn't much time left in a sample, so they are done in four goes.
; r0 = the voice's results, oscillator 3 begins at +$14 (turns per sample x 2 +$17, sync +$18, harden +$1C, width +$1D, wave +$1E).
; m7 = $5ff from here on: the turn of the lines, and as good as $ffff for what Novation does with r7.
; n3 = the voice's place in Y. Free: a, b, x0, x1, y0, y1, r1, n0.
move x:<(r0+$1e),x0
move x0,a
and #<$3,a
jeq back
move #>$36f,n0
move #>$5ff,m7
lua (r0)+n0,r1
; a new note starts on a string at rest: nothing comes back before a whole turn has gone in
move x:<(r1+$9),a
add #<$4,a
move x:<(r1+$1),x0
cmp x0,a
move a1,x1
jlt young
move x:<(r1+$a),y0
move y0,x:<(r1+$3)
; count on, but not for ever
btst #$11,x1
jcc young
move #>$8000,x1
young:
move x1,x:<(r1+$9)
; what comes back, a little less when it is loud: x - x³/3, so the bow finds its level
move x:<(r1+$4),y0
mpy y0,y0,b
move x:<(r1+$b),a
move #>$2aaaab,y1
move b,x0
mac -x0,y1,a
nop
move a,x:<(r1+$5)
btst #$2,x1
jcs odd
btst #$3,x1
jcs tone
; one turn = 2 / inc samples, without dividing: the last answer is brought closer. Notes too low for the line play an octave higher
move x:<(r0+$17),b
move #>$557a,x0
cmp x0,b
asl b iflt
cmp x0,b
asl b iflt
move x:<(r1+$7),x1
move #>$4000,a
move b,y1
mac -y1,x1,a
asl #$9,a,a
move #>$c00000,y0
cmp y0,a
tlt y0,a
tfr x1,b
move a,x0
mac x0,x1,b
nop
move b,x:<(r1+$7)
jmp back
; highs kept each turn: harden
tone:
move x:<(r0+$1c),x0
move x:<(r0+$18),x1
mpy x0,x1,a
asl #$11,a,a
add #>$0ccccd,a
move #>$7c0000,x0
cmp x0,a
tgt x0,a
move x:<(r1+$8),x1
move a,y1
move #>$2000,a
mac -y1,x1,a
move y1,x:<(r1+$a)
; the brighter the string, the harder the finger
move y1,x0
mpy x0,x0,b
nop
move b,x0
mpy x0,x0,b
nop
move b,x:<(r1+$e)
asl #$a,a,a
move #>$c00000,y0
cmp y0,a
tlt y0,a
nop
move a,x0
tfr x1,a
mac x0,x1,a
nop
move a,x:<(r1+$8)
jmp back
odd:
btst #$3,x1
jcs loss
; the length of the line: a turn, less what losing the highs takes
move x:<(r1+$7),b
move x:<(r0+$1e),x0
btst #$0,x0
jcc whole
; a tube: half as long, or for a cone up to the reed (slot D, 0 = straight), and the whole turn in slots F and 6
move x:<(r1+$d),x1
move x1,a
tst a
asr b ifeq
jeq whole
move x:<(r1+$8),x0
move b,a
asr #$d,a,a
sub x0,b
move a1,x0
move a0,a1
lsr a
move x0,x:<(r1+$f)
move a1,x0
move x0,x:<(r1+$6)
move b,x0
mpy x0,x1,b
jmp far
whole:
move x:<(r1+$8),x0
sub x0,b
far:
add #>$2000,b
asr #$d,b,b
nop
move b1,x0
move b0,b1
lsr b
move x0,x:<(r1+$1)
move b1,x1
move x1,x:<(r1+$2)
; a tube remembers other things in the next two
move x:<(r0+$1e),x0
btst #$0,x0
jcs back
; what never moves in the string itself, or it would stay there
move x:<(r1+$4),a
move x:<(r1+$d),y0
sub y0,a
asr #$6,a,a
add y0,a
nop
move a,x:<(r1+$d)
asr #$4,a,a
nop
move a,x:<(r1+$6)
jmp back
; what is lost each turn: width. The cube of how far it is from its end, times the length, so that it rings as long everywhere
loss:
move x:<(r0+$1d),b
asl #$5,b,b
neg b
add #>$400000,b
move x:<(r0+$1e),x0
btst #$0,x0
jcs reed
move b,x0
mpy x0,x0,b
nop
move b,x1
mpy x0,x1,b
move x:<(r1+$7),x1
move b,x0
mpy x0,x1,b
asl b
; what the bow gives back: sync
bow:
move x:<(r0+$18),a
sub #>$020000,a
asr #$3,a,a
sub b,a
nop
move a,x:<(r1+$b)
back:
move n3,r4
jmp $5fe
; a tube: width places the reed. At its end the tube is straight; from there down to the other end the reed moves along a cone, from
; 0.2 to 0.45 of the way: nearer the tip it squeaks (the note jumps to its third harmonic)
reed:
clr a
cmp #>$080000,b
jge bent
move a,x:<(r1+$f)
jmp place
bent:
move #>$67ae14,a
move b,x0
move #>$2147ae,x1
mac -x0,x1,a
place:
clr b
move a,x:<(r1+$d)
jmp bow
