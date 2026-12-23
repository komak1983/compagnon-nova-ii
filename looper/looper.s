; Nova II looper, third prototype. H8/300H, OS 2.0 addresses.
; Clock: 24 ticks per quarter note. 384 ticks = 4 bars = 64 sixteenth steps.
	.h8300h
	.section .text
	.equ OS_GETKEY,  0x00A2E2	; next physical key event, R6 (0 = none)
	.equ OS_GETBTN,  0x0099A6	; next button event, R6 = {01 press / FF release, button}, 0 = none
	.equ OS_NOTE,    0x011868	; arpeggiator note output {90|part, note, vel}
	.equ OS_TICK,    0x01936A	; rest of the arpeggiator tick
	.equ MODE,       0x05C6C4	; 1 program, 2 performance
	.equ OCTAVE,     0x05DDD8	; keyboard octave, 0x40 = centre
	.equ SELPART,    0x05C6FC	; part being edited
	.equ LEDS,       0x239700	; LED shadow, one byte per row
	.equ MAXT,       384
	.equ NEV,        256
	.equ NLANE,      8		; knobs per part
	.equ OS_PARAM,   0x00C564	; engine message for one part: ER6 = {B0|part, controller, value, 0}
	.equ OS_NRPN,    0x014564	; select NRPN r6h for part r6l
	.equ OS_KNOB,    0x0119EA	; rest of 'knob moved' (r6h value, r6l controller or 80|NRPN)
	.equ BTN_SOLO,   30
	.equ HOLDMS,     1000
	.equ PAGEMS,     300		; Latch held that long: show the looper page
	.equ OS_LOCAL,   0x00B6D2	; message from the keyboard's own wheels
	.equ OS_GETPOT,  0x009B20	; next pot event, ER6 = {0001, value, pot}, 0 = none
	.equ OS_LCD,     0x009FEA	; refresh the display
	.equ LCDBUF,     0x27F084	; what goes to the display: 2 lines of 22, then one byte
	.equ POT_DATA1,  0x20
	.equ POT_DATA2,  0x21
	.equ C_MOD,      0x101
	.equ C_BEND,     0x2E0
	.equ C_TOUCH,    0x2D0
	.equ NACT,       16
	.equ BTN_LATCH,  91
	.equ BTN_PART1,  24
	.equ BTN_PMUTE,  31

	.equ MSNOW,      0x039816	; millisecond counter
	.macro SAVEALL
	push.l	er6
	push.l	er5
	push.l	er4
	push.l	er3
	push.l	er2
	push.l	er1
	push.l	er0
	.endm
	.macro RESTALL
	pop.l	er0
	pop.l	er1
	pop.l	er2
	pop.l	er3
	pop.l	er4
	pop.l	er5
	pop.l	er6
	.endm

	.global my_getkey, my_event, my_tick, my_knob, my_wheel, my_pot, my_lcd
; ------------------------------------------------------------- keyboard
my_getkey:
	mov.b	@npend:24,r4l		; knob values waiting?
	beq	7f:16
	mov.l	@MSNOW:24,er4		; at most one every 3 ms: notes come first
	mov.l	@lastm:24,er5
	sub.l	er5,er4
	cmp.l	#3,er4
	bcs	7f:16
	SAVEALL
	jsr	@motion_out:24
	RESTALL
7:	jsr	@OS_GETKEY:24
	mov.w	r6,r6
	bne	1f:16
	mov.b	@ticking:24,r4l		; clock stopped while notes sound?
	beq	0f:16
	mov.l	@MSNOW:24,er5
	mov.l	@lastms:24,er4
	sub.l	er4,er5
	cmp.l	#250,er5
	bls	0f:16
	SAVEALL
	sub.b	r0l,r0l
	mov.b	r0l,@ticking:24
	jsr	@hush:24
	RESTALL
0:	sub.w	r6,r6
	rts
1:	SAVEALL
	mov.b	@state:24,r0l
	beq	9f:16
	mov.w	r6,r0			; r0h velocity / bit 7 release, r0l key
	mov.b	@OCTAVE:24,r1l
	add.b	#-64,r1l
	mov.b	#12,r2l
	mulxs.b	r2l,r1
	sub.b	r2h,r2h
	mov.b	r0l,r2l
	add.w	r2,r1
	cmp.w	#127,r1
	bhi	9f:16			; also catches negative notes
	btst	#7,r0h
	bne	2f:16
	jsr	@rec_on:24
	bra	9f:16
2:	jsr	@rec_off:24
9:	RESTALL
	rts

; r1l note, r0h velocity
rec_on:
	mov.b	@SELPART:24,r2l
	mov.b	@rpart:24,r2h
	cmp.b	r2l,r2h
	beq	1f:16
	rts
1:	mov.b	r2l,r3l
	jsr	@grid_of:24
	mov.b	@state:24,r2l
	cmp.b	#1,r2l
	bne	3f:16
	; first note of a take: free-running position unless loops already play
	jsr	@any_loop:24
	bne	1f:16
	sub.w	r2,r2
	mov.w	r2,@pos:24
1:	mov.w	@pos:24,r2
	mov.w	r2,@startp:24
	jsr	@quant:24
	mov.w	r2,@startq:24
	sub.w	r2,r2
	mov.w	r2,@elap:24
	mov.b	#2,r2l
	mov.b	r2l,@state:24
3:	jsr	@rec_events:24		; er3 = events of the recorded part, er4 -> count
	sub.w	e5,e5
	mov.w	@er4,r5
	cmp.w	#NEV,r5
	bcc	9f:16
	mov.w	r5,r2
	inc.w	#1,r2
	mov.w	r2,@er4
	shll.l	er5
	shll.l	er5
	shll.l	er5
	add.l	er5,er3
	mov.w	@startp:24,r2
	mov.w	@elap:24,e2
	add.w	e2,r2
	mov.w	r2,@(2,er3)		; raw time
	mov.b	@state:24,r5l
	cmp.b	#3,r5l
	beq	4f:16
	jsr	@quant:24
	mov.w	@startq:24,e2
	sub.w	e2,r2
	bra	5f:16
4:	mov.w	@pos:24,r2		; layer: place in the running loop
	mov.w	r2,r5
	jsr	@quant:24
	cmp.w	r5,r2
	bls	41f:16
	bset	#7,r0h			; ahead of now: do not play it twice
41:	push.l	er4
	push.l	er3
	mov.b	@rpart:24,r3l
	jsr	@len_ptr:24
	mov.w	@er4,r5
	pop.l	er3
	pop.l	er4
	sub.w	e2,e2
	divxu.w	r5,er2
	mov.w	e2,r2
