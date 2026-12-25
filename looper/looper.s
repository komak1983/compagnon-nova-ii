; Nova II looper and arpeggiator menu, fourth prototype. H8/300H, OS 2.0 addresses.
; Clock: 24 ticks per quarter note. 384 ticks = 4 bars = 64 sixteenth steps.
	.h8300h
	.section .text
	.equ OS_GETKEY,  0x00A2E2	; next physical key event, R6 (0 = none)
	.equ OS_GETBTN,  0x0099A6	; next button event, R6 = {01 press / FF release, button}, 0 = none
	.equ OS_NOTE,    0x011868	; arpeggiator note output {90|part, note, vel}
	.equ OS_TICK,    0x01936A	; rest of the arpeggiator tick
	.equ MODE,       0x05C6C4	; 1 program, 2 performance
	.equ OCTAVE,     0x05DDD8	; keyboard octave, 0x40 = centre
	.equ SELOSC,     0x05F361	; oscillator being edited, 0 to 2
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

	.equ BTN_ARPM,   81		; the arpeggiator's Menu button
	.equ BTN_NEXT,   87		; page buttons
	.equ BTN_PREV,   127
	.equ BTN_RANGE,  36
	.equ BTN_TUNE,   32
	.equ BTN_ASSIGN, 126
	.equ PROGARP,    0x05CC36	; sound of part 1, byte 240: arpeggiator settings; next part 0x11E further, 7th = Program mode
	.equ PARTARP,    0x05DC39	; part flags, bit 6: the part's own bank and pattern, in the next two bytes; next part 0x28 further
	.equ PARTFLG,    0x05C708	; bit 4: arpeggiator on; next part 0x2C further
	.equ ARPCHAN,    0x05E1C7	; arpeggiator MIDI channel; next part 0x58 further
	.equ LASTKNOB,   0x03A6FA	; code of the last knob value sent (0 = none)
	.equ OSMENU,     0x05F932	; not 0 while an OS menu is open, then +6 = its number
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

	.global my_getkey, my_event, my_tick, my_knob, my_wheel, my_pot, my_lcd, my_sysex, my_filt, my_filt2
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
1:	jsr	@step_key:24
	SAVEALL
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
	mov.b	#0xFF,r1l		; the step lights must look again
	mov.b	r1l,@stkey:24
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
lcd_late:
	mov.b	@ticked:24,r6h
	sub.b	r6l,r6l
	mov.b	r6l,@ticked:24
	mov.b	r6l,@inpot:24
	mov.b	@lcdlate:24,r6l
	beq	9f:16
	cmp.b	#1,r6l			; not on the very turn after a knob, a beat may be due, unless it has just come
	bne	0f:16
	mov.b	r6h,r6h
	bne	0f:16
	inc.b	r6l
	mov.b	r6l,@lcdlate:24
	rts
0:	push.l	er5
	push.l	er4
	mov.l	@MSNOW:24,er5
	mov.l	@lcdlast:24,er4
	sub.l	er4,er5
	pop.l	er4
	cmp.l	#LCDMAX,er5
	bcc	1f:16
	cmp.l	#LCDMS,er5
	bcs	8f:16
	mov.b	r6h,r6h
	beq	8f:16
1:	pop.l	er5
	jmp	@OS_LCD:24
8:	pop.l	er5
9:	rts
my_event:
	jsr	@lcd_late:24
	jsr	@mod_turn:24
	jsr	@bend_run:24
	jsr	@holding:24
	jsr	@paging:24
	SAVEALL
	jsr	@step_turn:24
	RESTALL
	mov.b	@pend:24,r6l
	beq	1f:16
	sub.b	r6l,r6l
	mov.b	r6l,@pend:24
	mov.w	#(0xFF00+BTN_LATCH),r6
	rts
1:	mov.b	@seqn:24,r6l		; presses played for the owner, to reach an OS page
	bne	seq_next:16
	jsr	@OS_GETBTN:24
	mov.w	r6,r6
	bne	2f:16
	rts
2:	SAVEALL		; stacked ER6 can be edited through er0
	jsr	@wheel_off:24
	jsr	@conn_btn:24
	jsr	@menu_btn:24
	mov.l	er7,er0
	mov.b	@mswal:24,r1l
	bne	swallow:16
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
	jsr	@one_mode:24
	mov.b	@latch:24,r0l
	mov.b	@page:24,r0h
	bne	2f:16
	mov.b	r0l,r0l
	beq	5f:16
	mov.l	@MSNOW:24,er1
	mov.l	@latcht:24,er2
	sub.l	er2,er1
	cmp.l	#PAGEMS,er1
	bcs	5f:16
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
5:	mov.b	@menu:24,r0l
	bne	51f:16
	jsr	@bend_hint:24
	bra	9b:16
51:	mov.b	@mdirty:24,r0l
	bne	6f:16
	mov.l	@MSNOW:24,er1
	mov.l	@paget:24,er2
	sub.l	er2,er1
	cmp.l	#150,er1
	bcs	9b:16
6:	sub.b	r0l,r0l
	mov.b	r0l,@mdirty:24
	jsr	@menu_leds:24
	bra	3b:16

; display refresh, in place of the OS routine when the looper page is on
; A step of a knob costs the OS 10 ms, 8 of them to draw the display again: the clock waited, the tempo shook. While a knob is being
; handled, the display is now drawn at most every LCDMS; lcd_late (once per turn of the main loop) draws what was left, right after a
; beat of the clock, when there is time before the next one.
	.equ LCDMS,      45
	.equ LCDMAX,     90
my_lcd:
	push.l	er0
	push.l	er1
	mov.l	@MSNOW:24,er0
	mov.b	@inpot:24,r1l
	beq	1f:16
	mov.b	#1,r0l			; a knob: the sound first, the display on the next turn of the main loop (lcd_late)
	mov.b	r0l,@lcdlate:24
	pop.l	er1
	pop.l	er0
	rts
1:	mov.l	er0,@lcdlast:24
	sub.b	r0l,r0l
	mov.b	r0l,@lcdlate:24
	pop.l	er1
	pop.l	er0
	push.w	r4
	push.l	er1
	push.l	er0
	mov.b	@page:24,r4l
	bne	1f:16
	mov.b	@menu:24,r4l
	bne	0f:16
	.ifndef SN2
	sub.b	r4l,r4l
	mov.b	r4l,@vuline:24
	mov.b	@wshow:24,r4l
	bne	78f:16
	SAVEALL
	jsr	@vu_close:24
	jsr	@out_line:24
	jsr	@knob_line:24
	jsr	@pic_off:24
	RESTALL
	.endif
	jsr	@strname:24
	jmp	@(OS_LCD+10):24
	.ifndef SN2
78:	push.l	er2
	push.l	er3
	jsr	@wheel_draw:24
	bra	9f:16
	.endif
0:	push.l	er2
	push.l	er3
	sub.b	r4l,r4l
	mov.b	r4l,@vuline:24
	jsr	@menu_draw:24
	jsr	@step_line:24
	jsr	@arp_pic:24
	bra	9f:16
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
3:	jsr	@parts_line:24
9:	mov.b	@vuline:24,r4l		; no meters on this page
	bne	91f:16
	jsr	@vu_close:24
