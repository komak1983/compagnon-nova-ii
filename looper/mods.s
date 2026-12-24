; ------------------------------------------------------------- what is connected to what
; Move the modulation wheel: the display tells what it does to this sound, then what the pressure of the keys does, two at a time.
; Turn a knob: the free second line gives its value before the move; for the filter's two big knobs, also what else moves them.
	.equ WHLMS,      2500		; the text stays that long after the last move
	.equ WPGMS,      1500		; next two connections
	.equ KNMS,       2000		; a knob left alone that long starts a new "was"
	.equ SNDLEN,     286
	.equ OSL1,       0x27F000	; the OS's own text, 20 columns
	.equ OSL2,       0x27F040

; er4 = the sound being edited
cursnd:	jsr	@aptr:24
	sub.l	#240,er4
	rts
; ask for the display to be drawn, right after a beat of the clock
ask_lcd:
	mov.l	@MSNOW:24,er0
	mov.l	er0,@lcdlast:24
	mov.b	#1,r0l
	mov.b	r0l,@lcdlate:24
	rts

; r6h = position of the wheel. A small tremble of an old wheel does not count
wheel_seen:
	mov.b	@wlast:24,r0l
	mov.b	r6h,r0h
	sub.b	r0l,r0h
	bpl	1f:16
	neg.b	r0h
1:	cmp.b	#4,r0h
	bcs	9f:16
	mov.b	r6h,@wlast:24
	mov.b	@page:24,r0l
	bne	9f:16
	mov.b	@menu:24,r0l
	bne	9f:16
	mov.l	@MSNOW:24,er0
	mov.l	er0,@wtime:24
	mov.b	@wshow:24,r0l
	bne	9f:16
	mov.l	@MSNOW:24,er0
	mov.l	er0,@wpgt:24
	sub.b	r0l,r0l
	mov.b	r0l,@wpg:24
	mov.b	#1,r0l
	mov.b	r0l,@wshow:24
	jsr	@ask_lcd:24
9:	rts

; once per turn of the main loop
mod_turn:
	push.l	er0
	mov.b	@wshow:24,r0l
	beq	9f:16
	push.l	er1
	mov.l	@MSNOW:24,er0
	mov.l	@wtime:24,er1
	sub.l	er1,er0
	cmp.l	#WHLMS,er0
	bcs	1f:16
	sub.b	r0l,r0l
	mov.b	r0l,@wshow:24
	bra	2f:16
1:	mov.l	@MSNOW:24,er0
	mov.l	@wpgt:24,er1
	sub.l	er1,er0
	cmp.l	#WPGMS,er0
	bcs	8f:16
	mov.l	@MSNOW:24,er0
	mov.l	er0,@wpgt:24
	mov.b	@wpages:24,r0h
	cmp.b	#2,r0h
	bcs	8f:16
	mov.b	@wpg:24,r0l
	inc.b	r0l
	cmp.b	r0h,r0l
	bcs	3f:16
	sub.b	r0l,r0l
3:	mov.b	r0l,@wpg:24
2:	jsr	@ask_lcd:24
8:	pop.l	er1
9:	pop.l	er0
	rts
; a button: the display goes back to the OS
wheel_off:
	push.l	er0
	mov.b	@wshow:24,r0l
	beq	9f:16
	sub.b	r0l,r0l
	mov.b	r0l,@wshow:24
	jsr	@ask_lcd:24
9:	pop.l	er0
	rts

wheel_draw:
	mov.l	#LCDBUF,er6
	mov.b	#44,r0l
	mov.b	#' ',r0h
1:	mov.b	r0h,@er6
	adds	#1,er6
	dec.b	r0l
	bne	1b:16
	jsr	@cursnd:24
	mov.l	er4,er5
	sub.b	r3h,r3h			; connections found
	mov.l	#h_wheel,er0
	mov.l	er0,@mhead:24
	mov.l	#m_wheel,er2
	jsr	@mscan:24
	mov.b	r3h,r3h
	bne	2f:16
	mov.l	#(m_none-2),er2
	mov.w	#0xFF80,r1
	jsr	@mentry:24
