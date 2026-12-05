#include <avr/io.h>

; .init2 has initialized the stack and zero register. Fall through to .init4.
.section .init3,"ax",@progbits
    wdr
    out _SFR_IO_ADDR(MCUSR), r1
    ldi r24, (1 << WDCE) | (1 << WDE)
    out _SFR_IO_ADDR(WDTCR), r24
    out _SFR_IO_ADDR(WDTCR), r1