91:	pop.l	er3
	pop.l	er2
	jmp	@0x00A0E6:24

; oscillator 3 on "Audio input (2)" is the string, on "(1)" the tube, when the mode is on: the OS's page says so. The OS's own text is at 0x27F000 and 0x27F040
strname:
	mov.b	@omode:24,r0l
	beq	9f:16
	mov.b	@SELOSC:24,r0l
	cmp.b	#2,r0l
	bne	9f:16
	mov.l	@0x27F000:24,er0	; "Spec"ial waveform
	cmp.l	#0x53706563,er0
	bne	9f:16
	mov.l	@0x27F050:24,er0	; Audio input" (2)"
	push.l	er5
	mov.l	#t_strname,er5
	cmp.l	#0x20283229,er0
	beq	2f:16
	mov.l	#t_tubename,er5
	cmp.l	#0x20283129,er0		; " (1)"
	bne	8f:16
2:
	mov.l	#0x27F044,er1
	mov.b	#16,r0h
1:	mov.b	@er5+,r0l
	mov.b	r0l,@er1
	adds	#1,er1
	dec.b	r0h
	bne	1b:16
8:	pop.l	er5
9:	rts
t_strname:
	.ascii	"          String"
t_tubename:
	.ascii	"            Tube"
	.balign 2

; second line: what each part does
parts_line:
	jsr	@vu_open:24
	mov.b	#1,r3l
	mov.b	r3l,@vuline:24
	mov.b	#5,r3l
4:	jsr	@symbol:24
	mov.b	r3l,r1l
	shll.b	r1l
	add.b	r3l,r1l
	sub.b	r1h,r1h
	extu.l	er1
	add.l	#(LCDBUF+23),er1
	mov.b	r0l,@er1
	mov.b	r3l,r0l			; its meter
	inc.b	r0l
	mov.b	r0l,@(1,er1)
	dec.b	r3l
	bpl	4b:16
	rts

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
	mov.w	@er4,r1
	beq	2f:16
	jsr	@mute_ptr:24
	mov.b	#'L',r0l
	mov.b	@er4,r1l
	beq	9b:16
2:	jsr	@arp_flag:24
	mov.b	#'A',r0l
	btst	#4,r0h
	bne	9b:16
	mov.b	#'-',r0l
	mov.w	r1,r1
	beq	9b:16
	mov.b	#'x',r0l
	rts

; pots: while Latch is held, either data knob sets the grid of the selected part
	.equ POTW,	0x039438	; the OS's queue of knob moves: 256 words, place and knob
	.equ POTR,	0x03943A
	.equ POTQ,	0x03943C
my_pot:
	mov.b	@potpass:24,r6l		; one move a turn of the main loop, so that the clock gets its say in between
	beq	10f
	sub.l	er6,er6
	mov.b	r6l,@potpass:24
	rts
10:	jsr	@OS_GETPOT:24
	mov.w	e6,e6
	bne	11f:16
	rts
11:	cmp.b	#32,r6l			; the same knob moved again meanwhile: only its last place counts. The OS worked through them all,
	bcc	1f:16			; up to 5 ms each with four notes held, and the clock waited
	push.l	er0
	push.l	er1
	mov.w	@POTR:24,r0
	mov.w	@POTW:24,r1
	cmp.w	r0,r1
	beq	12f
	extu.l	er0
	add.l	#POTQ,er0
	mov.w	@er0,r1
	cmp.b	r6l,r1l
	bne	12f
	pop.l	er1
	pop.l	er0
	bra	my_pot:16
12:	pop.l	er1
	pop.l	er0
1:	mov.b	#1,r5l
	mov.b	r5l,@inpot:24
	mov.b	r5l,@potpass:24
	mov.b	@kcsrc:24,r5l		; a source is held: this knob says how much it moves that
	cmp.b	#0xFF,r5l
	beq	15f:16
	mov.b	r5l,r5h
	mov.b	@menu:24,r5l
	bne	15f:16
	cmp.b	#6,r5h			; the Vocoder button
	bne	14f
	jsr	@talk_mine:24
	bne	15f:16
	SAVEALL
	jsr	@talk_pot:24
	RESTALL
	bra	my_pot:16
14:	jsr	@conn_is:24
	beq	15f:16
	SAVEALL
	jsr	@conn_pot:24
	RESTALL
	bra	my_pot:16
15:	jsr	@step_pot:24		; a step held: how hard, how long
	bne	my_pot:16
	mov.b	@latch:24,r5l
	beq	7f:16
	cmp.b	#POT_DATA1,r6l
	beq	2f:16
	cmp.b	#POT_DATA2,r6l
	beq	2f:16
8:	rts
78:	SAVEALL
	jsr	@knob_seen:24
	RESTALL
	rts
7:	mov.b	@menu:24,r5l
	beq	78b:16
	cmp.b	#POT_DATA1,r6l
	beq	71f:16
	cmp.b	#POT_DATA2,r6l
	bne	8b:16
71:	SAVEALL
	jsr	@menu_pot:24
	RESTALL
	bra	my_pot:16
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
	beq	arp_off:16		; the loop is back: no arpeggio on that part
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
	push.w	r3
	jsr	@arp_off:24
	pop.w	r3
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
	jsr	@step_held:24		; a step is held: this setting is for it alone
	beq	0f
	jsr	@step_lock:24
	bra	9f:16
0:	mov.b	@state:24,r0l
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
	mov.w	e6,r1
	and.b	#0xF0,r1h
	cmp.w	#0xB001,r1
	bne	4f:16
	jsr	@wheel_seen:24
4:	mov.w	e6,r1
	and.b	#0xF0,r1h
	cmp.b	#0xD0,r1h
	bne	5f:16
	jsr	@touch_seen:24
5:	mov.b	@state:24,r0l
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


; ------------------------------------------------------------- arpeggiator menu
; r3l = part shown by the menu, 6 in Program mode
cpart:	mov.b	@MODE:24,r3l
	cmp.b	#2,r3l
	bne	1f:16
	mov.b	@SELPART:24,r3l
	cmp.b	#6,r3l
	bcs	2f:16
1:	mov.b	#6,r3l
2:	rts

; er4 = arpeggiator settings of that part's sound
aptr:	jsr	@cpart:24
	sub.l	er4,er4
	mov.b	r3l,r4l
	mov.w	#0x11E,e4
	mulxu.w	e4,er4
	add.l	#PROGARP,er4
	rts

; er4 = bank and pattern in use: the sound's, or the part's own (bown = 1)
bptr:	sub.b	r0h,r0h
	mov.b	r0h,@bown:24
	jsr	@cpart:24
	cmp.b	#6,r3l
	beq	aptr:16
	sub.l	er4,er4
	mov.b	r3l,r4l
	mov.b	#0x28,r4h
	mulxu.b	r4h,r4
	add.l	#PARTARP,er4
	mov.b	@er4,r0h
	adds	#1,er4
	btst	#6,r0h
	beq	aptr:16
	mov.b	#1,r0h
	mov.b	r0h,@bown:24
	rts