5:	mov.w	r2,@er3			; quantised offset from the take start
	mov.b	r1l,@(4,er3)
	mov.b	r0h,@(5,er3)
	sub.w	r2,r2
	mov.w	r2,@(6,er3)		; duration 0 = still held
9:	rts

rec_off:
	mov.b	@state:24,r2l
	cmp.b	#2,r2l
	bcs	9f:16
	jsr	@rec_events:24
	mov.w	@er4,r5
	beq	9f:16
1:	mov.w	@(6,er3),r2
	bne	2f:16
	mov.b	@(4,er3),r2l
	cmp.b	r1l,r2l
	bne	2f:16
	jsr	@close_ev:24
2:	adds	#4,er3
	adds	#4,er3
	dec.w	#1,r5
	bne	1b:16
9:	rts

; er3 event: duration = now - raw, at least 3 ticks
close_ev:
	mov.w	@startp:24,r2
	mov.w	@elap:24,e2
	add.w	e2,r2
	mov.w	@(2,er3),e2
	sub.w	e2,r2
	cmp.w	#3,r2
	bcc	1f:16
	mov.w	#3,r2
1:	push.l	er4
	push.l	er3
	mov.b	@rpart:24,r3l
	jsr	@len_ptr:24
	mov.w	@er4,e2			; no longer than the loop, when it has a length
	beq	2f:16
	cmp.w	e2,r2
	bcs	2f:16
	mov.w	e2,r2
	dec.w	#1,r2
2:	pop.l	er3
	pop.l	er4
	mov.w	r2,@(6,er3)
	rts

; r2 = nearest step of the grid qg (0 = free)
quant:
	push.l	er4
	mov.w	@qg:24,r4
	beq	9f:16
	mov.w	r4,e4
	shlr.w	e4
	add.w	e4,r2
	sub.w	e2,e2
	divxu.w	r4,er2
	sub.w	e2,e2
	mulxu.w	r4,er2
9:	pop.l	er4
	rts

; r3l part: qg = its grid
grid_of:
	push.l	er4
	sub.l	er4,er4
	mov.b	r3l,r4l
	add.l	#qset,er4
	mov.b	@er4,r4l
	sub.b	r4h,r4h
	mov.w	r4,@qg:24
	pop.l	er4
	rts

; r3l part, r1l new grid: every note of its loop moves to it, from where it was really played
set_grid:
	sub.l	er4,er4
	mov.b	r3l,r4l
	add.l	#qset,er4
	mov.b	@er4,r1h
	cmp.b	r1h,r1l
	beq	9f:16
	mov.b	@state:24,r1h		; not in the middle of a first take
	cmp.b	#2,r1h
	bne	1f:16
	mov.b	@rpart:24,r1h
	cmp.b	r1h,r3l
	beq	9f:16
1:	mov.b	r1l,@er4
	jsr	@grid_of:24
	jsr	@len_ptr:24
	mov.w	@er4,r1
	beq	9f:16
	jsr	@part_events:24
	mov.w	@er4,r5
	beq	9f:16
2:	mov.w	@(2,er3),r2
	sub.w	e2,e2
	divxu.w	r1,er2
	mov.w	e2,r2
	jsr	@quant:24
	sub.w	e2,e2
	divxu.w	r1,er2
	mov.w	e2,@er3
	adds	#4,er3
	adds	#4,er3
	dec.w	#1,r5
	bne	2b:16
9:	rts

; er3 = events of rec part, er4 = &count
rec_events:
	mov.b	@rpart:24,r3l
; r3l = part
part_events:
	sub.w	e4,e4
	sub.b	r4h,r4h
	mov.b	r3l,r4l
	shll.b	r4l
	sub.b	r3h,r3h
	mov.w	#(NEV*8),e3
	mulxu.w	e3,er3
	add.l	#events,er3
	add.l	#count,er4
	rts

; Z clear when at least one loop exists
any_loop:
	jsr	@sum_len:24
	mov.b	@lsum+1:24,r2l
	rts
; lsum = 1 when at least one loop exists
sum_len:
	push.l	er0
	push.l	er1
	push.l	er2
	mov.l	#length,er1
	mov.b	#6,r2l
	sub.b	r2h,r2h
1:	mov.w	@er1+,r0
	beq	2f:16
	mov.b	#1,r2h
2:	dec.b	r2l
	bne	1b:16
	mov.b	r2h,@lsum+1:24
	pop.l	er2
	pop.l	er1
	pop.l	er0
	rts

; wheels to rest for all six parts
rest_all:
	mov.b	#5,r3l
1:	jsr	@hands_off:24
	dec.b	r3l
	bpl	1b:16
	rts

; every sounding loop note off (clock stopped, for instance)
hush:
	sub.b	r3l,r3l
1:	jsr	@quiet:24
	inc.b	r3l
	cmp.b	#6,r3l
	bcs	1b:16
	rts

; ------------------------------------------------------------- buttons
my_event:
	jsr	@holding:24
	jsr	@paging:24
	mov.b	@pend:24,r6l
	beq	1f:16
	sub.b	r6l,r6l
	mov.b	r6l,@pend:24
	mov.w	#(0xFF00+BTN_LATCH),r6
	rts
1:	jsr	@OS_GETBTN:24
	mov.w	r6,r6
	bne	2f:16
	rts
2:	SAVEALL		; stacked ER6 can be edited through er0
	mov.l	er7,er0
	mov.b	@MODE:24,r1l
	cmp.b	#2,r1l
	beq	3f:16
	sub.b	r1l,r1l
	mov.b	r1l,@latch:24
	mov.b	#0xFF,r1l
	mov.b	r1l,@holdbtn:24
	bra	pass:16
3:	cmp.b	#1,r6h			; release of a held button
	beq	32f:16
	mov.b	@holdbtn:24,r1l
	cmp.b	r1l,r6l
	bne	32f:16
	mov.b	#0xFF,r1l
	mov.b	r1l,@holdbtn:24
32:	cmp.b	#BTN_LATCH,r6l
	bne	4f:16
	cmp.b	#1,r6h
	bne	31f:16
	mov.b	#1,r1l			; Latch down: wait and see
	mov.b	r1l,@latch:24
	mov.l	@MSNOW:24,er5
	mov.l	er5,@latcht:24
	sub.b	r1l,r1l
	mov.b	r1l,@used:24
	bra	swallow:16
31:	mov.b	@latch:24,r1l
	beq	pass:16
	sub.b	r1l,r1l
	mov.b	r1l,@latch:24
	mov.b	@used:24,r1l
	bne	swallow:16
	mov.b	#1,r1l			; plain Latch tap: replay press, then release
	mov.b	r1l,@pend:24
	mov.w	#(0x0100+BTN_LATCH),r1
	mov.w	r1,@(26,er0)
	bra	pass:16
