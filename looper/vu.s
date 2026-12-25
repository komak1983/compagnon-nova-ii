; A meter for each of the six parts, in the blank after its letter in the line "1L 2A 3x 4- 5- 6-" (arpeggiator menu, looper page).
; Each part's effects keep a peak in Y:$C7 (the sound before the part's volume; the OS lights its overload LED with it), and the
; part's volume in X:$18D (7F0000 = full). One part is looked at every 7 ms, 24 times a second each. The peak falls too slowly by itself
; (six seconds): after each look a quarter of it is taken away. Six dB a dot, 48 dB in all. Signs 1 to 6, given back by pic_off.
	.equ OS_PSEL,    0x00470C	; part @OS_PNUM -> its effects chip and its place in it
	.equ OS_PNUM,    0x039B6E
	.equ VUMS,       7

vu_turn:
	mov.b	@vushow:24,r0l		; 2 = the signs are arpic.s's
	cmp.b	#1,r0l
	bne	9f:16
	mov.l	@MSNOW:24,er0
	mov.l	@vums:24,er1
	mov.l	er0,er2
	sub.l	er1,er2
	cmp.l	#VUMS,er2
	bcc	1f:16
9:	rts
1:	mov.l	er0,@vums:24
	mov.b	@vupart:24,r3l
	inc.b	r3l
	cmp.b	#6,r3l
	bcs	2f
	sub.b	r3l,r3l
2:	mov.b	r3l,@vupart:24
	mov.b	@OS_PNUM:24,r3h
	push.w	r3
	mov.b	r3l,@OS_PNUM:24
	jsr	@OS_PSEL:24
	mov.w	#0x80C7,r4
	jsr	@OS_VREAD:24
	mov.w	r4,@vupeak:24
	mov.w	@OS_VX:24,r4
	mov.w	@OS_VY:24,r0
	sub.w	r0,r4
	add.w	#0x18D,r4
	jsr	@OS_VREAD:24
	mov.w	r4,@vuvol:24
	mov.w	@vupeak:24,r0		; let it fall
	bgt	3f
	sub.w	r0,r0
	mov.w	r0,@vupeak:24
	bra	4f
3:	mov.w	r0,r1
	shlr.w	r1
	shlr.w	r1
	sub.w	r1,r0
	push.w	r0
	jsr	@OS_PSEL:24
	pop.w	r1
	mov.w	r1,e1
	sub.w	r1,r1
	mov.w	#0x80C7,r4
	jsr	@OS_DSPWORD:24
4:	pop.w	r3
	mov.b	r3h,@OS_PNUM:24
	mov.w	@vupeak:24,r0		; times the volume
	mov.w	@vuvol:24,r1
	bpl	5f
	sub.w	r1,r1
5:	mulxu.w	r1,er0
	mov.w	e0,r0			; 0 to 0x3FFF
	mov.b	#8,r2l			; dots: 8 from 0x2000, one less each time it halves
6:	cmp.w	#0x2000,r0
	bcc	7f
	shll.w	r0
	dec.b	r2l
	bne	6b
	inc.b	r2l			; always a foot
7:	extu.w	r3
	mov.b	r3l,r0l
	extu.w	r0
	extu.l	er0
	mov.l	#vuh,er1
	add.l	er0,er1
	mov.b	@er1,r0h
	cmp.b	r2l,r0h
	beq	9b:16
	mov.b	r2l,@er1
; sign r3l + 1, r2l dots high
vu_sign:
	mov.l	#vurows,er1
	mov.b	#8,r0h
1:	sub.b	r0l,r0l
	cmp.b	r0h,r2l
	bcs	2f
	mov.b	#0x1E,r0l
2:	mov.b	r0l,@er1
	adds	#1,er1
	dec.b	r0h
	bne	1b
	push.w	r3
	sub.b	r0l,r0l
	jsr	@OS_CHIP:24
	pop.w	r3
	extu.w	r3
	mov.w	r3,r4
	add.w	r4,r4
	add.w	#0x0102,r4
	jsr	@OS_DSPADR:24
	mov.l	#vurows,er4
	mov.w	#2,e3
	jmp	@OS_FONTSND:24

; the line is about to be drawn with the signs in it: they must look like meters. Keeps every register
vu_open:
	SAVEALL
	mov.b	@vushow:24,r0l
	cmp.b	#1,r0l
	beq	9f:16
	mov.b	#1,r0l
	mov.b	r0l,@vushow:24
	mov.b	r0l,@fdirty:24
	mov.b	@picmax:24,r0l
	cmp.b	#12,r0l
	bcc	1f
	mov.b	#12,r0l
	mov.b	r0l,@picmax:24
1:	mov.b	#5,r3l
2:	extu.w	r3
	mov.w	r3,r0
	extu.l	er0
	mov.l	#vuh,er1
	add.l	er0,er1
	mov.b	#1,r2l
	mov.b	r2l,@er1
	push.w	r3
	bsr	vu_sign:16
	pop.w	r3
	dec.b	r3l
	bpl	2b
9:	RESTALL
	rts

; the display shows something else: a drawing waiting behind gets its signs back (letters: pic_off does it)
vu_close:
	mov.b	@vushow:24,r0l
	bne	1f
	rts
1:	sub.b	r0l,r0l
	mov.b	r0l,@vushow:24
	mov.l	@OSL2:24,er0
	cmp.l	#0x01020304,er0
	bne	9f
	SAVEALL
	mov.l	#canvas,er4
	mov.b	#40,r0l
	jsr	@pic_send:24
	RESTALL
9:	rts
; its variables are with the others in looper.s: the simulator trips when a program writes within a few bytes of itself