; r3l part 0-5 -> r0h flags (bit 4 = arpeggiator on), er4 = their address
arp_flag:
	sub.l	er4,er4
	mov.b	r3l,r4l
	mov.b	#0x2C,r4h
	mulxu.b	r4h,r4
	add.l	#PARTFLG,er4
	mov.b	@er4,r0h
	rts

; r3l part 0-5: no arpeggio
arp_off:
	jsr	@arp_flag:24
	btst	#4,r0h
	beq	9f:16
	SAVEALL
	mov.b	r3l,r0h
	mov.w	#0x181,e0		; NRPN 1 = 73: off
	mov.b	#73,r1h
	jsr	@param:24
	RESTALL
	jsr	@fresh:24
	mov.b	@er4,r0h
	bclr	#4,r0h
	mov.b	r0h,@er4
	mov.b	@SELPART:24,r0h
	cmp.b	r0h,r3l
	bne	9f:16
	mov.b	#0,r0h
	jmp	@arp_led:24
9:	rts

; r0h = 1 or 0: light of the arpeggiator's On button
arp_led:
	mov.b	@LEDS+11:24,r1h
	bclr	#2,r1h
	btst	#0,r0h
	beq	1f:16
	bset	#2,r1h
1:	mov.b	#11,r1l
	jmp	@row:24

; an arpeggio just switched on silences the loop of its part
one_mode:
	mov.b	@MODE:24,r0l
	cmp.b	#2,r0l
	bne	9f:16
	mov.b	#5,r3l
1:	jsr	@arp_flag:24
	mov.b	@arpw:24,r1l
	btst	#4,r0h
	bne	2f:16
	bclr	r3l,r1l
	mov.b	r1l,@arpw:24
	bra	4f:16
2:	btst	r3l,r1l
	bne	4f:16
	bset	r3l,r1l
	mov.b	r1l,@arpw:24
	push.w	r3
	mov.b	@state:24,r1l
	beq	3f:16
	mov.b	@rpart:24,r1l
	cmp.b	r1l,r3l
	bne	3f:16
	jsr	@stop_rec:24
	mov.w	@er7,r3
3:	jsr	@loop_mute:24
	pop.w	r3
4:	dec.b	r3l
	bpl	1b:16
9:	rts

; r3l part: silence its loop if it plays
loop_mute:
	jsr	@mute_ptr:24
	mov.b	@er4,r1l
	bne	1f:16
	jmp	@toggle:24
1:	rts

; er6 = {press or release, button}. mswal = 1 when the OS must not see it. Keeps r6.
menu_btn:
	sub.b	r1l,r1l
	mov.b	r1l,@mswal:24
	mov.b	@stepon:24,r1l		; the keypad is the step grid
	beq	0f:16
	mov.b	@latch:24,r1l
	bne	0f:16
	cmp.b	#BTN_STEP,r6l
	bcs	0f:16
	cmp.b	#(BTN_STEP+22),r6l
	bhi	0f:16
	jsr	@step_btn:24
	bra	swal:16
0:	cmp.b	#1,r6h
	beq	1f:16
	mov.b	@msw:24,r1l
	cmp.b	r1l,r6l
	bne	9f:16
	mov.b	#0xFF,r1l
	mov.b	r1l,@msw:24
	bra	swal:16
9:	rts
1:	mov.b	@latch:24,r1l
	bne	9b:16
	mov.b	@menu:24,r1l
	bne	3f:16
	cmp.b	#BTN_NEXT,r6l
	bne	11f:16
	jsr	@on_harden:24
	bne	9b:16
	mov.b	#2,r1l			; the colour page, behind Harden
	bra	12f:16
11:	cmp.b	#BTN_ARPM,r6l
	bne	9b:16
	mov.b	@OSMENU:24,r1l		; the OS menu is open (it leads to Range, Tune and Assign): let it close
	beq	2f:16
	mov.b	@OSMENU+6:24,r1l
	cmp.b	#0x81,r1l
	beq	9b:16
2:	mov.b	#1,r1l
12:	mov.b	r1l,@menu:24
	mov.b	@LEDS+10:24,r1l
	mov.b	r1l,@msave:24
	mov.b	@LEDS+15:24,r1l
	mov.b	r1l,@msave+1:24
	sub.b	r1l,r1l
	mov.b	r1l,@mpg:24
	bra	turned:16
3:	cmp.b	#2,r1l
	bne	31f:16
	cmp.b	#BTN_NEXT,r6l
	bne	32f:16
	mov.b	@mpg:24,r1l		; colour, overdrive, distortion, our effect, chorus, comb, reverb, echo, feedback, filter, string oscillator
	cmp.b	#10,r1l
	bcc	swpr:16
	inc.b	r1l
	mov.b	r1l,@mpg:24
	bra	turned:16
32:	cmp.b	#BTN_PREV,r6l
	bne	10f:16
	mov.b	@mpg:24,r1l
	beq	33f:16
	dec.b	r1l
	mov.b	r1l,@mpg:24
	bra	turned:16
33:	jsr	@menu_close:24		; back to Harden
	bra	swpr:16
31:	cmp.b	#BTN_ARPM,r6l
	bne	4f:16
	jsr	@menu_close:24
	bra	swpr:16
4:	cmp.b	#BTN_NEXT,r6l
	bne	5f:16
	jsr	@npages:24
	mov.b	@mpg:24,r1l
	inc.b	r1l
	cmp.b	r0l,r1l
	bcc	swpr:16
	mov.b	r1l,@mpg:24
	bra	turned:16
5:	cmp.b	#BTN_PREV,r6l
	bne	6f:16
	mov.b	@mpg:24,r1l
	beq	swpr:16
	dec.b	r1l
	mov.b	r1l,@mpg:24
turned:	mov.b	#1,r1l
	mov.b	r1l,@mdirty:24
	sub.w	r1,r1			; the data knobs wait to be really turned
	mov.w	r1,@pseen:24
swpr:	mov.b	r6l,@msw:24
swal:	mov.b	#1,r1l
	mov.b	r1l,@mswal:24
	rts
6:	mov.b	#4,r1l			; Range, Tune, Assign belong to the OS menu: open it, then press them
	cmp.b	#BTN_RANGE,r6l
	beq	7f:16
	cmp.b	#BTN_TUNE,r6l
	beq	7f:16
	mov.b	#20,r1l
	cmp.b	#BTN_ASSIGN,r6l
	beq	7f:16
	cmp.b	#80,r6l			; arpeggiator, octave and part buttons leave the menu open
	bcs	8f:16
	cmp.b	#95,r6l
	bls	9b:16
	bra	10f:16
8:	cmp.b	#24,r6l
	bcs	10f:16
	cmp.b	#31,r6l
	bhi	10f:16
	mov.b	#1,r1l
	mov.b	r1l,@mdirty:24
	sub.w	r1,r1
	mov.w	r1,@pseen:24
	rts
7:	dec.b	r1l
	mov.b	r1l,@seqn:24
	mov.b	r6l,@seqb:24
	jsr	@menu_close:24
	bra	swal:16
10:	jmp	@menu_close:24

; seqn events still to give: Menu down, up, then Page back down, up ..., then the button itself
seq_next:
	push.w	r1
	dec.b	r6l
	mov.b	r6l,@seqn:24
	bne	1f:16
	mov.b	@seqb:24,r6l
	mov.b	#1,r6h
	bra	3f:16
