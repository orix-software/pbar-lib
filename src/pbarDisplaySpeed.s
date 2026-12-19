.include "telestrat.inc"
.include "pbar.inc"

.export pbar_display_speed

; Internal routine, shared by pbarInit and pbarSetSpeed
.proc pbar_display_speed
    ;;@brief Internal routine : displays a 16 bits value on 5 chars, right aligned, on the current line
    ;;@inputMEM_RESB Value
    ;;@modifyMEM_RESB
    ;;@modifyMEM_TR0
    ;;@modifyMEM_TR1
    ldy     #PBAR_SPEED_VALUE_COLUMN
    lda     #' '
    sta     TR1                     ; Displayed instead of 0, until the first digit
    ldx     #$00

@next_digit:
    lda     #$00
    sta     TR0

@subtract:
    lda     RESB
    cmp     power_low,x
    lda     RESB+1
    sbc     power_high,x
    bcc     @display_digit

    sta     RESB+1                  ; High byte is already computed, carry is set
    lda     RESB
    sbc     power_low,x
    sta     RESB
    inc     TR0
    bne     @subtract

@display_digit:
    lda     TR0
    bne     @not_zero
    lda     TR1
    bne     @store_digit

@not_zero:
    ora     #'0'
    pha
    lda     #'0'
    sta     TR1
    pla

@store_digit:
    sta     (ADSCR),y
    iny
    inx
    cpx     #4
    bne     @next_digit

    ; Units : always displayed
    lda     RESB
    ora     #'0'
    sta     (ADSCR),y

    rts

power_low:
    .byte   <10000, <1000, <100, <10
power_high:
    .byte   >10000, >1000, >100, >10
.endproc
