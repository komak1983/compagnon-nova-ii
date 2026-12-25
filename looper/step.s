; Steps. While the loop menu is open on a part set to LOOP, the keypad is its loop: 0 to 70 = steps 1 to 8, 0 to 7 (lower row) = steps 9
; to 16, 80 to 110 = bars 1 to 4. A step puts the last chord played, or the keys held; a lit step pressed again is emptied. Hold a step
; and press a later one: the note lasts until there. A bar further than the loop doubles it, what it holds with it.
; Same events as a recorded loop (8 bytes: place, raw place, note, velocity, length): both ways mix.
	.equ BTN_STEP,   40
	.equ BTN_BAR,    58
	.equ STEPSHOW,   1500

; once per turn of the main loop
step_turn:
	jsr	@step_want:24
	mov.b	@stepon:24,r0h
	cmp.b	r0h,r0l
	beq	3f:16
	mov.b	r0l,@stepon:24
	mov.b	r0l,r0l
	beq	2f:16
	mov.b	@eng:24,r1l		; the keypad's lights become ours (lights)
	bne	1f
	mov.b	#1,r1l
	mov.b	r1l,@eng:24
	mov.b	@LEDS+5:24,r1l
	mov.b	r1l,@save5:24
	mov.b	@LEDS+6:24,r1l
	mov.b	r1l,@save6:24
1:	mov.b	@LEDS+7:24,r1l
	mov.b	r1l,@save7:24
	mov.b	#0xFF,r1l
	mov.b	r1l,@sthold:24
	mov.b	r1l,@stkey:24
	sub.l	er1,er1
	mov.l	er1,@sttime:24
	bra	3f:16
2:	mov.b	@save7:24,r1h
	and.b	#0x7F,r1h
	mov.b	@LEDS+7:24,r1l
	and.b	#0x80,r1l
	or.b	r1l,r1h
	mov.b	#7,r1l
	jsr	@row:24
	jmp	@lights:24
3:	mov.b	r0l,r0l
	bne	4f
9:	rts
4:	mov.b	@stnew:24,r1l
	beq	41f
	jsr	@step_base:24
41:	mov.l	@MSNOW:24,er0
	mov.l	@stlast:24,er1
	mov.l	er0,er2
	sub.l	er1,er2
	cmp.l	#15,er2
	bcs	9b
	mov.l	er0,@stlast:24
	jsr	@cpart:24
	jsr	@step_len:24		; r1 = ticks
	mov.b	@stbar:24,r0l		; the bar shown is in the loop
	extu.w	r0
	mov.w	#96,r2
	mulxu.w	r2,er0
	cmp.w	r1,r0
	bcs	5f
	sub.b	r0l,r0l
	mov.b	r0l,@stbar:24
5:	mov.b	r3l,r6l
	jsr	@part_events:24		; has something changed? part, bar, notes, length
	mov.w	@er4,r2
	mov.b	@stbar:24,r0l
	shll.b	r0l
	shll.b	r0l
	shll.b	r0l
	or.b	r6l,r0l
	mov.b	@stkey:24,r0h
	cmp.b	r0h,r0l
	bne	6f
	mov.w	@stcnt:24,r4
	cmp.w	r4,r2
	bne	6f
	mov.w	@stlen:24,r4
	cmp.w	r4,r1
	beq	7f
6:	mov.b	r0l,@stkey:24
	mov.w	r2,@stcnt:24
	mov.w	r1,@stlen:24
	jsr	@step_mask:24
