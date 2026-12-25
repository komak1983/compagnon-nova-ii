; Our program for the Nova II's mixing chip (DSP563xx), added after Novation's: the outputs come back into the audio inputs.
; An oscillator set to "audio input" then plays what the synth has just sent out.
; Called once per sample and per side, just before the input (in a) is written for all the chips. Free here: b, x0, x1, y0, r1, r5, n5.
; Y:$7f0-7f2 = how much of the main outputs, of the second pair, of the third; $7f3-7f4 = memory of each side;
; $7f5-7f6 = the loudest each main output has been since the main processor last looked (out.s).
; Everything at 0 = the input is not touched, to the bit. The slow part of the loop is removed, or it would lock onto a constant.
; There is room for 67 words only: both sides share the work.
; left, instead of: move a,x:$8
move #$54,r1
move #$0,n5
jsr side
move a,x:$8
rts
; right, instead of: move a,x:$9
hook_right:
move #$5c,r1
move #$1,n5
jsr side
move a,x:$9
rts
; r1 = the main output of this side, the two others before it
side:
move #>$7f0,r5
move y:(r1)-,x1
move x1,x0
nop
move y:(r5)+,y0
mpy y0,x0,b
move y:(r1)-,x0
move y:(r5)+,y0
mac y0,x0,b
move y:(r1),x0
move y:(r5)+,y0
mac y0,x0,b
asl #$2,b,b
move (r5)+n5
move y:(r5),y0
move b,x0
tfr x0,b
sub y0,b
nop
move b,x0
asr #$7,b,b
add y0,b
add x0,a
move b,y:(r5)+
tfr x1,b
move (r5)+
abs b
move y:(r5),y0
cmp y0,b
tlt y0,b
nop
move b,y:(r5)
rts
