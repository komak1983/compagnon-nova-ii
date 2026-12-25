; ------------------------------------------------------------- shapes on the display
; The display is a grid of dots. The mixing chip draws the text from a table of characters, 8 rows of 6 dots, kept in its memory at
; X:$100, two words each. We lend it 20 characters of our own (codes 1 to 20): the whole second line, 120 dots by 8.
; The OS's own signs with those codes are put back as soon as the picture leaves the display.
	.equ OS_CHIP,    0x004666	; r0l = chip -> er5
	.equ OS_DSPADR,  0x0048E8	; r4 = address
	.equ OS_FONTSND, 0x002474	; er4 = rows of dots, e3 = words of four rows
	.equ OS_FONT,    0x03663C	; the OS's characters, 8 bytes each

; is there a shape for the text of the first line? -> Z clear, r1l = which: 1 to 3 envelopes, 5 and 6 LFOs, 8 the filter
pic_kind:
	mov.l	@OSL1:24,er0
	mov.b	@OSL1+4:24,r1l
	add.b	#-'0',r1l
	beq	9f:16
	cmp.b	#4,r1l
	bcc	2f:16
	cmp.l	#0x456E7620,er0		; "Env "
	beq	8f:16
	cmp.l	#0x4C464F20,er0		; "LFO "
	bne	2f:16
	cmp.b	#3,r1l
	bcc	9f:16
	add.b	#4,r1l
	rts
2:	cmp.l	#0x57696474,er0		; "Widt"h level: the square's
	beq	21f:16
	cmp.l	#0x53796E63,er0		; "Sync" level
	bne	22f:16
	bsr	pic_wave:16
	bcc	9f:16
	cmp.b	#2,r1l			; not for the audio inputs
	bcc	9f:16
	mov.b	#10,r1l
	bra	8f:16
21:	bsr	pic_wave:16
	bcc	9f:16
	mov.b	r1l,r1l
	bne	9f:16
	mov.b	#9,r1l
	bra	8f:16
22:	cmp.l	#0x46696C74,er0		; "Filt"er cutoff, resonance
	bne	9f:16
	mov.b	@OSL1+7:24,r0l
	cmp.b	#'c',r0l
	beq	3f:16
	cmp.b	#'r',r0l
	bne	9f:16
	mov.b	@OSL1+9:24,r0l		; "resonance", not "res mod"
	cmp.b	#'s',r0l
	bne	9f:16
	mov.b	@OSL1+10:24,r0l
	cmp.b	#'o',r0l
	bne	9f:16
3:	mov.b	@(207,er5),r0l		; types 3 to 9; the double filters have no picture
	cmp.b	#3,r0l
	bcs	9f:16
	cmp.b	#9,r0l
	bhi	9f:16
	bcs	4f:16
	mov.b	@ftype:24,r0l		; the Notch may be one of ours
	bne	9f:16
4:	mov.b	#8,r1l
8:	mov.b	r1l,r1l
	rts
9:	sub.b	r1l,r1l
	rts

; carry set if an oscillator is selected: r1l = its wave (0 square, 1 saw, 2 and 3 the inputs, 4 double saw), er4 = its first byte
pic_wave:
	mov.b	@(18,er5),r0l
	cmp.b	#3,r0l
	bcc	9f
	mov.b	#34,r0h
	mulxu.b	r0h,r0
	extu.l	er0
	add.l	er5,er0
	mov.l	er0,er4
	mov.b	@(22,er4),r1l
1:	cmp.b	#10,r1l			; written 10 to 14 and 20 to 24 for oscillators 2 and 3
	bcs	2f
	add.b	#-10,r1l
	bra	1b
2:	orc	#1,ccr
9:	rts

; draws shape r1l of the sound er5 and sends it to the chip
pic_draw:
	mov.l	er5,@psnd:24
	mov.b	#0xFF,r0l
	mov.b	r0l,@lvx:24
	mov.l	#canvas,er6
	sub.l	er0,er0
	mov.b	#40,r2l