7:	mov.w	@stmask:24,r5		; r5l steps 1 to 8, r5h 9 to 16
	jsr	@cpart:24
	jsr	@step_len:24
	mov.w	@pos:24,r2
	extu.l	er2
	divxu.w	r1,er2
	mov.w	e2,r2
	extu.l	er2
	mov.w	#6,r1
	divxu.w	r1,er2			; r2 = step playing
	mov.b	r2l,r0l
	shlr.b	r0l
	shlr.b	r0l
	shlr.b	r0l
	shlr.b	r0l			; its bar
	mov.b	@LEDS+7:24,r1h
	and.b	#0x80,r1h
	mov.b	@stbar:24,r0h
	mov.b	r0h,r4l
	add.b	#(BTN_BAR-56),r4l
	bset	r4l,r1h
	cmp.b	r0h,r0l
	bne	8f
	mov.b	r2l,r4l			; the running light turns that step's over
	btst	#3,r4l
	bne	71f
	bnot	r4l,r5l
	bra	81f
71:	bnot	r4l,r5h
	bra	81f
8:	btst	#1,r2l			; elsewhere: that bar's button blinks
	bne	81f
	mov.b	r0l,r4l
	add.b	#(BTN_BAR-56),r4l
	bset	r4l,r1h
81:	mov.b	@LEDS+7:24,r1l
	cmp.b	r1l,r1h
	beq	82f
	mov.b	#7,r1l
	jsr	@row:24
82:	mov.b	r5l,r1h
	mov.b	@LEDS+5:24,r1l
	cmp.b	r1l,r1h
	beq	83f
	mov.b	#5,r1l
	jsr	@row:24
83:	mov.b	r5h,r1h
	mov.b	@LEDS+6:24,r1l
	cmp.b	r1l,r1h
	beq	84f
	mov.b	#6,r1l
	jsr	@row:24
84:	rts

; r0l = 1 when the keypad is a step grid
step_want:
	mov.b	@menu:24,r0l
	cmp.b	#1,r0l
	bne	1f
	mov.b	@MODE:24,r0l
	cmp.b	#2,r0l
	bne	1f
	mov.b	@state:24,r0l
	bne	1f
	jsr	@g_mode:24
	cmp.b	#2,r0l
	bne	1f
	mov.b	#1,r0l
	rts
1:	sub.b	r0l,r0l
	rts

; r3l part -> r1 = length of its loop, a bar when there is none; er4 = its address
step_len:
	jsr	@len_ptr:24
	mov.w	@er4,r1
	bne	1f
	mov.w	#96,r1
1:	rts

; er3 event, r1 loop length -> r2 = its step. Keeps the rest
step_of:
	push.w	r0
	mov.w	@er3,r2
	inc.w	#1,r2
	inc.w	#2,r2
	extu.l	er2
	divxu.w	r1,er2
	mov.w	e2,r2
	extu.l	er2
	mov.w	#6,r0
	divxu.w	r0,er2
	pop.w	r0
	rts

; which steps of the bar shown hold a note
step_mask:
	sub.w	r0,r0
	mov.w	r0,@stmask:24
	jsr	@cpart:24
	jsr	@step_len:24
	jsr	@part_events:24
	mov.w	@er4,r5
	beq	9f
1:	mov.b	@(5,er3),r4l
	beq	3f
	jsr	@step_of:24
	mov.b	r2l,r4l
	shlr.b	r4l
	shlr.b	r4l
	shlr.b	r4l
	shlr.b	r4l
	mov.b	@stbar:24,r4h
	cmp.b	r4h,r4l
	bne	3f
	btst	#3,r2l
	bne	2f
	bset	r2l,r0l
	bra	3f
2:	bset	r2l,r0h
3:	adds	#4,er3
	adds	#4,er3
	dec.w	#1,r5
	bne	1b:16
	mov.w	r0,@stmask:24
9:	rts

; r6h press (1) or release, r6l button of the keypad. Keeps every register
step_btn:
	SAVEALL
	mov.b	r6l,r0l
	add.b	#-BTN_STEP,r0l
	cmp.b	#16,r0l
	bcc	5f:16
	mov.b	@stbar:24,r0h		; r0l = step in the loop
	shll.b	r0h
	shll.b	r0h
	shll.b	r0h
	shll.b	r0h
	or.b	r0h,r0l
	mov.b	@sthold:24,r0h
	cmp.b	#1,r6h
	bne	3f:16
	cmp.b	#0xFF,r0h
	bne	2f:16
	mov.b	r0l,@sthold:24		; down: wait, a second one may come
	mov.b	r0l,@stseen:24
	sub.b	r0l,r0l
	mov.b	r0l,@sttied:24
	mov.b	r0l,@stview:24
	mov.b	r0l,@stlk:24
	mov.b	r0l,@stnew:24
	jsr	@knob_snap:24		; the sound as it is before a knob is moved for this step
	bra	8f:16
