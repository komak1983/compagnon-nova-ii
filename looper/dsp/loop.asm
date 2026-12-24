; Our program for the Nova II's mixing chip (DSP563xx), added after Novation's: the outputs come back into the audio inputs.
; An oscillator set to "audio input" then plays what the synth has just sent out.
; Called once per sample and per side, just before the input (in a) is written for all the chips. Free here: b, x0, x1, y0.
; Y:$7f0-7f2 = how much of the main outputs, of the second pair, of the third; $7f3-7f4 = memory of each side.
; Everything at 0 = the input is not touched, to the bit. The slow part of the loop is removed, or it would lock onto a constant.
; left, instead of: move a,x:$8
move y:>$54,x0
move y:>$7f0,y0
mpy y0,x0,b
move y:>$53,x0
move y:>$7f1,y0
mac y0,x0,b
move y:>$52,x0
move y:>$7f2,y0
mac y0,x0,b
asl #$2,b,b
move y:>$7f3,x1
nop
move b,x0
tfr x0,b
sub x1,b
nop
move b,x0
asr #$7,b,b
add x1,b
add x0,a
move b,y:>$7f3
move a,x:$8
rts
; right, instead of: move a,x:$9
move y:>$5c,x0
move y:>$7f0,y0
mpy y0,x0,b
move y:>$5b,x0
move y:>$7f1,y0
mac y0,x0,b
move y:>$5a,x0
move y:>$7f2,y0
mac y0,x0,b
asl #$2,b,b
move y:>$7f4,x1
nop
move b,x0
tfr x0,b
sub x1,b
nop
move b,x0
asr #$7,b,b
add x1,b
add x0,a
move b,y:>$7f4
move a,x:$9
rts
