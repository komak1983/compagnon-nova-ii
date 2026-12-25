; ------------------------------------------------------------- the vocoder without a microphone
; Novation's vocoder runs in the mixing chip: 42 bands listen to a signal (Y:($674 + Y:$39)), and their levels (Y:$600 to $629) shape the
; carrier. Nothing in the chip is changed here. Y:$39 is only given other places than Novation's three: the synth's own output, or a
; silent word. In silence, with the fall of the bands stopped (4th word of each band's seven, from X:$400), the levels stay where
; the main processor writes them: vowels, a phrase sent by the app, or whatever was there (frozen).
; Vocoder button held + Data 1: what it hears; Data 2: how the words move on.
	.equ NBODY,      3		; bodies in vowels.s
	.equ TKMS,       14		; levels written at most that often
	.equ NFRAME,     96		; phrase: frames of 42 levels, 4 bits each
	.equ FSIZE,      21
	.equ VOCBAL,     0x05D20A	; vocoder balance, Program mode
	.equ VOCBALP,    0x05DC0C	; and Performance
	.equ VOCDECAY,   MIXPROG+6+3*(0x4B1+3) ; Novation's falls, in the OS's copy of the chip's program

; r1l = new source: 0 as set in the OS's menu, 1 the synth itself, 2 vowels, 3 the phrase, 4 frozen
talk_set:
	mov.b	@tksrc:24,r0l
	cmp.b	r1l,r0l
	bne	0f
	rts
0:	mov.b	r1l,@tksrc:24
	push.w	r1
	mov.b	r1l,r1l
	beq	2f
	mov.b	@tkbal:24,r0l		; heard at once: the balance goes to the middle if the vocoder was off
	bne	3f
	bsr	bal_ptr:16
	mov.b	@er4,r1l
	bne	3f
	mov.b	#1,r0l
	mov.b	r0l,@tkbal:24
	mov.b	#63,r1l
	bra	24f
2:	bsr	bal_ptr:16			; back: the OS writes its own settings again
	mov.b	@er4,r1l
	push.w	r1
	sub.b	r1l,r1l
	mov.b	#0xE6,r6l
	jsr	@knob:24
	pop.w	r1
	mov.b	@tkbal:24,r0l
	beq	24f
	sub.b	r1l,r1l
	mov.b	r1l,@tkbal:24
24:	mov.b	#0xE6,r6l		; NRPN 0x66
	jsr	@knob:24
3:	pop.w	r1
	mov.w	#0xFFFF,r0
	mov.w	r0,@tklast:24
	sub.w	r0,r0
	mov.w	r0,@tkpos:24
	mov.b	r0l,@tkn:24
	mov.b	#1,r0l
	mov.b	r0l,@tkgo:24
	cmp.b	#2,r1l
	bcs	tk_free:16
; the bands no longer fall
	mov.b	@tkheld:24,r0l
	bne	9f
	mov.b	#1,r0l
	mov.b	r0l,@tkheld:24
	sub.l	er6,er6
	bra	tk_fall
tk_free: mov.b	@tkheld:24,r0l
	beq	9f
	sub.b	r0l,r0l
	mov.b	r0l,@tkheld:24
	mov.l	#VOCDECAY,er6
tk_fall:
	sub.b	r0l,r0l			; er6 = the falls, 0 = none
	push.l	er6
	jsr	@OS_CHIP:24
	pop.l	er6
	mov.w	#0x0403,r2
	mov.b	#42,r3l
1:	mov.w	#0x7FFF,e1
	mov.b	#0xFF,r1h
	mov.l	er6,er6
	beq	2f
	mov.b	@er6,r0h
	mov.b	@(1,er6),r0l
	mov.w	r0,e1
	mov.b	@(2,er6),r1h
	add.l	#21,er6
2:	mov.w	r2,r4
	push.w	r2
	push.w	r3
	push.l	er6
	jsr	@OS_DSPWORD:24
	pop.l	er6
	pop.w	r3
	pop.w	r2
	add.w	#7,r2
	dec.b	r3l
	bne	1b
9:	rts
bal_ptr: mov.l	#VOCBAL,er4
	mov.b	@MODE:24,r0l
	cmp.b	#2,r0l
	bne	1f
	mov.l	#VOCBALP,er4
1:	rts

; once per turn of the main loop
talk_turn:
	mov.b	@tksrc:24,r0l
	bne	1f
	rts
1:	mov.l	@MSNOW:24,er0
	mov.l	@tkms:24,er1
	sub.l	er1,er0
	cmp.l	#TKMS,er0
	bcs	9f:16
	cmp.l	#200,er0
	bcs	2f
	mov.w	#200,r0
2:	SAVEALL
	mov.w	r0,r3			; r3 = milliseconds since last time
	mov.l	@MSNOW:24,er0
	mov.l	er0,@tkms:24
	mov.b	@tkn:24,r0l		; now and then, who is listened to: the OS may have changed it
	mov.b	r0l,r0h
	dec.b	r0l
	and.b	#15,r0l
	mov.b	r0l,@tkn:24
	mov.b	r0h,r0h
	bne	4f
	push.w	r3
	sub.b	r0l,r0l
	jsr	@OS_CHIP:24
	mov.w	#0x8039,r4
	mov.b	@tksrc:24,r0l
	mov.l	#0x00018B00,er1		; $7FF, a silent word
	cmp.b	#1,r0l
	bne	3f
	mov.l	#0xFFF9E000,er1		; $54, the main output
3:	jsr	@OS_DSPWORD:24
	pop.w	r3
4:	mov.b	@tksrc:24,r0l
	cmp.b	#2,r0l
	beq	5f
	cmp.b	#3,r0l
	beq	5f
	cmp.b	#5,r0l
	beq	5f
8:	RESTALL
9:	rts
5:	mov.b	@tkmove:24,r1l		; by the beat: talk_beat does it, unless something has changed
	cmp.b	#3,r1l
	bne	51f
	mov.w	@tklast:24,r1
	cmp.w	#0xFFFF,r1
	bne	8b
51:	jsr	@tk_where:24		; r2 = place in 1/256 of a frame
	mov.w	@tklast:24,r0
	cmp.w	r0,r2
	beq	8b
	mov.w	r2,@tklast:24
	jsr	@tk_write:24
	bra	8b

; at each clock, after the notes: a frame each when the words move by the beat. Registers saved by my_tick
talk_beat:
	mov.b	@tkmove:24,r0l
	cmp.b	#3,r0l
	bne	9f
	mov.b	@tksrc:24,r0l
	beq	9f
	cmp.b	#2,r0l
	beq	1f
	cmp.b	#3,r0l
	bne	9f
1:	jsr	@tk_where:24
	mov.w	@tklast:24,r0
	cmp.w	r0,r2
	beq	9f
	mov.w	r2,@tklast:24
	jmp	@tk_write:24
9:	rts

; r3 ms later -> r2 = place, in 1/256 of a frame
tk_where:
	mov.b	@tksrc:24,r0l
	cmp.b	#5,r0l			; a body: always the same place
	bne	0f
	mov.b	@tkbody:24,r2h
	sub.b	r2l,r2l
	rts
0:
	mov.w	#0x0500,r5		; r5h frames, r5l unused; e5 speed: 1/256 of a frame in 1/16 ms
	mov.w	#16,e5			; vowels: 256 ms each
	cmp.b	#2,r0l
	beq	1f
	mov.b	@tkframes:24,r5h
	mov.w	@tkspeed:24,e5
1:	mov.b	r5h,r5h
	beq	9f:16
	dec.b	r5h			; last frame
	mov.b	@tkmove:24,r1l
	cmp.b	#3,r1l
	bne	13f
	mov.w	@pos:24,r2		; a bar of 96 clocks: 96 frames, one each, whatever there is otherwise is stretched over it
	extu.l	er2
	mov.w	#96,r0
	divxu.w	r0,er2
	mov.w	e2,r2
	mov.b	r5h,r0l
	inc.b	r0l
	extu.w	r0
	mulxu.w	r0,er2			; clock x frames x 256/96
	shll.l	er2
	shll.l	er2
	shll.l	er2
	mov.w	#3,r0
	divxu.w	r0,er2
	rts
13:	cmp.b	#2,r1l
	bne	2f
	mov.b	@tkwheel:24,r0l		; the wheel is the place
	mov.b	r5h,r0h
	mulxu.b	r0h,r0
	shll.w	r0
	mov.w	r0,r2
	rts
2:	mov.w	@tkpos:24,r2
	mov.b	@tkgo:24,r0l
	beq	3f
	sub.b	r0l,r0l
	mov.b	r0l,@tkgo:24
	sub.w	r2,r2
	bra	7f
3:	mov.w	r3,r0
	mov.w	e5,r4
	mulxu.w	r4,er0
	shlr.l	er0
	shlr.l	er0
	shlr.l	er0
	shlr.l	er0
	add.w	r0,r2
	bcs	4f
	sub.b	r5l,r5l
	cmp.w	r5,r2
	bcs	7f
4:	sub.b	r5l,r5l
	cmp.b	#1,r1l
	bne	6f
	sub.w	r5,r2			; loop
	cmp.w	r5,r2
	bcs	7f
	sub.w	r2,r2
	bra	7f
6:	mov.w	r5,r2			; once: it stays on the last frame
7:	mov.w	r2,@tkpos:24
	rts
9:	sub.w	r2,r2
	rts

; the levels at place r2, half way between two frames if need be, to the chip
tk_write:
	mov.b	@tksrc:24,r0l
	mov.l	#vowels,er5
	mov.b	#5,r1h
	cmp.b	#2,r0l
	beq	1f
	mov.l	#bodies,er5
	mov.b	#NBODY,r1h
	cmp.b	#5,r0l
	beq	1f
	mov.b	@tkframes:24,r1h
	beq	9f:16
	mov.l	#phrase,er5
1:	mov.b	r2h,r0l
	mov.b	#FSIZE,r0h
	mulxu.b	r0h,r0
	extu.l	er0
	add.l	er0,er5			; er5 = this frame, er4 = the next one
	mov.l	er5,er4
	mov.b	r2h,r0l
	inc.b	r0l
	cmp.b	r1h,r0l
	bcc	2f
	add.l	#FSIZE,er4
2:	mov.b	r2l,r3l			; how far between the two
	extu.w	r3
	shlr.w	r3
	mov.l	#tkbuf,er6
	mov.b	#FSIZE,r3h
	push.w	r3
	mov.b	r3h,@tkleft:24
	extu.w	r3
	mov.w	r3,e3
3:	mov.b	@er5,r0l
	mov.b	@er4,r0h
	shlr.b	r0l
	shlr.b	r0l
	shlr.b	r0l
	shlr.b	r0l
	shlr.b	r0h
	shlr.b	r0h
	shlr.b	r0h
	shlr.b	r0h
	bsr	tk_level:16
	mov.b	@er5+,r0l
	mov.b	@er4+,r0h
	and.w	#0x0F0F,r0
	bsr	tk_level:16
	mov.b	@tkleft:24,r0l
	dec.b	r0l
	mov.b	r0l,@tkleft:24
	bne	3b
	pop.w	r3
	sub.b	r1l,r1l
	mov.w	#0x8600,r4
	jsr	@aim1:24
	mov.b	@tksize:24,r0l
	bne	4f
	mov.l	#tkbuf,er6
	mov.b	#42,r0l
	jmp	@sendn:24
4:	bsr	tk_size:16
	mov.l	#tkshb,er6
	mov.b	#42,r0l
	jmp	@sendn:24
9:	rts
; another mouth: every band takes the level found tksize quarters of a band below it. Keeps every register
tk_size: SAVEALL
	mov.b	@tksize:24,r3l
	neg.b	r3l
	exts.w	r3			; r3 = place, in quarters of a band
	mov.l	#tkshb,er6
	mov.b	#42,r4h
1:	mov.w	r3,r0
	bpl	2f
	sub.w	r0,r0
2:	cmp.w	#164,r0
	bls	3f
	mov.w	#164,r0
3:	mov.b	r0l,r4l
	and.b	#3,r4l			; quarters
	shlr.w	r0
	shlr.w	r0
	mov.w	r0,r1
	add.w	r1,r1
	add.w	r0,r1
	extu.l	er1
	add.l	#tkbuf,er1
	mov.w	@er1,r2			; r2 = this band, r5 = the next one
	mov.w	r2,r5
	cmp.b	#41,r0l
	bcc	4f
	adds	#2,er1
	adds	#1,er1
	mov.b	@er1,r5h
	mov.b	@(1,er1),r5l
4:	sub.w	r2,r5
	mov.b	r4l,r0l
	extu.w	r0
	mulxs.w	r0,er5
	shar.l	er5
	shar.l	er5
	add.w	r5,r2
	mov.b	r2h,@er6
	mov.b	r2l,@(1,er6)
	sub.b	r0l,r0l
	mov.b	r0l,@(2,er6)
	adds	#2,er6
	adds	#1,er6
	inc.w	#2,r3
	inc.w	#2,r3
	dec.b	r4h
	bne	1b:16
	RESTALL
	rts
; r0l level now, r0h level of the next frame, e3 = 0 to 127 between them -> three bytes at er6. er0 to er2 lost
tk_level:
	sub.l	er1,er1
	mov.b	r0h,r1l
	extu.w	r0
	extu.l	er0
	shll.l	er0
	add.l	#tk_tab,er0
	mov.w	@er0,r2			; now
	shll.l	er1
	add.l	#tk_tab,er1
	mov.w	@er1,r1
	sub.w	r2,r1			; to go; both under 32768
	mov.w	e3,r0
	exts.l	er1
	mov.w	r0,e2
	mulxs.w	e2,er1
	shar.l	er1
	shar.l	er1
	shar.l	er1
	shar.l	er1
	shar.l	er1
	shar.l	er1
	shar.l	er1
	add.w	r1,r2
	mov.b	r2h,@er6
	mov.b	r2l,@(1,er6)
	sub.b	r0l,r0l
	mov.b	r0l,@(2,er6)
	adds	#2,er6
	adds	#1,er6
	rts

; Z set when knob r6l is one of ours while Vocoder is held: the two Data knobs, and the filter's cutoff and resonance
	.equ POT_CUT,    6
	.equ POT_RES,    10
	.equ OS_VOCW,    0x001798	; r6l = width, 0 to 15, to the chip
talk_mine:
	cmp.b	#POT_DATA1,r6l
	beq	1f
	cmp.b	#POT_DATA2,r6l
	beq	1f
	cmp.b	#POT_CUT,r6l
	beq	1f
	cmp.b	#POT_RES,r6l
1:	rts
; the size of the mouth: r6h in the middle = as it is
talk_size:
	mov.b	r6h,r1l
	add.b	#-128,r1l
	shar.b	r1l
	shar.b	r1l
	mov.b	r1l,@tksize:24
	mov.w	#0xFFFF,r0
	mov.w	r0,@tklast:24		; the levels go out again
	mov.l	#t_tksize,er5
	mov.b	#'+',r0h
	mov.b	r1l,r0l
	bpl	1f
	mov.b	#'-',r0h
	neg.b	r0l
	bra	1f
; the width of Novation's vocoder, 0 to 15, kept in the sound or the Performance as its own menu does
talk_width:
	mov.b	r6h,r1l
	shlr.b	r1l
	shlr.b	r1l
	shlr.b	r1l
	shlr.b	r1l
	mov.b	@MODE:24,r0l
	cmp.b	#2,r0l
	beq	2f
	mov.b	@0x05D2F7:24,r0l
	and.b	#0x83,r0l
	mov.b	r1l,r0h
	shll.b	r0h
	shll.b	r0h
	or.b	r0h,r0l
	mov.b	r0l,@0x05D2F7:24
	bra	3f
2:	mov.b	r1l,r0l
	add.b	#0x70,r0l
	mov.b	r0l,@0x05DC0B:24
3:	push.w	r1
	mov.b	r1l,r6l
	jsr	@OS_VOCW:24
	pop.w	r1
	mov.l	#t_tkwid,er5
	mov.b	#' ',r0h
	mov.b	r1l,r0l
1:	push.w	r0
	mov.l	#kctext,er6
	mov.l	#0x20202020,er0
	mov.b	#11,r1l
4:	mov.l	er0,@er6
	adds	#4,er6
	dec.b	r1l
	bne	4b
	mov.l	#kctext,er6
	jsr	@mcopy:24
	pop.w	r0
	mov.b	r0h,@kctext+17:24
	extu.w	r0
	mov.b	#10,r1l
	divxu.b	r1l,r0
	add.w	#0x3030,r0
	mov.b	r0l,@kctext+18:24
	mov.b	r0h,@kctext+19:24
	jmp	@kcshow:24

; Vocoder button held: r6l = one of these four, r6h = where the knob is
talk_pot:
	mov.l	@MSNOW:24,er0
	mov.l	er0,@kctime:24
	cmp.b	#POT_CUT,r6l
	beq	talk_size:16
	cmp.b	#POT_RES,r6l
	beq	talk_width:16
	mov.b	#43,r0h			; six sources
	cmp.b	#POT_DATA1,r6l
	beq	1f
	mov.b	#64,r0h			; four ways, or three bodies
	mov.b	@tksrc:24,r0l
	cmp.b	#5,r0l
	bne	1f
	mov.b	#85,r0h
1:	mov.b	r6h,r1l
	extu.w	r1
	divxu.b	r0h,r1
	mov.b	#6,r2l
	cmp.b	#POT_DATA1,r6l
	beq	2f
	mov.b	#4,r2l
	cmp.b	#64,r0h
	beq	2f
	mov.b	#3,r2l
2:	cmp.b	r2l,r1l
	bcs	3f
	mov.b	r2l,r1l
	dec.b	r1l
3:	cmp.b	#POT_DATA1,r6l
	bne	4f
	jsr	@talk_set:24
	bra	5f
4:	mov.b	@tksrc:24,r0l
	cmp.b	#5,r0l
	bne	41f
	mov.b	r1l,@tkbody:24
	bra	5f
41:	mov.b	r1l,@tkmove:24
	mov.b	#1,r0l
	mov.b	r0l,@tkgo:24
; what the display says while the button is held
talk_say:
5:	mov.l	#kctext,er6
	mov.l	#0x20202020,er0
	mov.b	#11,r1l
6:	mov.l	er0,@er6
	adds	#4,er6
	dec.b	r1l
	bne	6b
	mov.l	#kctext,er6
	mov.l	#t_tkhear,er5
	jsr	@mcopy:24
	mov.b	@tksrc:24,r0l
	mov.l	#t_tksrc,er5
	bsr	tk_name:16
	mov.l	#(kctext+22),er6
	mov.b	@tksrc:24,r0l
	cmp.b	#2,r0l
	beq	7f
	cmp.b	#5,r0l
	bne	61f
	mov.l	#t_tkof,er5
	jsr	@mcopy:24
	mov.b	@tkbody:24,r0l
	mov.l	#t_tkbd,er5
	bsr	tk_name:16
	bra	8f
61:	cmp.b	#3,r0l
	bne	8f
	mov.b	@tkframes:24,r0l
	bne	7f
	mov.l	#t_tkempty,er5
	jsr	@mcopy:24
	bra	8f
7:	mov.l	#t_tkmove,er5
	jsr	@mcopy:24
	mov.b	@tkmove:24,r0l
	mov.l	#t_tkmv,er5
	bsr	tk_name:16
8:	jmp	@kcshow:24
tk_name: mov.b	#10,r0h
	mulxu.b	r0h,r0
	extu.l	er0
	add.l	er0,er5
	jmp	@mcopy:24

; SysEx 60 16 piece (0 to 15) then six frames, 252 levels of 4 bits, then their sum
talk_syx:
	mov.w	@SYXLEN:24,r5
	cmp.w	#264,r5
	bne	9f
	mov.b	@SYX+9:24,r0l
	cmp.b	#(NFRAME/6),r0l
	bcc	9f
	mov.l	#(SYX+10),er5
	sub.b	r1l,r1l
	mov.b	#252,r1h
1:	mov.b	@er5+,r0h
	add.b	r0h,r1l
	dec.b	r1h
	bne	1b
	and.b	#0x7F,r1l
	mov.b	@er5,r0h
	cmp.b	r0h,r1l
	bne	9f
	mov.b	#(6*FSIZE),r0h
	mulxu.b	r0h,r0
	extu.l	er0
	add.l	#phrase,er0
	mov.l	#(SYX+10),er5
	mov.b	#(6*FSIZE),r1h
2:	mov.b	@er5+,r1l
	shll.b	r1l
	shll.b	r1l
	shll.b	r1l
	shll.b	r1l
	mov.b	@er5+,r2l
	or.b	r2l,r1l
	mov.b	r1l,@er0
	adds	#1,er0
	dec.b	r1h
	bne	2b
	mov.w	#0xFFFF,r0
	mov.w	r0,@tklast:24
9:	jmp	@OS_SYXDONE:24
; SysEx 60 17 source, way, frames, speed high, speed low (7 bits each, 1/256 frame per 1/16 ms): 7F = unchanged
talk_syx2:
	SAVEALL
	mov.b	@SYX+11:24,r0l
	cmp.b	#0x7F,r0l
	beq	1f
	cmp.b	#NFRAME,r0l
	bhi	1f
	mov.b	r0l,@tkframes:24
	mov.b	@SYX+12:24,r1h
	shlr.b	r1h
	mov.b	@SYX+12:24,r1l
	rotr.b	r1l
	and.b	#0x80,r1l
	mov.b	@SYX+13:24,r0l
	or.b	r0l,r1l
	mov.w	r1,@tkspeed:24
1:	mov.b	@SYX+10:24,r0l
	cmp.b	#4,r0l
	bcc	2f
	mov.b	@SYX+9:24,r1l
	cmp.b	#5,r1l			; a body: which one
	bne	11f
	cmp.b	#NBODY,r0l
	bcc	2f
	mov.b	r0l,@tkbody:24
	mov.w	#0xFFFF,r1
	mov.w	r1,@tklast:24
	bra	2f
11:	mov.b	r0l,@tkmove:24
2:	mov.b	#1,r0l
	mov.b	r0l,@tkgo:24
	mov.b	@SYX+9:24,r1l
	cmp.b	#6,r1l
	bcc	3f
	jsr	@talk_set:24
3:	RESTALL
	jmp	@OS_SYXDONE:24

t_tkhear: .asciz "Voc hears "
t_tksrc: .asciz	"as set   "
	.asciz	"the synth"
	.asciz	"vowels   "
	.asciz	"phrase   "
	.asciz	"(frozen) "
	.asciz	"the body "
t_tkof:	.asciz	"of a "
t_tkbd:	.asciz	"guitar   "
	.asciz	"cello    "
	.asciz	"violin   "
t_tkmove: .asciz "moves by "
t_tkmv:	.asciz	"note     "
	.asciz	"itself   "
	.asciz	"the wheel"
	.asciz	"the beat "
t_tksize: .asciz	"Size  (- big)"
t_tkwid: .asciz	"Vocoder width"
t_tkempty: .asciz "none sent yet"
	.balign	2
; level -> word: 3 dB a step
tk_tab:	.word	0,81,115,162,230,325,460,650,919,1300,1838,2600,3677,5200,7354,10400
	.include "vowels.s"
tksize:	.byte	0		; mouth: quarters of a band, + = smaller
	.balign	4
tkms:	.long	0
tkpos:	.word	0
tklast:	.word	0xFFFF
tkspeed: .word	137			; 30 ms a frame
tksrc:	.byte	0
tkmove:	.byte	0
tkgo:	.byte	0
tkn:	.byte	0
tkbal:	.byte	0
tkheld:	.byte	0
tkwheel: .byte	0
tkframes: .byte	0
tkleft:	.byte	0
tkbody:	.byte	0
	.balign	4