2:	mov.b	#1,r1l			; the first one lasts until this one
	mov.b	r1l,@sttied:24
	mov.b	r0l,@stto:24
	mov.b	r0h,r0l
	jsr	@step_put:24
	jsr	@step_tie:24
	bra	8f:16
3:	cmp.b	r0h,r0l
	bne	9f:16
	jsr	@step_rest:24
	mov.b	#0xFF,r1l
	mov.b	r1l,@sthold:24
	mov.b	@sttied:24,r1l
	bne	8f
	jsr	@step_flip:24
	bra	8f
5:	cmp.b	#1,r6h			; a bar
	bne	9f
	add.b	#-(BTN_BAR-BTN_STEP),r0l
	cmp.b	#4,r0l
	bcc	9f
	mov.b	r0l,@stbar:24
	jsr	@step_bar:24
	bra	81f
8:	mov.l	@MSNOW:24,er0
	mov.l	er0,@sttime:24
81:	mov.b	#1,r0l
	mov.b	r0l,@mdirty:24
	mov.b	#0xFF,r0l
	mov.b	r0l,@stkey:24
9:	RESTALL
	rts

; step r0l: emptied when it holds something and no key is down, else the chord goes in
step_flip:
	mov.b	@kcdown:24,r1l
	bne	step_put
	jsr	@cpart:24
	jsr	@step_len:24
	jsr	@part_events:24
	mov.w	@er4,r5
	beq	step_put
	mov.l	er4,er6			; er6 = count
	mov.w	r5,e0
	extu.l	er5
	shll.l	er5
	shll.l	er5
	shll.l	er5
	add.l	er3,er5			; er5 = behind the last
	mov.b	#0,r0h			; found?
	mov.w	e0,e1
1:	jsr	@step_of:24
	cmp.b	r0l,r2l
	bne	2f
	mov.b	#1,r0h
	subs	#4,er5			; the last one takes its place
	mov.l	@er5,er4
	mov.l	er4,@(4,er3)
	subs	#4,er5
	mov.l	@er5,er4
	mov.l	er4,@er3
	mov.w	@er6,r4
	dec.w	#1,r4
	mov.w	r4,@er6
	bra	3f
2:	adds	#4,er3
	adds	#4,er3
3:	dec.w	#1,e1
	bne	1b:16
	mov.b	r0h,r0h
	beq	step_put
	sub.b	r1l,r1l			; too late to undo the take before
	mov.b	r1l,@utype:24
	jmp	@step_free:24

; the chord into step r0l, notes already there left alone. Keeps r0l
step_put:
	jsr	@cpart:24
	jsr	@len_ptr:24
	mov.w	@er4,r1
	bne	1f
	mov.w	#96,r1			; the loop begins here: a bar
	mov.w	r1,@er4
1:	push.w	r1
	sub.l	er4,er4			; a grid of eighths would skip half the steps
	mov.b	r3l,r4l
	add.l	#qset,er4
	mov.b	@er4,r1l
	cmp.b	#12,r1l
	bne	2f
	mov.b	#6,r1l
	mov.b	r1l,@er4
2:	pop.w	r1
	sub.b	r2l,r2l
	mov.b	r2l,@utype:24
	mov.l	#kcl,er6
	mov.b	@kcn:24,r5h