1:	mov.l	er0,@er6
	adds	#4,er6
	dec.b	r2l
	bne	1b
	mov.l	#canvas,er5		; er5 = character, r4l = its column, r4h = x, r3h = height, r3l = height of the last column drawn
	mov.w	#0x0020,r4
	sub.w	r3,r3
	cmp.b	#4,r1l
	bcs	2f
	cmp.b	#8,r1l
	beq	3f
	bhi	5f
	jsr	@pic_lfo:24
	bra	4f
2:	jsr	@pic_env:24
	bra	4f
5:	jsr	@pic_osc:24
	bra	4f
3:	jsr	@pic_flt:24
4:	mov.b	#1,r0l
	mov.b	r0l,@fdirty:24
	mov.l	#canvas,er4
	mov.b	#40,r0l			; characters 1 to 20
pic_send:
	mov.b	r0l,@picn:24
	push.l	er4
	sub.b	r0l,r0l
	jsr	@OS_CHIP:24
	mov.w	#0x0102,r4
	jsr	@OS_DSPADR:24
	pop.l	er4
	mov.b	@picn:24,r0l		; words: two a character
	extu.w	r0
	mov.w	r0,e3
	mov.b	@picmax:24,r0h		; what will have to be put back
	cmp.b	r0h,r0l
	bls	1f
	mov.b	r0l,@picmax:24
1:	jmp	@OS_FONTSND:24
; a gauge of 72 dots in the first 12 characters of the second line: the value as a bar (from the middle when it has a sign),
; and a notch where it was before the move
gauge:	mov.b	@knew:24,r1l
	bsr	gx:16
	mov.b	r1l,r2h			; r2l to r2h: the bar
	sub.b	r2l,r2l
	mov.b	@kfmt:24,r0l
	cmp.b	#'0',r0l
	bcc	1f
	mov.b	#36,r2l
	cmp.b	r2l,r2h
	bcc	1f
	mov.b	r2h,r2l
	mov.b	#36,r2h
1:	mov.b	@kold:24,r1l
	bsr	gx:16
	mov.b	r1l,r3l			; the notch
	mov.l	#canvas,er4
	sub.b	r3h,r3h			; x
2:	mov.b	r2l,r1l			; r1l = the bar's dots in this character, r1h = the notch's
	bsr	gmask:16
	mov.b	r0l,r1h
	mov.b	r2h,r1l
	inc.b	r1l
	bsr	gmask:16
	not.b	r0l
	and.b	r1h,r0l
	push.w	r0
	mov.b	r3l,r1l
	bsr	gmask:16
	mov.b	r0l,r1h
	mov.b	r3l,r1l
	inc.b	r1l
	bsr	gmask:16
	not.b	r0l
	and.b	r0l,r1h
	pop.w	r0
	mov.b	r0l,r1l
	add.b	#6,r3h
	mov.b	r1h,@er4
	mov.b	r1h,@(1,er4)
	mov.b	r1h,@(6,er4)
	or.b	r1h,r1l
	mov.b	r1l,@(2,er4)
	mov.b	r1l,@(3,er4)
	mov.b	r1l,@(4,er4)
	mov.b	r1l,@(5,er4)
	mov.b	#0x3F,r0l
	mov.b	r0l,@(7,er4)
	add.l	#8,er4
	cmp.b	#72,r3h
	bcs	2b
	mov.l	#kline,er6
	mov.b	#1,r0h
6:	mov.b	r0h,@er6
	adds	#1,er6
	inc.b	r0h
	cmp.b	#13,r0h
	bne	6b
	mov.b	#1,r0l
	mov.b	r0l,@fdirty:24
	mov.l	#canvas,er4
	mov.b	#24,r0l
	jmp	@pic_send:24
; dots of the character at x = r3h that are at r1l or after -> r0l
gmask:	mov.b	#0x3F,r0l
	sub.b	r3h,r1l
	bls	9f			; all of them
	cmp.b	#6,r1l
	bcs	1f
	sub.b	r0l,r0l			; none
	rts
