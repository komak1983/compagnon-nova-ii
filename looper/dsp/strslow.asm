; The settings of the string (strosc.asm). Jumped to from P:$5FD of the voice chips, when Novation has just worked out the settings of
; one voice (each one every fourth sample), back at P:$5FE. There isn't much time left in a sample, so they are done in four goes.
; r0 = the voice's results, oscillator 3 begins at +$14 (turns per sample x 2 +$17, sync +$18, harden +$1C, width +$1D, wave +$1E).
; m7 = $5ff from here on: the turn of the lines, and as good as $ffff for what Novation does with r7.
; n3 = the voice's place in Y. Free: a, b, x0, x1, y0, y1, r1, n0.
move x:<(r0+$1e),x0
move x0,a
and #<$3,a
jeq plain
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
; a blade when the hold is on the left of its middle: its all-pass, - 1 + 0.99 / turn (0.55 of the turn stays in the line)
clr a
move x:<(r0+$1d),b
tst b
jpl stiff
move #>$800000,a
move #>$3f5c29,x0
mac x0,y1,a
stiff:
nop
move a,x:<(r1+$11)
jmp back
; highs kept each turn: harden
tone:
btst #$4,x1
jcs shade
move x:<(r0+$1c),a
move x:<(r0+$18),b
asl #$b,a,a
; Novation holds its Harden back when Sync is up (the bow, the breath), and more and more as the notes go up (3.8 turns / 1024):
; fine for an edge, but the high strings choked and the knob did nothing under a bow. There, take the knob itself, X:-$84, which is
; 1 - harden: about h2 (0.52 + 1.81 h2)
cmp #>$030000,b
jge knob
move x:<(r1+$7),b
move b,x0
asl #$2,b,b
sub x0,b
nop
move b,x0
cmp x0,a
jlt known
knob:
move #>$ffff7c,n0
move y:$0,b
move x:(r0+n0),x0
sub x0,b
move #>$73bcd3,y0
move b,x0
mpy x0,x0,b
move #>$211a00,a
move b,x0
mac x0,y0,a
nop
move a,x1
mpy x0,x1,a
asl a
known:
nop
move a,x:<(r1+$13)
; are oscillator 2 and the two rings silent, and oscillator 1? Since last time too: then they can be left out (strosc.asm)
move x:<(r0+$13),a
move x:<(r0+$23),x0
or x0,a
move x:<(r0+$24),x0
or x0,a
nop
move a1,a
move #>$050000,b
move #>$010000,x0
tst a
tne x0,b
move x:<(r0+$9),x1
or x1,a
move #>$070000,x1
nop
move a1,a
tst a
teq x1,b
move x:<(r1+$12),x1
btst #$10,x1
tcc x0,b
nop
move b,x:<(r1+$12)
jmp back
shade:
move x:<(r1+$13),a
add #>$0ccccd,a
move #>$7c0000,x0
cmp x0,a
tgt x0,a
; and a short string loses less at each turn: 1 - kept goes down with the turn, from note 57 up
jsr cone
jne even
cmp #>$7fffff,b
jeq even
move x:<(r1+$7),x0
move #>$55c28f,y0
mpy x0,y0,b
asl #$3,b,b
move a,x1
move b,y0
move y:$0,b
sub x1,b
move y:$0,a
move b,x1
mac -x1,y0,a
even:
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
jeq bare
cmp #>$7a0000,a
jge across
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
; a flute: a whole turn, and where the jet listens, a turn and a half, at most the length of the line
across:
move b,a
asr a
add b,a
asr #$d,a,a
move #>$2ff,x0
cmp x0,a
tgt x0,a
nop
move a1,x0
clr a
sub x0,a
move x:<(r1+$8),x0
sub x0,b
move a,x:<(r1+$f)
add #>$5c0,b
jmp far
whole:
move x:<(r1+$11),a
tst a
jeq bare
move b,x0
move #>$466666,x1
mpy x0,x1,b
bare:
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
; on the left of the middle too, the end is the longest
sub #>$400000,b
abs b
neg b
add #>$400000,b
nop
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
blow:
sub #>$020000,a
asr #$3,a,a
sub b,a
nop
move a,x:<(r1+$b)
back:
move n3,r4
jmp $GATE
plain:
move #$0,x0
move x0,x:(r0+$381)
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
cmp #>$780000,b
jge jet
move #>$67ae14,a
move b,x0
move #>$2147ae,x1
mac -x0,x1,a
; closer to the tip than a third, the octave would start before the note: each note begins with the reed at 0.37, where it
; can't, then the reed slides to its place in about a tenth of a second
move x:<(r1+$d),x0
sub x0,a
asr #$7,a,a
add x0,a
move #>$50a3d7,x0
move x1,b
cmp #>$40,b
tlt x0,a
; and as long as there is little breath: a slow attack would let the reed go before the note is there
move x:<(r1+$b),b
cmp #>$04f5c3,b
tlt x0,a
place:
move a,x:<(r1+$d)
; Novation holds Sync back as the notes go up, to 8 turns / 1024: above note 84 no breath was left. At that limit, a full breath
clr b
move x:<(r0+$18),a
move x:<(r1+$7),x0
move #>$7e6666,y0
mpy x0,y0,b
asl #$3,b,b
move b,x0
cmp x0,a
jlt breath
move #>$6a0000,a
breath:
clr b
jmp blow
; NE when the voice is a cone: its high notes don't need help, they would jump to the next sound of the tube. b, x0 lost
cone:
move x:<(r0+$1e),x0
clr b
btst #$0,x0
jcc round
move x:<(r1+$d),b
round:
tst b
jeq helped
cmp #>$7fffff,b
helped:
rts
; Width at its other end: a flute
jet:
move #>$7fffff,a
jmp place
