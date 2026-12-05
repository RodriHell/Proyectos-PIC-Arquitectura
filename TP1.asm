=====================================================================
; Institución: Universidad Nacional de Lanús
; Materia: Arquitectura de Computadoras - Jueves TT / Trabajo Práctico 1.4
; =====================================================================

; NOTA: se interpreta que los 10s de los puntos 2 y 3 se esperan con los LEDs apagados
; para que cada LED se llegue a distinguir, se enciende durante 250 ms antes de apagarlo.
 
list 		p=16f628a
#include	<P16F628A.INC>
		__CONFIG		0X3F10

CONT            EQU 0X20	;Variable base para el retardo de 1ms
CONT2           EQU 0X21	;Variable base para el retardo de 250ms
CONT3           EQU 0X22	;Variable base para el retardo de 1s
CONT4        	EQU 0X23  	;Variable base para el retardo de 10s
CONT5			EQU	0X24	;Variable base para contar 10 repeticiones


		ORG		0
Inicio:
		; --- CONFIGURACION DE PUERTOS DE ENTRADA/SALIDA ---
		bsf		STATUS, RP0		;Cambiar al Banco 1
		movlw	b'11110000'		;Configurar RB0, RB1, RB2 y RB3 como salidas
		movwf	TRISB			;Cargar la configuracion en el registro TRISB
		bcf		STATUS,	RP0		;Cambiar al Banco 0
		clrf	PORTB			;Inicializar el puerto B apagado

		; --- SECUENCIA LEDS RB1 Y RB3 ENCENDIDOS (PUNTO 1) ---
		movlw	b'00001010'		;Cargar W
		movwf	PORTB			;Cargar puerto B en RB3=1 y RB1=1
		call	DELAY_10S		;Llamar subrutina de retardo 10S
		clrf	PORTB			;Apagar todos los leds del puerto B
	

		; --- INICIALIZA CONTADOR DE REPETICIONES ---
		movlw	.10				;Cargar literal 10 en W
		movwf	CONT5			;Guardar 10 en la variable CONT5

BUCLE:
		; --- SECUENCIA LED RB2 ENCENDIDA(PUNTO 2) ---
		call	DELAY_10S		;Llamar subrutina de retardo 10S
		movlw	b'00000100'		;Cargar W
		movwf	PORTB			;Cargar puerto B en RB2=1
		call	DELAY_250MS		;Llamar subrutina de retardo 250MS
		clrf	PORTB			;Apagar todos los leds del puerto B
		call	DELAY_10S		;Llamar subrutina de retardo 10S
		
		; --- SECUENCIA LED RB0 ENCENDIDA (PUNTO 3) ---
		movlw	b'00000001'		;Cargar W
		movwf	PORTB			;Cargar puerto B en RB0=1	
		call	DELAY_250MS		;Llamar subrutina de retardo 250MS
		clrf	PORTB			;Apagar todos los leds del puerto B

		decfsz	CONT5, F		;Descontar la variable CONT5, se repite 10 veces
		goto	BUCLE			;Repetir bucle

		goto	$				

		; --- SUBRUTINAS DE RETARDO ---
DELAY_1MS
		movlw	.250			;Cargar literal 250 en W
		movwf	CONT			;Guardar 250 en CONT
	LOOP:
		nop						;Instruccion que consume 1 ciclo
		decfsz	CONT,F			;Decrementar CONT
		goto	LOOP			;Volver a LOOP
		return					;Retorna a la rutina que hizo CALL

DELAY_250MS:            
    	movlw	.250          	;Cargar literal 250 en W
    	movwf	CONT2         	;Guardar 250 en CONT2
	LOOP2: 
    	call	DELAY_1MS    	;Llamar subrutina
    	decfsz	CONT2, F     	;Decrementar CONT2
    	goto	LOOP2          	;Volver a LOOP2
    	return

DELAY_1S:
		movlw	.4				;Cargar literal 4 en W
		movwf	CONT3
	LOOP3:
		call	DELAY_250MS		;Llamar a subrutina
		decfsz	CONT3, F		;Decrementar CONT3
		goto	LOOP3			;volver a LOOP3
		return

DELAY_10S:
		movlw	.10				;Cargar literal 10 en W
		movwf	CONT4			;Guardar en CONT4
	LOOP_10S:
		call	DELAY_1S		;Llamar subrutina
		decfsz	CONT4, F		;Decrementar CONT4
		goto	LOOP_10S		;Volver a LOOP_10S
		return

		end						