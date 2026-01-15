/*
 * Macros_P.asm
 *
 *  Created: 28/05/2022 12:44:37
 *   Author: Daniel Elmaleh
 */ 

; WS2812b4_WR0	; macro ; arg: void; used: void
; purpose: write an active-high zero-pulse to PD1
.macro	WS2812b4_WR0
	clr u
	sbi PORTD, 1
	out PORTD, u
	nop
	nop
	;nop	;deactivated on purpose of respecting timings
	;nop
.endm

; WS2812b4_WR1	; macro ; arg: void; used: void
; purpose: write an active-high one-pulse to PD1
.macro	WS2812b4_WR1
	sbi PORTD, 1
	nop
	nop
	cbi PORTD, 1
	;nop	;deactivated on purpose of respecting timings
	;nop
.endm

.macro UPDATE_PORTE ; P_status_reg
	clz
	mov		w,@0
	andi	w,0b10000000
	tst		w
	breq	P_fermer
	LDI2	a2,a3,1600
	rjmp	END_UPDATE_PORTE
	P_fermer:
			LDI2	a2,a3,2500
	END_UPDATE_PORTE:
.endm