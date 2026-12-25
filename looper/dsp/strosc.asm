; A string in place of oscillator 3, for the Nova II's voice chips (DSP563xx), when the wave of oscillator 3 is "audio input 2"
; (word 6), or a tube, "audio input 1" (word 5). Back at P:$6C7 (the mixer). What oscillators 1 and 2 and the noise send to the
; mixer plucks it.
; In: r0 = the settings of oscillator 3 (wave +A, level +C, noise level +E), r4 = just behind what oscillator 2 has written,
; r2 = noise, m7 = $5ff (strslow.asm). Free: a, b, x0, x1, y0, y1, r1, r7, n0, n1.
; X:$480 (+$10E per voice) = what a voice remembers: 0 place in its line, 1 length, 2 what is left over, 3 highs kept, 4 softened
; sound, 5 what comes back, less one, 6 what never moves, 7 one turn / 1024, 8 1 / highs kept / 1024, 9 samples since the note began,
; A and B = 3 and 5 as the settings want them, C = what is slow in what plucks, D = what never moves in the string,
; E how round the finger is, F the rounded sound that plucks.
; The lines: X:$800, $B00, $1000, $1300, 768 samples each.
; Every voice comes here at each sample, in place of P:$5FE (jumped to from P:$31A and from strslow.asm). Slot 12, written by
; strslow.asm: 0 = no string here, bit 16 = a string or a tube, bit 17 = and oscillators 1 and 2 and the
; rings are silent, bit 18 = and oscillator 2 and the rings are.
hook_gate:
move x:(r0+$381),x0
btst #$10,x0
jcc $5fe
btst #$11,x0
jcc both
; silent: oscillators 1 and 2 are not worked out at all, about 200 cycles less for each voice
lua (r4+$8),r4
lua (r0+$14),r0
move x:<(r0+$a),a
jmp strg
; oscillators 1 and 2: a copy of Novation's loop, P:$600 to $65B, that the main processor puts behind the first line of strloop.asm at
; power-up. Once when oscillator 2 is silent, twice otherwise. Then hook_tail
both:
btst #$12,x0
move #>$2,b
move #>$1,x1
tcs x1,b
move r0,x:>$47e
move b,x1
jmp $75a
hook_tail:
move n3,r4
move x:>$47e,r0
nop
lua (r4+$8),r4
lua (r0+$14),r0
nop
move x:<(r0+$a),a
strg:
lsr a
jcs tube
move #>$35b,n0
move y:(r4)-,x1
move x:<(r0+$e),y1
lua (r0)+n0,r1
move x:(r1)+,r7
move x:(r1)+,n7
move x:(r1)+,x1
move (r7)+n7
move x:(r7)+,y0
mpy -x1,y0,a
add y0,a x:(r7)-,y0
mac x1,y0,a x:(r1)+,y0
move (r7)-n7
; a blade? slot 11: 0 for a string
move x:<(r1+$d),b
tst b
jne blade
struck:
move y:<(r4-$4),b
; kept highs: old + kept x (new - old). y0 = kept
move x:(r1),x1
move a,x0
tfr x1,a
mac -x1,y0,a
mac x0,y0,a x:(r2),x0
; what plucks it: the noise, four times, and oscillators 1 and 2, less what never moves
mac x0,y1,b y:(r4)+,x1
mac x0,y1,b a,y0
mac x0,y1,b
mac x0,y1,b a,x:(r1)+
add x1,b x:(r1)+,x1
; what comes back
mac x1,y0,a x:(r1),x1
sub x1,b (r4)+
; a finger is round, noise isn't: what plucks goes in softened
move x:<(r1+$9),y0
sub y0,b
move x:<(r1+$8),x1
move b,x0
tfr y0,b
mac x0,x1,b
nop
move b,x:<(r1+$9)
; and nothing below 100 Hz, or the string would hold it like a note
move x:<(r1+$6),x1
sub x1,b
add b,a (r4)+
asr #$6,b,b
add x1,b
nop
move b,x:<(r1+$6)
move x:<(r0+$c),y0
move a,x:(r7)-
move a,x0
; into the mixer, where oscillator 3 would be, less the noise that the mixer adds: only the string is heard
mpy x0,y0,a x0,y:(r4)+
move x:(r2),x0
mac -x0,y1,a
move r7,x1
move x1,x:<(r1-$6)
move a,y:(r4)+
move #$d,n0
lua (r0)+n0,r0
jmp $6c7
; A blown tube, when the wave of oscillator 3 is "audio input 1": the same line, half as long because the sound turns over at the open
; end, so that only the odd harmonics stay, as in a clarinet. The reed is the usual textbook one (Cook, Scavone): a door that the breath
; pushes shut.
tube:
move #>$35b,n0
move y:(r4)-,x1
move x:<(r0+$e),y1
lua (r0)+n0,r1
move x:(r1)+,r7
move x:(r1)+,n7
move x:(r1)+,x1
move y:<(r4-$4),b
move (r7)+n7
move x:(r7)+,y0
mpy -x1,y0,a
add y0,a x:(r7)-,y0
mac x1,y0,a x:(r1)+,y0
move (r7)-n7
; kept highs: old + kept x (new - old). y0 = kept
move x:(r1),x1
move a,x0
tfr x1,a
mac -x1,y0,a
mac x0,y0,a x:(r2),x0
; the breath: the knob of the bow, up to 0.8 or the reed stays shut, then the noise and oscillators 1 and 2
mac x0,y1,b y:(r4)+,x1
add x1,b a,y0
move a,x:(r1)+
move x:<(r1+$6),a
asl #$4,a,a
move #>$666666,x0
cmp x0,a
tgt x0,a
add a,b (r4)+
; cone or straight? slot F: a whole turn, 0 when the tube is straight (strslow.asm)
move x:<(r1+$a),a
tst a
jne cone
move b,x1
; what the reed feels: what comes back upside down, less the breath
neg b
move #>$866667,x0
mac x0,y0,b
; it opens by 0.7 - 0.3 x that, and lets that much through
move #>$599999,a
move b,x0
move #>$266666,y1
mac -x0,y1,a
tfr x1,b
move a,y1
mac x0,y1,b x:(r1)+,x0
nop
move b,x:(r7)-
heard:
; the breath itself is not heard
move x:<(r1+$6),y1
sub y1,b (r4)+
nop
move b,x0
asr #$8,b,b
add y1,b
move x:<(r0+$c),y0
move b,x:<(r1+$6)
mpy x0,y0,a x0,y:(r4)+
move r7,x1
move x1,x:<(r1-$6)
move a,y:(r4)+
move #$d,n0
lua (r0)+n0,r0
jmp $6c7
; A cone, as in an oboe or a saxophone: all the harmonics. It sounds like a line of a whole turn with the reed part of the way along
; (width: strslow.asm): what comes back from the end (y0) and, a little later, what comes back from the tip, both upside down.
; Everything at half the size, or it would not fit.
cone:
jmi flute
move a1,n7
asr b
move #>$8570a4,x0
move b,x1
mpy x0,y0,a (r4)-
move x:<(r1+$1),y0
move (r7)+n7
move x:(r7)+,y1
tfr y1,b
move x:(r7)-,x0
mac x0,y0,b
mac -y1,y0,b
move (r7)-n7
move a,y0
move b,y1
move #>$8570a4,x0
; what the reed feels: the breath, less what is there
tfr x1,b
sub y0,b
mac x0,y1,b
move #>$30a3d7,a
move #>$5999a0,y1
move b,x0
mac x0,y1,a
mac x0,y1,a
tfr x1,b
move a,y1
mac -x0,y1,b
sub y0,b
nop
move b,x:(r7)-
; what is heard: what is there, then as for the straight tube
tfr x1,b (r4)+
sub x0,b
move x:(r1)+,x0
jmp heard
; A blade, when the hold is on the left of its middle: marimba, bell, skin. An all-pass (slot 10 = what it remembers) turns the line
; over around the note, so that the next sounds are 2.76, 4.6 and 6.4 times higher, as in a struck bar, instead of 2, 3 and 4.
blade:
move b,x1
move a,x0
move x:<(r1+$c),a
mac x0,x1,a
tfr x0,b
nop
move a,x0
mac -x0,x1,b
nop
move b,x:<(r1+$c)
jmp struck
; A flute, played across: the pipe is open at both ends, a whole turn with all its harmonics, and there is no reed but a jet of air that
; the sound itself pushes in and out of the hole (after Cook's and Verge's models): it answers half a turn late, so it is read at a
; turn and a half (slot F, negative), and bends like x³ - x. Slot 10: what never moves, taken away or the jet would miss the edge.
flute:
neg a
move b,x1
nop
move a1,n7
move x:<(r1+$b),a
move y0,b
sub a,b
nop
move b,y0
asr #$8,b,b
add a,b
move (r7)+n7
move b,x:<(r1+$b)
move x:(r7),b
move (r7)-n7
sub a,b
move #>$59999a,y1
move b,x0
tfr x1,b
mac -x0,y1,b
nop
move b,x0
mpy x0,x0,a
nop
move a,y1
mpy x0,y1,a
sub x0,a
move #>$666666,y1
mac y0,y1,a
nop
move a,x:(r7)-
; heard with a little of its square, which gives back the octave that the jet leaves out
move a,x0
mpy x0,x0,b
asr b
add a,b
move x:(r1)+,x0
jmp heard