4:	cmp.b	#1,r6h
	beq	5f:16
	mov.b	@swbtn:24,r1l		; release of a button whose press was swallowed
	cmp.b	r1l,r6l
	bne	pass:16
	mov.b	#0xFF,r1l
	mov.b	r1l,@swbtn:24
	bra	swallow:16
5:	mov.b	@latch:24,r1l
	beq	pass:16
	cmp.b	#BTN_PMUTE,r6l
	bne	6f:16
	mov.b	r1l,@used:24
	jsr	@hold_start:24
	push.w	r6
	mov.b	@SELPART:24,r3l
	jsr	@toggle:24
	pop.w	r6
	bra	swpress:16
6:	cmp.b	#BTN_SOLO,r6l
	bne	61f:16
	mov.b	r1l,@used:24
	push.w	r6
	jsr	@undo:24
	pop.w	r6
	bra	swpress:16
61:	cmp.b	#BTN_PART1,r6l
	bcs	pass:16
	cmp.b	#(BTN_PART1+5),r6l
	bhi	pass:16
	mov.b	r1l,@used:24
	push.w	r6
	add.b	#-BTN_PART1,r6l
	mov.b	r6l,r3l
	jsr	@len_ptr:24
	mov.w	@er4,r1
	beq	62f:16
	add.b	#BTN_PART1,r6l
	jsr	@hold_start:24		; a loop is there: holding erases it
62:	jsr	@combo:24
	pop.w	r6
	mov.b	r6l,r1l
	add.b	#-BTN_PART1,r1l
	mov.b	@SELPART:24,r2l
	cmp.b	r1l,r2l
	bne	pass:16			; let the OS select that part
swpress:
	mov.b	r6l,@swbtn:24
swallow:
	mov.l	er7,er0
	sub.l	er1,er1
	mov.l	er1,@(24,er0)
pass:	RESTALL
	rts

; the looper page lives as long as Latch is held
paging:
	SAVEALL
	mov.b	@latch:24,r0l
	mov.b	@page:24,r0h
	bne	2f:16
	mov.b	r0l,r0l
	beq	9f:16
	mov.l	@MSNOW:24,er1
	mov.l	@latcht:24,er2
	sub.l	er2,er1
	cmp.l	#PAGEMS,er1
	bcs	9f:16
	mov.b	#1,r0h			; looking is not tapping: Latch itself stays as it was
	mov.b	r0h,@page:24
	mov.b	r0h,@used:24
	bra	3f:16
2:	mov.b	r0l,r0l
	bne	4f:16
	mov.b	r0l,@page:24		; released: the OS page comes back
	bra	3f:16
4:	mov.l	@MSNOW:24,er1
	mov.l	@paget:24,er2
	sub.l	er2,er1
	cmp.l	#150,er1
	bcs	9f:16
3:	mov.l	@MSNOW:24,er1
	mov.l	er1,@paget:24
	jsr	@OS_LCD:24
9:	RESTALL
	rts

; display refresh, in place of the OS routine when the looper page is on
my_lcd:
	push.w	r4
	push.l	er1
	push.l	er0
	mov.b	@page:24,r4l
	bne	1f:16
	jmp	@(OS_LCD+10):24
1:	push.l	er2
	push.l	er3
	mov.l	#text,er5
	mov.l	#LCDBUF,er6
	mov.b	#44,r0l
2:	mov.b	@er5+,r0h
	mov.b	r0h,@er6
	adds	#1,er6
	dec.b	r0l
	bne	2b:16
	mov.b	@SELPART:24,r3l
	cmp.b	#6,r3l
	bcc	3f:16
	mov.b	r3l,r0l
	add.b	#0x31,r0l
	mov.b	r0l,@LCDBUF+5:24
	jsr	@grid_of:24
	mov.w	@qg:24,r0
	mov.l	#t_free,er5
	mov.w	r0,r0
	beq	31f:16
	mov.l	#t_16,er5
	cmp.w	#6,r0
	beq	31f:16
	mov.l	#t_8,er5
31:	mov.l	@er5,er0
	mov.l	er0,@LCDBUF+16:24
3:	mov.b	#5,r3l
4:	jsr	@symbol:24
	mov.b	r3l,r1l
	shll.b	r1l
	add.b	r3l,r1l
	sub.b	r1h,r1h
	extu.l	er1
	add.l	#(LCDBUF+23),er1
	mov.b	r0l,@er1
	dec.b	r3l
	bpl	4b:16
	pop.l	er3
	pop.l	er2
	jmp	@0x00A0E6:24

; r3l part -> r0l what its loop is doing
symbol:
	mov.b	@state:24,r0h
	beq	1f:16
	mov.b	@rpart:24,r1l
	cmp.b	r1l,r3l
	bne	1f:16
	mov.b	#'?',r0l
	cmp.b	#1,r0h
	beq	9f:16
	mov.b	#'R',r0l
9:	rts
1:	jsr	@len_ptr:24
	mov.b	#'-',r0l
	mov.w	@er4,r1
	beq	9b:16
	jsr	@mute_ptr:24
	mov.b	#'x',r0l
	mov.b	@er4,r1l
	bne	9b:16
	mov.b	#'>',r0l
	rts

; pots: while Latch is held, either data knob sets the grid of the selected part
my_pot:
	jsr	@OS_GETPOT:24
	mov.w	e6,e6
	bne	1f:16
	rts
1:	mov.b	@latch:24,r5l
	beq	8f:16
	cmp.b	#POT_DATA1,r6l
	beq	2f:16
	cmp.b	#POT_DATA2,r6l
	beq	2f:16
8:	rts
2:	SAVEALL
	mov.b	#0,r1l
	cmp.b	#85,r6h
	bcs	3f:16
	mov.b	#6,r1l
	cmp.b	#171,r6h
	bcs	3f:16
	mov.b	#12,r1l
3:	mov.b	@SELPART:24,r3l
	cmp.b	#6,r3l
	bcc	4f:16
	jsr	@set_grid:24
4:	mov.b	#1,r0l
	mov.b	r0l,@used:24
	mov.b	r0l,@page:24
	RESTALL
	bra	my_pot:16

; r6l button
hold_start:
	mov.b	r6l,@holdbtn:24
	mov.l	@MSNOW:24,er5
	mov.l	er5,@holdt:24
	rts

; button held for a second: erase
holding:
	mov.b	@holdbtn:24,r6l
	cmp.b	#0xFF,r6l
	beq	9f:16
	push.l	er5
	push.l	er4
	mov.l	@MSNOW:24,er5
	mov.l	@holdt:24,er4
	sub.l	er4,er5
	cmp.l	#HOLDMS,er5
	pop.l	er4
	pop.l	er5
	bcs	9f:16
	SAVEALL
	mov.b	#0xFF,r0l
	mov.b	r0l,@holdbtn:24
	cmp.b	#BTN_PMUTE,r6l
	bne	1f:16
	jsr	@clear_all:24
	bra	3f:16
