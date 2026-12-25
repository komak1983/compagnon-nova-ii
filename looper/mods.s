; ------------------------------------------------------------- what is connected to what
; Move the modulation wheel: the display tells what it does to this sound, then what the pressure of the keys does, two at a time.
; Keep the keys pressed for half a second: the same for the pressure alone.
; Turn a knob: the free second line gives its value before the move and what else moves it; then what this envelope or LFO moves.
	.equ WHLMS,      2500		; the text stays that long after the last move
	.equ WPGMS,      1500		; next two connections
	.equ KNMS,       2000		; a knob left alone that long starts a new "was"
	.equ KEEPMS,     20000		; the second line stops turning its pages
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
	mov.b	r6h,@tkwheel:24
	mov.b	@kcsrc:24,r0l
	cmp.b	#0xFF,r0l
	beq	0f
	rts
0:	mov.b	@wlast:24,r0l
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
	cmp.b	#1,r0l
	beq	9f:16
	mov.b	#1,r0h
; r0h = 1 the wheel, 2 the pressure, 3 the start-up picture, 4 a connection being made (conn.s): on the display, from the first page
wheel_on:
	mov.b	r0h,@wshow:24
	mov.l	@MSNOW:24,er0
	mov.l	er0,@wpgt:24
	sub.b	r0l,r0l
	mov.b	r0l,@wpg:24
	jmp	@ask_lcd:24
9:	rts

; r1l = pressure on the keys. Playing must not disturb the display: only a pressure that lasts brings it
	.equ TPRESS,     40
	.equ TMS,        600
touch_seen:
	jsr	@conn_touch:24
	mov.b	@kcsrc:24,r0l
	cmp.b	#0xFF,r0l
	beq	0f
	rts
0:	cmp.b	#TPRESS,r1l
	bcc	1f:16
	sub.b	r0l,r0l
	mov.b	r0l,@tdown:24
	rts
1:	mov.b	@tdown:24,r0l
	bne	9f:16
	mov.b	#1,r0l
	mov.b	r0l,@tdown:24
	mov.l	@MSNOW:24,er0
	mov.l	er0,@ttime:24
9:	rts
; pressed for long enough?
touch_turn:
	mov.b	@tdown:24,r0l
	beq	9f:16
	mov.l	@MSNOW:24,er0
	mov.b	@tdown:24,r1l
	cmp.b	#1,r1l
	beq	2f:16
	mov.b	@wshow:24,r1l		; shown already: it stays as long as the keys are pressed
	cmp.b	#2,r1l
	bne	9f:16
	mov.l	er0,@wtime:24
9:	rts
2:	mov.l	@ttime:24,er1
	sub.l	er1,er0
	cmp.l	#TMS,er0
	bcs	9b:16
	mov.b	#2,r0l
	mov.b	r0l,@tdown:24
	mov.b	@page:24,r0l
	bne	9b:16
	mov.b	@menu:24,r0l
	bne	9b:16
	mov.b	@wshow:24,r0l
	bne	9b:16
	mov.l	@MSNOW:24,er0
	mov.l	er0,@wtime:24
	mov.b	#2,r0h
	jmp	@wheel_on:24

; once per turn of the main loop
mod_turn:
	push.l	er0
	push.l	er1
	mov.b	@booted:24,r0l		; first turn after power-up: Simon's signature
	bne	7f:16
	mov.b	#1,r0l
	mov.b	r0l,@booted:24
	mov.l	@MSNOW:24,er0
	mov.l	er0,@wtime:24
	mov.b	#3,r0h
	jsr	@wheel_on:24
7:	jsr	@touch_turn:24
	jsr	@knob_turn:24
	SAVEALL
	jsr	@live_turn:24
	jsr	@vu_turn:24
	jsr	@out_turn:24
	RESTALL
	jsr	@conn_turn:24
	jsr	@talk_turn:24
	mov.b	@wshow:24,r0l
	beq	8f:16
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
	pop.l	er0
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
	mov.b	@wshow:24,r0l
	cmp.b	#3,r0l
	beq	logo:16
	cmp.b	#4,r0l
	beq	conn_draw:16
	jsr	@cursnd:24
	mov.l	er4,er5
	sub.b	r3h,r3h			; connections found
	mov.b	@wshow:24,r0l
	cmp.b	#2,r0l
	beq	2f:16
	mov.l	#h_wheel,er0
	mov.l	er0,@mhead:24
	mov.l	#m_wheel,er2
	jsr	@mscan:24
	jsr	@mnone:24
