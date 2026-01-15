;
; projet.asm
;
; Created: 22/05/2022 13:44:12
; Author : Daniel Elmaleh
;


; Replace with your application code


	;=== explanation ===

	;=== general includes ===
.include	"libraries\macros.asm"	
.include	"libraries\definitions.asm"
.include	"libraries\Macros_P.asm"

	;=========memoire=========
.dseg
.org	0x0400
	ETAT:			.byte	1		; bit7 = porte, bit0-5 = nb de visiteur actuel
	NB_TOTAL:		.byte	1		; nb de visiteur total de la journee
	NB_A_AFFICH:	.byte	200	
		
.cseg
	.org 0
		jmp	reset
	.org 0x400
		ZERO_P:			.db		0b10000001, 0b01000010, 0b00100100, 0b00011000, 0b00011000, 0b00100100, 0b01000010, 0b10000001
		UN_P:			.db		0b00000000, 0b00010000, 0b00011000, 0b00010100, 0b00010000, 0b00010000, 0b00010000, 0b00010000
		DEUX_P:			.db		0b00000000, 0b00111100, 0b00100000, 0b00100000, 0b00111100, 0b00000100, 0b00000100, 0b00111100
		TROIS_P:		.db		0b00000000, 0b00111100, 0b00100000, 0b00100000, 0b00111100, 0b00100000, 0b00100000, 0b00111100
		QUATRE_P:		.db		0b00000000, 0b00100100, 0b00100100, 0b00100100, 0b00111100, 0b00100000, 0b00100000, 0b00100000
		CINQ_P:			.db		0b00000000, 0b00111100, 0b00000100, 0b00000100, 0b00111100, 0b00100000, 0b00100000, 0b00111100
		SIX_P:			.db		0b00000000, 0b00111100, 0b00000100, 0b00000100, 0b00111100, 0b00100100, 0b00100100, 0b00111100
		SEPT_P:			.db		0b00000000, 0b00111100, 0b00100000, 0b00100000, 0b00100000, 0b00100000, 0b00100000, 0b00100000
		HUIT_P:			.db		0b00000000, 0b00111100, 0b00100100, 0b00100100, 0b00111100, 0b00100100, 0b00100100, 0b00111100
		NEUF_P:			.db		0b00000000, 0b00111100, 0b00100100, 0b00100100, 0b00111100, 0b00100000, 0b00100000, 0b00111100

twinkle:
		.db		do2,0,do2,0,so2,0,so2,0,la2,0,la2,0
		.db		so2,so2,0,fa2,0,fa2,0,mi2,0,mi2,0,re2
		.db		0,re2,0,do2,do2,0,so2,0,so2,0,fa2,0
		.db		fa2,0,mi2,0,mi2,0,re2,re2,0,so2,0,so2
		.db		0,fa2,0,fa2,0,mi2,0,mi2,0,re2,re2,0
		.db		do2,0,do2,0,so2,0,so2,0,la2,0,la2,0
		.db		so2,so2,0,fa2,0,fa2,0,mi2,0,mi2,0,re2,0,re2,0,do2,do2,0

	;=== interrupt table ===
.org	ADCCaddr
	jmp	ADCCaddr_sra
	
	;=== interrupt service routines ===
ADCCaddr_sra:
	ldi		r23, 0x01
	reti

	;=== initialization (reset) ===
reset:

reset_led:
	LDSP	RAMEND			; set up stack pointer (SP)
	rcall	ws2812b4_init	; initialize LEDs
	STI		ETAT,0x09		; porte ouverte , limite de visiteurs 
	STI		NB_TOTAL,0

reset_moteur:
	OUTI	DDRD,0xff		; configure portD to output

reset_son:
	OUTI	DDRE,0xff
	sbi		DDRE,SPEAKER
	OUTI	DDRB,0x00		; configure les buttons en entrees

reset_capteur_de_distance:
	sei
	OUTI	ADCSR, (1<<ADEN)+(1<<ADIE)+1
	rcall	LCD_init
	jmp		main			; jump ahead to the main program

	;=== routines includes ===
.include	"libraries\lcd.asm"
.include	"libraries\printf.asm"
.include	"libraries\Routines_P.asm"
.include	"libraries\sound.asm"

	;=== main program ===

main:

	;=========LED=========
main_led:
	LDIX	ETAT
	ld		_w,x			; liens avec nombre
	andi	_w,0b00011111	; masking to get nb. of visitors
	clz
	ldi		b0,9
	rcall	update_nb		; sets z (FLASH) acording to x (SRAM)

	LDIX	NB_A_AFFICH
	rcall	store_affich

	LDIX	NB_A_AFFICH
	_LDI	r0,64

loop:
	ld a0, x+
	ld a1, x+
	ld a2, x+

	cli
	rcall ws2812b4_byte3wr
	sei

	dec r0
	brne loop
	rcall ws2812b4_reset

end_led:

	;=========mtest de zero place=========

 	LDIX		ETAT
	ld			_w,x
	andi		_w,0b00011111
	clz
	tst			_w
	brne		main_moteur
	ori			_w,0b10000000
	st			x,_w	

	;=========moteur=========
main_moteur:	
	P0	PORTD,SERVO1			; pin=4
	;WAIT_US	200

	LDIX			ETAT
	ld				_w,x
	andi			_w,0x80		; mascage pour l'etat de la porte
	UPDATE_PORTE	_w
	
	P1	PORTD,SERVO1			; pin=4

loop_moteur:
	SUBI2	a2,a3,0x01
	brne	loop_moteur

end_moteur:
		
	;=========son=========
main_son:
	in		w,PINB
	andi	w,0b00000001	; test de l'etat du button 0 (sonnerie)
	clz
	tst		w
	brne	end_son
	LDIX	ETAT
	ld		_w,x	
	andi	_w,0b10000000	; test de l'etat de la porte
	clz
	tst		_w
	breq	end_son
	LDIZ	twinkle*2
	LDIX	0x800
	ldi		w,90
	st		x,w

play:
	lpm
	adiw	zl,1
	mov		a0,r0
	ldi		b0,100

	rcall	sound

	LDIX	0x800
	ld		w,x
	clz
	dec		w
	breq	end_son
	st		x,w

	rjmp	play

end_son:	

	;=========capteur distance=========
 main_dist:
	rcall	capteur_entree

	mov		c0,_w
	clr		c1
	PRINTF	LCD	
.db			CR,"Tot=",FDEC,b," Places=",FDEC,c,0
	clz

	LDIX	NB_TOTAL
	st		x,b0			; mise a jour du nb total de visiteurs
	LDIX	ETAT
	ld		w,x
	andi	w,0b10000000	; ne pas modifier letat de la porte
	or		_w,w
	st		x,_w				
	clz

	rcall	capteur_sortie

	mov		c0,_w
	clr		c1
	PRINTF	LCD	
.db			CR,"Tot=",FDEC,b," Places=",FDEC,c,0
	clz

	LDIX	NB_TOTAL
	st		x,b0			; mise a jour du nb total de visiteurs
	LDIX	ETAT
	ld		w,x
	andi	w,0b10000000	; ne pas modifier letat de la porte
	or		_w,w
	st		x,_w				
	clz

jmp	main