1:	add.b	#-BTN_PART1,r6l
	mov.b	r6l,r3l
	mov.b	@state:24,r1l
	beq	2f:16
	mov.b	@rpart:24,r2l
	cmp.b	r2l,r3l
	bne	2f:16
	sub.b	r1l,r1l
	mov.b	r1l,@state:24
2:	jsr	@clear_part:24
3:	RESTALL
9:	rts

; r3l part -> er4 = &muted[part]
mute_ptr:
	sub.l	er4,er4
	mov.b	r3l,r4l
	add.l	#muted,er4
	rts

; r3l part: silence or restart its loop
toggle:
	jsr	@len_ptr:24
	mov.w	@er4,r1
	beq	9f:16
	jsr	@mute_ptr:24
	mov.b	@er4,r1l
	xor.b	#1,r1l
	mov.b	r1l,@er4
	beq	9f:16
	jsr	@hands_off:24
	jmp	@quiet:24
9:	rts

; r3l part: wheels and knobs moved by the loop back to rest; all are sent again when it resumes
hands_off:
	SAVEALL
	mov.b	r3l,@hpart:24
	jsr	@lane_ptr:24
	sub.l	er4,er4
	mov.b	r3l,r4l
	mov.b	@hpart:24,r4l
	shll.b	r4l
	shll.b	r4l
	shll.b	r4l
	add.l	#lastv,er4
	mov.b	#NLANE,r2l
1:	mov.w	@er3+,r0
	mov.b	#0xFF,r1l
	mov.b	r1l,@er4
	mov.b	r1l,@(6*NLANE,er4)
	adds	#1,er4
	mov.b	#0,r1h
	cmp.w	#C_MOD,r0
	beq	2f:16
	cmp.w	#C_TOUCH,r0
	beq	2f:16
	mov.b	#0x40,r1h
	cmp.w	#C_BEND,r0
	beq	2f:16
	mov.w	r0,r0
	beq	3f:16
	mov.b	@(12*NLANE-1,er4),r1h	; a knob goes back to where it was before the loop moved it
2:	SAVEALL
	mov.w	r0,e0
	mov.b	@hpart:24,r0h
	jsr	@param:24
	RESTALL
3:	dec.b	r2l
	bne	1b:16
	RESTALL
	rts

; r3l = part. Empty: arm. Recording: close. Loop: start or stop a layer.
combo:
	mov.b	r3l,@tpart:24
	mov.b	@state:24,r1l
	beq	2f:16
	mov.b	@rpart:24,r2l
	push.w	r2
	jsr	@stop_rec:24
	pop.w	r2
	mov.b	@tpart:24,r3l
	cmp.b	r3l,r2l
	beq	9f:16
2:	mov.b	@tpart:24,r3l
	mov.b	r3l,@rpart:24
	jsr	@len_ptr:24
	mov.w	@er4,r1
	bne	3f:16
	jsr	@forget:24		; empty: arm
	jsr	@blend:24
	mov.b	@rpart:24,r1l
	mov.b	r1l,@upart:24
	mov.b	#1,r1l
	mov.b	r1l,@utype:24
	mov.b	r1l,@state:24
9:	rts
3:	jsr	@blend:24		; layer
	jsr	@snapshot:24
	sub.w	r1,r1
	mov.w	r1,@elap:24
	mov.b	r1l,@touched:24
	mov.w	@pos:24,r1
	mov.w	r1,@startp:24
	mov.b	@rpart:24,r3l
	jsr	@mute_ptr:24
	sub.b	r1l,r1l
	mov.b	r1l,@er4
	mov.b	#3,r1l
	mov.b	r1l,@state:24
	rts

; end whatever is being recorded
stop_rec:
	mov.b	@state:24,r1l
	cmp.b	#2,r1l
	bne	1f:16
	mov.b	#1,r1h
	jmp	@finish:24
1:	bcs	4f:16
	jsr	@rec_events:24		; layer: close the notes still held
	mov.w	@er4,r5
	beq	4f:16
2:	mov.w	@(6,er3),r2
	bne	3f:16
	jsr	@close_ev:24
3:	adds	#4,er3
	adds	#4,er3
	dec.w	#1,r5
	bne	2b:16
4:	sub.b	r1l,r1l
	mov.b	r1l,@state:24
	rts

; keep what undo needs: note count (layers only append) and the knob lanes
snapshot:
	mov.b	@rpart:24,r3l
	mov.b	r3l,@upart:24
	jsr	@part_events:24
	mov.w	@er4,r1
	mov.w	r1,@ucount:24
	mov.b	#2,r1l
	mov.b	r1l,@utype:24
	jsr	@lane_of:24
	mov.l	#ucode,er4
	mov.w	#(NLANE/2),r1
	jsr	@copy:24
	mov.l	er5,er3
	mov.l	#ulanes,er4
	mov.w	#(NLANE*MAXT/4),r1
; r1 long words from er3 to er4
copy:	mov.l	@er3+,er2
	mov.l	er2,@er4
	adds	#4,er4
	dec.w	#1,r1
	bne	copy:16
	rts

undo:
	jsr	@stop_rec:24
	mov.b	@utype:24,r1l
	beq	9f:16
	mov.b	@upart:24,r3l
	cmp.b	#1,r1l
	beq	clear_part:16
	push.w	r3
	jsr	@part_events:24
	mov.w	@ucount:24,r1
	mov.w	r1,@er4
	mov.b	@upart:24,r3l
	jsr	@hands_off:24
	jsr	@lane_of:24
	mov.l	er3,er4
	mov.l	#ucode,er3
	mov.w	#(NLANE/2),r1
	jsr	@copy:24
	mov.l	er5,er4
	mov.l	#ulanes,er3
	mov.w	#(NLANE*MAXT/4),r1
	jsr	@copy:24
	sub.b	r1l,r1l
	mov.b	r1l,@utype:24
	pop.w	r3
	jmp	@quiet:24
9:	rts

; er3 = lane codes, er5 = lane values, of the undo part / part r3l
lane_of:
	mov.b	@upart:24,r3l
lane_ptr:
	sub.b	r3h,r3h
	sub.w	e3,e3
	mov.l	er3,er5
	mov.w	#(NLANE*MAXT),e3
	mulxu.w	e3,er5
	add.l	#lanes,er5
	extu.l	er3
	shll.l	er3
	shll.l	er3
	shll.l	er3
	shll.l	er3
	add.l	#lcode,er3
	rts

; r3l part -> er4 = &length[part]
len_ptr:
	sub.l	er4,er4
	mov.b	r3l,r4l
	shll.l	er4
	add.l	#length,er4
	rts