3:	push.w	r5
	push.w	r1
	mov.b	@er6+,r5h		; note
	mov.b	@er6+,r5l		; velocity
	push.l	er6
	push.w	r5
	jsr	@cpart:24
	jsr	@part_events:24
	mov.w	@er4,r5
	mov.l	er4,er6
	mov.w	r5,e1
	beq	6f
4:	jsr	@step_of:24
	cmp.b	r0l,r2l
	bne	5f
	mov.b	@(4,er3),r2l
	mov.w	@er7,r4			; r4h the note to put
	cmp.b	r4h,r2l
	beq	8f			; there already
5:	adds	#4,er3
	adds	#4,er3
	dec.w	#1,e1
	bne	4b:16
6:	cmp.w	#NEV,r5
	bcc	8f
	inc.w	#1,r5
	mov.w	r5,@er6
	mov.b	r0l,r2l
	mov.b	#6,r2h
	mulxu.b	r2h,r2
	mov.w	r2,@er3
	mov.w	r2,@(2,er3)
	mov.w	@er7,r4
	mov.w	r4,@(4,er3)
	mov.w	#5,r2
	mov.w	r2,@(6,er3)
8:	pop.w	r4
	pop.l	er6
	pop.w	r1
	pop.w	r5
	dec.b	r5h
	bne	3b:16
	rts

; the notes of step r0l last to the end of step stto
step_tie:
	jsr	@cpart:24
	jsr	@step_len:24
	mov.b	@stto:24,r4l
	mov.b	r4l,r5l
	sub.b	r0l,r5l
	bcc	1f
	mov.w	r1,r2			; it goes round the end
	extu.l	er2
	mov.w	#6,r4
	divxu.w	r4,er2
	add.b	r2l,r5l
1:	inc.b	r5l
	mov.b	#6,r5h
	mulxu.b	r5h,r5
	dec.w	#1,r5
	mov.w	r5,e0			; ticks
	jsr	@part_events:24
	mov.w	@er4,r5
	beq	9f
2:	jsr	@step_of:24
	cmp.b	r0l,r2l
	bne	3f
	mov.w	e0,r4
	mov.w	r4,@(6,er3)
3:	adds	#4,er3
	adds	#4,er3
	dec.w	#1,r5
	bne	2b
9:	rts

; the bar asked for is in the loop: doubled as many times as needed
step_bar:
	jsr	@cpart:24
1:	jsr	@len_ptr:24
	mov.w	@er4,r1
	bne	2f
	mov.w	#96,r1
	mov.w	r1,@er4
2:	mov.b	@stbar:24,r0l
	extu.w	r0
	mov.w	#96,r2
	mulxu.w	r2,er0
	cmp.w	r1,r0
	bcc	3f
	rts
3:	mov.w	r1,e1
	add.w	r1,r1
	mov.w	r1,@er4
	sub.b	r0l,r0l
	mov.b	r0l,@utype:24
	push.w	r3
	jsr	@part_events:24		; the notes
	mov.w	@er4,r5
	beq	6f
	mov.w	r5,e5
	mov.l	er3,er6
	push.l	er5
	extu.l	er5
	shll.l	er5
	shll.l	er5
	shll.l	er5
	add.l	er5,er6
	pop.l	er5
4:	cmp.w	#NEV,r5
	bcc	5f
	mov.w	@er3,r0
	add.w	e1,r0
	mov.w	r0,@er6
	mov.w	@(2,er3),r0
	add.w	e1,r0
	mov.w	r0,@(2,er6)
	mov.l	@(4,er3),er0
	mov.l	er0,@(4,er6)
	adds	#4,er3
	adds	#4,er3
	adds	#4,er6
	adds	#4,er6
	inc.w	#1,r5
	dec.w	#1,e5
	bne	4b
5:	mov.w	r5,@er4
6:	mov.w	@er7,r3			; the knobs
	jsr	@lane_ptr:24
	mov.b	#NLANE,r2l
7:	mov.w	@er3+,r0
	beq	72f
	push.l	er5
	mov.l	er5,er6
	sub.l	er4,er4
	mov.w	e1,r4
	add.l	er4,er6