2:	mov.l	#h_touch,er0
	mov.l	er0,@mhead:24
	mov.l	#m_touch,er2
	jsr	@mscan:24
	mov.b	@wshow:24,r0l
	cmp.b	#2,r0l
	bne	3f:16
	jsr	@mnone:24
3:
	inc.b	r3h
	shlr.b	r3h
	mov.b	r3h,@wpages:24
	rts

mnone:	mov.b	r3h,r3h
	bne	9f:16
	mov.l	#(m_none-2),er2
	mov.w	#0xFF80,r1
	jmp	@mentry:24
9:	rts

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
	mov.b	@mk2nd:24,r0l
	beq	11f:16
	mov.b	@mtgt:24,r0l
	cmp.b	r0l,r0h
	bne	12f:16
	mov.l	#kline,er6
	bra	3f:16
12:	rts
11:	mov.l	#LCDBUF,er6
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
1:
knob_snap:
	mov.w	#0xFFFF,r0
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

; before the OS's text goes to the display. The free second line has several pages, turned by knob_turn once the knob is left alone:
; the shape of the envelope, LFO or filter (pics.s); what moves this value and what it was; then, for the knobs of an envelope or an LFO, what that one moves
knob_line:
	mov.b	@klast:24,r0l
	cmp.b	#0xFF,r0l
	beq	9f:16
	mov.l	@MSNOW:24,er0
	mov.l	@ktime:24,er1
	mov.l	er0,er2
	sub.l	er1,er2
	cmp.l	#300,er2
	bcs	1f:16
	mov.b	@kforce:24,r1l
	bne	11f:16
	mov.l	#OSL1,er4		; same name, another value: the Compare button, held or let go. What moves it, or its shape, comes too
	mov.l	#kl1,er5
	mov.b	#4,r3l
13:	mov.l	@er4+,er2
	mov.l	@er5+,er1
	cmp.l	er1,er2
	bne	9f:16
	dec.b	r3l
	bne	13b:16
	mov.l	@er4,er2
	mov.l	@er5,er1
	cmp.l	er1,er2
	bne	1f:16
	mov.l	@kpgt:24,er1		; the OS writes it twice when the button is let go
	mov.l	er0,er2
	sub.l	er1,er2
	cmp.l	#300,er2
	bcs	11f:16
9:	rts
1:	mov.l	er0,@kpgt:24		; the knob moves: first page
	sub.b	r1l,r1l
	mov.b	r1l,@kpg:24
	mov.l	#OSL1,er4
	mov.l	#kl1,er5
	mov.b	#5,r1l
12:	mov.l	@er4+,er0
	mov.l	er0,@er5
	adds	#4,er5
	dec.b	r1l
	bne	12b:16
11:	sub.b	r1l,r1l
	mov.b	r1l,@kforce:24
	mov.b	r1l,@kpages:24
	mov.l	#OSL2,er4		; free, or holding what we put there?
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
	mov.b	@kown:24,r0l		; the OS's own line, kept when a drawing took its place: back once nothing is to be drawn (another wave)
	beq	42f:16
	mov.b	r1l,r1l
	beq	41f:16			; the OS wrote a new one
	cmp.b	#2,r1l
	beq	41f:16			; or left it blank
	push.w	r1
	jsr	@cursnd:24
	mov.l	er4,er5
	jsr	@pic_kind:24
	mov.b	r1l,r0l
	pop.w	r1
	cmp.b	#9,r0l
	bcc	42f:16
	sub.b	r0l,r0l
	mov.b	r0l,@kown:24
	mov.l	#kos2,er5
	mov.l	#OSL2,er6
	mov.b	#5,r1h
	bra	1f:16
41:	sub.b	r0l,r0l
	mov.b	r0l,@kown:24
42:	mov.b	r1l,r1l
	bne	49f:16
	mov.b	@klast:24,r0l		; taken by the OS, for the amount of one source. The value knob of an oscillator gets its wave there:
	cmp.b	#2,r0l			; every source follows on the next page
	bne	9b:16
	jsr	@cursnd:24
	mov.l	er4,er5
	jsr	@pic_kind:24
	cmp.b	#9,r1l
	bcs	9b:16
	mov.l	#OSL2,er4
	mov.l	#kos2,er5
	mov.b	#5,r1h
