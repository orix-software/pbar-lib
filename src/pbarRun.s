.include "telestrat.inc"
.include "pbar.inc"

.export pbarRun

.import pbar_display_percentage

.proc pbarRun
    ;;@brief displays the next percentage and the next char for the progressbar. Each type the pbarRun is "called, the bar add "3%" to the current percentage.
    ;;@inputA Ptr
    ;;@inputX Ptr

    sta     RES
    stx     RES+1

    ora     RES+1
    bne     @valid_ptr
    rts                             ; NULL ptr (pbarInit failed)

@valid_ptr:
    ; Y step
    tya
    ldy     #progressbar_struct::step
    sta     (RES),y


    ldy     #progressbar_struct::counter+1
    lda     (RES),y
    dey
    ora     (RES),y
    beq     @move_forward
    jmp     @dec                    ; Too far for a branch

@move_forward:
    ldy     #progressbar_struct::number_of_values_needed_for_inc_progress_bar
    lda     (RES),y
    ldy     #progressbar_struct::counter
    sta     (RES),y

    ldy     #progressbar_struct::number_of_values_needed_for_inc_progress_bar+1
    lda     (RES),y
    ldy     #progressbar_struct::counter+1
    sta     (RES),y

    ; Compute the new percentage, 100% is only displayed by pbarEnd
    ldy     #progressbar_struct::current_percentage
    lda     (RES),y
    ldy     #progressbar_struct::inc_value
    clc
    adc     (RES),y
    bcs     @max_percentage
    cmp     #100
    bcc     @store_percentage

@max_percentage:
    lda     #99

@store_percentage:
    ldy     #progressbar_struct::current_percentage
    sta     (RES),y
    sta     RESB

    ldy     #progressbar_struct::type
    lda     (RES),y
    tax

    ldy     #progressbar_struct::posx
    lda     (RES),y

    cpx     #PBAR_TYPE_SPINNER
    beq     @spinner
    cpx     #PBAR_TYPE_SPEED
    beq     @speed

    ; Never draw after the last column of the bar
    cmp     #PBAR_LAST_FILL_COLUMN+1
    bcc     @draw_bar
    lda     #PBAR_LAST_FILL_COLUMN

@draw_bar:
    tay
    lda     fill_char-1,x
    sta     (ADSCR),y

    cpx     #PBAR_TYPE_FRAME
    beq     @frame

    iny
    lda     head_char-1,x
    sta     (ADSCR),y
    iny
    bne     @display_percentage

@frame:
    ldy     #PBAR_FRAME_TEXT_COLUMN
    bne     @display_percentage

@speed:
    ; One cell each 5%
    lda     RESB
    ldy     #$00

@next_cell:
    cmp     #5
    bcc     @end_cells
    sbc     #5                      ; Carry is already set
    tax
    iny
    lda     #'#'
    sta     (ADSCR),y
    txa
    bpl     @next_cell              ; Always taken (percentage is lower than 100)

@end_cells:
    ldy     #PBAR_SPEED_TEXT_COLUMN
    bne     @display_percentage

@spinner:
    and     #$03
    tax
    lda     spinner_char,x
    ldy     #$00
    sta     (ADSCR),y
    ldy     #PBAR_SPIN_TEXT_COLUMN

@display_percentage:
    lda     RESB
    jsr     pbar_display_percentage

    ; Move forward. The spinner always turns, the other bars stop at the last column
    ldy     #progressbar_struct::type
    lda     (RES),y
    tax
    ldy     #progressbar_struct::posx
    lda     (RES),y
    cpx     #PBAR_TYPE_SPINNER
    beq     @inc_posx
    cmp     #PBAR_LAST_FILL_COLUMN+1
    bcs     @dec

@inc_posx:
    clc
    adc     #$01
    sta     (RES),y

@dec:

    ldy     #progressbar_struct::counter
    lda     (RES),y
    bne     @out

    ldy     #progressbar_struct::counter+1
    lda     (RES),y
    sec
    sbc     #$01
    sta     (RES),y

@out:
    ldy     #progressbar_struct::counter
    lda     (RES),y
    sec
    sbc     #$01
    sta     (RES),y

    rts

; Indexed by PBAR_TYPE_* - 1 (SLIDE_EQUAL, SLIDE_HASH, SLIDE_BLOCK, FRAME)
fill_char:
    .byte   '=', '#', ' '+$80, '#'
head_char:                          ; Not used by FRAME
    .byte   '>', '#', ' '+$80
spinner_char:
    .byte   '|', '/', '-', $5C      ; $5C : backslash
.endproc
