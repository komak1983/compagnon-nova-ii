; The level of the main outputs, on the sound's own page: two bars on the left of the second line, where the OS writes nothing.
; loop.asm keeps the peak of each side in the mixing chip (Y:$7F5, $7F6); each is read and set back to 0 every 40 ms.
; Six dB a sign, one dot is about 1 dB, 54 dB in all; between the bars, a mark every 6 dB. The tenth sign lights up for a second
; when the output is at its very limit: what goes beyond is cut, and heard. Signs 11 to 20, given back by pic_off.
	.equ OUTMS,      20
	.equ OUTSIG,     0x0B0C0D0E
	.equ OUTCLIP,    50		; looks: one second

; the OS has just written its text: is it the page of the sound ("Prog A000", "Perf A000" from the twelfth column)?
; Called before anything else is put on the second line. Keeps every register
out_line:
	SAVEALL
	mov.l	@OSL2:24,er0
	cmp.l	#OUTSIG,er0
	beq	1f
	cmp.l	#0x20202020,er0
	bne	9f:16
	mov.l	@OSL2+4:24,er0
	cmp.l	#0x20202020,er0
	bne	9f:16
	mov.w	@OSL2+8:24,r0
	cmp.w	#0x2020,r0
	bne	9f:16
1:	mov.b	@OSL2+10:24,r0l
	cmp.b	#0x20,r0l
	bne	2f
	mov.b	@OSL2+11:24,r0l
	cmp.b	#'P',r0l
	bne	2f
	mov.w	@OSL2+14:24,r0
	cmp.w	#0x6720,r0		; "g "
	beq	3f
	cmp.w	#0x6620,r0		; "f "
	beq	3f
2:	mov.l	@OSL2:24,er0		; another page: blanks again
	cmp.l	#OUTSIG,er0
	bne	9f
	mov.l	#0x20202020,er0
	mov.l	er0,@OSL2:24
	mov.l	er0,@OSL2+4:24
	mov.w	r0,@OSL2+8:24
9:	RESTALL
	rts
3:	mov.l	#OUTSIG,er0
	mov.l	er0,@OSL2:24
	mov.l	#0x0F101112,er0
	mov.l	er0,@OSL2+4:24
	mov.w	#0x1314,r0
	mov.w	r0,@OSL2+8:24
	mov.b	#1,r0l
	mov.b	r0l,@fdirty:24
	mov.b	#40,r0l
	mov.b	r0l,@picmax:24
	jsr	@out_draw:24		; the signs may be the OS's again, or a drawing's
	bra	9b

; once per turn of the main loop: one side every 20 ms, each in its turn, and only the signs that change, so that the clock is not held up
out_turn:
	mov.l	@OSL2:24,er0
	cmp.l	#OUTSIG,er0
	bne	9f:16
	mov.b	@page:24,r0l
	bne	9f:16
	mov.b	@menu:24,r0l
	bne	9f:16
	mov.b	@wshow:24,r0l
	bne	9f:16
	mov.l	@MSNOW:24,er0
	mov.l	@outt:24,er1
	mov.l	er0,er2
	sub.l	er1,er2
	cmp.l	#OUTMS,er2
	bcc	1f:16
9:	rts
1:	mov.l	er0,@outt:24
	mov.b	@outside:24,r3l
	xor.b	#1,r3l
	mov.b	r3l,@outside:24
	extu.w	r3
	mov.w	r3,@outp:24
	sub.b	r0l,r0l
	jsr	@OS_CHIP:24
	mov.w	@outp:24,r4
	add.w	#0x87F5,r4
	mov.w	@OS_VY:24,r0		; the OS's reader adds the place of a voice: taken away first
	sub.w	r0,r4
	jsr	@OS_VREAD:24
	mov.w	r4,@outp+2:24
	beq	2f			; nothing since last time: nothing to put back
	sub.l	er1,er1
	mov.w	@outp:24,r4
	add.w	#0x87F5,r4
	jsr	@OS_DSPWORD:24
2:	mov.b	@outclip:24,r2l
	mov.b	r2l,r2h
	beq	3f
	dec.b	r2l
3:	mov.w	@outp+2:24,r0
	mov.w	@outp:24,r1
	extu.l	er1
	add.l	#outd,er1
	bsr	out_dots:16		; r3l = its bar before, r3h = now
	mov.b	r2l,@outclip:24
	mov.b	r2l,r2l			; the lamp: only when it lights up or goes out
	beq	4f
	mov.b	r2h,r2h
	bne	5f
	bra	41f
4:	mov.b	r2h,r2h
	beq	5f
