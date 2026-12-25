; Colour of the oscillators: another curve in the voice chips (docs/couleur.md).
; Distortion: the same table in the two effects chips. Filter: other weights for the Notch type.
; Fold: another overdrive table (Y:$600-$7FF), so that the overdrive folds the wave instead of squashing it.
; The curve is Y:$800-$BFF of every voice chip. Written 64 words at a time from the main loop, so that notes come first.
	.equ SYX,        0x05FCEE	; SysEx message just received, F0 first
	.equ SYXLEN,     0x041DC6	; its length, F0 and F7 included
	.equ SYXOUT,     0x05FEEE	; where answers are written
	.equ OS_SYXDONE, 0x02095E	; end of the OS SysEx routine
	.equ OS_SENDSYX, 0x02FD2E	; send er6 bytes from er5
	.equ OS_DSPADDR, 0x0048E8	; chip er5: next words go to address r4 (bit 15 = Y)
	.equ DSPCUR,     0x27F8C6	; address the OS believes the current chip is at, FFFF = none
	.equ VOICES,     0x039B6C	; voices found at power-up, 4 per chip
	.equ VOFFS,      0x27F8CB	; first of them in the table below
	.equ VCHIP,      0x0308DA	; voice -> entry of the chip table
	.equ CHIPS,      0x0307AE	; 20 bytes per chip, address at +8
	.equ ORGDRIVE,   0x03531C	; Novation's overdrive table, 512 words: 1/(2(1+i/512))
	.equ ORGCURVE,   0x03591C	; Novation's curve in the OS, 3 bytes a word
	.equ OSPAGE,     0x05F990	; page on the display, its number at +16h
	.equ PG_HARDEN,  0x72
	.equ OS_DSPWORD, 0x00499A	; word e1:r1h to address r4 of the current chip
	.equ OS_DSPNEXT, 0x004A0A	; word e1:r1h to the next address
	.equ FXPROG,     0x03366E	; the effects chips' program in the OS: length, address, words
	.equ VPROG,      0x032054	; the voice chips'
	.equ MIXPROG,    0x030910	; the same for the mixing chip
	.equ OS_FILT1,   0x0063FC	; inside the routine that starts a note: after the filter's first word
	.equ OS_FILT2,   0x0064AC	; and after its nine words
	.equ OS_DSPSEND, 0x004776	; e3 words from er4 to chip er5
	.equ NSHAPE,     254		; points kept, one in four
	.equ COL_USER,   8		; colours: 0 original, 1-7 ours, 8 received, 9 and 10 follow the keys, 11 to 13 the wavetable
	.equ COL_BLOOM,  9
	.equ COL_SETTLE, 10
	.equ COL_TABLE,  11		; the amount is the place in the table
	.equ COL_TUP,    12		; the note goes up it, like Bloom
	.equ COL_TDOWN,  13		; or down, like Settle
	.equ WPOINTS,    127		; points of a wave, one in four, the rest of the curve stays level
	.equ TOURMS,     3072		; from one end of the tour to the other
	.equ VKEY,       0x039C4A	; bit 6: the key of voice 1 is held; 24 bytes a voice

; jumped to by the OS for SysEx types it does not know
my_sysex:
	mov.b	@SYX+7:24,r6l
	cmp.b	#0x60,r6l
	bne	9f:16
	mov.b	@SYX+8:24,r6l
	cmp.b	#2,r6l
	bcs	1f:16
	beq	5f:16
	cmp.b	#3,r6l
	beq	6f:16
	cmp.b	#4,r6l
	beq	8f:16
	cmp.b	#5,r6l
	beq	10f:16
	cmp.b	#6,r6l
	beq	11f:16
	cmp.b	#7,r6l
	beq	12f:16
	cmp.b	#8,r6l
	beq	13f:16
	cmp.b	#9,r6l
	beq	16f:16
	cmp.b	#10,r6l
	beq	17f:16
	cmp.b	#11,r6l
	beq	18f:16
	cmp.b	#12,r6l
	beq	19f:16
	cmp.b	#13,r6l
	beq	20f:16
	cmp.b	#14,r6l
	beq	21f:16
	.ifndef SN2
	cmp.b	#15,r6l
	beq	peek:16
	cmp.b	#16,r6l
	beq	talk_syx:16
	cmp.b	#17,r6l
	beq	talk_syx2:16
	.endif
9:	jmp	@OS_SYXDONE:24
; 0 and 1: half a curve, 127 points of 14 bits, then the sum
1:	mov.w	@SYXLEN:24,r5
	cmp.w	#265,r5
	bne	9b:16
	mov.l	#(SYX+9),er5
	mov.w	#254,r4
	sub.b	r0l,r0l
2:	mov.b	@er5+,r0h
	add.b	r0h,r0l
	dec.w	#1,r4
	bne	2b:16
	and.b	#0x7F,r0l
	mov.b	@er5,r0h
	cmp.b	r0h,r0l
	bne	9b:16
	mov.l	#(SYX+9),er5
	mov.l	#cuser,er4
	mov.b	r6l,r6l
	beq	3f:16
	add.l	#254,er4
3:	mov.b	#127,r0l
4:	mov.b	@er5+,r6h		; 7 high bits, 7 low bits, 8192 = nothing
	mov.b	@er5+,r6l
	shll.b	r6l
	shll.w	r6
	xor.b	#0x80,r6h
	mov.w	r6,@er4
	adds	#2,er4
	dec.b	r0l
	bne	4b:16
	mov.b	@SYX+8:24,r6l
	beq	9b:16			; the first half waits for the other
	mov.b	#COL_USER,r6l
	mov.b	r6l,@cmat:24
	mov.b	@cdose:24,r6l
	bne	7f:16
	mov.b	#127,r6l		; so that something is heard
	mov.b	r6l,@cdose:24
	bra	7f:16
; 2: colour and amount
5:	mov.b	@SYX+9:24,r6l
	cmp.b	#COL_TDOWN,r6l
	bhi	9b:16
	mov.b	r6l,@cmat:24
	mov.b	@SYX+10:24,r6l
	mov.b	r6l,@cdose:24
7:	mov.b	#1,r6l
	mov.b	r6l,@cdirty:24
	mov.b	r6l,@mdirty:24
	jmp	@OS_SYXDONE:24
; 4: overdrive, kind and amount
8:	mov.b	@SYX+9:24,r6l
	cmp.b	#5,r6l
	bhi	9b:16
	mov.b	r6l,@dtype:24
	mov.b	@SYX+10:24,r6l
	mov.b	r6l,@damt:24
	mov.b	#1,r6l
	mov.b	r6l,@ddirty:24
	mov.b	r6l,@mdirty:24
	jmp	@OS_SYXDONE:24
; 5: distortion effect, kind and amount
10:	mov.b	@SYX+9:24,r6l
	cmp.b	#5,r6l
	bhi	9b:16
	mov.b	r6l,@xtype:24
	mov.b	@SYX+10:24,r6l
	mov.b	r6l,@xamt:24
	mov.b	#1,r6l
	mov.b	r6l,@xdirty:24
	mov.b	r6l,@mdirty:24
	jmp	@OS_SYXDONE:24
; 6: what the Notch filter becomes
11:	mov.b	@SYX+9:24,r6l
	cmp.b	#3,r6l
	bhi	9b:16
	mov.b	r6l,@ftype:24
	mov.b	#1,r6l
	mov.b	r6l,@mdirty:24
	jmp	@OS_SYXDONE:24
; 10: the reverb, kind and movement
17:	mov.b	@SYX+9:24,r6l
	cmp.b	#4,r6l
	bhi	9b:16
	mov.b	r6l,@rtype:24
	mov.b	@SYX+10:24,r6l
	and.b	#0x7F,r6l
	mov.b	r6l,@ramt:24
	mov.b	#1,r6l
	mov.b	r6l,@rdirty:24
	mov.b	r6l,@mdirty:24
	jmp	@OS_SYXDONE:24
; 11: the echo, kind and wear
18:	mov.b	@SYX+9:24,r6l
	cmp.b	#1,r6l
	bhi	9b:16
	mov.b	r6l,@tkind:24
	mov.b	@SYX+10:24,r6l
	and.b	#0x7F,r6l
	mov.b	r6l,@tamt:24
	mov.b	#1,r6l
	mov.b	r6l,@tdirty:24
	mov.b	r6l,@mdirty:24
	jmp	@OS_SYXDONE:24
; 12: the chorus, kind and amount
19:	mov.b	@SYX+9:24,r6l
	cmp.b	#4,r6l
	bhi	9b:16
	mov.b	r6l,@htype:24
	mov.b	@SYX+10:24,r6l
	and.b	#0x7F,r6l
	mov.b	r6l,@hamt:24
	mov.b	#1,r6l
	mov.b	r6l,@hdirty:24
	mov.b	r6l,@mdirty:24
	jmp	@OS_SYXDONE:24
; 13: the comb filter, kind and how long it rings
20:	mov.b	@SYX+9:24,r6l
	cmp.b	#2,r6l
	bhi	9b:16
	mov.b	r6l,@stype:24
	mov.b	@SYX+10:24,r6l
	and.b	#0x7F,r6l
	mov.b	r6l,@samt:24
	mov.b	#1,r6l
	mov.b	r6l,@sdirty:24
	mov.b	r6l,@mdirty:24
	jmp	@OS_SYXDONE:24