clear_all:
	sub.b	r1l,r1l
	mov.b	r1l,@state:24
	mov.b	#5,r3l
1:	push.w	r3
	jsr	@clear_part:24
	pop.w	r3
	dec.b	r3l
	bpl	1b:16
	rts

; r3l part: no length, no notes, no knobs, not muted
forget:
	jsr	@hands_off:24
	push.w	r3
	jsr	@len_ptr:24
	sub.l	er1,er1
	mov.w	r1,@er4
	jsr	@mute_ptr:24
	mov.b	r1l,@er4
	mov.b	r1l,@touched:24
	jsr	@part_events:24
	mov.w	r1,@er4
	pop.w	r3
	push.w	r3
	jsr	@lane_ptr:24
	mov.b	#(NLANE/2),r2l
1:	mov.l	er1,@er3
	adds	#4,er3
	dec.b	r2l
	bne	1b:16
	pop.w	r3
	rts

; r3l part: silence and forget
clear_part:
	push.w	r3
	jsr	@forget:24
	mov.b	@utype:24,r1l
	beq	1f:16
	mov.b	@upart:24,r1h
	pop.w	r3
	push.w	r3
	cmp.b	r1h,r3l
	bne	1f:16
	sub.b	r1l,r1l
	mov.b	r1l,@utype:24
1:	pop.w	r3
	mov.b	r3l,r3l
; r3l part: all its loop notes off
quiet:
	jsr	@act_ptr:24		; er2 = active notes
	mov.b	#NACT,r1l
1:	mov.w	@(2,er2),r0
	beq	2f:16
	sub.w	r0,r0
	mov.w	r0,@(2,er2)
	mov.b	@er2,r1h
	mov.b	#0,r0h
	jsr	@send:24
2:	adds	#4,er2
	dec.b	r1l
	bne	1b:16
	rts

; r3l part -> er2
act_ptr:
	sub.l	er2,er2
	mov.b	r3l,r2l
	shll.l	er2
	shll.l	er2
	shll.l	er2
	shll.l	er2
	shll.l	er2
	shll.l	er2
	add.l	#active,er2
	rts

; part r3l, note r1h, velocity r0h (0 = off). Keeps everything.
send:
	push.l	er4
	push.l	er5
	push.l	er6
	mov.b	r3l,r6h
	or.b	#0x90,r6h
	mov.b	r1h,r6l
	mov.w	r6,e6
	mov.b	r0h,r6h
	sub.b	r6l,r6l
	jsr	@OS_NOTE:24
	pop.l	er6
	pop.l	er5
	pop.l	er4
	rts

; part r3l, note r1h, velocity r0h, duration e0
play:
	push.l	er2
	push.l	er4
	push.l	er5
	jsr	@act_ptr:24
	sub.l	er5,er5			; free slot
	mov.b	#NACT,r4l
1:	mov.w	@(2,er2),e4
	bne	2f:16
	mov.l	er2,er5
	bra	3f:16
2:	mov.b	@er2,r4h
	cmp.b	r1h,r4h
	bne	3f:16
	mov.l	er2,er5			; same note still sounding: restart it
	push.w	r0
	mov.b	#0,r0h
	jsr	@send:24
	pop.w	r0
	bra	4f:16
3:	adds	#4,er2
	dec.b	r4l
	bne	1b:16
	mov.l	er5,er5
	beq	9f:16
4:	mov.b	r1h,@er5
	mov.w	e0,@(2,er5)
	jsr	@send:24
9:	pop.l	er5
	pop.l	er4
	pop.l	er2
	rts

; Close the take. r1h = 1 when asked by hand, 0 when the 4 bars are full.
finish:
	sub.b	r2l,r2l
	mov.b	r2l,@state:24
	mov.w	@elap:24,r2
	mov.w	#96,e1
	cmp.w	#108,r2
	bls	1f:16
	mov.w	#192,e1
	cmp.w	#216,r2
	bls	1f:16
	mov.w	#MAXT,e1
1:	mov.b	r1h,r1l
	sub.b	r1h,r1h
	add.w	r1,r2
	sub.w	e1,r2
	bpl	2f:16
	sub.w	r2,r2
2:	mov.w	r2,@late:24		; events before this offset are already due
	mov.w	e1,@newlen:24
	mov.b	@rpart:24,r3l
	jsr	@len_ptr:24
	push.l	er4
	mov.b	r3l,@tp2:24
	jsr	@part_events:24
	mov.w	@er4,r5
	pop.l	er4
	mov.w	r5,r5
	beq	9f:16
3:	mov.w	@(6,er3),r2
	bne	4f:16
	jsr	@close_ev:24
4:	mov.w	@newlen:24,e1
	mov.w	@(6,er3),r2
	cmp.w	e1,r2
	bcs	5f:16
	mov.w	e1,r2
	dec.w	#1,r2
	mov.w	r2,@(6,er3)
5:	mov.w	@er3,r2
	cmp.w	e1,r2
	bcs	6f:16
	sub.b	r1l,r1l			; beyond the loop end: drop
	mov.b	r1l,@(5,er3)
	bra	8f:16
6:	push.w	r2
	mov.w	@startq:24,e0
	add.w	e0,r2
	sub.w	e2,e2
	divxu.w	e1,er2
	mov.w	e2,@er3			; place in the loop
	pop.w	r2
	mov.w	@late:24,e0
	cmp.w	e0,r2
	bcc	8f:16
	mov.b	@(4,er3),r1h
	mov.b	@(5,er3),r0h
	mov.w	@(6,er3),e0
	push.l	er3
	mov.b	@tp2:24,r3l
	jsr	@play:24
	pop.l	er3
8:	adds	#4,er3
	adds	#4,er3
	dec.w	#1,r5
	bne	3b:16
	jsr	@fold:24
	mov.b	@rpart:24,r3l
	jsr	@len_ptr:24
	mov.w	@newlen:24,e1
	mov.w	e1,@er4
9:	rts

; knob lanes were written along the 4-bar line: wrap them into the loop, oldest first
fold:
	mov.w	@newlen:24,e1
	cmp.w	#MAXT,e1
	beq	9f:16
	mov.b	@rpart:24,r3l
	jsr	@lane_ptr:24
	mov.b	#NLANE,r1h
1:	mov.w	@er3,r2
	beq	8f:16
	push.l	er3
	push.l	er5
	mov.l	er5,er3			; lane -> tmp, lane emptied
	mov.l	#tmp,er4
	mov.w	#MAXT,r0
2:	mov.b	@er3,r2l
	mov.b	r2l,@er4
	mov.b	#0xFF,r2l
	mov.b	r2l,@er3
	adds	#1,er3
	adds	#1,er4
	dec.w	#1,r0
	bne	2b:16
	mov.w	@startp:24,r2
	mov.w	@elap:24,r0
	inc.w	#1,r0