2:	mov.l	#h_touch,er0
	mov.l	er0,@mhead:24
	mov.l	#m_touch,er2
	jsr	@mscan:24
	inc.b	r3h
	shlr.b	r3h
	mov.b	r3h,@wpages:24
	rts

; er2 = table, er5 = sound, r3h = entries so far
mscan:	mov.b	@er2,r4l
	bne	1f:16
	rts
1:	extu.w	r4
	extu.l	er4
	add.l	er5,er4
	mov.b	@(1,er2),r0l		; three oscillators: distance from one to the next
	bne	2f:16
	mov.b	@er4,r1l
	mov.b	#0xFF,r1h
	jsr	@mentry:24
	bra	8f:16
2:	extu.w	r0
	extu.l	er0
	push.l	er4
	mov.b	@er4,r1l
	add.l	er0,er4
	mov.b	@er4,r1h
	cmp.b	r1h,r1l
	bne	3f:16
	add.l	er0,er4
	mov.b	@er4,r1h
	cmp.b	r1h,r1l
	bne	3f:16
	pop.l	er4
	sub.b	r1h,r1h			; the same on all three: said once
	jsr	@mentry:24
	bra	8f:16
3:	pop.l	er4
	mov.b	#'1',r1h
4:	mov.b	@er4,r1l
	push.l	er0
	push.l	er1
	jsr	@mentry:24
	pop.l	er1
	pop.l	er0
	add.l	er0,er4
	inc.b	r1h
	cmp.b	#'4',r1h
	bne	4b:16
8:	add.l	#14,er2
	bra	mscan:16

; one connection: er2+2 its name, r1l its amount (0x40 = none, 0x80 = no number), r1h 0xFF, 0 = all oscillators, or '1' to '3'
mentry:	cmp.b	#0x40,r1l
	bne	1f:16
	rts
1:	mov.b	r3h,r0h
	inc.b	r3h
	mov.l	#LCDBUF,er6
	shlr.b	r0h
	bcc	2f:16
	mov.l	#(LCDBUF+22),er6
2:	mov.b	@wpg:24,r0l
	cmp.b	r0l,r0h
	beq	3f:16
	rts
3:	push.l	er5
	push.l	er6
	mov.l	@mhead:24,er5
	jsr	@mcopy:24
	cmp.b	#0xFF,r1h
	beq	5f:16
	mov.l	#t_osc,er5
	mov.b	r1h,r1h
	beq	4f:16
	mov.b	r1h,@t_on+1:24
	mov.l	#t_on,er5
4:	jsr	@mcopy:24
5:	mov.l	er2,er5
	adds	#2,er5
	jsr	@mcopy:24
	pop.l	er6
	pop.l	er5
	mov.b	r1l,r1l
	bmi	9f:16
	add.l	#17,er6
; r1l = 0 to 127 around 64 -> three characters at er6
signed3:
	mov.b	#'+',r0l
	add.b	#-64,r1l
	bpl	1f:16
	mov.b	#'-',r0l
	neg.b	r1l
1:	mov.b	r0l,@er6
	adds	#1,er6
	extu.w	r1
	mov.b	#10,r0l
	divxu.b	r0l,r1
	add.b	#'0',r1l
	add.b	#'0',r1h
	mov.b	r1l,@er6
	adds	#1,er6
	mov.b	r1h,@er6
	adds	#1,er6
9:	rts
mcopy:	mov.b	@er5+,r0l
	beq	9f:16
	mov.b	r0l,@er6
	adds	#1,er6
	bra	mcopy:16
9:	rts

; r6l = knob, before the OS handles its move: the sound as it was
knob_seen:
	cmp.b	#26,r6l			; pots 26, 27, 30: bend, wheel, pressure of the keys
	beq	9f:16
	cmp.b	#27,r6l
	beq	9f:16
	cmp.b	#30,r6l
	beq	9f:16
	jsr	@wheel_off:24
	mov.l	@MSNOW:24,er2
	mov.l	@ktime:24,er1
	mov.l	er2,@ktime:24
	sub.l	er1,er2
	mov.b	@klast:24,r0l
	mov.b	r6l,@klast:24
	cmp.b	r0l,r6l
	bne	1f:16
	cmp.l	#KNMS,er2
	bcs	9f:16
