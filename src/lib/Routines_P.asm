/*
 * Routines_P.asm
 *
 *  Created: 28/05/2022 12:45:00
 *   Author: Daniel Elmaleh
 */ 

;====================LED=======================

; ws2812b4_init		; arg: void; used: r16 (w)
; purpose: initialize AVR to support ws2812
ws2812b4_init:
	OUTI	DDRD,0x02
ret

; ws2812b4_byte3wr	; arg: a0,a1,a2 ; used: r16 (w)
; purpose: write contents of a0,a1,a2 (24 bit) into ws2812, 1 LED configuring
;     GBR color coding, LSB first
ws2812b4_byte3wr:

	ldi w,8
ws2b3_starta0:
	sbrc a0,7
	rjmp	ws2b3w1
	WS2812b4_WR0			; write a zero
	rjmp	ws2b3_nexta0
ws2b3w1:
	WS2812b4_WR1
ws2b3_nexta0:
	lsl a0
	dec	w
	brne ws2b3_starta0

	ldi w,8
ws2b3_starta1:
	sbrc a1,7
	rjmp	ws2b3w1a1
	WS2812b4_WR0			; write a zero
	rjmp	ws2b3_nexta1
ws2b3w1a1:
	WS2812b4_WR1
ws2b3_nexta1:
	lsl a1
	dec	w
	brne ws2b3_starta1

	ldi w,8
ws2b3_starta2:
	sbrc a2,7
	rjmp	ws2b3w1a2
	WS2812b4_WR0			; write a zero
	rjmp	ws2b3_nexta2
ws2b3w1a2:
	WS2812b4_WR1
ws2b3_nexta2:
	lsl a2
	dec	w
	brne ws2b3_starta2
ret

; ws2812b4_reset	; arg: void; used: r16 (w)
; purpose: reset pulse, configuration becomes effective
ws2812b4_reset:
	cbi PORTD, 1
	WAIT_US	50 	; 50 us are required, NO smaller works
ret

store_affich:
		cpi		_w,4
		brsh	elseif1
	if:
		imgld_loop_R:
		lpm		_w, z+
		rcall	store_red
		dec		b0
		brne imgld_loop_R
		ret

	elseif1:
		cpi		_w,7
		brsh	elseif2
		imgld_loop_G:
		lpm		_w, z+
		rcall	store_green
		dec		b0
		brne imgld_loop_G
		ret

	elseif2:
		cpi		_w,10
		brsh	elseOFF
		imgld_loop_B:
		lpm		_w, z+
		rcall	store_blue
		dec b0
		brne imgld_loop_B
		ret

	elseOFF:					; pas correct
		imgld_loop_F:
		lpm		_w, z+
		rcall	P_OFF
		dec		b0
		brne imgld_loop_F
ret


P_OFF:
	ldi	a0, 0x00	; off
	st	x+,a0
	ldi a0,0x00
	st	x+,a0
	ldi	a0, 0x00
	st	x+,a0
ret

P_BLUE:
	ldi	a0, 0x00	; light blue
	st	x+,a0
	ldi a0,0x00
	st	x+,a0
	ldi	a0, 0x0f
	st  x+,a0
ret

P_RED:
	ldi	a0, 0x00	; light red
	st	x+,a0
	ldi a0,0x0f
	st	x+,a0
	ldi	a0, 0x00
	st  x+,a0
ret

P_GREEN:
	ldi	a0, 0x0f	; light green
	st	x+,a0
	ldi a0,0x00
	st	x+,a0
	ldi	a0, 0x00
	st  x+,a0
ret

update_nb:
	sw_case0:
		cpi		_w,0
		brne	sw_case1
		LDIZ	ZERO_P*2
		jmp	next
	sw_case1:
		cpi		_w,1
		brne	sw_case2
		LDIZ	UN_P*2
		jmp	next
	sw_case2:
		cpi		_w,2
		brne	sw_case3
		LDIZ	DEUX_P*2
		jmp	next
	sw_case3:
		cpi		_w,3
		brne	sw_case4
		LDIZ	TROIS_P*2
		jmp	next
	sw_case4:
		cpi		_w,4
		brne	sw_case5
		LDIZ	QUATRE_P*2
		jmp	next
	sw_case5:
		cpi		_w,5
		brne	sw_case6
		LDIZ	CINQ_P*2
		jmp	next
	sw_case6:
		cpi		_w,6
		brne	sw_case7
		LDIZ	SIX_P*2
		jmp	next
	sw_case7:
		cpi		_w,7
		brne	sw_case8
		LDIZ	SEPT_P*2
		jmp	next
	sw_case8:
		cpi		_w,8
		brne	sw_case9
		LDIZ	HUIT_P*2
		jmp	next
	sw_case9:
		cpi		_w,9
		brne	next
		LDIZ	NEUF_P*2
		jmp	next
	next:
ret

store_blue:
	clz

	sbrs	_w,0
	rcall	P_OFF
	sbrc	_w,0
	rcall	P_BLUE

	sbrs	_w,1
	rcall	P_OFF
	sbrc	_w,1
	rcall	P_BLUE

	sbrs	_w,2
	rcall	P_OFF
	sbrc	_w,2
	rcall	P_BLUE

	sbrs	_w,3
	rcall	P_OFF
	sbrc	_w,3
	rcall	P_BLUE

	sbrs	_w,4
	rcall	P_OFF
	sbrc	_w,4
	rcall	P_BLUE

	sbrs	_w,5
	rcall	P_OFF
	sbrc	_w,5
	rcall	P_BLUE

	sbrs	_w,6
	rcall	P_OFF
	sbrc	_w,6
	rcall	P_BLUE

	sbrs	_w,7
	rcall	P_OFF
	sbrc	_w,7
	rcall	P_BLUE
ret

store_red:
	clz

	sbrs	_w,0
	rcall	P_OFF
	sbrc	_w,0
	rcall	P_RED

	sbrs	_w,1
	rcall	P_OFF
	sbrc	_w,1
	rcall	P_RED

	sbrs	_w,2
	rcall	P_OFF
	sbrc	_w,2
	rcall	P_RED

	sbrs	_w,3
	rcall	P_OFF
	sbrc	_w,3
	rcall	P_RED

	sbrs	_w,4
	rcall	P_OFF
	sbrc	_w,4
	rcall	P_RED

	sbrs	_w,5
	rcall	P_OFF
	sbrc	_w,5
	rcall	P_RED

	sbrs	_w,6
	rcall	P_OFF
	sbrc	_w,6
	rcall	P_RED

	sbrs	_w,7
	rcall	P_OFF
	sbrc	_w,7
	rcall	P_RED
ret

store_green:
	clz

	sbrs	_w,0
	rcall	P_OFF
	sbrc	_w,0
	rcall	P_GREEN

	sbrs	_w,1
	rcall	P_OFF
	sbrc	_w,1
	rcall	P_GREEN

	sbrs	_w,2
	rcall	P_OFF
	sbrc	_w,2
	rcall	P_GREEN

	sbrs	_w,3
	rcall	P_OFF
	sbrc	_w,3
	rcall	P_GREEN

	sbrs	_w,4
	rcall	P_OFF
	sbrc	_w,4
	rcall	P_GREEN

	sbrs	_w,5
	rcall	P_OFF
	sbrc	_w,5
	rcall	P_GREEN

	sbrs	_w,6
	rcall	P_OFF
	sbrc	_w,6
	rcall	P_GREEN

	sbrs	_w,7
	rcall	P_OFF
	sbrc	_w,7
	rcall	P_GREEN
ret

;====================moteur=======================

;====================capteur distance=======================

capteur_sortie:
	OUTI	ADMUX, 1		;lecture sortie
	WAIT_MS 100

	clr		r23
	sbi		ADCSR, ADSC
	WB0		r23, 0 

	in		a0, ADCL
	in		a1, ADCH

	LDIX	NB_TOTAL
	ld		b0,x			; storage pour affichage du nb total de visiteurs
	LDIX	ETAT
	ld		_w,x				
	andi	_w,0b00011111	; masking to get nb. of visitors
	clz

	cpi		a1, 3	
	brne	end_dist_s
	inc		_w
	WAIT_MS	1500

end_dist_s:

ret

 capteur_entree:
 	OUTI	ADMUX, 3 ;lecture entree
	WAIT_MS 100

	clr		r23
	sbi		ADCSR, ADSC
	WB0		r23, 0 

	in		a0, ADCL
	in		a1, ADCH

	LDIX	NB_TOTAL
	ld		b0,x			; storage pour affichage du nb total de visiteurs
	LDIX	ETAT
	ld		_w,x				
	andi	_w,0b00011111	; masking to get nb. of visitors
	clz
			
	cpi		a1, 3	
	brne	end_dist_e
	inc		b0
	dec		_w
	WAIT_MS	1500

end_dist_e:

ret