3:	cmp.w	#MAXT,r2
	bcs	4f:16
	sub.w	r2,r2
4:	sub.l	er4,er4
	mov.w	r2,r4
	add.l	#tmp,er4
	mov.b	@er4,r1l
	bmi	6f:16
	sub.l	er4,er4
	mov.w	r2,r4
5:	cmp.w	e1,r4
	bcs	51f:16
	sub.w	e1,r4
	bra	5b:16
51:	add.l	er5,er4
	mov.b	r1l,@er4
6:	inc.w	#1,r2
	dec.w	#1,r0
	bne	3b:16
	pop.l	er5
	pop.l	er3
8:	adds	#2,er3
	add.l	#MAXT,er5
	dec.b	r1h
	bne	1b:16
9:	rts

; ------------------------------------------------------------- knobs
; the OS reports every sound parameter moved by hand here
my_knob:
	SAVEALL
	btst	#7,r6h			; global settings are left alone
	bne	9f:16
	mov.b	r6l,r1l
	mov.b	#1,r1h			; code = 1xx
	mov.b	@state:24,r0l
	cmp.b	#2,r0l
	bcs	1f:16
	jsr	@store:24
	bra	9f:16
1:	jsr	@rebase:24
9:	RESTALL
	push.w	r2			; the instructions the hook replaced
	push.w	r3
	jmp	@OS_KNOB:24

; wheels and aftertouch of the keyboard: er6 = {status, d1, d2, x}
my_wheel:
	SAVEALL
	mov.b	@state:24,r0l
	cmp.b	#2,r0l
	bcs	9f:16
	mov.w	e6,r1			; r1h status, r1l d1; r6h d2
	and.b	#0xF0,r1h
	cmp.b	#0xB0,r1h
	bne	1f:16
	cmp.b	#1,r1l
	bne	9f:16
	mov.w	#C_MOD,r1
	bra	3f:16
1:	cmp.b	#0xE0,r1h
	bne	2f:16
	mov.w	#C_BEND,r1
	bra	3f:16
2:	cmp.b	#0xD0,r1h
	bne	9f:16
	mov.b	r1l,r6h
	mov.w	#C_TOUCH,r1
3:	and.b	#0x7F,r6h
	jsr	@store:24
9:	RESTALL
	jmp	@OS_LOCAL:24

; lane r0l of the recorded part -> er4
base_ptr:
	mov.b	@rpart:24,r4l
	shll.b	r4l
	shll.b	r4l
	shll.b	r4l
	add.b	r0l,r4l
	sub.b	r4h,r4h
	extu.l	er4
	add.l	#lbase,er4
	rts

; r1 code, r6h value: a knob moved by hand outside a take becomes the new rest value
rebase:
	mov.b	@SELPART:24,r3l
	cmp.b	#6,r3l
	bcc	9f:16
	mov.b	r3l,r2l
	shll.b	r2l
	shll.b	r2l
	shll.b	r2l
	jsr	@lane_ptr:24
	mov.b	#NLANE,r2h
1:	mov.w	@er3+,r4
	cmp.w	r1,r4
	beq	2f:16
	inc.b	r2l
	dec.b	r2h
	bne	1b:16
9:	rts
2:	sub.l	er4,er4
	mov.b	r2l,r4l
	add.l	#lbase,er4
	mov.b	r6h,@er4
	rts

; code r1, value r6h: into the lane of the part being recorded
store:
	mov.b	@SELPART:24,r3l
	mov.b	@rpart:24,r3h
	cmp.b	r3l,r3h
	bne	9f:16
	mov.w	r1,@code:24
	mov.w	@pos:24,r2
	sub.w	e2,e2
	jsr	@len_ptr:24
	mov.w	@er4,r1
	beq	1f:16
	divxu.w	r1,er2
	mov.w	e2,r2
1:	extu.l	er2			; place in the lane
	jsr	@lane_ptr:24
	mov.w	@code:24,r1
	mov.b	#0,r0l
2:	mov.w	@er3,r4
	beq	3f:16
	cmp.w	r1,r4
	beq	3f:16
	adds	#2,er3
	add.l	#MAXT,er5
	inc.b	r0l
	cmp.b	#NLANE,r0l
	bcs	2b:16
	bra	9f:16			; eight knobs already
3:	mov.w	r4,r4
	bne	31f:16
	jsr	@base_ptr:24		; new knob: remember where it starts
	mov.b	r6h,@er4
31:	mov.b	@touched:24,r0h
	btst	r0l,r0h
	bne	5f:16
	bset	r0l,r0h			; first move in this take: start afresh
	mov.b	r0h,@touched:24
	mov.l	er5,er4
	mov.w	#(MAXT/4),e0
	push.l	er1
	mov.l	#0xFFFFFFFF,er1
4:	mov.l	er1,@er4
	adds	#4,er4
	dec.w	#1,e0
	bne	4b:16
	pop.l	er1
	mov.w	r1,@er3
5:	add.l	er2,er5
	mov.b	r6h,@er5
	mov.b	@rpart:24,r2l
	shll.b	r2l
	shll.b	r2l
	shll.b	r2l
	add.b	r0l,r2l
	sub.w	r1,r1
	mov.b	r2l,r1l
	extu.l	er1
	add.l	#lastv,er1
	mov.b	r6h,@er1
	mov.b	#0xFF,r2l
	add.l	#(6*NLANE),er1
	mov.b	r2l,@er1
9:	rts

; next waiting knob value to the engine, each knob in turn
motion_out:
	mov.l	@MSNOW:24,er4
	mov.l	er4,@lastm:24
	mov.b	@scan:24,r2l
	mov.b	#(6*NLANE),r2h
1:	inc.b	r2l
	cmp.b	#(6*NLANE),r2l
	bcs	2f:16
	sub.b	r2l,r2l
2:	sub.l	er4,er4
	mov.b	r2l,r4l
	add.l	#pendv,er4
	mov.b	@er4,r1h
	bmi	3f:16
	mov.b	#0xFF,r1l
	mov.b	r1l,@er4
	bra	4f:16
3:	dec.b	r2h
	bne	1b:16
	sub.b	r1l,r1l			; none left
	mov.b	r1l,@npend:24
	rts
4:	mov.b	r2l,@scan:24
	sub.l	er4,er4
	mov.b	r2l,r4l
	shll.l	er4
	add.l	#lcode,er4
	mov.w	@er4,r0
	beq	10f:16			; erased meanwhile
	mov.w	r0,e0
	mov.b	r2l,r0h
	shlr.b	r0h
	shlr.b	r0h
	shlr.b	r0h
