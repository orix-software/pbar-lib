.include "telestrat.inc"
.include "pbar.inc"

.export pbarSetSpeed

.import pbar_display_speed

.proc pbarSetSpeed
    ;;@brief Displays the speed (kb/sec) at the end of a PBAR_TYPE_SPEED progress bar. It does nothing for the other types
    ;;@inputA Low Ptr of the pbar struct
    ;;@inputX High Ptr of the pbar struct
    ;;@inputMEM_RESB Speed in kb/sec (16 bits, 0 to 65535)
    ;;@modifyMEM_RES
    ;;@modifyMEM_RESB
    ;;@modifyMEM_TR0
    ;;@modifyMEM_TR1
    ;;@```ca65
    ;;@`lda         #<120
    ;;@`sta         RESB
    ;;@`lda         #>120
    ;;@`sta         RESB+1
    ;;@`lda         mypbar
    ;;@`ldx         mypbar+1
    ;;@`jsr         pbarSetSpeed
    ;;@```
    sta     RES
    stx     RES+1

    ora     RES+1
    beq     @out                    ; NULL ptr (pbarInit failed)

    ldy     #progressbar_struct::type
    lda     (RES),y
    cmp     #PBAR_TYPE_SPEED
    bne     @out

    jmp     pbar_display_speed

@out:
    rts
.endproc
