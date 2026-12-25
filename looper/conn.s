; ------------------------------------------------------------- connect without a menu
; Hold the button of a source (LFO 1, LFO 2, Env 2, Env 3, Wheel, in the oscillators' or the filter's mod section) and turn the knob
; of what it should move: cutoff, resonance, the LFO's speed, or the value knob of the oscillator section (pitch, width, sync, level,
; harden of the selected oscillator, ring or noise). The knob then sets the amount, starting from the amount there was; the value
; itself does not move. Wheel held + keys pressed hard: the source becomes the pressure of the keys.
	.equ CHINT,      500		; held that long: the display says what to do
	.equ CMAX,       20000		; a hold that never ended is forgotten

; a button: r6h = 1 pressed, r6l = which
conn_btn:
	mov.b	@menu:24,r0l
	bne	9f:16
	mov.b	r6l,r0l
	add.b	#-104,r0l
	cmp.b	#5,r0l
	bcs	1f
	add.b	#-16,r0l		; 120 to 124
	cmp.b	#5,r0l
	bcs	1f
	cmp.b	#63,r6l			; Vocoder: what it hears (talk.s)
	beq	1f
	cmp.b	#1,r6h			; any other button pressed ends it
	bne	9f
8:	mov.b	#0xFF,r0l
	mov.b	r0l,@kcsrc:24
9:	rts
1:	cmp.b	#1,r6h
	beq	2f
	mov.b	@kcbtn:24,r0h
	cmp.b	r0h,r6l
	beq	8b
	rts
2:	cmp.b	#63,r6l
	bne	3f
	mov.b	#6,r0l
	bra	4f
3:	extu.w	r0
	extu.l	er0
	add.l	#c_who,er0
	mov.b	@er0,r0l
4:	mov.b	r0l,@kcsrc:24
	mov.b	r6l,@kcbtn:24
	mov.w	#0xFFFF,r0
	mov.w	r0,@kclast:24
	sub.b	r0l,r0l
	mov.b	r0l,@kchint:24
	mov.l	@MSNOW:24,er0
	mov.l	er0,@kctime:24
	rts
c_who:	.byte	2,3,0,1,4		; LFO 1, LFO 2, Env 2, Env 3, Wheel -> place of the source
	.balign	2

; once per turn of the main loop
conn_turn:
	mov.b	@kcsrc:24,r0l
	cmp.b	#0xFF,r0l
	beq	9f
	mov.l	@MSNOW:24,er0
	mov.l	@kctime:24,er1
	sub.l	er1,er0
	cmp.l	#CMAX,er0
	bcs	1f
	mov.b	#0xFF,r0l
	mov.b	r0l,@kcsrc:24
9:	rts
1:	mov.b	@wshow:24,r1l
	cmp.b	#4,r1l
	bne	2f
	mov.l	@MSNOW:24,er1		; shown: it stays as long as the button is held
	mov.l	er1,@wtime:24
	rts
2:	cmp.l	#CHINT,er0
	bcs	9b
	mov.b	@kchint:24,r0l
	bne	9b
	mov.b	#1,r0l
	mov.b	r0l,@kchint:24
	mov.b	@page:24,r0l
	bne	9b
	mov.b	@menu:24,r0l
	bne	9b
	SAVEALL
	mov.b	@kcsrc:24,r0l
	cmp.b	#6,r0l
	bne	3f
	jsr	@talk_say:24
	RESTALL
	rts
3:	jsr	@kctitle:24
	mov.l	#t_cwhat,er5
	jsr	@mcopy:24
	mov.l	#(kctext+22),er6
	mov.l	#t_cturn,er5
	jsr	@mcopy:24
	jsr	@kcshow:24
	RESTALL
	rts

; blank text with the name of the source -> er6 after "LFO 1 > "
kctitle:	mov.l	#kctext,er6
	mov.l	#0x20202020,er0
	mov.b	#11,r1l
1:	mov.l	er0,@er6
	adds	#4,er6
	dec.b	r1l
	bne	1b
	mov.b	@kcsrc:24,r0l
	mov.b	#7,r0h
	mulxu.b	r0h,r0
	extu.l	er0
	add.l	#t_csrc,er0
	mov.l	er0,er5
	mov.l	#kctext,er6
	jsr	@mcopy:24
	mov.w	#0x3E20,r0		; "> "
	mov.w	r0,@er6
	adds	#2,er6
	rts