1:	mov.b	@seqb+1:24,r1l		; how many given so far
	inc.b	r1l
	mov.b	r1l,@seqb+1:24
	mov.b	#1,r6h
	btst	#0,r1l
	bne	2f:16
	mov.b	#0xFF,r6h
2:	mov.b	#BTN_ARPM,r6l
	cmp.b	#3,r1l
	bcs	4f:16
	mov.b	#BTN_PREV,r6l
	bra	4f:16
3:	sub.b	r1l,r1l
	mov.b	r1l,@seqb+1:24
4:	pop.w	r1
	mov.w	r6,r6
	rts

; keeps r6
menu_close:
	push.l	er6
	push.l	er0
	sub.b	r0l,r0l
	mov.b	r0l,@menu:24
	mov.b	@LEDS+10:24,r1h
	and.b	#0x7D,r1h
	mov.b	@msave:24,r0l
	and.b	#0x82,r0l
	or.b	r0l,r1h
	mov.b	#10,r1l
	jsr	@row:24
	mov.b	@LEDS+15:24,r1h
	and.b	#0x7F,r1h
	mov.b	@msave+1:24,r0l
	and.b	#0x80,r0l
	or.b	r0l,r1h
	mov.b	#15,r1l
	jsr	@row:24
	mov.l	@MSNOW:24,er1
	mov.l	er1,@paget:24
	push.l	er2
	push.l	er3
	push.l	er4
	push.l	er5
	jsr	@OS_LCD:24
	pop.l	er5
	pop.l	er4
	pop.l	er3
	pop.l	er2
	pop.l	er0
	pop.l	er6
	rts

; Menu button lit, page buttons lit when there is a page that way
menu_leds:
	mov.b	@menu:24,r1l
	cmp.b	#2,r1l
	bne	3f:16
	mov.b	@LEDS+10:24,r1h
	bset	#7,r1h
	mov.b	@mpg:24,r1l
	cmp.b	#10,r1l
	bcs	4f:16
	bclr	#7,r1h
4:
	mov.b	#10,r1l
	jsr	@row:24
	mov.b	@LEDS+15:24,r1h
	bset	#7,r1h
	mov.b	#15,r1l
	jmp	@row:24
3:	jsr	@npages:24
	mov.b	@mpg:24,r1l
	mov.b	@LEDS+10:24,r1h
	and.b	#0x7F,r1h
	bset	#1,r1h
	inc.b	r1l
	cmp.b	r0l,r1l
	bcc	1f:16
	bset	#7,r1h
1:	mov.b	#10,r1l
	jsr	@row:24
	mov.b	@LEDS+15:24,r1h
	and.b	#0x7F,r1h
	mov.b	@mpg:24,r1l
	beq	2f:16
	bset	#7,r1h
2:	mov.b	#15,r1l
	jmp	@row:24

; r0l = pages for the mode of this part; the current page is kept inside
npages:	jsr	@g_mode:24
	mov.b	#1,r1l
	mov.b	r0l,r0l
	beq	1f:16
	mov.b	#8,r1l
	cmp.b	#1,r0l
	beq	1f:16
	mov.b	#3,r1l
1:	mov.b	r1l,r0l
	mov.b	@mpg:24,r1l
	cmp.b	r0l,r1l
	bcs	2f:16
	mov.b	r0l,r1l
	dec.b	r1l
	mov.b	r1l,@mpg:24
	mov.b	#1,r1l
	mov.b	r1l,@mdirty:24
2:	rts

; er3 = item of line r2l (0 or 1), 0 when that line has none
item:	mov.b	@menu:24,r1l
	cmp.b	#2,r1l
	bne	10f:16
	sub.l	er4,er4
	mov.b	@mpg:24,r4l
	shll.b	r4l
	add.b	r2l,r4l
	shll.b	r4l
	shll.b	r4l
	add.l	#bendpages,er4
	mov.l	@er4,er3
	rts
10:	push.w	r2
	jsr	@npages:24
	pop.w	r2
	mov.b	@mpg:24,r1l
	bne	1f:16
	mov.l	#i_mode,er3
	mov.b	r2l,r2l
	beq	9f:16
	sub.l	er3,er3
9:	rts
1:	push.w	r2
	jsr	@g_mode:24
	pop.w	r2
	cmp.b	#2,r0l
	bne	2f:16
	mov.b	@mpg:24,r1l
	cmp.b	#2,r1l
	bne	11f
	mov.l	#i_swing,er3
	mov.b	r2l,r2l
	beq	9b:16
	mov.l	#i_tune,er3
	rts
11:	mov.l	#i_quant,er3
	mov.b	r2l,r2l
	bne	9b:16
	mov.l	#i_loop,er3
	rts
2:	sub.l	er4,er4
	mov.b	@mpg:24,r4l
	dec.b	r4l
	shll.b	r4l
	add.b	r2l,r4l
	shll.b	r4l
	shll.b	r4l
	add.l	#arppages,er4
	mov.l	@er4,er3
	rts

; r6 = {value, data knob}
menu_pot:
	mov.b	r6l,r2l
	add.b	#-POT_DATA1,r2l
	mov.b	r2l,@mline:24
	sub.l	er4,er4
	mov.b	r2l,r4l
	add.l	#pseen,er4
	mov.b	@er4,r0l
	bne	1f:16
	mov.b	#1,r0l			; first news of that knob on this page
	mov.b	r0l,@er4
	mov.b	r6h,@(2,er4)
	rts
1:	cmp.b	#1,r0l
	bne	2f:16
	mov.b	@(2,er4),r0h
	sub.b	r6h,r0h
	bcc	11f:16
	neg.b	r0h
11:	cmp.b	#6,r0h
	bcc	12f:16
	rts
12:	mov.b	#2,r0l
	mov.b	r0l,@er4
2:	push.w	r6
	jsr	@item:24
	pop.w	r6
	mov.l	er3,er3
	beq	9f:16
	mov.b	@(17,er3),r1l		; choices
	beq	9f:16
	cmp.l	#i_mode,er3
	bne	3f:16
	mov.b	@MODE:24,r0l
	cmp.b	#2,r0l
	beq	3f:16
	dec.b	r1l			; no loops in Program mode
3:	mulxu.b	r6h,r1
	mov.b	r1h,r1l
	push.w	r1
	mov.l	@(4,er3),er5
	push.l	er3
	jsr	@er5
	pop.l	er3
	pop.w	r1
	cmp.b	r0l,r1l
	beq	9f:16
	mov.l	@(8,er3),er5
	jsr	@er5
	mov.b	#1,r0l
	mov.b	r0l,@mdirty:24
9:	rts

; both lines
menu_draw:
	mov.l	#LCDBUF,er6
	mov.b	#44,r0l
	mov.b	#' ',r0h
1:	mov.b	r0h,@er6
	adds	#1,er6
	dec.b	r0l
	bne	1b:16
	mov.b	@menu:24,r0l
	cmp.b	#2,r0l
	beq	5f:16
	jsr	@npages:24
	mov.b	@mpg:24,r0l
	bne	3f:16
	jsr	@cpart:24		; page 1
	mov.l	#t_prog,er5
	cmp.b	#6,r3l
	beq	2f:16
	add.b	#0x31,r3l
	mov.b	r3l,@t_part+5:24
	mov.l	#t_part,er5