1:	mov.w	#0xFFFF,r0
	mov.w	r0,@koff:24
	jsr	@cursnd:24
	mov.l	er4,@ksnd:24
	mov.l	#ksnap,er5
	mov.b	#(SNDLEN/8+1),r1l
2:	mov.l	@er4+,er0
	mov.l	@er4+,er2
	mov.l	er0,@er5
	mov.l	er2,@(4,er5)
	adds	#4,er5
	adds	#4,er5
	dec.b	r1l
	bne	2b
9:	rts

; before the OS's text goes to the display
knob_line:
	mov.b	@klast:24,r0l
	cmp.b	#0xFF,r0l
	beq	9f:16
	mov.l	@MSNOW:24,er0
	mov.l	@ktime:24,er1
	sub.l	er1,er0
	cmp.l	#300,er0
	bcs	1f:16
9:	rts
1:	mov.l	#OSL2,er4		; free, or holding what we put there?
	mov.l	#kline,er5
	mov.b	#5,r1h
	mov.b	#3,r1l
2:	mov.l	@er4+,er0
	mov.l	@er5+,er2
	cmp.l	er2,er0
	beq	3f:16
	bclr	#0,r1l
3:	cmp.l	#0x20202020,er0
	beq	4f:16
	bclr	#1,r1l
4:	dec.b	r1h
	bne	2b:16
	mov.b	r1l,r1l
	beq	9b:16
	mov.l	#kline,er5
	mov.l	#0x20202020,er0
	mov.b	#5,r1h
5:	mov.l	er0,@er5
	adds	#4,er5
	dec.b	r1h
	bne	5b:16
	jsr	@cursnd:24
	mov.l	er4,er5
	mov.l	#kline,er6
	sub.b	r3l,r3l			; columns used
	mov.l	@OSL1:24,er0
	cmp.l	#0x46696C74,er0		; "Filt"er
	bne	7f:16
	mov.b	@OSL1+7:24,r0l
	sub.l	er4,er4
	cmp.b	#'c',r0l		; cutoff
	beq	6f:16
	mov.w	#10,r4
	cmp.b	#'r',r0l		; resonance
	bne	7f:16
6:	add.l	er5,er4
	jsr	@ksrc:24
7:	cmp.b	#13,r3l
	bcc	8f:16
	jsr	@kwas:24
8:	mov.l	#kline,er5
	mov.l	#OSL2,er6
	mov.b	#5,r1h
1:	mov.l	@er5+,er0
	mov.l	er0,@er6
	adds	#4,er6
	dec.b	r1h
	bne	1b:16
	rts

; what else moves this value: er4 = sound (+10 for the resonance), er6 = text
ksrc:	mov.l	#k_src,er2
1:	mov.b	@er2,r0l
	beq	9f:16
	extu.w	r0
	extu.l	er0
	add.l	er4,er0
	mov.b	@er0,r1l
	cmp.b	#0x40,r1l
	beq	3f:16
	cmp.b	#18,r3l
	bcs	2f:16
	mov.w	#0x2E2E,r0		; more than fits
	mov.w	r0,@er6
	rts
2:	mov.b	@(1,er2),r0l
	mov.b	r0l,@er6
	adds	#1,er6
	mov.b	@(2,er2),r0l
	mov.b	r0l,@er6
	adds	#1,er6
	jsr	@signed3:24
	adds	#1,er6
	add.b	#6,r3l
3:	adds	#4,er2
	bra	1b:16
9:	rts

; the value before the move, written like the one on the first line
kwas:	mov.l	#(OSL1+17),er4
	mov.b	@(2,er4),r0l
	add.b	#-'0',r0l
	cmp.b	#10,r0l
	bcc	9f:16
	mov.b	@(1,er4),r0h
	add.b	#-'0',r0h
	cmp.b	#10,r0h
	bcc	9f:16
	mov.b	#10,r1l
	mulxu.b	r0h,r1
	add.b	r0l,r1l			; tens and units
	mov.b	@er4,r2l
	cmp.b	#'+',r2l
	bne	1f:16
	add.b	#64,r1l
	bra	3f:16
1:	cmp.b	#'-',r2l
	bne	2f:16
	mov.b	#64,r0l
	sub.b	r1l,r0l
	mov.b	r0l,r1l
	bra	3f:16
