; A string in place of oscillator 3, for the Nova II's voice chips (DSP563xx). Jumped to from P:$65C, once per voice and per
; sample, just before oscillator 3; back at P:$65D when the voice wants its oscillator 3, at P:$6C7 (the mixer) when it wants a string,
; which is when the wave of oscillator 3 is "audio input 2". What oscillators 1 and 2 and the noise send to the mixer plucks it.
; In: r0 = the settings of oscillator 3 (wave +A, level +C, noise level +E), r4 = just behind what oscillator 2 has written,
; r2 = noise, m7 = $5ff (strslow.asm). Free: a, b, x0, x1, y0, y1, r1, r7, n0, n1.
; X:$480 (+$10E per voice) = what a voice remembers: 0 place in its line, 1 length, 2 what is left over, 3 highs kept, 4 softened
; sound, 5 what comes back, less one, 6 what never moves, 7 one turn / 1024, 8 1 / highs kept / 1024, 9 samples since the note began,
; A and B = 3 and 5 as the settings want them, C = what is slow in what plucks, D = what never moves in the string,
; E how round the finger is, F the rounded sound that plucks.
; The lines: X:$800, $B00, $1000, $1300, 768 samples each.
move x:<(r0+$a),x0
btst #$1,x0
jcs strg
move x:(r0)+,x0
jmp $65d
strg:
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
