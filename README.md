# Proyecto de Arquitectura - PIC16F628A

## Descripción
Proyecto práctico de la materia de Arquitectura. Simulación en SIMUPIC del microcontrolador PIC16F628A.

## Ejercicio 1 - LEDs

Circuito con 4 LEDs conectados a los pines RB0, RB1, RB2 y RB3.

### Comportamiento
1. Al inicio, los LEDs **RB1** y **RB3** se encienden durante 10 segundos y se apagan.
2. Cada 10 segundos se enciende el LED **RB2** y se apaga.
3. Cada 10 segundos se enciende el LED **RB0** y se apaga.
4. Los puntos 2 y 3 se repiten **10 veces** y finaliza con todos los LEDs apagados.

## Ejercicio 2 - Display de 7 Segmentos

Display de 7 segmentos conectado al PIC16F628A.

### Comportamiento
- Arranca en **30**.
- Sube de **3 en 3** hasta llegar a **90**.
- Baja de **3 en 3** hasta volver a **30**.
- Finaliza el programa.

## Herramientas
- Simulador: SIMUPIC
- Compilador: MPASM

## Archivos
| Archivo | Descripción |
|---------|-------------|
| `TP1.asm` | Control de LEDs |
| `TP2.asm` | Display 7 segmentos |   