2:	mov.l	er5,@ulabel:24
	mov.l	#i_mode,er3
	mov.l	#LCDBUF,er6
	jsr	@line:24
	jsr	@cpart:24
	cmp.b	#6,r3l
	beq	21f:16
	mov.b	#5,r3l
22:	mov.b	r3l,r1l
	shll.b	r1l
	add.b	r3l,r1l
	extu.w	r1
	extu.l	er1
	add.l	#(LCDBUF+22),er1
	mov.b	r3l,r0l
	add.b	#0x31,r0l
	mov.b	r0l,@er1
	dec.b	r3l
	bpl	22b:16
	jmp	@parts_line:24
21:	mov.l	#t_noloop,er5
	mov.l	#(LCDBUF+22),er6
	jmp	@puts:24
3:	jsr	@g_mode:24
	cmp.b	#2,r0l
	bne	5f:16
	jsr	@g_loop:24
	cmp.b	#5,r0l
	bne	4f:16
	mov.l	#t_empty,er5		; nothing yet: say how
	mov.l	#LCDBUF,er6
	jsr	@puts:24
	jsr	@cpart:24
	add.b	#0x31,r3l
	mov.b	r3l,@t_how+13:24
	mov.l	#t_how,er5
	mov.l	#(LCDBUF+22),er6
	jmp	@puts:24
4:	jsr	@cpart:24
	jsr	@len_ptr:24
	mov.l	#t_loop,er5
	mov.w	@er4,r1
	beq	41f:16
	mov.l	#t_loop1,er5
	cmp.w	#96,r1
	beq	41f:16
	mov.l	#t_loop2,er5
	cmp.w	#192,r1
	beq	41f:16
	mov.l	#t_loop4,er5
41:	mov.l	er5,@ulabel:24
5:	mov.b	#0,r2l
	jsr	@item:24
	mov.l	#LCDBUF,er6
	jsr	@line:24
	mov.b	#1,r2l
	jsr	@item:24
	mov.l	#(LCDBUF+22),er6
; er3 item, er6 place: label on the left, value on the right of 20 columns
line:	push.l	er6
	mov.l	@er3,er5
	bne	1f:16
	mov.l	@ulabel:24,er5
1:	jsr	@puts:24
	push.l	er3
	mov.l	@(4,er3),er5
	jsr	@er5
	pop.l	er3
	pop.l	er6
	mov.l	@(12,er3),er5
	beq	6f:16
2:	mov.b	r0l,r0l			; name number r0l
	beq	4f:16
3:	mov.b	@er5+,r0h
	bne	3b:16
	dec.b	r0l
	bra	2b:16
4:	mov.l	er5,er4			; its length
5:	mov.b	@er4+,r0h
	bne	5b:16
	sub.l	er5,er4
	add.l	#21,er6
	sub.l	er4,er6
	jmp	@puts:24
6:	mov.b	#100,r1l		; a number, three digits
	add.l	#17,er6
	jsr	@digit:24
	mov.b	#10,r1l
	jsr	@digit:24
	add.b	#0x30,r0l
	mov.b	r0l,@er6
	rts
digit:	extu.w	r0
	divxu.b	r1l,r0			; r0l quotient, r0h rest
	add.b	#0x30,r0l
	mov.b	r0l,@er6
	adds	#1,er6
	mov.b	r0h,r0l
	rts
; zero-ended text er5 -> er6
puts:	mov.b	@er5+,r0h
	beq	1f:16
	mov.b	r0h,@er6
	adds	#1,er6
	bra	puts:16
1:	rts

; ---- settings: g_ gives the choice in r0l, s_ sets choice r1l
; 0 off, 1 arpeggio, 2 loop
g_mode:	jsr	@cpart:24
	cmp.b	#6,r3l
	bne	1f:16
	jsr	@aptr:24
	mov.b	@(10,er4),r0h
	sub.b	r0l,r0l
	cmp.b	#0x48,r0h
	bne	9f:16
	mov.b	#1,r0l
9:	rts
1:	jsr	@arp_flag:24
	mov.b	#1,r0l
	btst	#4,r0h
	bne	9b:16
	mov.b	@state:24,r0h
	beq	2f:16
	mov.b	#2,r0l
	mov.b	@rpart:24,r0h
	cmp.b	r0h,r3l
	beq	9b:16
2:	jsr	@len_ptr:24
	mov.w	@er4,r1
	beq	3f:16
	jsr	@mute_ptr:24
	mov.b	#2,r0l
	mov.b	@er4,r0h
	beq	9b:16
	sub.b	r0l,r0l
	rts
3:	mov.b	@lsel:24,r0h		; no loop yet: what the owner chose
	mov.b	#2,r0l
	btst	r3l,r0h
	bne	9b:16
	sub.b	r0l,r0l
	rts
s_mode:	push.w	r1
	jsr	@cpart:24
	pop.w	r1
	cmp.b	#6,r3l
	beq	arp_sw:16
	mov.b	@lsel:24,r0l
	bclr	r3l,r0l
	cmp.b	#2,r1l
	bne	1f:16
	bset	r3l,r0l
1:	mov.b	r0l,@lsel:24
	cmp.b	#2,r1l
	beq	4f:16
	push.w	r1
	mov.b	@state:24,r0l		; leaving the loop: its take ends, the loop is kept, silent
	beq	2f:16
	mov.b	@rpart:24,r0l
	cmp.b	r0l,r3l
	bne	2f:16
	jsr	@stop_rec:24
2:	jsr	@cpart:24
	jsr	@loop_mute:24
	pop.w	r1
	bra	arp_sw:16
4:	jsr	@arp_off:24		; loop: heard again if there is one
	jsr	@mute_ptr:24
	mov.b	@er4,r0l
	beq	5f:16
	jmp	@toggle:24
5:	rts
; arpeggiator on (r1l = 1) or off, for the part shown
arp_sw:	push.w	r1
	mov.b	r1l,r0h
	jsr	@arp_led:24
	pop.w	r1
	mov.b	#73,r0l
	sub.b	r1l,r0l
	mov.b	r0l,r1l
; packed NRPN 1, value r1l, as if the OS menu had done it
knob1:	mov.b	#0x81,r6l
knob:	jsr	@fresh:24
	mov.b	r1l,r6h
	mov.w	#6,e6
	push.w	r2
	push.w	r3
	jmp	@OS_KNOB:24

; the OS drops a knob value equal to the last one it sent: make it forget. Keeps all but r0h
fresh:	sub.b	r0h,r0h
	mov.b	r0h,@LASTKNOB:24
	rts

; 0 playing, 1 muted, 2 waiting, 3 recording, 4 layer, 5 empty
g_loop:	jsr	@cpart:24
	mov.b	@state:24,r0l
	beq	1f:16
	mov.b	@rpart:24,r0h
	cmp.b	r0h,r3l
	bne	1f:16
	inc.b	r0l
	rts
