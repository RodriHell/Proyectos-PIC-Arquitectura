;==============================================================================
; Institución: Universidad Nacional de Lanús
; Materia: Arquitectura de Computadoras - Jueves TT / Trabajo Práctico 2
; Objetivo: Contar desde 30 hasta 90 incrementando de 3 en 3 hasta 90.
;			Restar de 3 en 3 desde 90 hasta 30 y detenerse.
; 
;==============================================================================

list 		p=16f628a
#include	<P16F628A.INC>
		__CONFIG		0X3F10


;------------------------------------------------------------------------------
; DEFINICION DE VARIABLES (Mapa de Memoria RAM - Banco 0)
;------------------------------------------------------------------------------
UNI     EQU     0x20    ; Registro para guardar el numero de las Unidades (0 al 9)
DEC     EQU     0x21    ; Registro para guardar el numero de las Decenas (0 al 9)
MUXCNT  EQU     0x22    ; Registro contador de vueltas para el parpadeo rapido
DIVCNT  EQU     0x23    ; Registro divisor para ralentizar el avance de los numeros
DLY     EQU     0x24    ; Registro usado para el tiempo de retraso de cada display
BANDERA EQU		0X25	; Registro usado para control ascendente o descendente
;------------------------------------------------------------------------------
; VECTOR DE INICIO (RESET)
;------------------------------------------------------------------------------
        ORG     0       ; Se inicia la memoria de programa
        GOTO    CONFIG_MICRO ; Salta directo a la inicializacion del sistema

;------------------------------------------------------------------------------
; SECCION DE CONFIGURACION ELECTRONICA
;------------------------------------------------------------------------------
CONFIG_MICRO:
        ; --- Gestión de Bancos de Memoria RAM ---
        BSF     STATUS, RP0  ; Abre la puerta para entrar al BANCO 1 (Configuración)

        CLRF    TRISB        ; Todo el Puerto B como salida (segmentos del display)

        MOVLW   b'11111100'  ; Carga el binario para configurar TRISA
        MOVWF   TRISA        ; Bits 0 y 1 como salidas (RA0 y RA1 para activar displays)
                             ; Bits del 2 al 7 como entradas

        BCF     STATUS, RP0  ; Regresa al BANCO 0

        ; --- Configuracion de Pines Digitales ---
        MOVLW   b'00000111'  ; Carga el valor 7
        MOVWF   CMCON        ; Apaga los comparadores analogicos internos

        ; --- Limpieza y Carga del Valor Inicial (30) ---
        CLRF    PORTA        ; Apaga el Puerto A
        CLRF    PORTB        ; Apaga el Puerto B
        CLRF    UNI          ; Las unidades empiezan en 0
        MOVLW   d'3'
        MOVWF   DEC          ; Configura el inicio en 30
        CLRF    MUXCNT       ; Inicializa el control de parpadeo rapido en 0
        CLRF    DIVCNT       ; Inicializa el ralentizador de tiempo en 0
		CLRF    BANDERA      ; Inicializa en modo ascendente (0)

;------------------------------------------------------------------------------
; BUCLE PRINCIPAL
;------------------------------------------------------------------------------
loop
        ; --- Mostrar Unidades ---
        CLRF    PORTA        ; Apaga ambos displays
        MOVF    UNI, W       ; Copia el valor de UNI en W
        CALL    tabla        ; Traduce a codigo de 7 segmentos
        MOVWF   PORTB        ; Envia el patron al Puerto B
        BSF     PORTA, 0     ; Enciende el display derecho (Unidades)
        CALL    demora       ; Mantiene encendido un instante

        ; --- Mostrar Decenas ---
        CLRF    PORTA        ; Apaga ambos displays
        MOVF    DEC, W       ; Copia el valor de DEC en W
        CALL    tabla        ; Traduce a codigo de 7 segmentos
        MOVWF   PORTB        ; Envia el patron al Puerto B
        BSF     PORTA, 1     ; Enciende el display izquierdo (Decenas)
        CALL    demora       ; Mantiene encendido un instante

        ; --- Control del Tiempo del Parpadeo ---
        INCFSZ  MUXCNT, F    ; Incrementa el contador de refresco rapido
        GOTO    loop         ; Si no se desbordo, repite el refresco

        ; --- Ralentizador del Reloj ---
        INCF    DIVCNT, F    ; Incrementa el freno secundario
        MOVLW   d'3'         ; Ajusta la velocidad del conteo
        SUBWF   DIVCNT, W    
        BTFSS   STATUS, Z    
        GOTO    loop         

        CLRF    DIVCNT       ; Reinicia el freno secundario