1:	shlr.b	r0l
	dec.b	r1l
	bne	1b
9:	rts
; r1l = 0 to 127 -> 0 to 71
gx:	mov.b	#9,r0l
	mulxu.b	r0l,r1
	shlr.w	r1
	shlr.w	r1
	shlr.w	r1
	shlr.w	r1
	rts

; the start-up picture, over the two lines: instead of the wheel's text
logo:	mov.l	#logo_txt,er5
	mov.l	#LCDBUF,er6
	mov.b	#20,r0l
1:	mov.b	@(20,er5),r0h
	mov.b	r0h,@(22,er6)
	mov.b	@er5+,r0h
	mov.b	r0h,@er6
	adds	#1,er6
	dec.b	r0l
	bne	1b
	mov.b	#1,r0l
	mov.b	r0l,@wpages:24
	mov.b	r0l,@fdirty:24
	mov.l	#logo_chr,er4
	mov.b	#62,r0l
	jmp	@pic_send:24
; the OS's signs come back when the picture is no longer there
pic_off:
	mov.b	@fdirty:24,r0l
	beq	9f
	mov.l	@OSL2:24,er0
	cmp.l	#0x01020304,er0
	beq	9f
	cmp.l	#OUTSIG,er0		; the output meter (out.s)
	beq	9f
	sub.b	r0l,r0l
	mov.b	r0l,@fdirty:24
	mov.l	#(OS_FONT+8),er4
	mov.b	@picmax:24,r0l
	jsr	@pic_send:24
	sub.b	r0l,r0l
	mov.b	r0l,@picmax:24
	rts
9:	rts

; from where the pen is to x = r1l, height r1h
pto:	mov.b	r1l,r0l
	sub.b	r4h,r0l
	beq	8f
	bcs	8f
	push.l	er1
	extu.w	r0
	mov.b	r3h,r2h			; height, with a fraction in r2l
	mov.b	#0x80,r2l
	sub.b	r3h,r1h
	sub.b	r1l,r1l
	exts.l	er1
	divxs.w	r0,er1
1:	add.w	r1,r2
	mov.b	r2h,r0h
	bsr	pcol:16
	dec.b	r0l
	bne	1b
	pop.l	er1
8:	mov.b	r1h,r3h
	rts
; one column, joined to the one before; r0h = height
pcol:	cmp.b	#120,r4h
	bcc	8f
	push.w	r0
	push.l	er1
	mov.b	r3l,r1l
	mov.b	r0h,r3l
	cmp.b	r1l,r0h
	bhi	1f
	beq	2f
	mov.b	r0h,r1h			; down: from the last one - 1 to this one
	mov.b	r1l,r0h
	dec.b	r0h
	mov.b	r1h,r1l
	bra	3f
1:	inc.b	r1l			; up
	bra	3f
2:	mov.b	r0h,r1l
3:	mov.b	r0h,r0l			; r0h the highest, r1l the lowest
	sub.b	r1l,r0l
	inc.b	r0l
	mov.b	#7,r1l
	sub.b	r0h,r1l
	extu.w	r1
	extu.l	er1
	add.l	er5,er1
4:	mov.b	@er1,r0h
	or.b	r4l,r0h
	mov.b	r0h,@er1
	adds	#1,er1
	dec.b	r0l
	bne	4b
	pop.l	er1
	pop.w	r0
	shlr.b	r4l
	bne	8f
	mov.b	#0x20,r4l
	add.l	#8,er5
8:	inc.b	r4h
	rts

; envelope r1l: delay, attack, decay, sustain, release
pic_env:
	mov.l	@psnd:24,er6
	dec.b	r1l
	beq	1f
	dec.b	r1l
	bne	2f
	mov.b	@(193,er6),r1l		; 2
	add.l	#188,er6
	bra	3f
