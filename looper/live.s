; The drawing lives: while a note sounds, a bar walks along the envelope or the LFO on the display, where the newest note of
; this part really is. The sound chips are asked, 25 times a second, with the OS's own way of reading them (it watches Y:$7F,
; envelope 1, to know which voice it may take). For a voice: Y:$7F, $80, $81 = envelopes 1, 2, 3 (0 to 1, a sustain of s being s
; squared), Y:$86, $8B = where LFO 1 and 2 are in their turn (-1 to 1), X:$33 = 0xFFFFxx while its key is down.
; The mixing chip draws the display from its signs all the time: changing the two signs under the bar is enough.
	.equ OS_VSEL,    0x0046A0	; voice @OS_VNUM -> its chip and its place in it
	.equ OS_VREAD,   0x00480E	; r4 = address -> r4 (the 16 high bits), r0l
	.equ OS_VNUM,    0x039B6D
	.equ OS_VX,      0x27F8C2	; what the voice's place adds to an address in X, in Y
	.equ OS_VY,      0x27F8C4
	.equ VTAB,       0x039C3E	; 24 bytes a voice: 0 its sound, 12 level (0 = free), 14 counts down since the note
	.equ LIVEMS,     40

live_turn:
	mov.b	@fdirty:24,r0l
	beq	8f:16
	mov.b	@kpic:24,r0l		; 1 to 3 envelopes, 5 and 6 LFOs
	beq	8f:16
	cmp.b	#7,r0l
	bcc	8f:16
	mov.b	@page:24,r0l
	bne	8f:16
	mov.b	@menu:24,r0l
	bne	8f:16
	mov.b	@wshow:24,r0l
	bne	8f:16
	mov.l	@OSL2:24,er0
	cmp.l	#0x01020304,er0
	beq	1f:16
8:	mov.b	#0xFF,r0l
	mov.b	r0l,@lvx:24
	sub.b	r0l,r0l
	mov.b	r0l,@lvon:24
	rts
1:	mov.l	@MSNOW:24,er0
	mov.l	@lvt:24,er1
	mov.l	er0,er2
	sub.l	er1,er2
	cmp.l	#LIVEMS,er2
	bcc	2f:16
	rts
2:	mov.l	er0,@lvt:24
; the newest note of this sound
	mov.l	#VTAB,er2
	mov.l	@psnd:24,er1
	sub.w	r3,r3			; r3 = its count
	mov.b	@VOICES:24,r0h
	sub.b	r0l,r0l
3:	mov.l	@er2,er4
	cmp.l	er1,er4
	bne	4f
	mov.w	@(12,er2),r4
	beq	4f
	mov.w	@(14,er2),r4
	cmp.w	r3,r4
	bls	4f
	mov.w	r4,r3
	mov.b	r0l,@lvnew:24
4:	add.l	#24,er2
	inc.b	r0l
	cmp.b	r0h,r0l
	bcs	3b:16
	mov.w	r3,r3
	bne	5f:16
	sub.b	r0l,r0l			; silence
	mov.b	r0l,@lvon:24
	mov.b	#0xFF,r1l
	bra	live_put:16
5:	mov.b	@lvnew:24,r0l		; another voice, or the same one struck again: from the start
	mov.b	@lvv:24,r0h
	cmp.b	r0h,r0l
	bne	6f:16
	mov.w	@lvage:24,r1
	cmp.w	r1,r3
	bls	7f:16
6:	sub.b	r1l,r1l
	mov.b	r1l,@lvst:24
	mov.b	r1l,@lvrep:24
	sub.w	r1,r1
	mov.w	r1,@lvlev:24
	mov.b	r0l,@lvv:24
7:	mov.w	r3,@lvage:24
	mov.b	#1,r1l
	mov.b	r1l,@lvon:24
	mov.b	@OS_VNUM:24,r1l
	push.w	r1
	mov.b	r0l,@OS_VNUM:24
	jsr	@OS_VSEL:24
	mov.b	@kpic:24,r0l
	cmp.b	#5,r0l
	bcc	live_lfo:16
	extu.w	r0
	add.w	#0x807E,r0
	mov.w	r0,r4
	jsr	@OS_VREAD:24
	mov.w	r4,@lvnow:24
	mov.w	@OS_VX:24,r4
	mov.w	@OS_VY:24,r0
	sub.w	r0,r4
	add.w	#0x33,r4
	jsr	@OS_VREAD:24
	mov.b	r4h,r2l			; key
	pop.w	r1
	mov.b	r1l,@OS_VNUM:24
	mov.w	@lvnow:24,r3		; r3 = level, e3 = the one before
	bpl	1f
	sub.w	r3,r3
