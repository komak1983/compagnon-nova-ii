; Our own program for the Nova II's effects chips (DSP563xx), added after Novation's and called once per part and per sample.
; In: b = the part's sound, on its way out of the distortion table. Out: the same, or changed.
; Free here: a, x0, x1, y0, y1, r0. Everything at 0 = the sound is not touched, to the bit, and nothing more is computed.
; Y:$34 = lo-fi (0 = every sample is taken), $35 = ring speed, $36 = ring amount, $37 = sub amount. Y:$25-$33 = what each part remembers.
move y:$34,a
tst a y:$36,x1
jeq ring
; lo-fi: a new sample is taken only when the counter goes round
move y:>$40,r0
move y:$0,x1
tfr x1,a a,x0
sub x0,a
move y:(r0-$bfc),y0
add y0,a
cmp x1,a
sub x1,a ifge
move a,y:(r0-$bfc)
move y:(r0-$bf9),a
tfr b,a ifge
move a,y:(r0-$bf9)
tfr a,b
jmp done
; ring: times a sine, or nearly: p(1-|p|)
ring:
tfr x1,a y:$37,y1
tst a
jeq sub
move y:>$40,r0
move y:$0,x1
move y:(r0-$bf6),a
move y:$35,x0
add x0,a
nop
move a1,y:(r0-$bf6)
move a1,a
move a,y0
abs a
sub x1,a
nop
move a,x0
mpy x0,y0,a
asl #$2,a,a
nop
move a,x0
move b,y0
mpy x0,y0,a
sub b,a
asr a
move y:$36,y1
move a,x0
mac x0,y1,b
mac x0,y1,b
jmp done
; sub: every second wave is turned upside down
sub:
tfr y1,a
tst a
jeq done
move y:>$40,r0
nop
move y:(r0-$bf3),a
nop
move b,y:(r0-$bf3)
tst b
clr a ifmi
tst a
move y:(r0-$bf0),a
not a ifmi
nop
move a1,y:(r0-$bf0)
move a1,a
move b,x0
tst a
mac -x0,y1,b ifmi
mac -x0,y1,b ifmi
; the instruction the call replaced
done:
move y:(r5)+,x1
rts