; 14: the string in place of oscillator 3
21:	mov.b	@SYX+9:24,r6l
	cmp.b	#1,r6l
	bhi	9b:16
	mov.b	r6l,@omode:24
	mov.b	r6l,@mdirty:24
	jmp	@OS_SYXDONE:24
; 9: the loop, which outputs and how much
16:	mov.b	@SYX+9:24,r6l
	cmp.b	#3,r6l
	bhi	9b:16
	mov.b	r6l,@ktype:24
	mov.b	@SYX+10:24,r6l
	and.b	#0x7F,r6l
	mov.b	r6l,@kamt:24
	mov.b	#1,r6l
	mov.b	r6l,@kdirty:24
	mov.b	r6l,@mdirty:24
	jmp	@OS_SYXDONE:24
; 8: one of the table's eight waves: its number, 127 points of 14 bits, then the sum
13:	mov.w	@SYXLEN:24,r5
	cmp.w	#266,r5
	bne	9b:16
	mov.b	@SYX+9:24,r6l
	cmp.b	#7,r6l
	bhi	9b:16
	mov.l	#(SYX+10),er5
	mov.w	#(2*WPOINTS),r4
	sub.b	r0l,r0l
14:	mov.b	@er5+,r0h
	add.b	r0h,r0l
	dec.w	#1,r4
	bne	14b:16
	and.b	#0x7F,r0l
	mov.b	@er5,r0h
	cmp.b	r0h,r0l
	bne	9b:16
	sub.b	r6h,r6h
	mov.w	#(2*WPOINTS),r4
	mulxu.w	r4,er6
	add.l	#waves,er6
	mov.l	er6,er4
	mov.l	#(SYX+10),er5
	mov.b	#WPOINTS,r0l
15:	mov.b	@er5+,r6h
	mov.b	@er5+,r6l
	shll.b	r6l
	shll.w	r6
	xor.b	#0x80,r6h
	mov.w	r6,@er4
	adds	#2,er4
	dec.b	r0l
	bne	15b:16
	mov.b	@cmat:24,r6l
	cmp.b	#COL_TABLE,r6l
	bcs	9b:16
	bra	7b:16
; 7: our own effect, kind and amount
12:	mov.b	@SYX+9:24,r6l
	cmp.b	#3,r6l
	bhi	9b:16
	mov.b	r6l,@etype:24
	mov.b	@SYX+10:24,r6l
	and.b	#0x7F,r6l
	mov.b	r6l,@eamt:24
	mov.b	#1,r6l
	mov.b	r6l,@edirty:24
	mov.b	r6l,@mdirty:24
	jmp	@OS_SYXDONE:24
; 3: which colour, which amount, still being written or not
6:	mov.l	@SYX:24,er6
	mov.l	er6,@SYXOUT:24
	mov.l	@SYX+4:24,er6
	mov.l	er6,@SYXOUT+4:24
	mov.b	#3,r6h
	mov.b	@cmat:24,r6l
	mov.w	r6,@SYXOUT+8:24
	mov.b	@cdose:24,r6h
	mov.b	@cleft:24,r6l
	mov.b	@cdirty:24,r5l
	or.b	r5l,r6l
	mov.b	@ddirty:24,r5l
	or.b	r5l,r6l
	mov.b	@dleft:24,r5l
	or.b	r5l,r6l
	mov.b	@xdirty:24,r5l
	or.b	r5l,r6l
	mov.b	@xleft:24,r5l
	or.b	r5l,r6l
	beq	61f:16
	mov.b	#1,r6l
61:	mov.w	r6,@SYXOUT+10:24
	mov.b	@dtype:24,r6h
	mov.b	@damt:24,r6l
	mov.w	r6,@SYXOUT+12:24
	mov.b	@xtype:24,r6h
	mov.b	@xamt:24,r6l
	mov.w	r6,@SYXOUT+14:24
	mov.b	@ftype:24,r6h
	mov.b	@etype:24,r6l
	mov.w	r6,@SYXOUT+16:24
	mov.b	@eamt:24,r6h
	mov.b	#0xF7,r6l
	mov.w	r6,@SYXOUT+18:24
	mov.l	#SYXOUT,er5
	mov.l	#20,er6
	jsr	@OS_SENDSYX:24
	jmp	@OS_SYXDONE:24

.ifndef SN2
; 15: read memory, for the diagnosis of a real machine. Address in four bytes of 7 bits, then how many bytes, 64 at most.
; Memory only (RAM, flash, ROM), never a device: reading one could disturb it. The answer gives each byte as two halves.
peek:	SAVEALL
	mov.l	#SYX,er5
	mov.l	#SYXOUT,er6
	mov.b	#14,r2l
1:	mov.b	@er5+,r0l
	mov.b	r0l,@er6
	adds	#1,er6
	dec.b	r2l
	bne	1b
	mov.l	#(SYX+9),er5
	sub.l	er1,er1
	mov.b	#4,r2l
2:	mov.b	#7,r2h
3:	shll.l	er1
	dec.b	r2h
	bne	3b
	mov.b	@er5+,r0l
	and.b	#0x7F,r0l
	or.b	r0l,r1l
	dec.b	r2l
	bne	2b
	mov.b	@er5,r2l
	cmp.b	#64,r2l
	bls	4f
	mov.b	#64,r2l
4:	mov.l	er1,er0
	bsr	pk_ok
	bne	5f
	sub.l	er0,er0
	mov.b	r2l,r0l
	add.l	er1,er0
	subs	#1,er0
	bsr	pk_ok
	beq	6f
5:	sub.b	r2l,r2l
6:	mov.b	r2l,@SYXOUT+13:24
	mov.b	r2l,r2l
	beq	8f
7:	mov.b	@er1+,r0l
	mov.b	r0l,r0h
	shlr.b	r0h
	shlr.b	r0h
	shlr.b	r0h
	shlr.b	r0h
	and.b	#15,r0l
	mov.b	r0h,@er6
	mov.b	r0l,@(1,er6)
	adds	#2,er6
	dec.b	r2l
	bne	7b
8:	mov.b	#0xF7,r0l
	mov.b	r0l,@er6
	adds	#1,er6
	sub.l	#SYXOUT,er6
	mov.l	#SYXOUT,er5
	jsr	@OS_SENDSYX:24
	RESTALL
	jmp	@OS_SYXDONE:24
; Z set when er0 is memory
pk_ok:	cmp.l	#0x100000,er0
	bcs	1f
	cmp.l	#0x200000,er0
	bcs	2f
	cmp.l	#0x280000,er0
	bcs	1f
	cmp.l	#0x400000,er0
	bcs	2f
	cmp.l	#0x500000,er0
	bcs	1f
	cmp.l	#0x600000,er0
	bcs	2f
	cmp.l	#0x700000,er0
	bcs	1f
2:	mov.b	#1,r0l
	rts
1:	sub.b	r0l,r0l
	rts
	.endif

; the OS sends a chip its program, at power-up: the effects chips get ours behind it
my_send:
	cmp.l	#MIXPROG,er4
	beq	2f:16
	cmp.l	#VPROG,er4
	beq	3f:16
	cmp.l	#FXPROG,er4
	bne	1f:16
	mov.w	e3,r0			; the length in the OS already counts our words
	sub.w	#FXWORDS,r0
	mov.w	r0,e3
	jsr	@OS_DSPSEND:24
	mov.l	#fxcode,er4
	mov.w	#FXWORDS,e3
1:	jmp	@OS_DSPSEND:24
2:	mov.w	e3,r0
	sub.w	#LPWORDS,r0
	mov.w	r0,e3
	jsr	@OS_DSPSEND:24
	mov.l	#lpcode,er4
	mov.w	#LPWORDS,e3
	jmp	@OS_DSPSEND:24
3:	mov.w	e3,r0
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
	jmp	@OS_DSPSEND:24

; the reverb: its sizes (plate.asm). Amount = how far the lengths move, 64 = as designed
	.include "plates.s"
rv_push:
	mov.b	@rtype:24,r0l
	beq	5f:16
	dec.b	r0l
	mov.b	#PLBYTES,r0h
	mulxu.b	r0h,r0
	extu.l	er0
	add.l	#plates,er0
	mov.l	#dbuf,er1
	mov.b	#PLBYTES,r2l
1:	mov.b	@er0+,r2h
	mov.b	r2h,@er1
	adds	#1,er1
	dec.b	r2l
	bne	1b:16
	mov.b	@dbuf+PLMOD:24,r0l	; how far the lengths move
	mov.b	@ramt:24,r0h
	mulxu.b	r0h,r0
	shll.w	r0
	shll.w	r0
	mov.b	r0h,@dbuf+PLMOD:24
	mov.b	#7,r1l
	jsr	@2f:24
	mov.b	#8,r1l
2:	push.w	r1
	mov.w	#PLDATA,r4
	jsr	@aim1:24
	mov.l	#dbuf,er6
	mov.b	#PLWORDS,r0l
	jsr	@sendn:24
	pop.w	r1
	push.w	r1
	mov.w	#0x0033,r4		; shimmer
	jsr	@aim1:24
	mov.l	#dbuf+PLSHIM,er6
	mov.b	#1,r0l
	jsr	@sendn:24
	pop.w	r1
	push.w	r1
	mov.w	#0x003E,r4
	jsr	@aim1:24
	mov.l	#dbuf+PLDECAY,er6
	mov.b	#1,r0l
	jsr	@sendn:24
	pop.w	r1