48:	mov.l	@er4+,er0
	mov.l	er0,@er5
	adds	#4,er5
	dec.b	r1h
	bne	48b:16
	mov.b	#1,r0l
	mov.b	r0l,@kown:24
49:	mov.l	#kline,er5
	mov.l	#0x20202020,er0
	mov.b	#5,r1h
5:	mov.l	er0,@er5
	adds	#4,er5
	dec.b	r1h
	bne	5b:16
	jsr	@cursnd:24
	mov.l	er4,er5			; er5 = the sound, all along
	jsr	@pic_kind:24		; an envelope, an LFO, the filter: its shape is the first page
	mov.b	@kpg:24,r0l
	mov.b	r1l,@kpic:24
	beq	52f:16
	mov.b	r0l,r0l
	bne	51f:16
	push.l	er5
	jsr	@pic_draw:24
	pop.l	er5
	mov.l	#kline,er6
	mov.b	#1,r0h
53:	mov.b	r0h,@er6
	adds	#1,er6
	inc.b	r0h
	cmp.b	#21,r0h
	bne	53b
	sub.b	r0l,r0l
51:	dec.b	r0l
52:	mov.b	r0l,@kp:24		; page of text, 0xFF while the shape is there
	jsr	@kfind:24
	jsr	@kbase:24
	sub.w	r3,r3			; r3h connections, r3l columns used
	mov.l	er2,er2
	beq	6f:16
	jsr	@ksrc:24
6:	mov.b	@kp:24,r0l
	bne	7f:16
	cmp.b	#13,r3l
	bcc	7f:16
	sub.b	r0l,r0l
	mov.b	r0l,@kwok:24
	push.w	r3
	jsr	@kwas:24
	pop.w	r3
	mov.b	r3h,r3h			; a plain value, nothing moves it, no shape: a gauge, with a notch where it was
	bne	7f:16
	mov.b	@kpic:24,r0l
	bne	7f:16
	mov.b	@kwok:24,r0l
	beq	7f:16
	push.w	r3
	push.l	er5
	jsr	@gauge:24
	pop.l	er5
	pop.w	r3
7:	mov.b	#1,r2h			; pages so far
	cmp.b	#4,r3h
	bcs	71f:16
	inc.b	r2h
71:	mov.b	@kp:24,r0l		; the pages that follow: one connection each
	sub.b	r2h,r0l			; 0xF0 and more: not there yet
	mov.b	r0l,@mtgt:24
	push.w	r2
	jsr	@kmoves:24
	pop.w	r2
	add.b	r3h,r2h
	mov.b	@kpic:24,r0l
	beq	72f
	inc.b	r2h
72:	mov.b	r2h,@kpages:24
8:	mov.l	#kline,er5
	mov.l	#OSL2,er6
	mov.b	#5,r1h
1:	mov.l	@er5+,er0
	mov.l	er0,@er6
	adds	#4,er6
	dec.b	r1h
	bne	1b:16
	rts

; next page of the second line, once the knob is left alone; after a while it stops on the first
knob_turn:
	mov.b	@lvon:24,r0l		; a note walks along the drawing: it stays
	bne	9f:16
	mov.b	@kpages:24,r0l
	cmp.b	#2,r0l
	bcs	9f:16
	mov.b	@wshow:24,r0l
	bne	9f:16
	mov.b	@page:24,r0l
	bne	9f:16
	mov.b	@menu:24,r0l
	bne	9f:16
	mov.l	@MSNOW:24,er0
	mov.l	@kpgt:24,er1
	sub.l	er1,er0
	cmp.l	#WPGMS,er0
	bcs	9f:16
	mov.l	@MSNOW:24,er0
	mov.l	er0,@kpgt:24
	mov.l	@ktime:24,er1
	sub.l	er1,er0
	cmp.l	#KEEPMS,er0
	bcs	1f:16
	mov.b	@kpg:24,r0l
	beq	9f:16
1:	push.l	er4
	push.l	er5
	mov.l	#OSL1,er4		; the OS has moved on to something else?
	mov.l	#kl1,er5
2:	mov.l	@er4+,er0
	mov.l	@er5+,er1
	cmp.l	er1,er0
	bne	3f:16
	cmp.l	#(OSL1+20),er4
	bne	2b:16
	pop.l	er5
	pop.l	er4
	mov.b	@kpages:24,r0h
	mov.b	@kpg:24,r0l
	inc.b	r0l
	cmp.b	r0h,r0l
	bcs	4f:16
	sub.b	r0l,r0l