1:	mov.w	@lvlev:24,e3
	mov.w	r3,@lvlev:24
	mov.w	r3,r1			; r1h = root of the level, 0 to 255
	shll.w	r1
	bsr	root:16
	mov.b	r2l,r2l
	beq	live_rel:16
	sub.b	r0l,r0l
	mov.b	r0l,@lvrel:24
	mov.w	r3,r0
	mov.w	e3,r1
	sub.w	r1,r0			; what it did since the last look
	cmp.w	#8,r0
	bge	live_att:16
	cmp.w	#-8,r0
	ble	live_dec:16
	mov.w	r3,r3
	bne	2f:16
	mov.b	@lvst:24,r0l		; nothing yet: the delay
	bne	live_sus:16
	mov.b	@ex0:24,r1l
	shlr.b	r1l
	bra	live_put:16
2:	cmp.w	#0x7E00,r3		; the top
	bcs	live_sus:16
	mov.b	@ex1:24,r1l
	bra	live_put:16
live_att:
	mov.b	#1,r0l
	mov.b	r0l,@lvst:24
	mov.b	r2h,@lvtop:24
	mov.b	@ex0:24,r1h
	mov.b	@ex1:24,r1l
	sub.b	r1h,r1l
	extu.w	r1
	mulxu.w	r3,er1			; level 0 to 0x7FFF
	shll.l	er1
	mov.w	e1,r1
	mov.b	@ex0:24,r1h
	add.b	r1h,r1l
	bra	live_put:16
; from the top to the sustain: how far, by the root of the level
live_dec:
	mov.b	#2,r0l
	mov.b	r0l,@lvst:24
	mov.b	@lvtop:24,r0h		; from
	mov.b	@esus:24,r0l		; to
	bsr	far:16
	bcs	live_sus:16
	mov.b	@ex2:24,r1h
	mov.b	@ex1:24,r1l
	bra	live_mix:16
; held: it walks slowly along the flat part
live_sus:
	mov.b	@lvx:24,r1l
	mov.b	@ex2:24,r1h
	cmp.b	#0xFF,r1l
	beq	1f
	cmp.b	r1h,r1l
	bcs	1f
	mov.b	@lvst:24,r0l
	cmp.b	#3,r0l
	bne	1f
	inc.b	r1l
	mov.b	@ex3:24,r1h
	cmp.b	r1h,r1l
	bls	live_put:16
1:	mov.b	#3,r0l
	mov.b	r0l,@lvst:24
	mov.b	r1h,r1l
	bra	live_put:16
live_rel:
	mov.w	r3,r3
	bne	1f
	mov.b	#0xFF,r1l
	bra	live_put:16
1:	mov.b	@lvrel:24,r0h
	bne	2f
	mov.b	r2h,r0h			; the level it left from
	bne	3f
	inc.b	r0h
3:	mov.b	r0h,@lvrel:24
2:	sub.b	r0l,r0l
	bsr	far:16
	mov.b	@ex4:24,r1h
	mov.b	@ex3:24,r1l
; r1l + (r1h - r1l) * r0l / 256 -> r1l
live_mix:
	sub.b	r1l,r1h
	mov.b	r1l,r2l
	mov.b	r1h,r1l
	mulxu.b	r0l,r1
	mov.b	r1h,r1l
	add.b	r2l,r1l
	bra	live_put:16
; where r2h is on the way from r0h down to r0l -> r0l, 0 to 255; carry set = there, or past it
far:	mov.b	r0h,r1l
	sub.b	r0l,r0h			; the way
	bls	8f
	cmp.b	r2h,r1l
	bls	7f
	sub.b	r2h,r1l			; done
	cmp.b	r0h,r1l
	bcc	8f
	mov.b	r1l,r1h
	sub.b	r1l,r1l
	mov.b	r0h,r0l
	extu.w	r0
	extu.l	er1
	divxu.w	r0,er1
	mov.b	r1l,r0l
	andc	#0xFE,ccr
	rts
7:	sub.b	r0l,r0l
	andc	#0xFE,ccr
	rts
8:	mov.b	#0xFF,r0l
	orc	#1,ccr
	rts
; r2h = root of r1 (0 to 65535 -> 0 to 255)
root:	mov.w	r1,e1
	sub.b	r2h,r2h
	mov.b	#0x80,r0h