kcshow:	mov.l	@MSNOW:24,er0
	mov.l	er0,@wtime:24
	mov.b	#4,r0h
	jmp	@wheel_on:24

; the pressure of the keys while Wheel is held: r1l
conn_touch:
	mov.b	@kcsrc:24,r0l
	cmp.b	#4,r0l
	bne	9f
	cmp.b	#TPRESS,r1l
	bcs	9f
	mov.b	#5,r0l
	mov.b	r0l,@kcsrc:24
	mov.w	#0xFFFF,r0
	mov.w	r0,@kclast:24
	sub.b	r0l,r0l
	mov.b	r0l,@kchint:24		; said again, with the new name
	mov.l	@MSNOW:24,er0
	sub.l	#CHINT,er0
	mov.l	er0,@kctime:24
	sub.b	r0l,r0l
	mov.b	r0l,@wshow:24
9:	rts

; Z clear when this knob can be a target: r6l
conn_is:
	cmp.b	#6,r6l
	beq	1f
	cmp.b	#10,r6l
	beq	1f
	cmp.b	#2,r6l
	beq	1f
	cmp.b	#5,r6l
	beq	1f
	sub.b	r5l,r5l
	rts
1:	mov.b	#1,r5l
	rts

; r6l = knob, r6h = where it is
conn_pot:
	mov.l	@MSNOW:24,er0
	mov.l	er0,@kctime:24
	mov.w	r6,@kcpot:24
	jsr	@kctitle:24
	push.l	er6
	jsr	@cursnd:24
	mov.l	er4,er5			; er5 = the sound
	pop.l	er6
	mov.w	@kcpot:24,r2		; r2h where the knob is, r2l which
	sub.w	r3,r3			; r3l = byte of the target, r3h = kind: 0 oscillators, 1 filter, 2 LFO
	cmp.b	#6,r2l
	bne	1f
	mov.w	#0x01D3,r3		; 211
	mov.l	#t_cff,er4
	bra	5f:16
1:	cmp.b	#10,r2l
	bne	2f
	mov.w	#0x01DD,r3		; 221
	mov.l	#t_cfr,er4
	bra	5f:16
2:	cmp.b	#5,r2l
	bne	3f
	mov.w	#0x02A3,r3		; 163, 173
	mov.l	#t_cl1,er4
	mov.b	@(21,er5),r0l
	btst	#2,r0l
	beq	5f:16
	mov.b	#173,r3l
	mov.l	#t_cl2,er4
	bra	5f:16
3:	mov.b	@(18,er5),r1l		; the oscillator section: which one, and which of its values
	mov.b	@(19,er5),r1h
	and.b	#7,r1h
	cmp.b	#3,r1l
	bcc	35f
	cmp.b	#5,r1h
	bcc	39f:16
	mov.b	r1l,r0l
	add.b	#'1',r0l
	mov.b	#'O',r0h
	mov.w	r0,@er6
	adds	#2,er6
	adds	#1,er6
	mov.b	r1h,r0l
	extu.w	r0
	extu.l	er0
	mov.l	er0,er4
	add.l	#c_obase,er0
	mov.b	@er0,r3l
	shll.l	er4
	shll.l	er4
	shll.l	er4
	add.l	#t_cdest,er4
	mov.b	#34,r0l
	cmp.b	#3,r1h
	bne	31f
	mov.b	#6,r0l
31:	mulxu.b	r1l,r0
	add.b	r0l,r3l
	bra	5f:16
35:	cmp.b	#3,r1l
	bne	36f
	mov.b	#142,r3l
	mov.l	#t_cr1,er4
	bra	38f
36:	cmp.b	#4,r1l
	bne	37f
	mov.b	#148,r3l
	mov.l	#t_cr2,er4
	bra	38f
37:	mov.b	#154,r3l
	mov.l	#t_cnl,er4
	cmp.b	#4,r1h
	bne	38f
	mov.b	#201,r3l
	mov.l	#t_cns,er4
	bra	5f
38:	cmp.b	#3,r1h
	beq	5f
39:	mov.l	#t_cthis,er5
	jsr	@mcopy:24
	bra	7f:16