5:	rts
; r0h words of ebuf to address r4 of chip r1l
few:	push.w	r0
	jsr	@aim1:24
	pop.w	r0
	mov.b	r0h,r0l
	mov.l	#ebuf,er6
	jmp	@sendn:24
; the echo (tape.asm): how far it wavers, how much of the highs it keeps
tp_push:
	sub.l	er0,er0
	mov.l	er0,@ebuf:24
	mov.l	er0,@ebuf+4:24
	mov.b	@tkind:24,r0l
	beq	1f:16
	mov.b	@tamt:24,r0l
	mov.b	#101,r0h
	mulxu.b	r0h,r0
	shll.w	r0
	mov.b	r0h,r0h
	bne	3f:16
	mov.b	#1,r0h
3:	mov.b	r0h,@ebuf+2:24
	mov.b	@tamt:24,r0l
	shlr.b	r0l
	mov.b	r0l,r0h
	shlr.b	r0h
	add.b	r0h,r0l
	mov.b	#0x7F,r0h
	sub.b	r0l,r0h
	mov.b	r0h,@ebuf+3:24
1:	mov.b	#7,r1l
	jsr	@4f:24
	mov.b	#8,r1l
4:	mov.w	#0x003B,r4
	mov.b	#2,r0h
	bra	few:16

; the chorus (mirror.asm, wide.asm, jet.asm): how wide, then the jet's sweep and level
ch_push:
	mov.l	#ebuf,er2
	sub.l	er0,er0
	mov.l	er0,@er2
	mov.l	er0,@(4,er2)
	mov.l	er0,@(8,er2)
	mov.b	@hamt:24,r0l
	mov.b	@htype:24,r1l
	beq	1f:16
	dec.b	r1l
	beq	2f:16
	cmp.b	#3,r1l			; ensemble: wide, and the quick shake (mirror.asm)
	bne	6f:16
	mov.b	#6,r1h
	mov.b	r0l,r1l
	mulxu.b	r1h,r1
	mov.b	r1h,@(6,er2)
	mov.b	r1l,@(7,er2)
	mov.b	#127,r0l
	bra	2f
6:	mov.b	r0l,r0l			; jet: as wide as can be
	bne	3f:16
	mov.b	#1,r0l
3:	mov.b	r0l,@(6,er2)
	mov.b	#0x58,r0h
	dec.b	r1l
	beq	4f:16
	mov.b	#0xA8,r0h
4:	mov.b	r0h,@(9,er2)
	mov.b	#127,r0l
2:	mov.b	r0l,@er2		; wide: amount / 128
	cmp.b	#127,r0l
	bne	1f:16
	mov.w	#0xFFFF,r0
	mov.b	r0h,@(1,er2)
	mov.b	r0l,@(2,er2)
1:	mov.b	#7,r1l
	jsr	@5f:24
	mov.b	#8,r1l
5:	mov.w	#0x003F,r4
	mov.b	#4,r0h
	bra	few:16

; the comb filter as a string (string.asm, tune.asm): highs kept, what goes in, what comes back. u = 127 - amount
st_push:
	mov.l	#ebuf,er2
	sub.l	er0,er0
	mov.l	er0,@er2
	mov.l	er0,@(4,er2)
	mov.b	r0l,@(8,er2)
	mov.b	@stype:24,r1l
	beq	1f:16
	mov.w	#0x4CCC,r0		; 0.6
	mov.b	r0h,@er2
	mov.b	r0l,@(1,er2)
	mov.b	#127,r1l
	mov.b	@samt:24,r0l
	sub.b	r0l,r1l
	extu.w	r1
	mov.w	r1,r0			; goes in: 0.008 + 0.07 u/127
	mov.w	#4624,r3
	mulxu.w	r3,er0
	add.l	#67109,er0
	mov.w	e0,r3
	mov.b	r3l,@(3,er2)
	mov.b	r0h,@(4,er2)
	mov.b	r0l,@(5,er2)
	mov.w	r1,r0			; comes back: 0.998 - 0.1 (u/127)²
	mulxu.w	r1,er0
	mov.w	#52,r3
	mulxu.w	r3,er0
	mov.l	#0x7FBE76,er1
	sub.l	er0,er1
	mov.w	e1,r3
	mov.b	r3l,@(6,er2)
	mov.b	r1h,@(7,er2)
	mov.b	r1l,@(8,er2)
	mov.l	#0x01010101,er0		; and every part's note
	mov.l	er0,@snew:24
	mov.w	r0,@snew+4:24
1:	mov.b	#7,r1l
	jsr	@5f:24
	mov.b	#8,r1l
5:	mov.w	#0x0043,r4
	mov.b	#3,r0h
	bra	few:16

; the length of the string of each part that has just played: one turn of the note, in samples x 4096
st_note:
	sub.b	r2l,r2l
1:	sub.w	r0,r0
	mov.b	r2l,r0l
	extu.l	er0
	add.l	#snote,er0
	mov.b	@(6,er0),r1l
	beq	2f:16
	sub.b	r1l,r1l
	mov.b	r1l,@(6,er0)
	mov.b	@er0,r1l		; one string: the last note on both sides
	mov.b	r1l,r1h
	mov.b	@stype:24,r3l
	cmp.b	#2,r3l
	bne	3f:16
	mov.b	@(12,er0),r1l		; two: one note each
	mov.b	@(18,er0),r1h
3:	push.w	r1
	jsr	@turn_len:24
	mov.w	e0,r3
	mov.b	r3l,@ebuf:24
	mov.b	r0h,@ebuf+1:24
	mov.b	r0l,@ebuf+2:24
	pop.w	r1
	mov.b	r1h,r1l
	jsr	@turn_len:24
	mov.l	er0,er1			; the right one a hair longer (1/512): they beat slowly, and the sound is wide
	mov.b	#9,r3l
4:	shlr.l	er1
	dec.b	r3l
	bne	4b:16
	add.l	er1,er0
	mov.w	e0,r3
	mov.b	r3l,@ebuf+3:24
	mov.b	r0h,@ebuf+4:24
	mov.b	r0l,@ebuf+5:24
	mov.b	r2l,r0l			; parts 1 to 3 on one chip, 4 to 6 on the other
	mov.b	#7,r1l
	cmp.b	#3,r0l
	bcs	9f:16
	add.b	#-3,r0l
	inc.b	r1l
9:	mov.b	#0x67,r0h
	mulxu.b	r0h,r0
	add.w	#0x0300,r0
	mov.w	r0,r4
	push.w	r2
	mov.b	#2,r0h
	jsr	@few:24
	pop.w	r2
2:	inc.b	r2l
	cmp.b	#6,r2l
	bne	1b:16
	rts
; note r1l -> er0 = one turn of its string. r2 stays
turn_len:
3:	cmp.b	#45,r1l			; Novation's lines hold 384 samples: below A2, an octave or more higher
	bcc	4f:16
	add.b	#12,r1l
	bra	3b:16
4:	add.b	#-45,r1l
	sub.b	r3l,r3l
5:	cmp.b	#12,r1l
	bcs	6f:16
	add.b	#-12,r1l
	inc.b	r3l
	bra	5b:16
6:	extu.w	r1
	extu.l	er1
	shll.l	er1
	shll.l	er1
	add.l	#turns,er1
	mov.l	@er1,er0
	mov.b	r3l,r3l
	beq	8f:16
7:	shlr.l	er0
	dec.b	r3l
	bne	7b:16
8:	sub.l	#2703,er0		; what losing the highs already takes
	rts
; every note of a part passes here: r6l = part, r6h = note, r5l = velocity
my_note:
	push.l	er0			; the instruction the hook replaced
	mov.b	r5l,r5l
	beq	1f:16
	.ifndef SN2
	mov.b	#1,r0l			; the vocoder's words start again (talk.s)
	mov.b	r0l,@tkgo:24
	.endif
	sub.w	r0,r0
	mov.b	r6l,r0l
	cmp.b	#6,r0l
	bcs	11f:16
	bne	1f:16
	sub.b	r0l,r0l			; 6 = Program mode: its effects are those of the first part
11:	push.w	r1
	extu.l	er0
	add.l	#snote,er0
	mov.b	r6h,@er0
	mov.b	@(12,er0),r1l		; two strings: a note already there keeps its string,
	cmp.b	r6h,r1l
	beq	3f:16
	mov.b	@(18,er0),r1l
	cmp.b	r6h,r1l
	beq	5f:16
	mov.b	@(24,er0),r1l		; another takes the one that played longest ago
	bne	4f:16
	mov.b	r6h,@(12,er0)
3:	mov.b	#1,r1l
	bra	6f:16
4:	mov.b	r6h,@(18,er0)
5:	sub.b	r1l,r1l
6:	mov.b	r1l,@(24,er0)
	mov.b	r5l,@(6,er0)
	pop.w	r1
1:	mov.l	@er7,er0
	jmp	@0x017D4C:24