1:	jsr	@len_ptr:24
	mov.b	#5,r0l
	mov.w	@er4,r1
	beq	2f:16
	jsr	@mute_ptr:24
	mov.b	@er4,r0l
2:	rts
g_quant: jsr	@cpart:24
	jsr	@grid_of:24
	mov.w	@qg:24,r0
	mov.b	#6,r1l
	divxu.b	r1l,r0
	rts
s_quant: push.w	r1
	jsr	@cpart:24
	pop.w	r1
	mov.b	#6,r1h
	mulxu.b	r1h,r1
	jmp	@set_grid:24

g_swing: jsr	@cpart:24
	mov.l	#swing,er4
	bra	1f
g_tune:	jsr	@cpart:24
	mov.l	#transp,er4
1:	sub.l	er5,er5
	mov.b	r3l,r5l
	add.l	er5,er4
	mov.b	@er4,r0l
	cmp.l	#transp,er4
	bcs	2f
	add.b	#12,r0l
2:	rts
s_swing: push.w	r1
	bsr	g_swing
	pop.w	r1
	mov.b	r1l,@er4
	rts
s_tune:	push.w	r1
	bsr	g_tune
	pop.w	r1
	add.b	#-12,r1l
	mov.b	r1l,@er4
	rts

; r0l minus r1l when below r1h, else 0
within:	sub.b	r1l,r0l
	cmp.b	r1h,r0l
	bcs	1f:16
	sub.b	r0l,r0l
1:	rts
g_style: jsr	@bptr:24
	mov.b	@er4,r0l
	mov.w	#0x044C,r1
	bra	within:16
s_style: push.w	r1
	jsr	@bptr:24
	pop.w	r1
	add.b	#0x4C,r1l
	mov.b	@bown:24,r0l
	bne	1f:16
	cmp.b	#0x4F,r1l		; User V has no number of its own in that NRPN
	beq	1f:16
	jmp	@knob1:24
1:	mov.b	r1l,@er4
	rts
g_patt:	jsr	@bptr:24
	mov.b	@(1,er4),r0l
	and.b	#0x7F,r0l
	rts
s_patt:	push.w	r1
	jsr	@bptr:24
	pop.w	r1
	mov.b	@bown:24,r0l
	beq	1f:16
	mov.b	r1l,@(1,er4)
	rts
1:	mov.b	#3,r6l
	jmp	@knob:24
g_step:	jsr	@aptr:24
	mov.b	@(12,er4),r0l
	mov.w	#(34*256+1),r1
	bra	within:16
s_step:	mov.b	#0xEE,r6l
	jmp	@knob:24
g_rest:	jsr	@aptr:24
	mov.b	@(3,er4),r0l
	add.b	#-0x4A,r0l
	beq	1f:16
	mov.b	#1,r0l
1:	rts
s_rest:	add.b	#0x4A,r1l
	jmp	@knob1:24
g_hold:	jsr	@aptr:24
	mov.b	@(8,er4),r0l
	mov.w	#0x024F,r1
	bra	within:16
s_hold:	add.b	#0x4F,r1l
	jmp	@knob1:24
g_time:	jsr	@aptr:24
	mov.b	@(5,er4),r0l
	mov.w	#0x0551,r1
	bra	within:16
s_time:	add.b	#0x51,r1l
	jmp	@knob1:24
g_vel:	jsr	@aptr:24
	mov.b	@(2,er4),r0l
	mov.w	#0x0456,r1
	bra	within:16
s_vel:	add.b	#0x56,r1l
	jmp	@knob1:24
g_of:	jsr	@aptr:24		; order * 2 + fill in
	mov.b	@(4,er4),r0l
	mov.w	#0x067A,r1
	bra	within:16
g_order: jsr	@g_of:24
	shlr.b	r0l
	rts
g_fill:	jsr	@g_of:24
	and.b	#1,r0l
	rts
s_order: push.w	r1
	jsr	@g_of:24
	pop.w	r1
	and.b	#1,r0l
	shll.b	r1l
	bra	s_of:16
s_fill:	push.w	r1
	jsr	@g_of:24
	pop.w	r1
	and.b	#0xFE,r0l
s_of:	add.b	r0l,r1l
	add.b	#0x7A,r1l
	jmp	@knob1:24
g_trans: jsr	@aptr:24
	mov.b	@(11,er4),r0h
	sub.b	r0l,r0l
	cmp.b	#0x5C,r0h
	bne	1f:16
	mov.b	#1,r0l
1:	rts
s_trans: mov.b	#0x5D,r0l
	sub.b	r1l,r0l
	mov.b	r0l,r1l
	jmp	@knob1:24
g_to:	jsr	@aptr:24
	mov.b	@(9,er4),r0h
	mov.b	#2,r0l
	btst	#5,r0h
	bne	1f:16
	dec.b	r0l
	btst	#6,r0h
	bne	1f:16
	dec.b	r0l
1:	rts
s_to:	add.b	#0x66,r1l
	jmp	@knob1:24
chptr:	jsr	@cpart:24
	sub.l	er4,er4
	mov.b	r3l,r4l
	mov.b	#0x58,r4h
	mulxu.b	r4h,r4
	add.l	#ARPCHAN,er4
	rts
g_chan:	jsr	@chptr:24
	mov.b	@er4,r0l
	mov.w	#0x1100,r1
	jmp	@within:24
s_chan:	push.w	r1
	jsr	@chptr:24
	pop.w	r1
	mov.b	r1l,@er4
	rts
voc:	jsr	@aptr:24
	add.l	#-31,er4
	mov.b	@er4,r0h
	sub.b	r0l,r0l
	rts
g_const: jsr	@voc:24
	btst	#5,r0h
	beq	1f:16
	inc.b	r0l
1:	rts
s_const: add.b	#0x46,r1l
	jmp	@knob1:24
g_range: jsr	@voc:24
	btst	#6,r0h
	beq	1f:16
	inc.b	r0l
1:	rts
s_range: add.b	#0x4E,r1l
	mov.b	#0xEE,r6l
	jmp	@knob:24

	.balign 4
	.macro ITEM label,get,set,names,n
	.long	\label,\get,\set,\names
	.word	\n,0
	.endm
i_mode:	ITEM	0,g_mode,s_mode,n_mode,3
i_loop:	ITEM	0,g_loop,0,n_loop,0
i_quant: ITEM	l_quant,g_quant,s_quant,n_quant,3
i_swing: ITEM	l_swing,g_swing,s_swing,n_swing,4
i_tune:	ITEM	l_tune,g_tune,s_tune,n_tune,25
i_style: ITEM	l_style,g_style,s_style,n_style,4
i_patt:	ITEM	l_patt,g_patt,s_patt,0,128
i_step:	ITEM	l_step,g_step,s_step,n_step,34
i_rest:	ITEM	l_rest,g_rest,s_rest,n_rest,2
i_hold:	ITEM	l_hold,g_hold,s_hold,n_hold,2
i_time:	ITEM	l_time,g_time,s_time,n_time,5
i_order: ITEM	l_order,g_order,s_order,n_order,3
i_vel:	ITEM	l_vel,g_vel,s_vel,n_vel,4
i_fill:	ITEM	l_fill,g_fill,s_fill,n_offon,2
i_trans: ITEM	l_trans,g_trans,s_trans,n_offon,2
i_to:	ITEM	l_to,g_to,s_to,n_to,3
i_chan:	ITEM	l_chan,g_chan,s_chan,n_chan,17
i_const: ITEM	l_const,g_const,s_const,n_offon,2
i_range: ITEM	l_range,g_range,s_range,n_onoff,2
arppages:
	.long	i_style,i_patt, i_step,i_rest, i_hold,i_time, i_order,i_vel
	.long	i_fill,i_trans, i_to,i_chan, i_const,i_range