71:	mov.b	@er5+,r0l
	mov.b	r0l,@er6
	adds	#1,er6
	dec.w	#1,r4
	bne	71b
	pop.l	er5
72:	add.l	#MAXT,er5
	dec.b	r2l
	bne	7b
	pop.w	r3
	bra	1b:16

; a key: r6h velocity (bit 7 = released), r6l key. The last chord is kept: the first key after a silence begins another. Keeps every register
step_key:
	SAVEALL
	mov.b	@kcdown:24,r0l
	btst	#7,r6h
	beq	1f
	mov.b	r0l,r0l
	beq	9f:16
	dec.b	r0l
	mov.b	r0l,@kcdown:24
	bra	9f:16
1:	mov.b	@OCTAVE:24,r1l
	add.b	#-64,r1l
	mov.b	#12,r2l
	mulxs.b	r2l,r1
	mov.b	r6l,r2l
	extu.w	r2
	add.w	r2,r1
	cmp.w	#127,r1
	bhi	9f
	inc.b	r0l
	mov.b	r0l,@kcdown:24
	mov.b	@kcn:24,r2l
	cmp.b	#1,r0l
	bne	2f
	sub.b	r2l,r2l
2:	cmp.b	#8,r2l
	bcc	9f
	extu.w	r2
	extu.l	er2
	mov.l	er2,er3
	add.l	er3,er3
	add.l	#kcl,er3
	mov.b	r1l,@er3
	mov.b	r6h,@(1,er3)
	inc.b	r2l
	mov.b	r2l,@kcn:24
9:	RESTALL
	rts

; "Step 05    C3 E3 G3" on the first line while a step is touched, and a little after
step_line:
	mov.b	@stepon:24,r0l
	beq	9f:16
	mov.b	@sthold:24,r0l
	cmp.b	#0xFF,r0l
	bne	1f
	mov.l	@sttime:24,er0
	beq	9f:16
	mov.l	@MSNOW:24,er1
	sub.l	er0,er1
	cmp.l	#STEPSHOW,er1
	bcc	9f:16
1:	SAVEALL
	mov.b	@stview:24,r0l
	cmp.b	#2,r0l
	bne	11f
	mov.l	#OSL1,er5		; the OS has written the knob's name and value, behind our menu
	mov.l	#LCDBUF,er6
	mov.b	#20,r1l
10:	mov.b	@er5+,r0l
	mov.b	r0l,@er6
	adds	#1,er6
	dec.b	r1l
	bne	10b
	bra	7f:16
11:	mov.l	#LCDBUF,er6
	mov.l	#t_step,er5
	jsr	@puts:24
	mov.b	@stseen:24,r0l
	inc.b	r0l
	extu.w	r0
	mov.b	#10,r1l
	divxu.b	r1l,r0
	add.w	#0x3030,r0
	mov.b	r0l,@LCDBUF+5:24
	mov.b	r0h,@LCDBUF+6:24
	jsr	@cpart:24
	jsr	@step_len:24
	jsr	@part_events:24
	mov.w	@er4,r5
	beq	8f:16
	mov.b	@stseen:24,r0l
	mov.b	@stview:24,r0h
	bne	step_vl:16
	mov.l	#(LCDBUF+8),er6
	mov.b	#0,r0h
2:	jsr	@step_of:24
	cmp.b	r0l,r2l
	bne	3f
	mov.b	@(4,er3),r2l
	jsr	@notename:24
	mov.b	#1,r0h
	cmp.l	#(LCDBUF+18),er6
	bcc	7f
3:	adds	#4,er3
	adds	#4,er3
	dec.w	#1,r5
	bne	2b
	mov.b	r0h,r0h
	bne	7f
8:	mov.b	#'-',r0l
	mov.b	r0l,@LCDBUF+8:24
