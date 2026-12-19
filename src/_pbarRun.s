.export _pbarRun

.importzp ptr1

.import popa, pbarRun

.proc _pbarRun
    ;;@proto void pbarRun(unsigned char step, struct pbar *ptr)
    ;;@bried displays the next percentage and the next char for the progressbar. Each type the pbarRun is "called, the bar add "3%" to the current percentage.

    sta     ptr1
    stx     ptr1+1

    ; Get step
    jsr popa
    tay

    ; Get struct
    lda     ptr1
    ldx     ptr1+1

    jmp     pbarRun
    ; No RTS
.endproc