l_quant: .asciz "Quantise"
l_swing: .asciz "Swing"
l_tune:	.asciz	"Loop transpose"
l_style: .asciz "Style"
l_patt:	.asciz	"Pattern"
l_step:	.asciz	"Step length"
l_rest:	.asciz	"Restart"
l_hold:	.asciz	"Latch"
l_time:	.asciz	"Timing"
l_order: .asciz "Note order"
l_vel:	.asciz	"Velocity"
l_fill:	.asciz	"Fill in"
l_trans: .asciz "Transpose zone"
l_to:	.asciz	"Notes to"
l_chan:	.asciz	"MIDI channel"
l_const: .asciz "Constant pitch"
l_range: .asciz "Output ranging"
n_mode:	.ascii	"OFF\0ARP\0LOOP\0"
n_loop:	.ascii	"PLAYING\0MUTED\0WAITING NOTE\0RECORDING\0LAYER\0"
n_quant: .ascii	"Off\0001/16\0001/8\0"
n_swing: .ascii	"Off\0Light\0Triplet\0Hard\0"
n_tune:	.ascii	"-12\0-11\0-10\0-9\0-8\0-7\0-6\0-5\0-4\0-3\0-2\0-1\0None\0+1\0+2\0+3\0+4\0+5\0+6\0+7\0+8\0+9\0+10\0+11\0+12\0"
n_style: .ascii	"Single\0Chord\0User U\0User V\0"
n_step:	.ascii	"1/32T\0001/32\0001/16T\0001/16\0001/8T\0001/16.\0001/8\0001/4T\0001/8.\0001/4\0001/2T\0001/4.\0001/2\0001 bar T\0001/2.\000"
	.ascii	"1 bar\0002 bar T\0001 bar.\0002 bars\0004 bar T\0003 bars\0005 bar T\0004 bars\0003 bar.\0007 bar T\0005 bars\0008 bar T\0006 bars\000"
	.ascii	"7 bars\0005 bar.\0008 bars\0006 bar.\0007 bar.\0008 bar.\000"
n_rest:	.ascii	"Each key\0Never\0"
n_hold:	.ascii	"Forever\0Once\0"
n_time:	.ascii	"Free\0On beat\0Relaxed\0On beat, lock\0Relaxed, lock\0"
n_order: .ascii	"Up\0Down\0Played\0"
n_vel:	.ascii	"Played\0Full\0Half\0Pattern\0"
n_offon: .ascii	"Off\0On\0"
n_onoff: .ascii	"On\0Off\0"
n_to:	.ascii	"Nova\0Nova + MIDI\0MIDI\0"
n_chan:	.ascii	"Input\0001\0002\0003\0004\0005\0006\0007\0008\0009\00010\00011\00012\00013\00014\00015\00016\0"
t_prog:	.asciz	"Program"
t_noloop: .asciz "Loops in Performance"
t_empty: .asciz	"Empty"
t_loop:	.asciz	"Loop"
t_loop1: .asciz	"Loop 1 bar"
t_loop2: .asciz	"Loop 2 bars"
t_loop4: .asciz	"Loop 4 bars"
	.balign 4

; ------------------------------------------------------------- clock
my_tick:
	SAVEALL
	mov.b	#1,r0l
	mov.b	r0l,@ticked:24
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
8:	jsr	@talk_beat:24
	RESTALL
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
	bpl	12f
	cmp.b	#0x80,r0l		; 80 = back to where the knob rests (a step's own setting ends); FF = nothing here
	bne	13f:16
12:	mov.b	@tp2:24,r2l		; place = part * 8 + lane
	shll.b	r2l
	shll.b	r2l
	shll.b	r2l
	add.b	#NLANE,r2l
	sub.b	r4l,r2l
	sub.w	r1,r1
	mov.b	r2l,r1l
	extu.l	er1
	add.l	#lastv,er1
	cmp.b	#0x80,r0l
	bne	121f
	mov.b	@(12*NLANE,er1),r0l	; lbase
121:	mov.b	@er1,r2l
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
	sub.l	er4,er4
	mov.b	@tp2:24,r4l
	add.l	#swing,er4
	mov.b	@er4,r0l
	beq	14f			; straight
	push.l	er2			; swing: what is on the second of two sixteenths comes 1, 2 or 3 clocks late
	mov.w	e2,r2
	sub.w	e2,e2
	mov.w	#12,r1
	divxu.w	r1,er2
	mov.w	e2,r1
	pop.l	er2
	cmp.w	#6,r1
	beq	8f:16
	extu.w	r0
	add.w	#6,r0
	cmp.w	r0,r1
	bne	14f
	push.w	r0
	jsr	@now:24
	pop.w	r0
	sub.w	#6,r0
	sub.w	r0,e2
14:	jsr	@now:24
8:	pop.w	r3
9:	rts
; the notes of part tp2 whose place is e2
now:	mov.b	@tp2:24,r3l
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
	sub.l	er4,er4
	mov.b	@tp2:24,r4l
	add.l	#transp,er4
	mov.b	@er4,r1l
	add.b	r1l,r1h
	bmi	2f:16			; beyond the last note
	push.l	er3
	mov.b	@tp2:24,r3l
	jsr	@play:24
	pop.l	er3
2:	adds	#4,er3
	adds	#4,er3
	dec.w	#1,r5
	bne	1b:16
8:	rts

; ------------------------------------------------------------- lights
; keypad: upper row = block of 8 steps, lower row = step in the block
lights:
	mov.b	@stepon:24,r1h		; step.s has the keypad
	bne	blink:16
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
	.include "mods.s"
	.include "pics.s"
	.include "live.s"
	.include "vu.s"
	.include "out.s"
	.include "step.s"
	.include "arpic.s"
	.include "conn.s"
	.include "talk.s"
	.include "bend.s"
	.balign 256		; variables away from the code (emulator requirement)
; (these must be right at power-up, so not in .bss, which nothing clears)
.balign	4
vums:	.long	0
outt:	.long	0
outp:	.word	0,0
outd:	.byte	0,0		; output meter: dots shown, left and right
outclip:	.byte	0
outside:	.byte	0
vupeak:	.word	0
vuvol:	.word	0
vurows:	.space	8
vuh:	.space	6		; height shown
vushow:	.byte	0
vupart:	.byte	0
vuline:	.byte	0
	.balign	2
arpkey:	.word	0		; the pattern drawn
	.balign	4
