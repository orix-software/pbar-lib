.define PBAR_TYPE_SLIDE_EQUAL $01 ; |=====>42%
.define PBAR_TYPE_SLIDE_HASH  $02 ; |######42%
.define PBAR_TYPE_SLIDE_BLOCK $03 ; Same as SLIDE_HASH with solid blocks (inverse video)
.define PBAR_TYPE_FRAME       $04 ; [######.......]42%
.define PBAR_TYPE_SPINNER     $05 ; / 42% (rotating char)
.define PBAR_TYPE_SPEED       $06 ; [########............]42%    12kb/sec, see pbarSetSpeed
.define PBAR_TYPE_LAST        PBAR_TYPE_SPEED

; Columns used to draw the bars
.define PBAR_LAST_FILL_COLUMN  33
.define PBAR_FRAME_END_COLUMN  34
.define PBAR_FRAME_TEXT_COLUMN 35
.define PBAR_SPIN_TEXT_COLUMN  2

; PBAR_TYPE_SPEED : 20 cells (5% each), percentage, speed on 5 digits and its unit
.define PBAR_SPEED_LAST_FILL_COLUMN 20
.define PBAR_SPEED_END_COLUMN       21
.define PBAR_SPEED_TEXT_COLUMN      22
.define PBAR_SPEED_VALUE_COLUMN     27
.define PBAR_SPEED_UNIT_COLUMN      32
.define PBAR_SPEED_UNIT_LENGTH      6

.struct progressbar_struct
    type              .byte
    step              .byte
    posx              .byte
    number_of_values_needed_for_inc_progress_bar .word
    counter                                      .word
    inc_value                                    .word
    current_percentage                           .byte
.endstruct