7:	RESTALL
9:	rts
; note r2l at er6, three columns, er6 moved on. 60 = C3, as the Nova writes it
notename:
	push.w	r0
	push.l	er1
	extu.w	r2
	mov.b	#12,r0l
	divxu.b	r0l,r2			; r2l octave, r2h note
	sub.l	er1,er1
	mov.b	r2h,r1l
	add.l	er1,er1
	add.l	#t_notes,er1
	mov.b	@er1+,r0l
	mov.b	r0l,@er6
	adds	#1,er6
	mov.b	@er1,r0l
	cmp.b	#' ',r0l
	beq	1f
	mov.b	r0l,@er6
	adds	#1,er6
1:	add.b	#-2,r2l
	bpl	2f
	mov.b	#'-',r0l
	mov.b	r0l,@er6
	adds	#1,er6
	neg.b	r2l
2:	add.b	#0x30,r2l
	mov.b	r2l,@er6
	adds	#1,er6
	adds	#1,er6
	pop.l	er1
	pop.w	r0
	rts
; "Step 05 v100 len 83%": the first note of that step
step_vl:
2:	jsr	@step_of:24
	cmp.b	r0l,r2l
	beq	3f
	adds	#4,er3
	adds	#4,er3
	dec.w	#1,r5
	bne	2b
	bra	9f
3:	mov.w	#0x2076,r0		; " v"
	mov.b	r0l,@LCDBUF+8:24
	mov.b	@(5,er3),r0l
	and.b	#0x7F,r0l
	extu.w	r0
	mov.l	#(LCDBUF+9),er6
	bsr	num3:16
	mov.l	#(LCDBUF+13),er6
	mov.l	#t_len,er5
	jsr	@puts:24
	mov.w	@(6,er3),r0		; percent of a step
	mov.w	#100,r1
	mulxu.w	r1,er0
	mov.w	#6,r1
	divxu.w	r1,er0
	cmp.w	#999,r0
	bls	4f
	mov.w	#999,r0
4:	mov.l	#(LCDBUF+16),er6
	bsr	num3:16
9:	RESTALL
	rts
; r0 = 0 to 999, three digits at er6
num3:	mov.b	#10,r1l
	extu.l	er0
	divxu.b	r1l,r0			; r0l tens, r0h units
	add.b	#0x30,r0h
	mov.b	r0h,@(2,er6)
	extu.w	r0
	divxu.b	r1l,r0
	add.w	#0x3030,r0
	mov.b	r0h,@(1,er6)
	mov.b	r0l,@er6
	rts

; Z clear when a step is held
step_held:
	mov.b	@stepon:24,r0l
	beq	1f
	mov.b	@sthold:24,r0l
	inc.b	r0l
1:	rts

; a knob while a step is held: er6 = {.., place, knob}. Data 1 = how hard, Data 2 = how long, and Z clear: it is dealt with
step_pot:
	push.l	er0
	jsr	@step_held:24
	beq	9f
	cmp.b	#POT_DATA1,r6l
	beq	1f
	cmp.b	#POT_DATA2,r6l
	beq	1f
9:	pop.l	er0
	sub.b	r5l,r5l
	rts
1:	SAVEALL
	mov.b	@sthold:24,r0l
	jsr	@step_put:24		; an empty step gets the chord first
	jsr	@cpart:24
	jsr	@step_len:24
	jsr	@part_events:24
	mov.w	@er4,r5
	beq	8f
	mov.b	@sthold:24,r0l
	mov.l	er7,er4
	mov.w	@(26,er4),r6		; (er6 as it came)
	mov.b	r6h,r0h
	shlr.b	r0h			; 0 to 127
2:	jsr	@step_of:24
	cmp.b	r0l,r2l
	bne	4f
	cmp.b	#POT_DATA1,r6l
	bne	3f
	mov.b	r0h,r4l
	bne	21f
	inc.b	r4l
21:	mov.b	r4l,@(5,er3)
	bra	4f