5:	push.l	er5
	mov.l	er4,er5
	jsr	@mcopy:24
	pop.l	er5
	mov.b	r3h,r0l			; where this source is, from the target
	mov.b	#6,r0h
	mulxu.b	r0h,r0
	mov.b	@kcsrc:24,r1l
	add.b	r1l,r0l
	extu.w	r0
	extu.l	er0
	add.l	#c_off,er0
	mov.b	@er0,r0l
	cmp.b	#0xFF,r0l
	beq	7f:16
	add.b	r0l,r3l
	mov.l	#c_ctl,er4		; and what sets it
6:	mov.w	@er4+,r0
	beq	7f:16
	cmp.b	r0h,r3l
	bne	6b
	mov.b	r0l,@kcctl:24
	sub.l	er4,er4
	mov.b	r3l,r4l
	add.l	er5,er4			; er4 = the amount in the sound
	mov.b	r2l,r3h			; this knob on this amount: a gesture already begun?
	mov.w	@kclast:24,r0
	cmp.w	r0,r3
	beq	61f
	mov.w	r3,@kclast:24
	mov.b	r2h,@kcref:24
	mov.b	@er4,r0l
	mov.b	r0l,@kcbase:24
61:	mov.b	r2h,r0l
	extu.w	r0
	mov.b	@kcref:24,r1l
	extu.w	r1
	sub.w	r1,r0
	shar.w	r0
	mov.b	@kcbase:24,r1l
	extu.w	r1
	add.w	r1,r0
	bpl	62f
	sub.w	r0,r0
62:	cmp.w	#127,r0
	bls	63f
	mov.w	#127,r0
63:	mov.b	r0l,@kcval:24
	mov.b	@er4,r1l
	cmp.b	r1l,r0l
	beq	64f
	mov.b	r0l,r1l
	mov.b	@kcctl:24,r6l
	jsr	@knob:24
64:	mov.l	#(kctext+22),er6
	mov.l	#t_camt,er5
	jsr	@mcopy:24
	mov.l	#(kctext+22+17),er6
	mov.b	@kcval:24,r1l
	jsr	@signed3:24
	jmp	@kcshow:24
7:	mov.l	#(kctext+22),er6		; not a connection the Nova has
	mov.l	#t_cno,er5
	jsr	@mcopy:24
	jmp	@kcshow:24

; for wheel_draw
conn_draw:
	mov.l	#kctext,er5
	mov.l	#LCDBUF,er6
	mov.b	#11,r0l
1:	mov.l	@er5+,er1
	mov.l	er1,@er6
	adds	#4,er6
	dec.b	r0l
	bne	1b
	mov.b	#1,r0l
	mov.b	r0l,@wpages:24
	rts

c_obase: .byte	27,41,47,124,35		; pitch, width, sync, level, harden of oscillator 1
; from the value to its amount: Env 2, Env 3, LFO 1, LFO 2, wheel, pressure; 0xFF = the Nova has no such connection
c_off:	.byte	2,3,4,5,1,0xFF
	.byte	3,4,5,6,1,2
	.byte	0xFF,1,0xFF,0xFF,2,3
t_csrc:	.asciz	"Env 2 "
	.asciz	"Env 3 "
	.asciz	"LFO 1 "
	.asciz	"LFO 2 "
	.asciz	"Wheel "
	.asciz	"Touch "
t_cdest: .asciz	"pitch  "
	.asciz	"width  "
	.asciz	"sync   "
	.asciz	"level  "
	.asciz	"harden "
t_cff:	.asciz	"Filter freq"
t_cfr:	.asciz	"Filter reso"
t_cl1:	.asciz	"LFO 1 speed"
t_cl2:	.asciz	"LFO 2 speed"
t_cr1:	.asciz	"Ring 1*3"
t_cr2:	.asciz	"Ring 2*3"
t_cnl:	.asciz	"Noise level"
t_cns:	.asciz	"Noise soft"
t_cwhat: .asciz	"?"
t_cthis: .asciz	"this value"
t_cturn: .asciz	"turn a knob to link"
t_camt:	.asciz	"amount"
t_cno:	.asciz	"no such link here"
	.balign	4
	.include "ctl.s"
kctime:	.long	0
kclast:	.word	0xFFFF
kcpot:	.word	0
kcsrc:	.byte	0xFF
kcbtn:	.byte	0
kchint:	.byte	0
kcref:	.byte	0
kcbase:	.byte	0
kcval:	.byte	0
kcctl:	.byte	0
	.balign	4
