; The arpeggiator's pattern, drawn beside its number: "Pattern 037" says nothing. The OS keeps them in RAM, 130 bytes each: the length (Chord) or
; how many keys it is for (Single), the length (Single), then two bytes a step: which of the held keys (Single) or how many semitones up (Chord), and the velocity: 0 = nothing,
; 80 = the note goes on, above 80 with an accent. The first eleven of Single have no steps, the OS works them out: they get a name (found by listening).
; Eight signs, three dots a step, sixteen steps at most. Lent and given back as the meters' (vu.s): vushow = 2.
	.equ PAT_ONE,    0x0423A2	; Single: 117 patterns, then User U 0-63, User V 0-63
	.equ PAT_CHORD,  0x04A052	; Chord: 128, then User U 64-127, User V 64-127

; the page is in LCDBUF: er3 is lost
arp_pic:
	mov.b	@menu:24,r0l
	cmp.b	#1,r0l
	bne	9f
	mov.b	@mpg:24,r0l
	cmp.b	#1,r0l
	bne	9f
	jsr	@g_mode:24
	cmp.b	#1,r0l
	beq	1f
9:	rts
1:	jsr	@bptr:24
	mov.b	@er4,r2h
	mov.b	@(1,er4),r2l
	and.b	#0x7F,r2l
	mov.b	r2l,r1l
	mov.l	#PAT_CHORD,er5
	mov.b	r2h,r0h
	cmp.b	#0x4D,r0h
	beq	3f
	cmp.b	#0x4C,r0h
	bne	2f
	add.b	#-11,r1l
	bcs	21f			; at least 11
	mov.l	#n_pat,er5		; a name
	mov.b	r2l,r0l
	mov.b	#9,r0h
	mulxu.b	r0h,r0
	extu.l	er0
	add.l	er0,er5
	mov.l	#(LCDBUF+30),er6
	jmp	@puts:24
2:	mov.b	#0x40,r0l		; User U and V: half of each kind
	mov.b	#0x75,r1h
	cmp.b	#0x4E,r0h
	beq	22f
	cmp.b	#0x4F,r0h
	bne	9b
	mov.b	#0x80,r0l
	mov.b	#0xB5,r1h
22:	cmp.b	#0x40,r2l
	bcs	23f
	add.b	r0l,r1l
	bra	3f
23:	add.b	r1h,r1l
21:	mov.l	#PAT_ONE,er5
3:	mov.b	#130,r1h
	mulxu.b	r1h,r1
	extu.l	er1
	add.l	er1,er5			; the pattern
	mov.l	#(LCDBUF+30),er6
	mov.b	#1,r0l
	mov.b	r0l,@vuline:24
4:	mov.b	r0l,@er6
	adds	#1,er6
	inc.b	r0l
	cmp.b	#9,r0l
	bne	4b
	mov.b	@vushow:24,r0l
	cmp.b	#2,r0l
	bne	5f
	mov.w	@arpkey:24,r0
	cmp.w	r0,r2
	beq	9b:16
5:	mov.w	r2,@arpkey:24
	mov.b	#2,r0l
	mov.b	r0l,@vushow:24
	mov.b	r0l,@fdirty:24
	mov.l	#arbuf,er6
	sub.l	er0,er0
	mov.b	#16,r2h
6:	mov.l	er0,@er6
	adds	#4,er6
	dec.b	r2h
	bne	6b
	; r2l kind (1 = Single), r3h steps left, r3l dot, r4l row, FF = nothing sounds
	mov.b	#1,r2l
	cmp.l	#PAT_CHORD,er5
	bcs	61f
	sub.b	r2l,r2l
61:	mov.b	@er5+,r3h
	mov.b	@er5+,r1h
	mov.b	r2l,r2l
	beq	63f
	mov.b	r1h,r3h
63:
	cmp.b	#17,r3h
	bcs	62f
	mov.b	#16,r3h
62:	sub.b	r3l,r3l
	mov.b	#0xFF,r4l
	mov.b	r3h,r3h
	beq	8f:16
7:	mov.b	@er5+,r1h
	mov.b	@er5+,r1l
	bne	71f
	mov.b	#0xFF,r4l		; nothing
	bra	79f
71:	cmp.b	#0x80,r1l
	bne	72f
	cmp.b	#0xFF,r4l
	beq	79f
	mov.b	r3l,r0l			; it goes on: joined to what was before
	dec.b	r0l
	bsr	arp_dot
	bra	78f
72:	mov.b	r2l,r2l
	beq	73f
	mov.b	r1h,r0l			; Single: the lowest key at the foot, two dots a key
	cmp.b	#4,r0l
	bls	74f
	mov.b	#4,r0l
74:	add.b	r0l,r0l
	mov.b	#8,r4l
	sub.b	r0l,r4l
	bra	78f
73:	shar.b	r1h			; Chord: a dot for four semitones, the key itself in the middle
	shar.b	r1h
	mov.b	#3,r4l
	sub.b	r1h,r4l
	bpl	75f
	sub.b	r4l,r4l
75:	cmp.b	#7,r4l
	bcs	78f
	mov.b	#6,r4l
78:	mov.b	r3l,r0l
	bsr	arp_dot
	mov.b	r3l,r0l
	inc.b	r0l
	bsr	arp_dot
79:	add.b	#3,r3l
	dec.b	r3h
	bne	7b:16
8:	mov.l	#arbuf,er4
	mov.b	#16,r0l
	jmp	@pic_send:24
; dots at x = r0l, rows r4l and r4l + 1. er0 and er1 are lost, r1 too
arp_dot:
	extu.w	r0
	mov.b	#6,r1l
	divxu.b	r1l,r0			; r0l sign, r0h dot in it
	mov.b	#0x20,r1h
1:	mov.b	r0h,r0h
	beq	2f
	shlr.b	r1h
	dec.b	r0h
	bra	1b
2:	shll.b	r0l
	shll.b	r0l
	shll.b	r0l
	add.b	r4l,r0l
	extu.w	r0
	extu.l	er0
	add.l	#arbuf,er0
	mov.b	@er0,r1l
	or.b	r1h,r1l
	mov.b	r1l,@er0
	mov.b	@(1,er0),r1l
	or.b	r1h,r1l
	mov.b	r1l,@(1,er0)
	rts
n_pat:	.asciz	"Up      "
	.asciz	"Down    "
	.asciz	"Up+down "
	.asciz	"Up+dn x2"
	.asciz	"Played  "
	.asciz	"Bass+   "
	.asciz	"Top+    "
	.asciz	"First+  "
	.asciz	"Random  "
	.asciz	"Random 2"
	.asciz	"Random 3"
	.balign 2
