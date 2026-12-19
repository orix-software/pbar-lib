.export pbarEnd
.export _pbarEnd

.include "telestrat.inc"
.include "pbar.inc"

.proc _pbarEnd
    ;;@brief End progress bar, it will free ptr
.endproc

.proc pbarEnd
    ;;@brief End progress bar, it will free ptr
    ;;@inputA Low Ptr malloc
    ;;@inputX high Ptr malloc
    ;;@```ca65
    ;;@`lda         mypbar
    ;;@`ldx         mypbar+1
    ;;@`jsr         pbarEnd
    ;;@` ; A and X mypbar will be free
    ;;@```
    sta     RES
    stx     RES+1

    ora     RES+1
    bne     @valid_ptr
    rts                             ; NULL ptr (pbarInit failed)

@valid_ptr:
    ldy     #progressbar_struct::type
    lda     (RES),y
    cmp     #PBAR_TYPE_FRAME
    beq     @end_frame
    cmp     #PBAR_TYPE_SPINNER
    beq     @end_spinner
    cmp     #PBAR_TYPE_SPEED
    beq     @end_speed

    ldy     #progressbar_struct::posx
    lda     (RES),y
    tay

    lda     #'|'
    sta     (ADSCR),y
    iny
    bne     @display_100

@end_frame:
    ldy     #PBAR_LAST_FILL_COLUMN
    lda     #'#'

@fill_frame:
    sta     (ADSCR),y
    dey
    bne     @fill_frame

    ldy     #PBAR_FRAME_TEXT_COLUMN
    bne     @display_100

@end_speed:
    ; The last speed displayed is kept
    ldy     #PBAR_SPEED_LAST_FILL_COLUMN
    lda     #'#'

@fill_speed:
    sta     (ADSCR),y
    dey
    bne     @fill_speed

    ldy     #PBAR_SPEED_TEXT_COLUMN
    bne     @display_100

@end_spinner:
    ldy     #$00
    lda     #'*'
    sta     (ADSCR),y
    ldy     #PBAR_SPIN_TEXT_COLUMN

@display_100:
    lda     #'1'
    sta     (ADSCR),y

    iny
    lda     #'0'
    sta     (ADSCR),y

    iny
    lda     #'0'
    sta     (ADSCR),y

    iny
    lda     #'%'
    sta     (ADSCR),y
    iny

    ; With PBAR_TYPE_SPEED, the line ends after the unit
    cpy     #PBAR_SPEED_TEXT_COLUMN+4
    bne     @store_scrx
    sty     RESB
    ldy     #progressbar_struct::type
    lda     (RES),y
    ldy     RESB
    cmp     #PBAR_TYPE_SPEED
    bne     @store_scrx
    ldy     #PBAR_SPEED_UNIT_COLUMN+PBAR_SPEED_UNIT_LENGTH

@store_scrx:
    sty     SCRX


    lda     RES
    ldy     RES+1
    BRK_TELEMON XFREE

    BRK_TELEMON(XCRLF)

    rts
.endproc