; ------------------------------------------------------------------------------
; SELECTOR DE FASE
; ------------------------------------------------------------------------------
        MOVF    BANDERA, W
        BTFSS   STATUS, Z    ; Si Z = 1 (BANDERA == 0), está subiendo
        GOTO    FASE_BAJADA  ; Si BANDERA == 1, va directo a restar

; ------------------------------------------------------------------------------
; SUMAR DE 3 EN 3 HASTA 90
; ------------------------------------------------------------------------------
FASE_SUBIDA:
        MOVLW   d'3'
        ADDWF   UNI, F

        MOVLW   d'10'
        SUBWF   UNI, W       
        BTFSS   STATUS, C    
        GOTO    VERIFICAR_90 
        
        MOVWF   UNI          
        INCF    DEC, F       

VERIFICAR_90:

        MOVLW   d'9'
        SUBWF   DEC, W
        BTFSS   STATUS, Z    
        GOTO    loop         
        
        MOVF    UNI, W
        BTFSS   STATUS, Z    
        GOTO    loop         

        MOVLW   d'1'
        MOVWF   BANDERA      ; BANDERA = 1 (Comienza a bajar)
        GOTO    loop

; ------------------------------------------------------------------------------
; RESTAR DE 3 EN 3 DESDE 90 HASTA 30
; ------------------------------------------------------------------------------
FASE_BAJADA:
        MOVLW   d'3'
        SUBWF   UNI, F

        BTFSC   STATUS, C    
        GOTO    VERIFICAR_30

        
        MOVLW   d'10'
        ADDWF   UNI, F       
        DECF    DEC, F       

VERIFICAR_30:
        MOVLW   d'3'
        SUBWF   DEC, W
        BTFSS   STATUS, Z    
        GOTO    loop         
        
        MOVF    UNI, W
        BTFSS   STATUS, Z    
        GOTO    loop         

        GOTO    FIN_CONTEO

;------------------------------------------------------------------------------
; FIN DEL PROGRAMA
;------------------------------------------------------------------------------
FIN_CONTEO
        ; Refresca constantemente el 90 para que no desaparezca de la pantalla
        CLRF    PORTA
        MOVF    UNI, W
        CALL    tabla
        MOVWF   PORTB
        BSF     PORTA, 0
        CALL    demora

        CLRF    PORTA
        MOVF    DEC, W
        CALL    tabla
        MOVWF   PORTB
        BSF     PORTA, 1
        CALL    demora

        GOTO    FIN_CONTEO  

;------------------------------------------------------------------------------
; SALTO INDEXADO (Memoria de Programa)
;------------------------------------------------------------------------------
tabla
        ADDWF   PCL, F       ; Salto indexado según el valor en W
        RETLW   b'00111111'  ; 0
        RETLW   b'00000110'  ; 1
        RETLW   b'01011011'  ; 2
        RETLW   b'01001111'  ; 3
        RETLW   b'01100110'  ; 4
        RETLW   b'01101101'  ; 5
        RETLW   b'01111101'  ; 6
        RETLW   b'00000111'  ; 7
        RETLW   b'01111111'  ; 8
        RETLW   b'01101111'  ; 9

;------------------------------------------------------------------------------
; SUBRUTINA DE RETRASO INTERNO
;------------------------------------------------------------------------------
demora
        MOVLW   0x40         ; Define la duración del brillo
        MOVWF   DLY
demora1
        DECFSZ  DLY, F       
        GOTO    demora1      
        RETURN               

        END