2:	cmp.b	#'0',r2l
	bcs	9f:16
	cmp.b	#'1',r2l
	bhi	9f:16
	bcs	3f:16
	add.b	#100,r1l
3:	mov.l	@ksnd:24,er0
	cmp.l	er0,er5
	bne	9f:16
	mov.w	@koff:24,r3
	cmp.w	#0xFFFF,r3
	bne	6f:16
	sub.w	r3,r3			; which number of the sound took this value?
	mov.l	#ksnap,er4
4:	mov.w	@er5+,r0
	mov.w	@er4+,e0
	cmp.w	e0,r0
	bne	5f
41:	adds	#2,er3
	cmp.w	#SNDLEN,r3
	bcs	4b
9:	rts
5:	mov.w	e0,r2			; r2l is put back below
	cmp.b	r2h,r0h
	beq	51f
	cmp.b	r1l,r0h
	beq	52f
51:	cmp.b	r2l,r0l
	beq	41b
	cmp.b	r1l,r0l
	bne	41b
	inc.w	#1,r3
52:	mov.w	r3,@koff:24
	mov.b	@OSL1+17:24,r2l
6:	extu.l	er3
	add.l	#ksnap,er3
	mov.b	@er3,r1l
	mov.l	#(kline+13),er6
	mov.l	#t_was,er5
	jsr	@mcopy:24
	cmp.b	#'2',r2l
	bcs	7f:16
	rts
7:	cmp.b	#'0',r2l
	bcc	8f:16
	jmp	@signed3:24
8:	extu.w	r1
	mov.b	#100,r0l
	divxu.b	r0l,r1
	add.b	#'0',r1l
	mov.b	r1l,@er6
	adds	#1,er6
	mov.b	r1h,r1l
	extu.w	r1
	mov.b	#10,r0l
	divxu.b	r0l,r1
	add.b	#'0',r1l
	add.b	#'0',r1h
	mov.b	r1l,@er6
	mov.b	r1h,@(1,er6)
	rts

h_wheel: .asciz	"Wheel>"
h_touch: .asciz	"Touch>"
t_osc:	.asciz	"Osc "
t_on:	.asciz	"O1 "
t_was:	.asciz	"was "
m_none:	.asciz	" nothing"
	.macro MD off,step,name
9999:	.byte	\off,\step
	.ascii	"\name"
	.org	9999b+14,0
	.endm
; byte of the sound, distance to the next oscillator's, name
m_wheel:
	MD	33,34,"vibrato"
	MD	28,34,"pitch"
	MD	212,0,"Filter freq"
	MD	222,0,"Filter reso"
	MD	218,0,"Freq (LFO2)"
	MD	228,0,"Reso (LFO2)"
	MD	199,0,"Volume"
	MD	125,6,"level"
	MD	42,34,"width"
	MD	48,34,"sync"
	MD	36,34,"harden"
	MD	165,0,"LFO1 speed"
	MD	175,0,"LFO2 speed"
	MD	143,0,"Ring 1*3"
	MD	149,0,"Ring 2*3"
	MD	155,0,"Noise level"
	MD	202,0,"Noise soft"
	.byte	0
m_touch:
	MD	34,34,"vibrato"
	MD	213,0,"Filter freq"
	MD	223,0,"Filter reso"
	MD	219,0,"Freq (LFO2)"
	MD	229,0,"Reso (LFO2)"
	MD	200,0,"Volume"
	MD	166,0,"LFO1 speed"
	MD	176,0,"LFO2 speed"
	.byte	0
; what moves the cutoff; the resonance is ten bytes further
k_src:	.byte	214,'E','2',0, 215,'E','3',0, 216,'L','1',0, 217,'L','2',0, 212,'W','h',0, 213,'T','o',0, 0
	.balign	4
wtime:	.long	0
wpgt:	.long	0
mhead:	.long	0
ktime:	.long	0
ksnd:	.long	0
koff:	.word	0xFFFF
wshow:	.byte	0
wlast:	.byte	0
wpg:	.byte	0
wpages:	.byte	0
klast:	.byte	0xFF
	.balign	2