41:	push.w	r3
	mov.b	#9,r3l
	mov.b	#1,r3h
	bsr	out_signs:16
	pop.w	r3
5:	cmp.b	r3l,r3h
	beq	9b:16
	bcc	6f
	mov.b	r3l,r0l
	mov.b	r3h,r3l
	mov.b	r0l,r3h
6:	dec.b	r3h			; from dot r3l to dot r3h: the signs that hold them
	mov.b	#6,r1l
	mov.b	r3l,r0l
	sub.b	r0h,r0h
	divxu.b	r1l,r0
	mov.b	r0l,r3l
	mov.b	r3h,r0l
	sub.b	r0h,r0h
	divxu.b	r1l,r0
	mov.b	r0l,r3h
	sub.b	r3l,r3h
	inc.b	r3h
	bra	out_signs:16
; the ten signs
out_draw:
	sub.b	r3l,r3l
	mov.b	#10,r3h
; r3h signs from the r3l-th on, out of outd (dots, left and right) and outclip
out_signs:
	mov.w	r3,@outp:24
	mov.l	#OUTBUF,er4
	mov.b	#6,r0l
	mulxu.b	r3l,r0			; the dots before them
	mov.b	@outd:24,r2h
	mov.b	@outd+1:24,r2l
	mov.b	r0l,r1l
1:	cmp.b	#9,r3l
	beq	4f
	mov.b	r2h,r0l
	bsr	out_bits:16
	mov.b	r0l,@er4
	mov.b	r0l,@(1,er4)
	mov.b	r0l,@(2,er4)
	mov.b	#0x20,r0l
	mov.b	r0l,@(3,er4)
	mov.b	r2l,r0l
	bsr	out_bits:16
3:	mov.b	r0l,@(4,er4)
	mov.b	r0l,@(5,er4)
	mov.b	r0l,@(6,er4)
	sub.b	r0l,r0l
	mov.b	r0l,@(7,er4)
	add.b	#6,r1l
	inc.b	r3l
	adds	#4,er4
	adds	#4,er4
	dec.b	r3h
	bne	1b
	sub.b	r0l,r0l
	jsr	@OS_CHIP:24
	mov.w	@outp:24,r0
	mov.b	r0l,r4l			; two words a sign
	sub.b	r4h,r4h
	add.w	r4,r4
	add.w	#0x0116,r4
	jsr	@OS_DSPADR:24
	mov.l	#OUTBUF,er4
	mov.b	@outp:24,r0l
	extu.w	r0
	add.w	r0,r0
	mov.w	r0,e3
	jmp	@OS_FONTSND:24
4:	mov.b	@outclip:24,r0l		; the lamp
	beq	5f
	mov.b	#0x1F,r0l
5:	mov.b	r0l,@er4
	mov.b	r0l,@(1,er4)
	mov.b	r0l,@(2,er4)
	mov.b	r0l,r0h
	or.b	#0x20,r0h
	mov.b	r0h,@(3,er4)
	bra	3b

; r0l = a bar, r1l = the dots before this sign -> the six dots of a row
out_bits:
	sub.b	r1l,r0l
	bcc	1f
	sub.b	r0l,r0l
1:	cmp.b	#6,r0l
	bcs	2f
	mov.b	#6,r0l
2:	extu.w	r0
	extu.l	er0
	add.l	#outrow,er0
	mov.b	@er0,r0l
	rts

; r0 = a peak, er1 = its bar, which goes up at once and comes down two dots at a time -> r3l = the bar before, r3h = now.
; r2l = the lamp
out_dots:
	cmp.w	#0x7FF0,r0
	bcs	1f
	mov.b	#OUTCLIP,r2l
1:	mov.w	r0,r0
	bpl	12f
	mov.w	#0x7FFF,r0
12:	mov.b	#54,r3h
2:	cmp.w	#0x4000,r0
	bcc	3f
	shll.w	r0
	add.b	#-6,r3h
	bne	2b
	bra	5f
3:	add.w	#-0x4000,r0		; within its 6 dB: 1 to 6 dots
	mov.w	#6,e0
	mulxu.w	e0,er0
	shll.l	er0
	shll.l	er0
	mov.w	e0,r0
	add.b	#-5,r0l
	add.b	r0l,r3h
5:	mov.b	@er1,r3l
	mov.b	r3l,r0l
	add.b	#-2,r0l
	bcs	6f			; no borrow
	sub.b	r0l,r0l
6:	cmp.b	r0l,r3h
	bcc	7f
	mov.b	r0l,r3h
7:	mov.b	r3h,@er1
	rts

outrow:	.byte	0,0x20,0x30,0x38,0x3C,0x3E,0x3F
	.balign 2