; one value to the engine: e0 code word, r0l code, r0h part, r1h value
param:
	mov.w	e0,r5
	mov.b	r5l,r0l
	cmp.b	#2,r5h
	beq	5f:16
	btst	#7,r0l
	beq	1f:16
	mov.b	r0l,r6h
	and.b	#0x7F,r6h
	mov.b	r0h,r6l
	push.l	er0
	push.l	er1
	jsr	@OS_NRPN:24
	pop.l	er1
	pop.l	er0
	mov.b	#6,r0l
1:	mov.b	r0h,r6h
	or.b	#0xB0,r6h
	mov.b	r0l,r6l
	mov.w	r6,e6
	mov.b	r1h,r6h
	sub.b	r6l,r6l
	mov.w	#0x0100,r5
	jmp	@OS_PARAM:24
5:	mov.b	r0h,r6h			; bend or aftertouch
	or.b	r0l,r6h
	cmp.b	#0xE0,r0l
	bne	6f:16
	mov.b	#0,r6l
	cmp.b	#0x7F,r1h
	bne	51f:16
	mov.b	r1h,r6l
51:	mov.w	r6,e6
	mov.b	r1h,r6h
	bra	7f:16
6:	mov.b	r1h,r6l
	mov.w	r6,e6
	mov.b	#0xFF,r6h
7:	mov.b	#0x80,r6l
	sub.w	r5,r5
	jmp	@OS_PARAM:24
10:	rts

; ------------------------------------------------------------- clock
my_tick:
	SAVEALL
	mov.l	@MSNOW:24,er0
	mov.l	er0,@lastms:24
	mov.b	#1,r0l
	mov.b	r0l,@ticking:24
	mov.b	@MODE:24,r0l
	cmp.b	#2,r0l
	beq	11f:16
	mov.b	@paused:24,r0l
	bne	12f:16
	mov.b	#1,r0l
	mov.b	r0l,@paused:24
	jsr	@stop_rec:24
	jsr	@hush:24
	jsr	@rest_all:24
	jsr	@lights:24
12:	mov.w	@pos:24,r0		; time goes on, so everything comes back in place
	inc.w	#1,r0
	cmp.w	#MAXT,r0
	bcs	13f:16
	sub.w	r0,r0
13:	mov.w	r0,@pos:24
	bra	8f:16
11:	mov.b	@paused:24,r0l
	beq	1f:16
	sub.b	r0l,r0l
	mov.b	r0l,@paused:24
	jsr	@rest_all:24
1:	; note lengths
	sub.b	r3l,r3l
2:	jsr	@act_ptr:24
	mov.b	#NACT,r4l
3:	mov.w	@(2,er2),r0
	beq	4f:16
	dec.w	#1,r0
	mov.w	r0,@(2,er2)
	bne	4f:16
	mov.b	@er2,r1h
	mov.b	#0,r0h
	jsr	@send:24
4:	adds	#4,er2
	dec.b	r4l
	bne	3b:16
	inc.b	r3l
	cmp.b	#6,r3l
	bcs	2b:16
	; position
	mov.w	@pos:24,r0
	inc.w	#1,r0
	cmp.w	#MAXT,r0
	bcs	5f:16
	sub.w	r0,r0
5:	mov.w	r0,@pos:24
	mov.b	@state:24,r0l
	cmp.b	#2,r0l
	bcs	6f:16
	mov.w	@elap:24,r0
	inc.w	#1,r0
	cmp.w	#(MAXT*128),r0
	bcs	61f:16
	sub.w	r0,r0
61:	mov.w	r0,@elap:24
	mov.b	@state:24,r1l
	cmp.b	#2,r1l
	bne	6f:16
	cmp.w	#MAXT,r0
	bcs	6f:16
	mov.b	#0,r1h
	jsr	@finish:24
	; playback
6:	sub.b	r3l,r3l
7:	jsr	@run_part:24
	inc.b	r3l
	cmp.b	#6,r3l
	bcs	7b:16
	jsr	@lights:24
8:	RESTALL
	push.l	er0			; the instruction the hook replaced
	jmp	@OS_TICK:24

; r3l part
run_part:
	jsr	@len_ptr:24
	mov.w	@er4,r1
	beq	9f:16
	mov.w	@pos:24,r2
	sub.w	e2,e2
	divxu.w	r1,er2			; e2 = place in this loop
	push.w	r3
	mov.b	r3l,@tp2:24
	jsr	@mute_ptr:24
	mov.b	@er4,r1l
	bne	8f:16
	; knobs
	push.l	er2
	jsr	@lane_ptr:24
	mov.w	e2,r2
	extu.l	er2
	add.l	er2,er5
	mov.b	#NLANE,r4l
11:	mov.w	@er3+,r1
	beq	13f:16
	mov.b	@er5,r0l
	bmi	13f:16
	mov.b	@tp2:24,r2l		; place = part * 8 + lane
	shll.b	r2l
	shll.b	r2l
	shll.b	r2l
	add.b	#NLANE,r2l
	sub.b	r4l,r2l
	sub.w	r1,r1
	mov.b	r2l,r1l
	extu.l	er1
	add.l	#lastv,er1
	mov.b	@er1,r2l
	cmp.b	r0l,r2l
	beq	13f:16			; not moving
	mov.b	r0l,@er1
	add.l	#(6*NLANE),er1
	mov.b	r0l,@er1
	mov.b	#1,r2l
	mov.b	r2l,@npend:24
13:	add.l	#MAXT,er5
	dec.b	r4l
	bne	11b:16
	pop.l	er2
	mov.b	@tp2:24,r3l
	jsr	@grid_of:24
	mov.w	@qg:24,r1
	beq	15f:16
	push.l	er2
	mov.w	e2,r2
	sub.w	e2,e2
	divxu.w	r1,er2
	mov.w	e2,r1
	pop.l	er2
	mov.w	r1,r1
	bne	8f:16			; between two steps: no note can start
15:	jsr	@part_events:24
	mov.w	@er4,r5
	beq	8f:16
1:	mov.w	@er3,r2
	cmp.w	e2,r2
	bne	2f:16
	mov.b	@(5,er3),r0h
	beq	2f:16
	bpl	14f:16
	and.b	#0x7F,r0h		; just played by hand: from the next turn on
	mov.b	r0h,@(5,er3)
	bra	2f:16
14:	mov.b	@(4,er3),r1h
	mov.w	@(6,er3),e0
	beq	2f:16			; still held
	push.l	er3
	mov.b	@tp2:24,r3l
	jsr	@play:24
	pop.l	er3
2:	adds	#4,er3
	adds	#4,er3
	dec.w	#1,r5
	bne	1b:16
8:	pop.w	r3
9:	rts

