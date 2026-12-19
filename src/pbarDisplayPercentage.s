.include "telestrat.inc"

.export pbar_display_percentage

; Internal routine, shared by pbarInit and pbarRun
.proc pbar_display_percentage
    ;;@brief Internal routine : displays a percentage on 2 digits followed by '%' on the current line
    ;;@inputA Percentage (0 to 99)
    ;;@inputY Column
    ;;@modifyA
    ;;@modifyX
    ;;@modifyY
    ldx     #'0'

@tens:
    cmp     #10
    bcc     @display
    sbc     #10                     ; Carry is already set
    inx
    bne     @tens

@display:
    pha
    txa
    sta     (ADSCR),y

    iny
    pla
    ora     #'0'
    sta     (ADSCR),y

    iny
    lda     #'%'
    sta     (ADSCR),y

    rts
.endproc