; Our programs wait behind Novation's. Each runs only if one word of Novation's program is replaced by a call to it: poll.asm does
; that when we send the word (X:$46), then its address (X:$47). hooked = what is in place; what has changed is sent to both chips
hooks:
	mov.b	@fxk:24,r0l		; any effect of ours: the silent parts rest (gate.asm)
	mov.b	@tkind:24,r0h
	or.b	r0h,r0l
	mov.b	@rtype:24,r0h
	or.b	r0h,r0l
	mov.b	@htype:24,r0h
	or.b	r0h,r0l
	mov.b	@stype:24,r0h
	or.b	r0h,r0l
	beq	6f
	mov.b	#1,r0l
6:	mov.b	r0l,@anyfx:24
	mov.l	#hooktab,er6
	sub.b	r2l,r2l
1:	mov.l	@er6,er5
	mov.b	@er5,r1l
	cmp.b	#3,r1l			; kinds after the third: the reverb's run the third's program, the chorus's the first's
	bls	4f:16
	mov.b	#3,r1l
	cmp.l	#htype,er5
	bne	4f:16
	mov.b	#1,r1l
4:	sub.w	r0,r0
	mov.b	r2l,r0l
	extu.l	er0
	add.l	#hooked,er0
	mov.b	@er0,r1h
	cmp.b	r1h,r1l
	beq	2f:16
	mov.b	r1l,@er0
	mov.b	r1l,r0l
	mov.b	#3,r0h
	mulxu.b	r0h,r0
	extu.l	er0
	add.l	er6,er0
	mov.b	@(6,er0),r1l
	mov.b	r1l,@ebuf:24
	mov.b	@(7,er0),r1l
	mov.b	r1l,@ebuf+1:24
	mov.b	@(8,er0),r1l
	mov.b	r1l,@ebuf+2:24
	sub.b	r1l,r1l
	mov.b	r1l,@ebuf+3:24
	mov.w	@(4,er6),r0
	mov.w	r0,@ebuf+4:24
	push.l	er6
	push.w	r2
	mov.b	#7,r1l
	jsr	@3f:24
	mov.b	#8,r1l
	jsr	@3f:24
	pop.w	r2
	pop.l	er6
2:	add.l	#18,er6
	inc.b	r2l
	cmp.b	#NHOOK,r2l
	bne	1b:16
	rts
3:	mov.w	#0x0046,r4
	mov.b	#2,r0h
	jmp	@few:24

; the string oscillator: strosc.asm, strnote.asm and strslow.asm in place, or Novation's words back. ohave = which
os_push:
	sub.b	r2l,r2l			; r2l = the chip
1:	mov.b	@ohave:24,r0l
	beq	4f:16
	sub.b	r2h,r2h			; first what its four voices remember
2:	push.w	r2
	mov.b	#60,r0l
	mulxu.b	r2h,r0
	extu.l	er0
	add.l	#strinit,er0
	push.l	er0
	mov.w	#0x010E,r0
	mov.b	r2h,r1l
	extu.w	r1
	mulxu.w	r1,er0
	add.w	#0x0480,r0
	mov.w	r0,r4
	mov.b	r2l,r0l
	jsr	@aim:24
	pop.l	er6
	mov.b	#20,r0l
	jsr	@sendn:24
	pop.w	r2
	inc.b	r2h
	cmp.b	#4,r2h
	bne	2b:16
	mov.l	#strput,er6
	bra	3f:16
4:	mov.l	#strback,er6
3:	mov.b	#3,r2h
5:	push.w	r2
	push.l	er6
	mov.b	r2l,r0l
	jsr	@pword:24
	pop.l	er6
	add.l	#6,er6
	pop.w	r2
	dec.b	r2h
	bne	5b:16
	inc.b	r2l
	mov.b	@VOICES:24,r0l
	shlr.b	r0l
	shlr.b	r0l
	cmp.b	r0l,r2l
	bcs	1b:16
	rts
; a word of program to voice chip r0l (strhost.asm). er6 = the word, 0, then its address
pword:	push.l	er6
	mov.w	#0x047F,r4
	jsr	@aim:24
	mov.l	@er7,er6
	mov.b	#1,r0l
	jsr	@sendn:24
	pop.l	er6
	mov.l	er4,er5
	sub.l	#0x20000,er5
	mov.w	@(4,er6),r6
	mov.w	#2000,e6
1:	mov.b	@er4,r0l		; the word before has gone
	btst	#2,r0l
	bne	2f:16
	dec.w	#1,e6
	bne	1b:16
2:	mov.b	#8,r0l			; an address comes
	mov.b	r0l,@er5
	mov.w	#2000,e6
3:	mov.b	@er4,r0l
	btst	#4,r0l
	bne	4f:16
	dec.w	#1,e6
	bne	3b:16
4:	sub.b	r0l,r0l
	mov.b	r0l,@er5
	mov.b	#0x81,r0l
	mov.b	r0l,@er1
	mov.b	r6h,@er2
	mov.b	r6l,@er3
	mov.w	#2000,e6
5:	mov.b	@er4,r0l
	btst	#4,r0l
	beq	6f:16
	dec.w	#1,e6
	bne	5b:16
6:	mov.w	#0xFFFF,r0
	mov.w	r0,@DSPCUR:24
	rts

; the loop's three settings (loop.asm) to the mixing chip: (amount / 128)² on the outputs that come back
lp_push:
	mov.l	#ebuf,er2
	sub.l	er0,er0
	mov.l	er0,@er2
	mov.l	er0,@(4,er2)
	mov.l	er0,@(8,er2)
	mov.b	@ktype:24,r1l
	beq	1f:16
	dec.b	r1l
	extu.w	r1
	mov.w	r1,r0
	add.w	r1,r1
	add.w	r0,r1
	extu.l	er1
	add.l	er1,er2
	mov.b	@kamt:24,r0l
	mov.b	r0l,r0h
	mulxu.b	r0h,r0
	shll.w	r0			; squares are 14 bits, a word starts with its sign
	mov.b	r0h,@er2
	mov.b	r0l,@(1,er2)
1:	sub.b	r1l,r1l
	mov.w	#0x87F0,r4
	jsr	@aim1:24
	mov.l	#ebuf,er6
	mov.b	#3,r0l
	jmp	@sendn:24

; our effect's four settings (lofi.asm, ring.asm, sub.asm) to both effects chips
fx_push:
	mov.l	#ebuf,er2
	sub.l	er0,er0
	mov.l	er0,@er2
	mov.l	er0,@(4,er2)
	mov.l	er0,@(8,er2)
	sub.b	r3l,r3l
	mov.b	@eamt:24,r1l
	beq	8f:16
	mov.b	@etype:24,r3l
8:	mov.b	r3l,@fxk:24		; none at all when the amount is 0
	beq	9f:16
	extu.w	r1
	cmp.b	#2,r3l
	bcs	1f:16
	beq	2f:16
	adds	#4,er2			; sub: amount / 128
	adds	#4,er2
	adds	#1,er2
	mov.b	r1l,r0h
	cmp.b	#127,r1l
	bne	3f:16
	mov.b	#0xFF,r0l
3:	mov.b	r0h,@er2
	mov.b	r0l,@(1,er2)
	mov.b	r0l,@(2,er2)
	bra	9f:16
1:	mov.w	#160,r0			; lo-fi: (160 - amount)² / 25600 of the samples are taken
	sub.w	r1,r0
	mov.w	r0,r1
	mulxu.w	r1,er0
	mov.w	#327,r1
	mulxu.w	r1,er0
	mov.l	#0x7FFFFF,er1
	sub.l	er0,er1
	bra	4f:16
2:	mov.w	r1,r0			; ring: 0.2 Hz x amount²
	mulxu.w	r1,er0
	mov.w	#80,r1
	mulxu.w	r1,er0
	mov.l	er0,er1
	adds	#2,er2
	adds	#1,er2
	mov.w	#0x7FFF,r0		; and all of it
	mov.b	r0h,@(3,er2)
	mov.b	r0l,@(4,er2)
	mov.b	r0l,@(5,er2)
4:	mov.w	e1,r0
	mov.b	r0l,@er2
	mov.b	r1h,@(1,er2)
	mov.b	r1l,@(2,er2)
9:	mov.b	#7,r1l
	jsr	@1f:24
	mov.b	#8,r1l
1:	mov.w	#0x8034,r4
	jsr	@aim1:24
	mov.l	#ebuf,er6
	mov.b	#4,r0l
	jmp	@sendn:24

; once per turn of the main loop: a little of the work, if there is any
bend_run:
	mov.b	@omode:24,r6l		; the string oscillator: in the voice chips once a sound has asked for it, until it is turned off
	bne	11f:16
	mov.b	r6l,@oseen:24
11:	mov.b	@oseen:24,r6l
	mov.b	@ohave:24,r6h
	cmp.b	r6h,r6l
	beq	9f:16
	SAVEALL
	mov.b	r6l,@ohave:24
	jsr	@os_push:24
	RESTALL
9:
	mov.b	@stype:24,r6l		; the string follows the notes: first
	beq	9f:16
	mov.l	@snew:24,er6
	bne	10f:16
	mov.w	@snew+4:24,r6
	beq	9f:16
10:	SAVEALL
	jsr	@st_note:24
	RESTALL
