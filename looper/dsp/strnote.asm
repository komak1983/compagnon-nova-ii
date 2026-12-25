; The string starts at rest: called at P:$299 of the voice chips when a note begins. r0 = the voice (X:$33 + $10E per voice).
; r1 is free. X:$484 = its softened sound, $489 = samples since the note began, $48F = what plucks it (+$10E per voice).
move #$0,r1
move r1,x:(r0+$456)
move r1,x:(r0+$451)
move r1,x:(r0+$45c)
move r1,x:(r0+$45d)
move #$3f,r1
rts
