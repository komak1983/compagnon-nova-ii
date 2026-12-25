; Supernova II, keyboard and rack: the string, the tube, the Notch filter and the steady clock only. No looper, no menu: there is no room for them.
; The voice chips run the very program of the Nova II, so string and tube are the same words. build_sn2.py puts the addresses of
; the model in front, and behind them the parts shared with the Nova II, cut out of bend.s.
	.h8300h
	.text
	.global _start, sn_event, sn_sysex, sn_send, sn_pot, sn_tick, my_lcd, lcd_late, my_filt, my_filt2, bssend
_start:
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
; once per turn of the main loop, where it asks for a button: strings in the voice chips once a sound has asked, until turned off
sn_event:
	jsr	@lcd_late:24
	mov.b	@omode:24,r6l
	bne	1f:16
	mov.b	r6l,@oseen:24
1:	mov.b	@oseen:24,r6l
	mov.b	@ohave:24,r6h
	cmp.b	r6h,r6l
	beq	9f:16
	SAVEALL
	mov.b	r6l,@ohave:24
	jsr	@os_push:24
	RESTALL
9:	jmp	@OS_GETBTN:24
; the steady clock of the Nova II's version: a knob is being handled, the clock has just beaten (looper.s)
sn_pot:	jsr	@OS_GETPOT:24
	mov.w	e6,e6
	beq	1f:16
	mov.b	#1,r5l
	mov.b	r5l,@inpot:24
1:	rts
sn_tick:
	push.l	er0			; the instruction the hook replaced
	push.l	er0
	mov.b	#1,r0l
	mov.b	r0l,@ticked:24
	pop.l	er0
	jmp	@OS_TICK:24
; SysEx types the OS does not know: 60, then 3 = are you there, 6 kind = what the Notch filter becomes, 14 on = string and tube
sn_sysex:
	mov.b	@SYX+7:24,r6l
	cmp.b	#0x60,r6l
	bne	9f:16
	mov.b	@SYX+8:24,r6l
	mov.b	@SYX+9:24,r6h
	cmp.b	#3,r6l
	beq	3f:16
	cmp.b	#6,r6l
	beq	6f:16
	cmp.b	#14,r6l
	bne	9f:16
	cmp.b	#1,r6h
	bhi	9f:16
	mov.b	r6h,@omode:24
	bra	9f:16
6:	cmp.b	#3,r6h
	bhi	9f:16
	mov.b	r6h,@ftype:24
9:	jmp	@OS_SYXDONE:24
; the answer has the shape of the Nova's: 3, colour, amount, busy
3:	mov.l	@SYX:24,er6
	mov.l	er6,@SYXOUT:24
	mov.l	@SYX+4:24,er6
	mov.l	er6,@SYXOUT+4:24
	mov.l	#0x03000000,er6
	mov.l	er6,@SYXOUT+8:24
	mov.b	@omode:24,r6h
	mov.b	#0xF7,r6l
	mov.w	r6,@SYXOUT+12:24
	mov.l	#SYXOUT,er5
	mov.l	#14,er6
	jsr	@OS_SENDSYX:24
	jmp	@OS_SYXDONE:24
; at power-up the voice chips get our words behind Novation's
sn_send:
	cmp.l	#VPROG,er4
	bne	1f:16
	mov.w	e3,r0			; the length in the OS already counts our words
	sub.w	#STWORDS,r0
	mov.w	r0,e3
	jsr	@OS_DSPSEND:24
	mov.l	#stcode,er4		; the first line of strloop.asm, Novation's oscillator (92 words, P:$600) once more, then the rest
	mov.w	#2,e3
	jsr	@OS_DSPSEND:24
	mov.l	#(VPROG+6+3*0x600),er4
	mov.w	#92,e3
	jsr	@OS_DSPSEND:24
	mov.l	#(stcode+6),er4
	mov.w	#(STWORDS-94),e3
1:	jmp	@OS_DSPSEND:24