9:	mov.b	@hdirty:24,r6l
	beq	9f:16
	SAVEALL
	sub.b	r0l,r0l
	mov.b	r0l,@hdirty:24
	jsr	@ch_push:24
	jsr	@hooks:24
	RESTALL
	rts
9:	mov.b	@sdirty:24,r6l
	beq	9f:16
	SAVEALL
	sub.b	r0l,r0l
	mov.b	r0l,@sdirty:24
	jsr	@st_push:24
	jsr	@hooks:24
	RESTALL
	rts
9:	mov.b	@rdirty:24,r6l
	beq	9f:16
	SAVEALL
	sub.b	r0l,r0l
	mov.b	r0l,@rdirty:24
	jsr	@rv_push:24
	jsr	@hooks:24
	RESTALL
	rts
9:	mov.b	@tdirty:24,r6l
	beq	9f:16
	SAVEALL
	sub.b	r0l,r0l
	mov.b	r0l,@tdirty:24
	jsr	@tp_push:24
	jsr	@hooks:24
	RESTALL
	rts
9:	mov.b	@kdirty:24,r6l
	beq	9f:16
	SAVEALL
	sub.b	r0l,r0l
	mov.b	r0l,@kdirty:24
	jsr	@lp_push:24
	RESTALL
	rts
9:	mov.b	@edirty:24,r6l
	beq	8f:16
	SAVEALL
	sub.b	r0l,r0l
	mov.b	r0l,@edirty:24
	jsr	@fx_push:24
	jsr	@hooks:24
	RESTALL
	rts
8:
	mov.b	@cdirty:24,r6l
	bne	1f:16
	mov.b	@ddirty:24,r6l
	bne	5f:16
	mov.b	@cleft:24,r6l
	bne	2f:16
	mov.b	@dleft:24,r6l
	bne	2f:16
	mov.b	@xdirty:24,r6l
	bne	6f:16
	mov.b	@xleft:24,r6l
	bne	2f:16
	mov.b	@aleft:24,r6l
	bne	2f:16
	mov.b	@cmat:24,r6l		; nothing left to write: the colours that follow the keys take a step
	cmp.b	#COL_BLOOM,r6l
	bcs	7f:16
	cmp.b	#COL_TABLE,r6l
	beq	7f:16
	mov.b	@cdose:24,r6l
	beq	7f:16
	SAVEALL
	jsr	@alive_step:24
	RESTALL
7:	rts
6:	push.w	r0
	sub.b	r0l,r0l
	mov.b	r0l,@xdirty:24
	mov.b	#16,r0l			; two chips
	mov.b	r0l,@xleft:24
	pop.w	r0
	rts
5:	push.w	r0
	sub.b	r0l,r0l
	mov.b	r0l,@ddirty:24
	mov.b	@VOICES:24,r0l		; 8 pieces a chip
	shll.b	r0l
	mov.b	r0l,@dleft:24
	pop.w	r0
	rts
1:	SAVEALL
	sub.b	r0l,r0l
	mov.b	r0l,@cdirty:24
	mov.b	r0l,@aleft:24
	mov.b	@cmat:24,r1l		; the tables travel like Bloom and Settle
	cmp.b	#COL_TABLE,r1l
	bcs	10f:16
	add.b	#(COL_BLOOM-COL_TUP),r1l
10:	mov.b	r1l,@cway:24
	sub.w	r0,r0			; every chip starts at the beginning of the travel
	mov.l	#apos,er1
	mov.b	#24,r2l
11:	mov.w	r0,@er1
	adds	#2,er1
	dec.b	r2l
	bne	11b:16
	jsr	@place:24
	jsr	@bend_mix:24
	mov.b	@VOICES:24,r0l		; the whole curve again, from where we are
	shll.b	r0l
	shll.b	r0l
	mov.b	r0l,@cleft:24
	RESTALL
	rts
2:	SAVEALL
	mov.b	#3,r0l			; the main loop turns about 100 times a second: three pieces a turn, 1.5 ms
3:	mov.b	r0l,@cseg+1:24
	mov.b	@cleft:24,r0h
	beq	31f:16
	dec.b	r0h
	mov.b	r0h,@cleft:24
	jsr	@bend_push:24
	bra	32f:16
31:	mov.b	@dleft:24,r0h
	beq	33f:16
	dec.b	r0h
	mov.b	r0h,@dleft:24
	jsr	@fold_push:24
	bra	32f:16
33:	mov.b	@xleft:24,r0h
	beq	34f:16
	dec.b	r0h
	mov.b	r0h,@xleft:24
	jsr	@dist_push:24
	bra	32f:16
34:	mov.b	@aleft:24,r0h
	beq	4f:16
	dec.b	r0h
	mov.b	r0h,@aleft:24
	mov.b	#16,r0l			; from the front of the curve to its end
	sub.b	r0h,r0l
	dec.b	r0l
	mov.b	r0l,@pslice:24
	mov.b	@achip:24,r0l
	mov.b	r0l,@pchip:24
	jsr	@push1:24
32:
	mov.b	@cseg+1:24,r0l
	dec.b	r0l
	bne	3b:16
4:	RESTALL
	rts

; ceff = original + (colour - original) * amount
bend_mix:
	mov.b	#1,r0l
	mov.b	r0l,@corg:24
	mov.b	@cdose:24,r1l
	mov.b	@cmat:24,r2l
	beq	9f:16
	cmp.b	#COL_TABLE,r2l
	bne	10f:16
	extu.w	r1			; still table: the amount says where, 0 to 3072
	mov.w	#3096,r0
	mulxu.w	r1,er0
	shll.l	er0
	mov.b	r0h,r0l
	mov.w	e0,r1
	mov.b	r1l,r0h
	mov.w	r0,@aq:24
	mov.b	#127,r1l
10:	mov.b	r1l,r1l
	beq	9f:16
	sub.b	r0l,r0l
	mov.b	r0l,@corg:24
	sub.b	r1h,r1h
	cmp.b	#127,r1l
	bne	1f:16
	inc.b	r1l
1:	cmp.b	#COL_BLOOM,r2l
	bcs	11f:16
	push.w	r1
	jsr	@alive:24
	pop.w	r1
	mov.w	r1,e1
	mov.l	#calive,er3
	bra	2f:16
11:	mov.w	r1,e1			; 1 to 128
	mov.l	#cuser,er3
	cmp.b	#COL_USER,r2l
	beq	2f:16
	dec.b	r2l
	sub.b	r2h,r2h
	mov.w	#(2*NSHAPE),e2
	mulxu.w	e2,er2
	add.l	#shapes,er2
	mov.l	er2,er3
2:	mov.l	#ORGCURVE,er4
	mov.l	#ceff,er5
	mov.b	#253,r1l
3:	mov.w	@er4,r0
	mov.w	@er3+,r2
	mov.w	r0,e0
	shar.w	r2
	shar.w	r0
	sub.w	r0,r2
	mulxs.w	e1,er2
	shar.l	er2
	shar.l	er2
	shar.l	er2
	shar.l	er2
	shar.l	er2
	shar.l	er2
	add.w	e0,r2
	mov.w	r2,@er5
	adds	#2,er5
	add.l	#12,er4
	dec.b	r1l
	bne	3b:16
	mov.b	#4,r1l			; the end stays level
4:	mov.w	r2,@er5
	adds	#2,er5
	dec.b	r1l
	bne	4b:16
9:	rts

; calive = the shape at place aq of the tour: 0 the first, 1024 the second, 2048, 3072
alive:	mov.b	@cmat:24,r1l
	cmp.b	#COL_TABLE,r1l
	bcc	wave:16
	mov.w	@aq:24,r1
	mov.w	r1,r2
	shlr.w	r1
	shlr.w	r1
	shlr.w	r1
	and.w	#127,r1
	mov.w	r1,e1			; 0 to 127, how far
	mov.b	r2h,r2l
	shlr.b	r2l
	shlr.b	r2l
	extu.w	r2
	extu.l	er2
	shll.l	er2
	shll.l	er2
	add.l	#tour,er2
	mov.l	@er2+,er3
	mov.l	@er2,er4
	mov.l	#calive,er5
	mov.b	#NSHAPE,r1l
1:	mov.w	@er3+,r0
	mov.w	@er4+,r2
	mov.w	r0,e0
	shar.w	r2
	shar.w	r0
	sub.w	r0,r2
	mulxs.w	e1,er2
	shar.l	er2
	shar.l	er2
	shar.l	er2
	shar.l	er2
	shar.l	er2
	shar.l	er2
	add.w	e0,r2
	mov.w	r2,@er5
	adds	#2,er5
	dec.b	r1l
	bne	1b:16
	rts

; the same, through the eight waves of the table
wave:	mov.w	@aq:24,r1
	mov.w	#598,r2			; 3072 -> a little over 7 x 1024
	mulxu.w	r1,er2
	mov.b	r2h,r2l			; / 256
	mov.w	e2,r1
	mov.b	r1l,r2h
	mov.w	r2,r1
	shlr.w	r1
	shlr.w	r1
	shlr.w	r1
	and.w	#127,r1
	mov.w	r1,e1
	mov.b	r2h,r2l
	shlr.b	r2l
	shlr.b	r2l
	cmp.b	#7,r2l
	bcs	1f:16
	mov.b	#6,r2l			; the very end: all of the last wave
	mov.w	#128,e1