4:	mov.b	r0l,@kpg:24
	mov.b	#1,r0l
	mov.b	r0l,@kforce:24
	jmp	@ask_lcd:24
3:	pop.l	er5
	pop.l	er4
	sub.b	r0l,r0l
	mov.b	r0l,@kpages:24
9:	rts

; which number of the sound does the knob change? -> koff; kfmt = how its value is written: '0' or '1', '+' or '-', 0 = something else
kfind:	push.l	er5
	sub.b	r0l,r0l
	mov.b	r0l,@kfmt:24
	mov.l	@ksnd:24,er0
	cmp.l	er0,er5
	bne	9f:16
	mov.l	#(OSL1+17),er4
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
3:	mov.b	r2l,@kfmt:24
	mov.b	r1l,@knew:24
	mov.w	@koff:24,r3
	cmp.w	#0xFFFF,r3
	bne	9f:16
	sub.l	er3,er3
	mov.l	#ksnap,er4
4:	mov.w	@er5+,r0
	mov.w	@er4+,e0
	cmp.w	e0,r0
	bne	5f
41:	adds	#2,er3
	cmp.w	#SNDLEN,r3
	bcs	4b
	bra	9f:16
5:	mov.w	e0,r2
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
9:	pop.l	er5
	rts

; can something move that number? -> er4 = its place, er2 = its sources, or er2 = 0
kbase:	mov.w	@koff:24,r1
	cmp.w	#0xFFFF,r1
	bne	1f:16
	mov.l	@OSL1:24,er0		; a value that has not changed yet: the filter's two are known by name
	cmp.l	#0x46696C74,er0		; "Filt"er
	bne	9f:16
	mov.b	@OSL1+7:24,r0l
	mov.w	#211,r1
	cmp.b	#'c',r0l
	beq	1f:16
	mov.w	#221,r1
	cmp.b	#'r',r0l
	bne	9f:16
1:	mov.b	r1h,r1h
	bne	9f:16
	mov.l	#kb_tab,er4
2:	mov.b	@er4+,r0l
	beq	9f:16
	mov.b	@er4+,r0h
	cmp.b	r0l,r1l
	bne	2b:16
	mov.b	r0h,r0l
	extu.w	r0
	extu.l	er0
	add.l	#ks_osc,er0
	mov.l	er0,er2
	extu.l	er1
	mov.l	er1,er4
	add.l	er5,er4
	rts
9:	sub.l	er2,er2
	rts

; its sources, three to a page: er4 = the number's place, er2 = table; adds to r3h and r3l
ksrc:	mov.l	#kline,er6
1:	mov.b	@er2,r0l
	beq	8f:16
	extu.w	r0
	extu.l	er0
	add.l	er4,er0
	mov.b	@er0,r1l
	cmp.b	#0x40,r1l
	beq	3f:16
	inc.b	r3h
	mov.b	r3h,r0h			; 1 to 3 on page 0, 4 to 6 on page 1
	mov.b	@kp:24,r0l
	beq	11f:16
	dec.b	r0l
	bne	3f:16
	add.b	#-3,r0h
	ble	3f:16
11:	cmp.b	#4,r0h
	bcc	3f:16
	mov.b	@(1,er2),r0l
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
8:	cmp.b	#4,r3h
	bcs	9f:16
	mov.b	@kp:24,r0l
	bne	9f:16
	mov.w	#0x2E2E,r0		; the rest follows
	mov.w	r0,@kline+18:24
9:	rts

; the value before the move, written like the one on the first line
kwas:	mov.b	@kfmt:24,r2l
	beq	9f:16
	mov.w	@koff:24,r3
	cmp.w	#0xFFFF,r3
	beq	9f:16
	extu.l	er3
	add.l	#ksnap,er3
	mov.b	@er3,r1l
	mov.b	r1l,@kold:24
	mov.b	#1,r0l
	mov.b	r0l,@kwok:24
	push.l	er5
	mov.l	#(kline+13),er6
	mov.l	#t_was,er5
	jsr	@mcopy:24
	pop.l	er5
	cmp.b	#'0',r2l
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
9:	rts