1:	sub.b	r1l,r1l			; 1: no delay
	add.l	#194,er6
	bra	3f
2:	mov.b	@(187,er6),r1l		; 3
	add.l	#182,er6
3:	mov.b	#20,r1h
	mulxu.b	r1h,r1
	shlr.w	r1
	shlr.w	r1
	shlr.w	r1
	shlr.w	r1
	shlr.w	r1
	shlr.w	r1
	shlr.w	r1
	add.b	#2,r1l
	sub.b	r1h,r1h
	bsr	pto:16
	mov.b	r4h,@ex0:24
	mov.b	@er6,r1l
	bsr	quart:16
	add.b	r4h,r1l
	mov.b	#7,r1h
	bsr	pto:16
	mov.b	r4h,@ex1:24
	mov.b	@(2,er6),r1l		; height of the sustain
	mov.b	r1l,r0l
	shll.b	r0l
	mov.b	r0l,@esus:24
	bsr	h7:16
	mov.b	r1l,r1h
	mov.b	@(1,er6),r0l
	mov.b	r0l,r1l
	bsr	quart:16
	add.b	r4h,r1l
	bsr	pto:16
	mov.b	r4h,@ex2:24
	mov.b	@(3,er6),r1l
	bsr	quart:16
	mov.b	r1l,r0l
	mov.b	#118,r1l
	sub.b	r0l,r1l
	push.w	r0
	bsr	pto:16
	pop.w	r0
	mov.b	r4h,@ex3:24
	mov.b	r4h,r1l
	add.b	r0l,r1l
	sub.b	r1h,r1h
	bsr	pto:16
	mov.b	r4h,@ex4:24
	mov.b	#120,r1l
	bra	pto:16
; r1l = 0 to 127 -> 1 to 32 dots; keeps r1h
quart:	shlr.b	r1l
	shlr.b	r1l
	inc.b	r1l
	rts
; r1l = 0 to 127 -> 0 to 7
h7:	mov.b	#7,r0l
	mulxu.b	r0l,r1
	add.w	#64,r1
	shll.w	r1
	mov.b	r1h,r1l
	rts

; LFO r1l = 5 or 6: its wave, the faster the closer
pic_lfo:
	mov.l	@psnd:24,er6
	add.l	#160,er6
	cmp.b	#5,r1l
	beq	1f
	add.l	#10,er6
1:	mov.b	@(3,er6),r1l		; one turn: 100 dots to 7
	mov.b	#94,r1h
	mulxu.b	r1h,r1
	shll.w	r1
	mov.b	#100,r0l
	sub.b	r1h,r0l
	mov.b	r0l,@pper:24
	mov.b	@(1,er6),r0l
	and.b	#3,r0l
	mov.b	r0l,@pwave:24
	sub.b	r0h,r0h
	mov.b	r0h,@pseq:24
	sub.w	r1,r1
	cmp.b	#2,r0l
	bne	2f
	mov.w	#0x0707,r3		; the triangle starts high, the square low, the saw rises: measured in the chip
2:	mov.b	@pwave:24,r0l
	beq	3f
	cmp.b	#1,r0l
	beq	4f
	cmp.b	#2,r0l
	beq	5f
	mov.b	@pseq:24,r0l		; steps at random
	mov.b	r0l,r0h
	inc.b	r0h
	and.b	#7,r0h
	mov.b	r0h,@pseq:24
	extu.w	r0
	extu.l	er0
	add.l	#t_rnd,er0
	mov.b	@er0,r1h
	mov.b	r4h,r1l			; the jump
	bsr	pto:16
	bsr	half:16
	bsr	pto:16
	bra	7f
3:	sub.b	r1h,r1h
	mov.b	r4h,r1l
	bsr	pto:16
	bsr	half:16
	bsr	pto:16
	mov.b	#7,r1h
	bsr	pto:16
	bsr	half:16
	bsr	pto:16
	bra	7f
