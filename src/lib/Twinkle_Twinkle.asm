/*
 * Twinkle_Twinkle.asm
 *
 *  Created: 31/05/2022 12:19:08
 *   Author: Daniel Elmaleh
 */ 

twinkle:
.db		do2,0,do2,0,so2,0,so2,0,la2,0,la2,0
.db		so2,so2,0,fa2,0,fa2,0,mi2,0,mi2,0,re2
.db		0,re2,0,do2,do2,0,so2,0,so2,0,fa2,0
.db		fa2,0,mi2,0,mi2,0,re2,re2,0,so2,0,so2
.db		0,fa2,0,fa2,0,mi2,0,mi2,0,re2,re2,0
.db		do2,0,do2,0,so2,0,so2,0,la2,0,la2,0
.db		so2,so2,0,fa2,0,fa2,0,mi2,0,mi2,0,re2,0,re2,0,do2,do2,0


main:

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
		breq	end
		st		x,w

		rjmp	play

end:	

		rjmp	end