1:	extu.w	r2
	mov.w	#(2*WPOINTS),r3
	mulxu.w	r3,er2
	add.l	#waves,er2
	mov.l	er2,er3
	mov.l	er2,er4
	add.l	#(2*WPOINTS),er4
	mov.l	#calive,er5
	mov.b	#WPOINTS,r1l
2:	mov.w	@er3+,r0
	mov.w	@er4+,r2
	mov.w	r0,e0
	shar.w	r2
	shar.w	r0
	sub.w	r0,r2
	mulxs.w	e1,er2
	shar.l	er2
	shar.l	er2
	shar.l	er2
	shar.l	er2
	shar.l	er2
	shar.l	er2
	add.w	e0,r2
	mov.w	r2,@er5
	adds	#2,er5
	dec.b	r1l
	bne	2b:16
	mov.b	#(NSHAPE-WPOINTS),r1l
3:	mov.w	r2,@er5
	adds	#2,er5
	dec.b	r1l
	bne	3b:16
	rts
; place r0 of the travel -> aq. Settle goes the other way, twice as fast
place:	mov.b	@cway:24,r1l
	cmp.b	#COL_BLOOM,r1l
	beq	1f:16
	shll.w	r0
	mov.w	#TOURMS,r1
	sub.w	r0,r1
	mov.w	r1,r0
1:	mov.w	r0,@aq:24
	rts
; each voice chip travels while one of its keys is held; one of those that moved gets its curve
alive_step:
	mov.w	@MSNOW+2:24,r0
	mov.w	@alast:24,r1
	mov.w	r0,@alast:24
	sub.w	r1,r0
	cmp.w	#2000,r0
	bls	1f:16
	mov.w	#2000,r0
1:	mov.w	r0,e0			; milliseconds since last time
	mov.l	#VKEY,er2
	mov.l	#apos,er3
	mov.b	@VOICES:24,r1l
	shlr.b	r1l
	shlr.b	r1l			; chips
2:	mov.b	#4,r1h
	sub.b	r4l,r4l
3:	mov.b	@er2,r4h
	or.b	r4h,r4l
	add.l	#24,er2
	dec.b	r1h
	bne	3b:16
	mov.w	@er3,r5
	mov.b	@cway:24,r4h
	btst	#6,r4l
	beq	5f:16
	sub.w	r6,r6			; held: forward, then it stays there
	mov.w	r6,@(48,er3)
	mov.w	#TOURMS,r6
	cmp.b	#COL_BLOOM,r4h
	beq	4f:16
	shlr.w	r6
4:	add.w	e0,r5
	cmp.w	r6,r5
	bls	7f:16
	mov.w	r6,r5
	bra	7f:16
5:	cmp.b	#COL_BLOOM,r4h
	bne	6f:16
	mov.w	e0,r6			; let go: bloom closes, four times faster
	shll.w	r6
	shll.w	r6
	sub.w	r6,r5
	bcc	7f:16
	sub.w	r5,r5
	bra	7f:16
6:	mov.w	@(48,er3),r6		; settle stays, and is ready again after a second and a half
	add.w	e0,r6
	cmp.w	#1500,r6
	bcs	61f:16
	mov.w	#1500,r6
	sub.w	r5,r5
61:	mov.w	r6,@(48,er3)
7:	mov.w	r5,@er3
	adds	#2,er3
	dec.b	r1l
	bne	2b:16
	mov.b	@VOICES:24,r1l
	shlr.b	r1l
	shlr.b	r1l
	mov.b	r1l,r1h
	mov.b	@achip:24,r2l
1:	inc.b	r2l			; the next one that moved
	cmp.b	r1h,r2l
	bcs	2f:16
	sub.b	r2l,r2l
2:	mov.b	r2l,r0l
	extu.w	r0
	extu.l	er0
	shll.l	er0
	add.l	#apos,er0
	mov.w	@er0,r5
	mov.w	@(24,er0),r6
	cmp.w	r5,r6
	bne	3f:16
	dec.b	r1l
	bne	1b:16
	rts
3:	mov.w	r5,@(24,er0)
	mov.b	r2l,@achip:24
	mov.w	r5,r0
	jsr	@place:24
	mov.b	#16,r0l
	mov.b	r0l,@aleft:24
	jmp	@bend_mix:24

; wait until the chip takes a word, give up after a while
	.macro READY out
77:	mov.b	@er4,r5l
	btst	#1,r5l
	bne	78f:8
	dec.w	#1,e5
	bne	77b:8
	bra	\out:16
78:
	.endm
	.macro WORD
	READY	bp_end
	mov.w	e0,r5
	mov.b	r5h,@er1
	mov.b	r5l,@er2
	mov.b	r0h,@er3
	add.l	er6,er0
	.endm
; chip r0l: ready for words at address r4. er1, er2, er3 = where the three bytes go, er4 = its state
aim:	sub.b	r0h,r0h
	shll.b	r0l
	shll.b	r0l
	mov.b	@VOFFS:24,r1l
	add.b	r1l,r0l
	extu.l	er0
	add.l	#VCHIP,er0
	mov.b	@er0,r1l
; same, entry r1l of the chip table
aim1:	sub.b	r1h,r1h
	mov.w	#20,e1
	mulxu.w	e1,er1
	add.l	#(CHIPS+8),er1
	mov.l	@er1,er5
	push.l	er5
	jsr	@OS_DSPADDR:24
	mov.w	#0xFFFF,r0
	mov.w	r0,@DSPCUR:24
	pop.l	er5
	mov.l	er5,er1
	add.l	#0x50000,er1
	mov.l	er5,er2
	add.l	#0x60000,er2
	mov.l	er5,er3
	add.l	#0x70000,er3
	mov.l	er5,er4
	add.l	#0x20000,er4
	rts
; r4l * 64
times64: sub.b	r4h,r4h
	shll.w	r4
	shll.w	r4
	shll.w	r4
	shll.w	r4
	shll.w	r4
	shll.w	r4
	rts
; 64 words of the curve to one chip
bend_push:
	mov.b	@cslice:24,r0l
	mov.b	r0l,@pslice:24
	mov.b	@cchip:24,r0l
	mov.b	r0l,@pchip:24
	jsr	@push1:24
	mov.b	@VOICES:24,r1l
	shlr.b	r1l
	shlr.b	r1l
	mov.b	@cchip:24,r0l
	inc.b	r0l
	cmp.b	r1l,r0l
	bcs	5f:16
	mov.b	@cslice:24,r0l
	inc.b	r0l
	and.b	#15,r0l
	mov.b	r0l,@cslice:24
	sub.b	r0l,r0l
5:	mov.b	r0l,@cchip:24
	rts
; piece pslice of the curve to chip pchip
push1:	mov.b	@pslice:24,r4l
	jsr	@times64:24
	add.w	#0x8800,r4
	mov.b	@pchip:24,r0l
	jsr	@aim:24
	sub.l	er6,er6
	mov.b	@pslice:24,r6l
	mov.b	@corg:24,r5l
	bne	3f:16
	shll.l	er6			; 16 points of two bytes, 4 words each
	shll.l	er6
	shll.l	er6
	shll.l	er6
	shll.l	er6
	add.l	#ceff,er6
	mov.l	er6,@csrc:24
	mov.b	#16,r5l
	mov.b	r5l,@cseg:24
2:	mov.l	@csrc:24,er5
	mov.w	@er5+,e0
	sub.w	r0,r0
	mov.l	er5,@csrc:24
	mov.w	@er5,e6
	sub.w	r6,r6
	shar.l	er6
	shar.l	er6
	mov.l	er0,er5
	shar.l	er5
	shar.l	er5
	sub.l	er5,er6			; a quarter of the way to the next point
	mov.w	#2000,e5
	WORD
	WORD
	WORD
	WORD
	mov.b	@cseg:24,r5l
	dec.b	r5l
	mov.b	r5l,@cseg:24
	bne	2b:16
	bra	bp_end:16
3:	mov.b	#192,r5l		; Novation's own words
	mulxu.b	r5l,r6
	add.l	#ORGCURVE,er6
	jsr	@send64:24
bp_end:	rts

; 64 words from er6, after aim
send64:	mov.b	#64,r0l
sendn:	mov.w	#2000,e5
4:	READY	9f
	mov.b	@er6+,r5l
	mov.b	r5l,@er1
	mov.b	@er6+,r5l
	mov.b	r5l,@er2
	mov.b	@er6+,r5l
	mov.b	r5l,@er3
	dec.b	r0l
	bne	4b:16
9:	rts

; 64 words of the overdrive table to one chip: Novation's value times 1 - amount * (1 - cos)
fold_push:
	mov.b	@dslice:24,r4l
	mov.b	@dtype:24,r2l
	mov.b	@damt:24,r3l
	jsr	@fold_words:24
	push.l	er6
	mov.b	@dchip:24,r0l
	jsr	@aim:24
	pop.l	er6
	jsr	@send64:24
	mov.b	@VOICES:24,r1l
	shlr.b	r1l
	shlr.b	r1l
	mov.b	@dchip:24,r0l
	inc.b	r0l
	cmp.b	r1l,r0l
	bcs	6f:16
	mov.b	@dslice:24,r0l
	inc.b	r0l
	and.b	#7,r0l
	mov.b	r0l,@dslice:24
	sub.b	r0l,r0l