1:	mov.b	r2h,r0l
	or.b	r0h,r0l
	mov.b	r0l,r1l
	mulxu.b	r0l,r1
	cmp.w	r1,e1
	bcs	2f
	mov.b	r0l,r2h
2:	shlr.b	r0h
	bne	1b
	rts

live_lfo:
	mov.w	#0x8086,r4
	cmp.b	#5,r0l
	beq	1f
	mov.w	#0x808B,r4
1:	jsr	@OS_VREAD:24
	pop.w	r1
	mov.b	r1l,@OS_VNUM:24
	add.b	#0x80,r4h		; 0 to 65535 in a turn
	mov.b	@lvst:24,r0l		; another turn?
	mov.b	r4h,@lvst:24
	mov.b	@pper:24,r1l
	mov.b	@pwave:24,r1h
	cmp.b	#3,r1h
	bne	3f
	shlr.b	r1l			; at random: a step a turn
	cmp.b	r0l,r4h
	bcc	2f
	mov.b	@lvrep:24,r0l
	add.b	r1l,r0l
	mov.b	r0l,@lvrep:24
	add.b	r1l,r0l
	cmp.b	#121,r0l
	bcs	2f
	sub.b	r0l,r0l
	mov.b	r0l,@lvrep:24
2:	mulxu.b	r4h,r1
	mov.b	r1h,r1l
	mov.b	@lvrep:24,r0l
	add.b	r0l,r1l
	bra	live_put
3:	mulxu.b	r4h,r1
	mov.b	r1h,r1l
; the bar at r1l, 0xFF = none
live_put:
	cmp.b	#0xFF,r1l
	beq	1f
	cmp.b	#118,r1l
	bls	1f
	mov.b	#118,r1l
1:	mov.b	@lvx:24,r0l
	cmp.b	r1l,r0l
	bne	2f
	rts
2:	mov.b	r1l,@lvx:24
	push.w	r1
	bsr	flip:16			; the old one goes
	pop.w	r1
	mov.b	r1l,r0l
	bsr	flip:16
	rts
; two columns the other way round, from r0l, then their signs go to the chip
flip:	cmp.b	#0xFF,r0l
	beq	9f:16
	push.w	r0
	bsr	fcol:16
	pop.w	r0
	push.w	r0
	inc.b	r0l
	bsr	fcol:16
	pop.w	r0
	extu.w	r0
	mov.b	#6,r1l
	divxu.b	r1l,r0			; r0l = sign, r0h = dot in it
	mov.w	#2,e3			; words
	cmp.b	#5,r0h
	bne	1f
	mov.w	#4,e3
1:	mov.b	r0l,r1l
	push.w	r1
	sub.b	r0l,r0l
	jsr	@OS_CHIP:24
	pop.w	r1
	extu.w	r1
	mov.w	r1,r4
	add.w	r4,r4
	add.w	#0x0102,r4
	push.w	r1
	push.w	e3
	jsr	@OS_DSPADR:24
	pop.w	e3
	pop.w	r1
	extu.l	er1
	shll.l	er1
	shll.l	er1
	shll.l	er1
	add.l	#canvas,er1
	mov.l	er1,er4
	jmp	@OS_FONTSND:24
9:	rts
fcol:	extu.w	r0
	mov.b	#6,r1l
	divxu.b	r1l,r0
	mov.b	#0x20,r1h
1:	mov.b	r0h,r0h
	beq	2f
	shlr.b	r1h
	dec.b	r0h
	bra	1b
2:	extu.w	r0
	extu.l	er0
	shll.l	er0
	shll.l	er0
	shll.l	er0
	add.l	#canvas,er0
	mov.b	#8,r1l
3:	mov.b	@er0,r2l
	xor.b	r1h,r2l
	mov.b	r2l,@er0
	adds	#1,er0
	dec.b	r1l
	bne	3b
	rts

	.balign	4
lvt:	.long	0
lvage:	.word	0
lvlev:	.word	0
lvnow:	.word	0
lvx:	.byte	0xFF		; first column of the bar
lvv:	.byte	0xFF		; voice followed
lvnew:	.byte	0
lvst:	.byte	0		; envelope: 0 not begun, 1 attack, 2 decay, 3 sustain; LFO: where it was
lvrep:	.byte	0
lvtop:	.byte	0xFF
lvrel:	.byte	0
lvon:	.byte	0		; a note is followed: the drawing stays
ex0:	.byte	0		; the corners of the envelope drawn
ex1:	.byte	0
ex2:	.byte	0
ex3:	.byte	0
ex4:	.byte	0
esus:	.byte	0
	.balign	4