4:	sub.b	r1h,r1h			; saw
	mov.b	r4h,r1l
	bsr	pto:16
	mov.b	#7,r1h
	mov.b	@pper:24,r1l
	add.b	r4h,r1l
	bsr	pto:16
	bra	7f
5:	sub.b	r1h,r1h			; triangle
	bsr	half:16
	bsr	pto:16
	mov.b	#7,r1h
	bsr	half:16
	bsr	pto:16
7:	cmp.b	#120,r4h
	bcs	2b:16
	rts
half:	mov.b	@pper:24,r1l
	shlr.b	r1l
	add.b	r4h,r1l
	rts

; oscillator, three turns of 40 dots. r1l = 9: the square, as wide as Width says; 10: Sync, the wave starts again before its end
pic_osc:
	push.l	er5
	mov.l	@psnd:24,er5
	push.l	er4
	push.w	r1
	bsr	pic_wave:16
	mov.b	r1l,@pwave:24
	mov.b	@(41,er4),r1h
	mov.b	r1h,@pcx:24
	mov.b	@(47,er4),r1h
	mov.b	r1h,@ppk:24
	pop.w	r1
	pop.l	er4
	pop.l	er5
	cmp.b	#10,r1l
	beq	3f
	mov.b	@pcx:24,r1l		; high for 3 to 37 dots
	mov.b	#35,r1h
	mulxu.b	r1h,r1
	shll.w	r1
	add.b	#3,r1h
	mov.b	r1h,@pfall:24
	mov.w	#0x0707,r3
	sub.b	r0l,r0l
1:	mov.b	r0l,@pseq:24		; where this turn begins
	mov.b	r0l,r1l
	mov.b	#7,r1h
	bsr	pto:16
	mov.b	@pseq:24,r1l
	mov.b	@pfall:24,r0l
	add.b	r0l,r1l
	bsr	pto:16
	sub.b	r1h,r1h
	bsr	pto:16
	mov.b	@pseq:24,r1l
	add.b	#40,r1l
	bsr	pto:16
	mov.b	@pseq:24,r0l
	add.b	#40,r0l
	cmp.b	#120,r0l
	bcs	1b:16
	rts
3:	mov.b	@ppk:24,r1h		; its own turn: 40 dots down to 8
	mov.b	#33,r1l
	mulxu.b	r1h,r1
	shll.w	r1
	mov.b	#40,r0l
	sub.b	r1h,r0l
	mov.b	r0l,@pfall:24
	sub.b	r0l,r0l
	mov.b	r0l,@pseq:24
4:	mov.b	@pseq:24,r0l		; from r4h, to its own end or to the next start
	add.b	#40,r0l
	mov.b	@pfall:24,r1l
	add.b	r4h,r1l
	cmp.b	r0l,r1l
	bls	5f
	mov.b	r0l,r1l
5:	mov.b	r1l,@prise:24		; the end
	mov.b	@pwave:24,r2l
	bne	6f
	push.w	r1			; square: high, then low
	mov.b	r4h,r1l
	mov.b	#7,r1h
	bsr	pto:16
	mov.b	@pfall:24,r1l
	shlr.b	r1l
	add.b	r4h,r1l
	mov.b	@prise:24,r0l
	cmp.b	r0l,r1l
	bls	51f
	mov.b	r0l,r1l
51:	bsr	pto:16
	pop.w	r1
	cmp.b	r1l,r4h
	bcc	7f
	sub.b	r1h,r1h
	push.w	r1
	mov.b	r4h,r1l
	bsr	pto:16
	pop.w	r1
	bsr	pto:16
	bra	7f
6:	push.w	r1			; saw: up to where there is time to go
	sub.b	r4h,r1l
	mov.b	#7,r1h
	mulxu.b	r1h,r1
	mov.b	@pfall:24,r0l
	divxu.b	r0l,r1
	mov.b	r1l,r0l
	push.w	r0
	sub.b	r1h,r1h
	mov.b	r4h,r1l
	bsr	pto:16
	pop.w	r0
	pop.w	r1
	mov.b	r0l,r1h
	bsr	pto:16
