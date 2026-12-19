.include "telestrat.inc"

.export _pbarSetSpeed

.importzp ptr1

.import popax, pbarSetSpeed

.proc _pbarSetSpeed
    ;;@proto void pbarSetSpeed(unsigned int speed, struct pbar *ptr)
    ;;@brief displays the speed (kb/sec) at the end of a PBAR_TYPE_SPEED progress bar. It does nothing for the other types

    sta     ptr1
    stx     ptr1+1

    ; Get speed
    jsr     popax
    sta     RESB
    stx     RESB+1

    ; Get struct
    lda     ptr1
    ldx     ptr1+1

    jmp     pbarSetSpeed
    ; No RTS
.endproc