6:	mov.b	r0l,@dchip:24
	rts
; the same to the effects chips, entries 7 and 8
dist_push:
	mov.b	@xslice:24,r4l
	shlr.b	r4l
	mov.b	@xtype:24,r2l
	mov.b	@xamt:24,r3l
	jsr	@fold_words:24
	push.l	er6
	mov.b	@xslice:24,r1l
	and.b	#1,r1l
	add.b	#7,r1l
	jsr	@aim1:24
	pop.l	er6
	jsr	@send64:24
	mov.b	@xslice:24,r0l
	inc.b	r0l
	and.b	#15,r0l
	mov.b	r0l,@xslice:24
	rts
; piece r4l, kind r2l, amount r3l -> er6 = its 64 words, r4 = where they go
fold_words:
	jsr	@times64:24
	mov.w	r4,r0
	extu.l	er0
	mov.l	er0,er6
	shll.l	er6
	add.l	er0,er6
	add.l	#ORGDRIVE,er6
	mov.b	r2l,r2l
	beq	5f:16
	mov.b	r3l,r3l
	beq	5f:16
	sub.b	r3h,r3h
	cmp.b	#127,r3l
	bne	1f:16
	inc.b	r3l
1:	sub.b	r2h,r2h			; r2 turns, r3 amount, e3 place in the table
	push.w	r4
	mov.l	#dbuf,er5
	mov.w	r0,e3
	mov.b	#64,r0l
	mov.b	r0l,@dcnt:24
2:	mov.w	e3,r0
	cmp.b	#4,r2l
	bcs	21f:16
	shll.w	r0			; 4 and 5: eight steps instead of turns
	shll.w	r0
	mov.b	r0h,r0l
	mov.b	r2l,r0h
	and.b	#1,r0h
	beq	22f:16
	add.b	#8,r0l
22:	extu.w	r0
	extu.l	er0
	shll.l	er0
	add.l	#steps,er0
	bra	23f:16
21:	mulxu.w	r2,er0
	and.w	#511,r0
	extu.l	er0
	shll.l	er0
	add.l	#turn,er0
23:	mov.w	@er0,r1
	mov.w	#32767,r0
	sub.w	r1,r0
	shlr.w	r0			; half of 1 - cos
	mulxu.w	r3,er0
	shlr.l	er0
	shlr.l	er0
	shlr.l	er0
	shlr.l	er0
	shlr.l	er0
	shlr.l	er0
	mov.w	#32767,r1
	sub.w	r0,r1
	mov.b	@er6+,r0h
	mov.b	@er6+,r0l
	adds	#1,er6
	mulxs.w	r1,er0
	shll.l	er0
	mov.w	e0,r1
	mov.b	r1h,@er5
	mov.b	r1l,@(1,er5)
	mov.b	r0h,@(2,er5)
	adds	#2,er5
	adds	#1,er5
	inc.w	#1,e3
	mov.b	@dcnt:24,r0l
	dec.b	r0l
	mov.b	r0l,@dcnt:24
	bne	2b:16
	pop.w	r4
	mov.l	#dbuf,er6
5:	add.w	#0x8600,r4
	rts

; ---- the Notch filter can become something else
; end of the OS routine that changes the type of a sounding voice (er6 = sound)
my_filt:
	jsr	@OS_DSPWORD:24
	mov.b	@ftype:24,r0l
	beq	9f:16
	mov.b	@(0xCF,er6),r0h
	cmp.b	#9,r0h
	bne	9f:16
	push.l	er2
	push.l	er3
	jsr	@filt_ptr:24
	mov.w	@er2+,r1		; how the two stages are joined
	mov.b	r1l,r1h
	sub.w	e1,e1
	mov.w	#0xCD,r4
	jsr	@OS_DSPWORD:24
	mov.b	#8,r3l
1:	mov.w	@er2+,e1		; input, band, low, high, twice
	sub.w	r1,r1
	mov.w	#0xD6,r4
	mov.b	r3l,r0l
	extu.w	r0
	sub.w	r0,r4
	jsr	@OS_DSPWORD:24
	dec.b	r3l
	bne	1b:16
	pop.l	er3
	pop.l	er2
9:	rts
; r0l kind 1-3 -> er2 = its nine words
filt_ptr: dec.b	r0l
	mov.b	#18,r0h
	mulxu.b	r0h,r0
	extu.l	er0
	add.l	#filters,er0
	mov.l	er0,er2
	rts
; inside the OS routine that starts a note: it sends the same nine words in a row
my_filt2:
	mov.b	@(90,er6),r0l		; er6 = the sound: does its oscillator 3 want to be a string (23) or a tube (22)?
	and.b	#0xFE,r0l
	cmp.b	#22,r0l
	bne	9f:16
	mov.b	#1,r0l
	mov.b	r0l,@oseen:24
9:
	.ifndef SN2
	mov.b	r5l,r0l			; er5 = 80000s, s = the chip: its travel starts again
	and.b	#15,r0l
	cmp.b	#10,r0l			; the expansion's chips are at F down to A, after the six of the main board
	bcs	71f
	mov.b	#21,r0h
	sub.b	r0l,r0h
	mov.b	r0h,r0l
	bra	72f
71:	dec.b	r0l
	cmp.b	#6,r0l
	bcc	7f:16
72:	mov.b	@VOFFS:24,r0h		; chips that are not fitted do not count
	shlr.b	r0h
	shlr.b	r0h
	sub.b	r0h,r0l
	bcs	7f:16
	cmp.b	#12,r0l
	bcc	7f:16
	extu.w	r0
	extu.l	er0
	shll.l	er0
	add.l	#apos,er0
	sub.w	e1,e1
	mov.w	e1,@er0
	.endif
7:	mov.b	@ftype:24,r0l
	beq	8f:16
	mov.b	@(0xCF,er6),r0h
	cmp.b	#9,r0h
	bne	8f:16
	push.l	er3
	jsr	@filt_ptr:24
	mov.w	@er2+,r1
	mov.b	r1l,r1h
	sub.w	e1,e1
	jsr	@OS_DSPNEXT:24
	mov.b	#8,r3l
1:	mov.w	@er2+,e1
	sub.w	r1,r1
	jsr	@OS_DSPNEXT:24
	dec.b	r3l
	bne	1b:16
	pop.l	er3
	jmp	@OS_FILT2:24
8:	sub.w	e1,e1			; the instructions the hook replaced
	jsr	@OS_DSPNEXT:24
	jmp	@OS_FILT1:24

; ---- the page behind Harden
; Page up is lit on the Harden page: something comes after it
bend_hint:
	mov.l	@OSPAGE:24,er1
	beq	9f:16
	mov.b	@(0x16,er1),r0l
	cmp.b	#PG_HARDEN,r0l
	bne	9f:16
	mov.b	@LEDS+10:24,r1h
	btst	#7,r1h
	bne	9f:16
	bset	#7,r1h
	mov.b	#10,r1l
	jmp	@row:24
9:	rts
; Z set when the Harden page is on the display. Keeps r6
on_harden:
	push.l	er1
	mov.l	@OSPAGE:24,er1
	beq	1f:16
	mov.b	@(0x16,er1),r1l
	cmp.b	#PG_HARDEN,r1l
	bne	1f:16
	pop.l	er1
	cmp.b	r6l,r6l
	rts
1:	pop.l	er1
	cmp.b	#0xFF,r6l
	rts
g_col:	mov.b	@cmat:24,r0l
	rts
s_col:	mov.b	r1l,@cmat:24
	bra	1f:16
g_dose:	mov.b	@cdose:24,r0l
	rts
s_dose:	mov.b	r1l,@cdose:24
1:	mov.b	#1,r0l
	mov.b	r0l,@cdirty:24
	rts
g_drv:	mov.b	@dtype:24,r0l
	rts
s_drv:	mov.b	r1l,@dtype:24
	bra	2f:16
g_damt:	mov.b	@damt:24,r0l
	rts
s_damt:	mov.b	r1l,@damt:24
2:	mov.b	#1,r0l
	mov.b	r0l,@ddirty:24
	rts
g_xt:	mov.b	@xtype:24,r0l
	rts
s_xt:	mov.b	r1l,@xtype:24
	bra	3f:16
g_xa:	mov.b	@xamt:24,r0l
	rts
s_xa:	mov.b	r1l,@xamt:24
3:	mov.b	#1,r0l
	mov.b	r0l,@xdirty:24
	rts
g_rt:	mov.b	@rtype:24,r0l
	rts
s_rt:	mov.b	r1l,@rtype:24
	bra	6f:16
g_ra:	mov.b	@ramt:24,r0l
	rts
s_ra:	mov.b	r1l,@ramt:24
6:	mov.b	#1,r0l
	mov.b	r0l,@rdirty:24
	rts
g_tt:	mov.b	@tkind:24,r0l
	rts
s_tt:	mov.b	r1l,@tkind:24
	bra	7f:16
g_ta:	mov.b	@tamt:24,r0l
	rts
s_ta:	mov.b	r1l,@tamt:24
7:	mov.b	#1,r0l
	mov.b	r0l,@tdirty:24
	rts
g_ht:	mov.b	@htype:24,r0l
	rts
s_ht:	mov.b	r1l,@htype:24
	bra	8f:16