; ------------------------------------------------------------- lights
; keypad: upper row = block of 8 steps, lower row = step in the block
lights:
	jsr	@sum_len:24
	mov.b	@paused:24,r1h
	bne	21f:16
	mov.b	@lsum+1:24,r0l
	mov.b	@state:24,r0h
	mov.b	r0h,r1h
	or.b	r0l,r1h
	bne	2f:16
21:
	mov.b	@eng:24,r1l		; nothing left: give the keypad back
	beq	1f:16
	sub.b	r1l,r1l
	mov.b	r1l,@eng:24
	mov.b	@save5:24,r1h
	mov.b	#5,r1l
	jsr	@row:24
	mov.b	@save6:24,r1h
	mov.b	#6,r1l
	jsr	@row:24
1:	bra	blink:16
2:	mov.b	@eng:24,r1l
	bne	3f:16
	mov.b	#1,r1l
	mov.b	r1l,@eng:24
	mov.b	@LEDS+5:24,r1l
	mov.b	r1l,@save5:24
	mov.b	@LEDS+6:24,r1l
	mov.b	r1l,@save6:24
	bra	4f:16
3:	mov.w	@pos:24,r2
	sub.w	e2,e2
	mov.w	#6,e4
	divxu.w	e4,er2
	mov.w	e2,e2
	bne	blink:16			; only on a new step
4:	mov.b	#0,r1h
	mov.b	#0,r4h
	mov.b	@lsum+1:24,r0l
	bne	5f:16
	mov.b	@state:24,r0h
	cmp.b	#2,r0h
	bcs	6f:16			; armed and nothing playing: dark
5:	mov.w	@pos:24,r2
	sub.w	e2,e2
	mov.w	#6,e4
	divxu.w	e4,er2
	mov.b	r2l,r2h
	and.b	#7,r2l
	shlr.b	r2h
	shlr.b	r2h
	shlr.b	r2h
	mov.b	#0,r1h
	mov.b	#0,r4h
	bset	r2h,r1h
	bset	r2l,r4h
6:	mov.b	#5,r1l
	jsr	@row:24
	mov.b	r4h,r1h
	mov.b	#6,r1l
	jsr	@row:24
; part LED: quick blink = armed, slow blink = recording
blink:	mov.b	@state:24,r0h
	bne	1f:16
blend:	mov.b	@blsave:24,r0l		; put the OS state of that LED back
	beq	9f:16
	sub.b	r0l,r0l
	mov.b	r0l,@blsave:24
	mov.b	@blpart:24,r2l
	mov.b	@LEDS+3:24,r1h
	bclr	r2l,r1h
	mov.b	@blold:24,r0l
	btst	r2l,r0l
	beq	8f:16
	bset	r2l,r1h
8:	mov.b	#3,r1l
	jmp	@row:24
9:	rts
1:	mov.b	@blsave:24,r0l
	bne	2f:16
	mov.b	#1,r0l
	mov.b	r0l,@blsave:24
	mov.b	@rpart:24,r0l
	mov.b	r0l,@blpart:24
	mov.b	@LEDS+3:24,r0l
	mov.b	r0l,@blold:24
	sub.b	r0l,r0l
	mov.b	r0l,@blcnt:24
2:	mov.b	@blcnt:24,r0l
	inc.b	r0l
	mov.b	r0l,@blcnt:24
	cmp.b	#2,r0h
	bcc	3f:16
	shll.b	r0l			; armed: twice as fast
3:	mov.b	@LEDS+3:24,r1h
	mov.b	@blpart:24,r2l
	bset	r2l,r1h
	and.b	#15,r0l
	cmp.b	#8,r0l
	bcs	4f:16
	bclr	r2l,r1h
4:	mov.b	@LEDS+3:24,r0l
	cmp.b	r0l,r1h
	beq	9b:16
	mov.b	#3,r1l
	jmp	@row:24

; write LED row r1l with bits r1h, the way the OS does it
row:
	push.l	er0
	sub.l	er0,er0
	mov.b	r1l,r0l
	add.l	#LEDS,er0
	mov.b	r1h,@er0
	mov.b	r1h,@0xD3:8
	mov.b	r1l,r0l
	or.b	#0xC0,r0l
	mov.b	r0l,@0xD6:8
	bclr	#7,@0xD6:8
	bset	#7,@0xD6:8
	pop.l	er0
	rts

	.balign 4
text:	.ascii	"Part 1 Quantise 1/16  "
	.ascii	"1- 2- 3- 4- 5- 6-     "
	.balign 4
t_free:	.ascii	" Off"
t_16:	.ascii	"1/16"
t_8:	.ascii	" 1/8"
	.balign 1024		; variables away from the code (emulator requirement)
state:	.byte 0		; 0 idle, 1 armed, 2 recording, 3 adding a layer
rpart:	.byte 0
tpart:	.byte 0
tp2:	.byte 0
latch:	.byte 0
used:	.byte 0
pend:	.byte 0
swbtn:	.byte 0xFF
eng:	.byte 0
save5:	.byte 0
save6:	.byte 0
blsave:	.byte 0
blold:	.byte 0
blcnt:	.byte 0
blpart:	.byte 0
ticking: .byte 0
	.balign 2
	.global state, pos, length, count, events, active, eng, elap, rpart
pos:	.word 0
elap:	.word 0
startp:	.word 0
startq:	.word 0
late:	.word 0
newlen:	.word 0
lsum:	.word 0
	.balign 4
lastms:	.long 0
holdt:	.long 0
latcht:	.long 0
paget:	.long 0
lastm:	.long 0
holdbtn: .byte 0xFF
touched: .byte 0
upart:	.byte 0
utype:	.byte 0		; 0 nothing to undo, 1 first take, 2 layer
npend:	.byte 0
page:	.byte 0
paused:	.byte 0
hpart:	.byte 0
qset:	.byte 6,6,6,6,6,6
scan:	.byte 0
	.balign 2
ucount:	.word 0
qg:	.word 6
code:	.word 0
muted:	.space 6
	.balign 4
lastv:	.fill 6*NLANE,1,0xFF
pendv:	.fill 6*NLANE,1,0xFF
lbase:	.space 6*NLANE
	.balign 4
count:	.space 12
length:	.space 12
	.balign 4
lcode:	.space 6*NLANE*2
active:	.space 6*NACT*4
	.balign 4
	.global muted, lcode, lanes, touched, utype, npend, pendv, lastv, holdbtn, page, qset, paused
; Not in the OS file: only read once the counters above say so.
	.section .bss
	.balign 4
events:	.space 6*NEV*8
lanes:	.space 6*NLANE*MAXT
ulanes:	.space NLANE*MAXT
ucode:	.space NLANE*2
tmp:	.space MAXT
bssend:	.global bssend