sttime:	.long	0		; last step touched, 0 = none yet
stlast:	.long	0
stcnt:	.word	0
stlen:	.word	0
stmask:	.word	0
kcl:	.byte	60,100,0,0,0,0,0,0,0,0,0,0,0,0,0,0	; the last chord: note, velocity
stkey:	.byte	0
stbar:	.byte	0
sthold:	.byte	0
sttied:	.byte	0
stto:	.byte	0
stseen:	.byte	0
stview:	.byte	0		; first line: 0 the notes, 1 how hard and how long, 2 the knob being set
stlk:	.byte	0		; knobs (lanes) set for the step held
stnew:	.byte	0		; one of them is new: 1 + its lane
stval:	.byte	0
save7:	.byte	0
stepon:	.byte	0
kcdown:	.byte	0
kcn:	.byte	1
	.balign	4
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
swing:	.byte 0,0,0,0,0,0	; of each part, in clocks
transp:	.byte 0,0,0,0,0,0	; of each part's loop, in semitones
scan:	.byte 0
	.balign 2
ucount:	.word 0
qg:	.word 6
code:	.word 0
muted:	.space 6
menu:	.byte 0		; 1 = our arpeggiator menu is on the screen
mpg:	.byte 0
inpot:	.byte 0		; a knob is being handled
lcdlate:	.byte 0		; the display waits to be drawn
ticked:	.byte 0		; the clock has just beaten
	.balign 4
lcdlast:	.long 0		; when it was last drawn
mdirty:	.byte 0
mswal:	.byte 0
msw:	.byte 0xFF
mline:	.byte 0
bown:	.byte 0
msave:	.byte 0,0
seqn:	.byte 0
seqb:	.byte 0,0
lsel:	.byte 0		; parts set to LOOP that have no loop yet
arpw:	.byte 0		; parts whose arpeggiator was on last time
	.balign 2
pseen:	.byte 0,0,0,0	; data knobs: 0 unknown, 1 first place known, 2 turned; then those places
t_part:	.asciz	"Part 1"
t_how:	.asciz	"Latch + Part 1 = rec"
	.balign 4
ulabel:	.long 0
	.global menu, mpg, lsel, arpw
cmat:	.byte 0		; colour of the oscillators, 0 = Novation's
cdose:	.byte 127
cdirty:	.byte 0		; 1 = the curve must be worked out again
cleft:	.byte 0		; pieces still to write
cchip:	.byte 0		; next chip and next sixteenth of the curve
cslice:	.byte 0
corg:	.byte 1		; 1 = write Novation's curve
cseg:	.byte 0,0
dtype:	.byte 0		; overdrive: 0 = Novation's, 1-3 = folds, that many turns
damt:	.byte 127
ddirty:	.byte 0
dleft:	.byte 0
dchip:	.byte 0
dslice:	.byte 0
dcnt:	.byte 0
xtype:	.byte 0		; distortion effect, like dtype
xamt:	.byte 127
xdirty:	.byte 0
xleft:	.byte 0
xslice:	.byte 0
rtype:	.byte 0		; reverb: 0 Novation's, 1 plate, 2 room, 3 endless, 4 shimmer
ramt:	.byte 64
rdirty:	.byte 0
tkind:	.byte 0		; echo: 0 Novation's, 1 tape
tamt:	.byte 64
tdirty:	.byte 0
htype:	.byte 0		; chorus: 0 Novation's, 1 wide, 2 jet, 3 jet upside down
hamt:	.byte 127
hdirty:	.byte 0
stype:	.byte 0		; comb filter: 0 Novation's, 1 a string tuned to the notes, 2 two of them
samt:	.byte 90
sdirty:	.byte 0
	.balign 2		; snew must be even, and right behind
snote:	.byte 60,60,60,60,60,60	; last note of each part, then: is it new?
snew:	.byte 0,0,0,0,0,0
	.byte 60,60,60,60,60,60	; with two strings: the note of the left one
	.byte 60,60,60,60,60,60	; of the right one
sturn:	.byte 0,0,0,0,0,0	; which one plays next
omode:	.byte 0		; oscillator 3 can be a string: 1 = yes
oseen:	.byte 0		; a sound has asked for it
ohave:	.byte 0		; it is in the voice chips
ktype:	.byte 0		; feedback through the mixing chip: 0 none, 1 main outputs, 2 and 3 the others
kamt:	.byte 32
kdirty:	.byte 0
etype:	.byte 0		; our effect in the effects chips: 0 none, 1 lo-fi, 2 ring, 3 sub
eamt:	.byte 64
edirty:	.byte 0
fxk:	.byte 0		; the same, 0 when the amount is 0
anyfx:	.byte 0
hooked:	.byte 0,0,0,0,0,0,0,0,0,0,0,0	; which of our programs are in place in the effects chips
ftype:	.byte 0		; what the Notch filter becomes
	.balign 4
csrc:	.long 0
	.global xtype, xamt, xdirty, xleft, ftype, filters, turn, dtype, damt, ddirty, dleft, shapes, cmat, cdose, cdirty, cleft, ceff, cuser, calive, tour, apos, aleft, etype, eamt, edirty, fxcode, waves, lpcode, ktype, kamt, kdirty, rtype, ramt, tkind, tamt, plates, htype, hamt, stype, samt, snote, turns, hooktab, hooked, fxk, sturn, snew, omode, oseen, ohave, stcode, strinit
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
	.balign 4
cuser:	.fill 2*NSHAPE,1,0	; the owner's curve: in the file, so that the app can put one there (start-up settings)
; Not in the OS file: only read once the counters above say so.
; The OS keeps the chips' programs in RAM and sends them once, at power-up, before its main loop: 11 KB nobody reads again.
; 0x32060 to 0x33660 (voices) and 0x33680 to 0x34D00 (effects). Not cleared at power-up: garbage there must be harmless.
	.equ ulanes,	0x32060		; NLANE*MAXT, 3072 bytes
	.equ phrase,	0x32C60		; NFRAME*FSIZE, 2016 bytes, to 0x33440
	.equ ksnap,	0x33680		; 288
	.equ canvas,	0x337A0		; 248
	.equ kctext,	0x338A0		; 44
	.equ tmp,	0x338D0		; MAXT, 384
	.equ tkbuf,	0x33B10		; 126, vocoder levels
	.equ tkshb,	0x33B90		; 126, the same moved. 
	.equ ceff,	0x33C10		; 514
	.equ calive,	0x33E20		; 508
	.equ arbuf,	0x34020		; 64, the arpeggiator's pattern
	.equ OUTBUF,	0x34060		; 80, the output meter. Free from 0x340B0 to 0x34D00
	.equ dbuf,	0x33A50		; 192
	.section .bss
	.balign 4
events:	.space 6*NEV*8
	.balign 4
kline:	.space 20
kos2:	.space 20
	.balign	4
	.balign 4
lanes:	.space 6*NLANE*MAXT
ucode:	.space NLANE*2
	.balign 4
apos:	.space 24			; how far each voice chip has travelled, in ms
ashown:	.space 24			; what it has been given
aidle:	.space 24			; since when nothing is held on it
aq:	.space 2
cway:	.space 1
	.space 1
ebuf:	.space 12
alast:	.space 2
achip:	.space 1
aleft:	.space 1
pslice:	.space 1
pchip:	.space 1
	.balign 4
	.balign 4
bssend:	.global bssend