g_ha:	mov.b	@hamt:24,r0l
	rts
s_ha:	mov.b	r1l,@hamt:24
8:	mov.b	#1,r0l
	mov.b	r0l,@hdirty:24
	rts
g_st:	mov.b	@stype:24,r0l
	rts
s_st:	mov.b	r1l,@stype:24
	bra	9f:16
g_sa:	mov.b	@samt:24,r0l
	rts
s_sa:	mov.b	r1l,@samt:24
9:	mov.b	#1,r0l
	mov.b	r0l,@sdirty:24
	rts
g_ot:	mov.b	@omode:24,r0l
	rts
s_ot:	mov.b	r1l,@omode:24
	rts
g_kt:	mov.b	@ktype:24,r0l
	rts
s_kt:	mov.b	r1l,@ktype:24
	bra	5f:16
g_ka:	mov.b	@kamt:24,r0l
	rts
s_ka:	mov.b	r1l,@kamt:24
5:	mov.b	#1,r0l
	mov.b	r0l,@kdirty:24
	rts
g_et:	mov.b	@etype:24,r0l
	rts
s_et:	mov.b	r1l,@etype:24
	bra	4f:16
g_ea:	mov.b	@eamt:24,r0l
	rts
s_ea:	mov.b	r1l,@eamt:24
4:	mov.b	#1,r0l
	mov.b	r0l,@edirty:24
	rts
g_ft:	mov.b	@ftype:24,r0l
	rts
s_ft:	mov.b	r1l,@ftype:24
	rts
g_nil:	sub.b	r0l,r0l
	rts
	.balign 4
steps:	.word	32767,-22937,11468,-32767,26214,-6553,19660,32767	; broken; both ends whole, so that it comes in with the knob
	.word	32767,8192,8192,32767,32767,8192,8192,32767			; holes
	.macro HOOK var,addr,w0,w1,w2=0,w3=0	; which choice, where, Novation's word, then ours
	.long	\var
	.word	\addr
	.irp	w,\w0,\w1,\w2,\w3
	.byte	(\w)>>16,((\w)>>8)&255,(\w)&255
	.endr
	.endm
	.equ JSR,  0x0D0000
	.equ JMP,  0x0C0000
	.equ NHOOK, 12
	.include "chips.s"
	.balign 4
hooktab:
	HOOK	fxk,0x55F,0x4DDD00,JSR+P_LOFI,JSR+P_RING,JSR+P_SUB	; just after the distortion
	HOOK	fxk,HOOK_C,0,0,JSR+P_RINGLFO,0
	HOOK	tkind,0x731,0x566161,JSR+P_TAPE				; where the delay line is written
	HOOK	tkind,HOOK_A,0,JSR+P_TAPELFO
	HOOK	rtype,HOOK_B,0,JSR+P_PLATELFO,JSR+P_PLATELFO,JSR+P_PLATELFO
	HOOK	rtype,0x68B,0x205F00,JMP+P_PLATE,JMP+P_PLATE,JMP+P_PLATE	; start of the reverb, back at 71F
	HOOK	htype,0x393,0x5E6C00,JSR+P_MIRROR,JSR+P_MIRROR,JSR+P_MIRROR	; the four waves of the chorus are ready
	HOOK	htype,0x40E,0x381100,JSR+P_WIDE,JSR+P_JET,JSR+P_JET		; its delays and levels are written
	HOOK	stype,0x337,0x682000,JSR+P_TUNE,JSR+P_TUNE				; the comb's delays are written
	HOOK	stype,0x5AC,0x6A5C00,JMP+P_STRING,JMP+P_STRING			; the comb filter, back at 5CC
	HOOK	anyfx,0x538,0x041C85,JMP+P_GATE					; start of a part's work, back at 539
	HOOK	anyfx,HOOK_D,0,JSR+P_DOZE
	.macro PWORD w,addr
	.byte	(\w)>>16,((\w)>>8)&255,(\w)&255,0
	.word	\addr
	.endm
strput:	PWORD	JSR+P_STRNOTE,0x299	; a note begins
	PWORD	JMP+P_STRSLOW,0x5FD	; the settings of a voice are ready, back at 5FE
	PWORD	JMP+HOOK_GATE,0x31A	; the oscillators of a voice begin, back at 5FE or 6C7
strback:	PWORD	0x0C05FE,0x31A
	PWORD	0x237400,0x5FD
	PWORD	0x313F00,0x299
	.macro VOICE line		; what a voice's string remembers (strosc.asm)
	.byte	0,\line,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0x18,0,0,0,0x40,0
	.fill	33,1,0
	.endm
strinit:	VOICE	0x08
	VOICE	0x0B
	VOICE	0x10
	VOICE	0x13
	.balign 4
turns:	.long	1565819,1477936,1394986,1316691,1242791,1173039,1107201,1045059,986404,931041,878786,829464	; A2 to G#3, in samples x 4096
filters:			; flag 1: second stage detuned by the width, 2: stages side by side; 16384 = as loud as the input
	.word	0, 0,22938,16384,16384, 0,11469,8192,8192		; peak: everything passes, the cutoff stands out
	.word	1, 0,29491,16384,3932,  0,14746,8192,1966		; vowel: two peaks, the width sets them apart
	.word	3, 0,-16384,16384,16384, 0,-16384,16384,16384		; phaser: two holes
i_xt:	ITEM	l_xt,g_xt,s_xt,n_drv,6
i_xa:	ITEM	l_dose,g_xa,s_xa,0,128
i_rt:	ITEM	l_rt,g_rt,s_rt,n_rt,5
i_ra:	ITEM	l_ra,g_ra,s_ra,0,128
i_tt:	ITEM	l_tt,g_tt,s_tt,n_tt,2
i_ta:	ITEM	l_ta,g_ta,s_ta,0,128
i_ht:	ITEM	l_ht,g_ht,s_ht,n_ht,5
i_ha:	ITEM	l_dose,g_ha,s_ha,0,128
i_st:	ITEM	l_st,g_st,s_st,n_st,3
i_sa:	ITEM	l_sa,g_sa,s_sa,0,128
i_kt:	ITEM	l_kt,g_kt,s_kt,n_kt,4
i_ka:	ITEM	l_dose,g_ka,s_ka,0,128
i_et:	ITEM	l_et,g_et,s_et,n_et,4
i_ea:	ITEM	l_dose,g_ea,s_ea,0,128
i_ft:	ITEM	l_ft,g_ft,s_ft,n_ft,4
i_ot:	ITEM	l_ot,g_ot,s_ot,n_ot,2
i_ot2:	ITEM	l_ot2,g_nil,0,n_ot2,0
i_ft2:	ITEM	l_ft2,g_nil,0,n_ft2,0
	.balign 4
bendpages: .long i_col,i_dose, i_drv,i_damt, i_xt,i_xa, i_et,i_ea, i_ht,i_ha, i_st,i_sa, i_rt,i_ra, i_tt,i_ta, i_kt,i_ka, i_ft,i_ft2, i_ot,i_ot2
i_drv:	ITEM	l_drv,g_drv,s_drv,n_drv,6
i_damt:	ITEM	l_dose,g_damt,s_damt,0,128
i_col:	ITEM	l_col,g_col,s_col,n_col,14
i_dose:	ITEM	l_dose,g_dose,s_dose,0,128
l_col:	.asciz	"Colour (all)"
l_dose:	.asciz	"Amount"
l_xt:	.asciz	"Distortion all"
l_rt:	.asciz	"Reverb all"
n_rt:	.ascii	"Normal\0Plate\0Room\0Endless\0Shimmer\0"
l_ra:	.asciz	"Movement"
l_tt:	.asciz	"Delay all"
n_tt:	.ascii	"Normal\0Tape\0"
l_ta:	.asciz	"Wear"
l_ht:	.asciz	"Chorus all"
n_ht:	.ascii	"Normal\0Wide\0Jet\0Jet neg\0Ensemble\0"
l_st:	.asciz	"Comb all"
n_st:	.asciz	"Normal"
	.asciz	"String"
	.asciz	"2 strings"
l_sa:	.asciz	"Ring"
l_kt:	.asciz	"Feedback"
n_kt:	.ascii	"Off\0Main outs\0Aux A\0Aux B\0"
l_et:	.asciz	"Extra effect"
n_et:	.ascii	"Off\0Lo-fi\0Ring\0Sub\0"
l_ft:	.asciz	"Notch filter"
l_ft2:	.asciz	"From the"
n_ft:	.ascii	"Normal\0Peak\0Vowel\0Phaser\0"
l_ot:	.asciz	"String/Tube"
n_ot:	.ascii	"Off\0On\0"
l_ot2:	.asciz	"Osc 3 wave"
n_ot2:	.ascii	"Special\0"
n_ft2:	.ascii	"next note\0"
l_drv:	.asciz	"Overdrive all"
n_drv:	.ascii	"Normal\0Fold 1\0Fold 2\0Fold 3\0Broken\0Holes\0"
n_col:	.ascii	"Original\0Metal\0Glass\0Voice\0Hollow\0Hoarse\0Dirty\0Extreme\0User\0Bloom\0Settle\0Table\0Table up\0Table dn\0"
	.include "shapes.s"
	.include "waves.s"
	.balign 4