7:	mov.b	@pseq:24,r0l
	add.b	#40,r0l
	cmp.b	r0l,r4h
	bcs	4b:16
	mov.b	r0l,@pseq:24
	cmp.b	#120,r0l
	bcs	4b:16
	rts

; filter: what goes through, low notes on the left
pic_flt:
	mov.l	@psnd:24,er6
	mov.b	@(211,er6),r1l
	mov.b	#100,r1h
	mulxu.b	r1h,r1
	shll.w	r1
	add.b	#10,r1h
	mov.b	r1h,@pcx:24
	mov.b	@(221,er6),r1l
	mov.b	#4,r0l
	mulxu.b	r0l,r1
	add.w	#64,r1
	shll.w	r1
	add.b	#3,r1h
	mov.b	r1h,@ppk:24
	mov.b	@(208,er6),r0l		; dots for one row down: 4, 3 or 2
	mov.b	#4,r0h
	sub.b	r0l,r0h
	mov.b	r1h,r1l
	mulxu.b	r0h,r1
	mov.b	r1l,@pfall:24		; from the peak to the bottom
	mov.b	@ppk:24,r1l
	add.b	#-3,r1l
	shll.b	r1l
	mov.b	r1l,@prise:24		; from the peak to the level part
	mov.b	@(207,er6),r2h
	cmp.b	#9,r2h
	beq	notch:16
	add.b	#-3,r2h
	cmp.b	#3,r2h
	bcs	1f
	add.b	#-3,r2h
1:	mov.b	r2h,@pwave:24		; 0 low, 1 band, 2 high
	bne	2f
	mov.w	#0x0303,r3
	mov.b	@pcx:24,r1l
	mov.b	@prise:24,r0l
	sub.b	r0l,r1l
	mov.b	#3,r1h
	bsr	pto:16
	bra	4f
2:	mov.b	@pcx:24,r1l
	mov.b	@pfall:24,r0l
	cmp.b	r0l,r1l
	bcc	3f
	sub.b	r1l,r0l			; the slope begins before the picture: at a height of (fall - cx) / dots
	mov.b	r0l,r1l
	extu.w	r1
	mov.b	r0h,r0h
	mov.b	@(208,er6),r0l
	mov.b	#4,r0h
	sub.b	r0l,r0h
	divxu.b	r0h,r1
	mov.b	r1l,r3h
	mov.b	r1l,r3l
	bra	4f
3:	sub.b	r0l,r1l
	sub.b	r1h,r1h
	bsr	pto:16
4:	mov.b	@pcx:24,r1l
	mov.b	@ppk:24,r1h
	bsr	pto:16
	mov.b	@pwave:24,r0l
	cmp.b	#2,r0l
	beq	5f
	mov.b	@pfall:24,r0l
	add.b	r0l,r1l
	sub.b	r1h,r1h
	bra	6f
5:	mov.b	@prise:24,r0l
	add.b	r0l,r1l
	mov.b	#3,r1h
6:	bsr	pto:16
	mov.b	#120,r1l
	bra	pto:16
notch:	mov.w	#0x0404,r3
	mov.b	@pcx:24,r1l
	add.b	#-7,r1l
	mov.b	#4,r1h
	bsr	pto:16
	add.b	#7,r1l
	sub.b	r1h,r1h
	bsr	pto:16
	add.b	#7,r1l
	mov.b	#4,r1h
	bsr	pto:16
	mov.b	#120,r1l
	bra	pto:16

t_rnd:	.byte	3,6,1,5,0,7,2,4
psnd:	.long	0
pper:	.byte	0
pwave:	.byte	0
pseq:	.byte	0
pcx:	.byte	0
ppk:	.byte	0
pfall:	.byte	0
prise:	.byte	0
fdirty:	.byte	0
picn:	.byte	0
picmax:	.byte	0
	.balign	4
	.include "logo.s"
	.balign	4
