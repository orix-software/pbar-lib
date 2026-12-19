.export pbarInit
.export _pbarInit

.include "telestrat.inc"
.include "pbar.inc"

.import pbar_display_percentage
.import pbar_display_speed

; A the type of the progressbar
; Returns the ptr of struct in A and X (NULL if there is no memory left)
.proc _pbarInit
    ;;@proto struct pbar *pbarInit(unsigned char pbartype)
    ;;@returns returns a pbar ptr struct (a malloc to the Orix kernel), or NULL if there is no memory left. arg is the type of the pbar (PBAR_TYPE_*), an unknown type is displayed as PBAR_TYPE_SLIDE_EQUAL
.endproc

.proc pbarInit
    ;;@brief Init pbar (malloc is performed)
    ;;@inputA Type of the progress bar (PBAR_TYPE_*), an unknown type is displayed as PBAR_TYPE_SLIDE_EQUAL
    ;;@returnsA Low Ptr malloc (A and X equal to 0 if there is no memory left)
    ;;@returnsX high Ptr malloc
    ;;@```ca65
    ;;@`lda         #PBAR_TYPE_SLIDE_EQUAL
    ;;@`jsr         pbarInit
    ;;@` ; A and X contains pbar struct
    ;;@```

    ; Unknown type : use the default one
    cmp     #PBAR_TYPE_SLIDE_EQUAL
    bcc     @default_type
    cmp     #PBAR_TYPE_LAST+1
    bcc     @type_ok

@default_type:
    lda     #PBAR_TYPE_SLIDE_EQUAL

@type_ok:
    pha                             ; XMALLOC modifies A, X and Y

    lda     #<.sizeof(progressbar_struct)
    ldy     #>.sizeof(progressbar_struct)

    BRK_TELEMON XMALLOC

    sta     RES
    sty     RES+1

    ora     RES+1
    bne     @allocated

    ; No memory left, returns NULL
    pla
    lda     #$00
    tax
    rts

@allocated:
    ; Store the type of progressbar
    pla
    ldy     #progressbar_struct::type
    sta     (RES),y
    tax

    ; Set step to 0 by default
    ldy     #progressbar_struct::step
    lda     #$00
    sta     (RES),y

    ldy     #progressbar_struct::posx
    lda     #$01
    sta     (RES),y

    cpx     #PBAR_TYPE_SPINNER
    beq     @init_spinner
    cpx     #PBAR_TYPE_FRAME
    beq     @init_frame
    cpx     #PBAR_TYPE_SPEED
    beq     @init_speed

    ldy     #$00
    lda     #'|'
    sta     (ADSCR),y
    iny
    bne     @display_percentage

@init_spinner:
    ldy     #$00
    lda     #'|'
    sta     (ADSCR),y
    iny
    lda     #' '
    sta     (ADSCR),y
    iny                             ; PBAR_SPIN_TEXT_COLUMN
    bne     @display_percentage

@init_frame:
    ldy     #PBAR_FRAME_END_COLUMN
    lda     #']'
    sta     (ADSCR),y
    dey
    lda     #'.'

@fill_frame:
    sta     (ADSCR),y
    dey
    bne     @fill_frame

    lda     #'['
    sta     (ADSCR),y
    ldy     #PBAR_FRAME_TEXT_COLUMN

    bne     @display_percentage

@init_speed:
    ldy     #PBAR_SPEED_END_COLUMN
    lda     #']'
    sta     (ADSCR),y
    dey
    lda     #'.'

@fill_speed:
    sta     (ADSCR),y
    dey
    bne     @fill_speed

    lda     #'['
    sta     (ADSCR),y

    ; Unit
    ldx     #PBAR_SPEED_UNIT_LENGTH-1
    ldy     #PBAR_SPEED_UNIT_COLUMN+PBAR_SPEED_UNIT_LENGTH-1

@display_unit:
    lda     speed_unit,x
    sta     (ADSCR),y
    dey
    dex
    bpl     @display_unit

    lda     #$00
    sta     RESB
    sta     RESB+1
    jsr     pbar_display_speed

    ldy     #PBAR_SPEED_TEXT_COLUMN

@display_percentage:
    lda     #$00
    jsr     pbar_display_percentage

    ldy     #progressbar_struct::number_of_values_needed_for_inc_progress_bar
    lda     #<1
    sta     (RES),y
    iny
    lda     #>1
    sta     (RES),y

    ldy     #progressbar_struct::counter
    lda     #<1
    sta     (RES),y
    iny
    lda     #>1
    sta     (RES),y

    ldy     #progressbar_struct::inc_value
    lda     #3                      ; 3% each time the bar moves forward
    sta     (RES),y
    iny
    lda     #$00
    sta     (RES),y

    ldy     #progressbar_struct::current_percentage
    lda     #$00
    sta     (RES),y

    lda     RES
    ldx     RES+1

    rts

speed_unit:
    .byte   "kb/sec"
.endproc