; a knob of an envelope or an LFO: what that one moves, the mtgt-th of them into kline -> r3h = how many
kmoves:	sub.b	r3h,r3h
	mov.l	@OSL1:24,er0
	mov.b	@OSL1+4:24,r1l
	add.b	#-'1',r1l
	cmp.b	#3,r1l
	bcc	9f:16
	cmp.l	#0x4C464F20,er0		; "LFO "
	beq	1f:16
	cmp.l	#0x456E7620,er0		; "Env "
	bne	9f:16
	dec.b	r1l
	bpl	2f:16
	mov.b	#1,r0l			; envelope 1 is the volume's
	mov.b	r0l,@mk2nd:24
	mov.l	#h_moves,er0
	mov.l	er0,@mhead:24
	mov.l	#(m_vol-2),er2
	bra	5f:16
1:	cmp.b	#2,r1l
	bcc	9f:16
	add.b	#2,r1l
2:	mov.b	#1,r0l
	mov.b	r0l,@mk2nd:24
	mov.l	#h_moves,er0
	mov.l	er0,@mhead:24
	extu.w	r1
	extu.l	er1
	push.l	er1
	push.l	er5
	add.l	er1,er5			; the four sources follow each other in the sound
	mov.l	#m_src,er2
	jsr	@mscan:24
	pop.l	er5
	pop.l	er1
	cmp.b	#1,r1l			; envelope 3 moves the speed of the LFOs as well
	bne	4f:16
	mov.l	#m_env3,er2
	jsr	@mscan:24
4:	mov.b	r3h,r3h
	bne	6f:16
	mov.l	#(m_none-1),er2
5:	mov.w	#0xFF80,r1
	jsr	@mentry:24
6:	sub.b	r0l,r0l
	mov.b	r0l,@mk2nd:24
9:	rts

h_wheel: .asciz	"Wheel>"
h_touch: .asciz	"Touch>"
t_osc:	.asciz	"Osc "
t_on:	.asciz	"O1 "
t_was:	.asciz	"was "
m_none:	.asciz	" nothing"
m_vol:	.asciz	"Volume"
h_moves: .asciz	"moves "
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
; the same for envelope 2; envelope 3, LFO 1 and LFO 2 are in the next three bytes
m_src:
	MD	214,0,"Filter freq"
	MD	224,0,"Filter reso"
	MD	29,34,"pitch"
	MD	126,6,"level"
	MD	43,34,"width"
	MD	49,34,"sync"
	MD	37,34,"harden"
	MD	144,0,"Ring 1*3"
	MD	150,0,"Ring 2*3"
	MD	156,0,"Noise level"
	MD	203,0,"Noise soft"
	.byte	0
m_env3:
	MD	164,0,"LFO1 speed"
	MD	174,0,"LFO2 speed"
	.byte	0
; numbers that something can move, and their sources: distance from the number, two letters
; the second byte is the place of the table after ks_osc: 0, 21 (the filter's) or 46 (the LFOs')
kb_tab:	.irp	b,27,61,95,41,75,109,47,81,115,35,69,103,124,130,136,142,148,154,201
	.byte	\b,0
	.endr
	.byte	211,21, 221,21, 163,46, 173,46, 0
ks_osc:	.byte	2,'E','2',0, 3,'E','3',0, 4,'L','1',0, 5,'L','2',0, 1,'W','h',0, 0
ks_flt:	.byte	3,'E','2',0, 4,'E','3',0, 5,'L','1',0, 6,'L','2',0, 1,'W','h',0, 2,'T','o',0, 0
ks_lfo:	.byte	1,'E','3',0, 2,'W','h',0, 3,'T','o',0, 0
	.balign	4
wtime:	.long	0
wpgt:	.long	0
mhead:	.long	0
ktime:	.long	0
kpgt:	.long	0
kl1:	.space	20
ttime:	.long	0
ksnd:	.long	0
koff:	.word	0xFFFF
wshow:	.byte	0
wlast:	.byte	0
kpg:	.byte	0
booted:	.byte	0
kpages:	.byte	0
kpic:	.byte	0
kwok:	.byte	0
kold:	.byte	0
knew:	.byte	0
kp:	.byte	0
kforce:	.byte	0
kown:	.byte	0
potpass:	.byte	0
kfmt:	.byte	0
mk2nd:	.byte	0
mtgt:	.byte	0
tdown:	.byte	0		; 1 the keys are pressed, 2 and that was dealt with
wpg:	.byte	0
wpages:	.byte	0
klast:	.byte	0xFF
	.balign	2