3:	mov.b	r0h,r4l			; 1 to 26 ticks: from a dot to four steps
	extu.w	r4
	mov.b	#5,r4h
	divxu.b	r4h,r4
	extu.w	r4
	inc.w	#1,r4
	mov.w	r4,@(6,er3)
4:	adds	#4,er3
	adds	#4,er3
	dec.w	#1,r5
	bne	2b
	mov.b	#1,r1l
	mov.b	r1l,@stview:24
	bsr	step_did:16
8:	RESTALL
	pop.l	er0
	mov.b	#1,r5l
	rts
step_did:
	mov.b	#1,r1l
	mov.b	r1l,@sttied:24		; letting go does not empty the step
	mov.b	r1l,@mdirty:24
	sub.b	r1l,r1l
	mov.b	r1l,@utype:24
	mov.l	@MSNOW:24,er1
	mov.l	er1,@sttime:24
	rts

; a sound knob moved while a step is held: code r1, value r6h. The step gets this value, the next one what was there before
; (0x80 = where the knob rests). In the same lanes as knobs recorded by hand: eight for each part
step_lock:
	mov.w	r1,@code:24
	mov.b	r6h,@stval:24
	mov.b	#2,r1l
	mov.b	r1l,@stview:24
	bsr	step_did:16
	jsr	@cpart:24
	jsr	@len_ptr:24
	mov.w	@er4,r1
	bne	1f
	mov.w	#96,r1
	mov.w	r1,@er4
1:	mov.w	r1,e1			; e1 = length
	mov.b	r3l,r2h			; r2h = part * 8 + lane
	shll.b	r2h
	shll.b	r2h
	shll.b	r2h
	jsr	@lane_ptr:24
	mov.w	@code:24,r1
	mov.b	#0,r0l
2:	mov.w	@er3,r4
	beq	3f
	cmp.w	r1,r4
	beq	5f
	adds	#2,er3
	add.l	#MAXT,er5
	inc.b	r0l
	cmp.b	#NLANE,r0l
	bcs	2b
	rts				; eight already
3:	mov.w	r1,@er3
	push.l	er5
	mov.w	#(MAXT/4),e0
	mov.l	#0xFFFFFFFF,er6
4:	mov.l	er6,@er5
	adds	#4,er5
	dec.w	#1,e0
	bne	4b
	pop.l	er5
	mov.b	r0l,r1h
	inc.b	r1h
	mov.b	r1h,@stnew:24
	add.b	r0l,r2h
	bsr	step_lb:16
	mov.b	@stval:24,r1h
	mov.b	r1h,@er4		; near enough, until step_base knows better
	bra	6f
5:	add.b	r0l,r2h
6:	mov.b	@stlk:24,r1h
	bset	r0l,r1h
	mov.b	r1h,@stlk:24
	mov.b	@sthold:24,r0l
	mov.b	#6,r0h
	mulxu.b	r0h,r0			; r0 = where the step begins
	extu.l	er0
	mov.l	er5,er3
	add.l	er0,er3			; er3 = there
	mov.w	r0,r4
	add.w	#6,r4
	cmp.w	e1,r4
	bcs	7f
	sub.w	r4,r4
7:	extu.l	er4
	add.l	er5,er4			; er4 = the next step
	mov.b	@er4,r1l
	cmp.b	#0xFF,r1l
	bne	12f
	mov.w	e1,e0			; what was in force here: the last value before
	mov.l	er3,er6
8:	mov.b	@er6,r1l
	cmp.b	#0xFF,r1l
	bne	11f
	cmp.l	er5,er6
	bne	9f
	sub.l	er6,er6
	mov.w	e1,r6
	add.l	er5,er6
9:	subs	#1,er6
	dec.w	#1,e0
	bne	8b
	mov.b	#0x80,r1l
11:	mov.b	r1l,@er4
12:	mov.b	@stval:24,r1l
	mov.b	r1l,@er3
	mov.b	#0xFF,r1h
	mov.b	r1h,@(1,er3)
	mov.b	r1h,@(2,er3)
	mov.b	r1h,@(3,er3)
	mov.b	r1h,@(4,er3)
	mov.b	r1h,@(5,er3)
	bsr	step_lb:16
	mov.b	r1l,@(-12*NLANE,er4)	; lastv: the OS has just played it
	rts
; r2h = part * 8 + lane -> er4 = &lbase
step_lb: sub.l	er4,er4
	mov.b	r2h,r4l
	add.l	#lbase,er4
	rts

; the knob just taken: its rest value is the one the sound had before the move, when that number is found in the sound
step_base:
	push.l	er0
	push.l	er2
	push.l	er4
	mov.b	r1l,r2h
	dec.b	r2h
	push.w	r2
	jsr	@step_find:24
	pop.w	r2
	mov.w	e0,e0
	beq	9f
	mov.b	r1l,r0l
	push.w	r0
	jsr	@cpart:24
	pop.w	r0
	shll.b	r3l
	shll.b	r3l
	shll.b	r3l
	add.b	r3l,r2h
	bsr	step_lb:16
	mov.b	r0l,@er4
	sub.b	r1l,r1l
	mov.b	r1l,@stnew:24
9:	pop.l	er4
	pop.l	er2
	pop.l	er0
	rts
; e0 not 0: r1l = what the sound held before (ksnap), at the one place that now holds stval
step_find:
	mov.l	@ksnd:24,er4
	mov.l	#ksnap,er2
	mov.w	#SNDLEN,e0
	mov.b	@stval:24,r0h
1:	mov.b	@er4+,r0l
	mov.b	@er2+,r1l
	cmp.b	r0l,r1l
	beq	2f
	cmp.b	r0h,r0l
	beq	3f
2:	dec.w	#1,e0
	bne	1b
3:	rts

; the step is let go: the knobs set for it go back to rest, in the sound being heard
step_rest:
	SAVEALL
	mov.b	@stnew:24,r1l
	beq	0f
	jsr	@step_base:24
0:	jsr	@cpart:24
	mov.b	r3l,r2h
	shll.b	r2h
	shll.b	r2h
	shll.b	r2h
	push.w	r3
	jsr	@lane_ptr:24
	pop.w	r1
	mov.b	r1l,r0h			; part
	mov.b	#0,r2l
1:	mov.b	@stlk:24,r1l
	btst	r2l,r1l
	beq	2f
	bsr	step_lb:16
	mov.b	@er4,r1h
	mov.b	r1h,@(-12*NLANE,er4)
	mov.w	@er3,r1
	SAVEALL
	mov.w	r1,e0
	mov.b	@er4,r1h
	jsr	@param:24
	RESTALL
2:	adds	#2,er3
	inc.b	r2h
	inc.b	r2l
	cmp.b	#NLANE,r2l
	bcs	1b
	sub.b	r1l,r1l
	mov.b	r1l,@stlk:24
	RESTALL
	rts

; step r0l is emptied: its own settings go too (one value, then nothing until the next step)
step_free:
	jsr	@cpart:24
	jsr	@lane_ptr:24
	mov.b	#6,r0h
	mulxu.b	r0h,r0
	extu.l	er0
	mov.b	#NLANE,r2l
1:	mov.w	@er3+,r1
	beq	3f
	mov.l	er5,er4
	add.l	er0,er4
	mov.b	@er4,r1l
	bmi	3f
	mov.b	@(1,er4),r1l
	mov.b	@(2,er4),r1h
	and.b	r1h,r1l
	mov.b	@(4,er4),r1h
	and.b	r1h,r1l
	cmp.b	#0xFF,r1l
	bne	3f			; a movement recorded by hand: left alone
	mov.b	#0x80,r1l
	mov.b	r1l,@er4
3:	add.l	#MAXT,er5
	dec.b	r2l
	bne	1b
	rts
t_len:	.asciz	"len000%"
t_step:	.asciz	"Step                "
t_notes: .ascii	"C C#D D#E F F#G G#A A#B "
	.balign	2
