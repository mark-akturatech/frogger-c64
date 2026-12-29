#importonce
.filenamespace display
//----------------------------------------------------------------------------------------------------------------------
// Playfield, openings and status line
// Draws the parts of the screen that do not move with a lane: the empty river and road, the five openings in the far
// bank with their pictures, the status line and the bottom text row. It also adds points to the score, gives the extra
// frogs and chooses the opening for a new picture.
//----------------------------------------------------------------------------------------------------------------------

.segment Display1

//----------------------------------------------------------------------------------------------------------------------
// The word FAST in the character codes of the bottom row: $34 F, $33 A, $37 S, $38 T. The letters are reverse-video
// shapes that set-up copies from the character ROM, in the order of data__reverse_text_char_code_list.
// draw_status_lines copies it to the bottom row from column 1, the same four cells txt__slow is written to.
//----------------------------------------------------------------------------------------------------------------------
txt__fast:
    .byte $34,$33,$37,$38

//----------------------------------------------------------------------------------------------------------------------
// The word SLOW in the character codes of the bottom row: $37 S, $35 L, $36 O, $39 W.
// draw_status_lines copies it to the bottom row from column 1, the same four cells txt__fast is written to.
//----------------------------------------------------------------------------------------------------------------------
txt__slow:
    .byte $37,$35,$36,$39

//----------------------------------------------------------------------------------------------------------------------
// The word TIMER in the character codes of the bottom row: $38 T, $3A I, $3B M, $3C E, $3D R.
// draw_status_lines copies it to the bottom row from column 16 and puts the two digits of the time bonus after it. When
// the word is not wanted, data__timer_cover_char_list goes over the same cells.
//----------------------------------------------------------------------------------------------------------------------
txt__timer:
    .byte $38,$3A,$3B,$3C,$3D

//----------------------------------------------------------------------------------------------------------------------
// The text "R=" in the character codes of the bottom row: $3D R, $3E the equals sign.
// draw_status_lines copies it to the bottom row at columns 34 and 35 and draws the two digits of the round number after
// it.
//----------------------------------------------------------------------------------------------------------------------
txt__r_equals:
    .byte $3D,$3E

//----------------------------------------------------------------------------------------------------------------------
// Eight times character $31, the plain character that set-up fills the bottom two screen rows with.
// draw_status_lines copies them to the bottom row from column 16, over the five letters of txt__timer, the cell after
// them and the two digits of the time bonus, so that the row is plain there again.
//----------------------------------------------------------------------------------------------------------------------
data__timer_cover_char_list:
    .byte $31,$31,$31,$31,$31,$31,$31,$31

.segment Display2

//----------------------------------------------------------------------------------------------------------------------
// Clears the river, screen rows 3 to 12, to empty water before the lanes start.
// Preserves:
// - X
// Mutates:
// - state__round: $FE, the river is cleared and the openings and the road are next
// Notes:
// - start_next_round runs into this routine. The interrupt handler also calls it while state__round is negative.
// - Normally that is once: the other part of the handler, later in the same frame, sees $FE and has the openings and
//   the road drawn, which leaves 1. While the game is paused that part stops before it looks at state__round, so the
//   river is cleared again every frame.
//----------------------------------------------------------------------------------------------------------------------
clear_river:
    lda #$07                            // character code of empty water
    // Ten rows of 40 characters are 400 bytes, too many for one 8-bit index: 255 are filled here and the other 145 by
    // the second loop.
    ldy #$FF
fill_upper_river:
    sta $4477,y                         // Y from $FF down to $01, 255 passes; fills 255 bytes with $07
    dey
    bne fill_upper_river
    ldy #$91
fill_lower_river:
    sta $4576,y                         // Y from $91 down to $01, 145 passes; fills 145 bytes with $07
    dey
    bne fill_lower_river
    lda #$FE
    sta state__round
    rts

//----------------------------------------------------------------------------------------------------------------------
// Draws each of the five openings in the far bank as its state says, and clears the road to one plain character.
// Requires:
// - data__opening_state_list: the states of the five openings, leftmost first
// Preserves:
// - X
// Mutates:
// - state__round: 1
// - A: 1, the same value
// - Y: 0
// Notes:
// - The states are 0 for an empty opening, 1 for the bonus picture, 2 for a crocodile coming in, $FE for one that is
//   all the way in, and $FF for an opening that a frog has filled. The last one is not tested for: every state that is
//   not one of the others is drawn as filled.
// - All four pictures are green. The first three are drawn in multicolor cells, the fourth in hires cells: on the
//   multicolor text screen, bit 3 of a cell's color picks between the two.
// - The road is screen rows 15 to 22, 320 characters, cleared in two runs of 255 and 65.
//----------------------------------------------------------------------------------------------------------------------
draw_openings_and_clear_road:
    // The five openings, from the rightmost to the leftmost: the state of each one picks what is drawn in it.
    ldy #$04
    sty data__opening_num
draw_opening_by_state:
    lda #$0D                            // green (5) with bit 3 set: multicolor cells, for states 1, 2 and $FE
    sta data__opening_picture_color
    lda data__opening_state_list,y
    beq draw_opening_state_empty
    bmi check_opening_state_fe
    cmp #$01
    beq draw_opening_state_one
    cmp #$02
    beq draw_opening_state_two
check_opening_state_fe:
    cmp #$FE
    beq draw_opening_state_fe
    lda #$37                            // first of 6 characters: an opening that a frog has filled
    sta param__opening_char
    lda #$05                            // the same green with bit 3 clear: hires cells
    sta data__opening_picture_color
    jsr draw_opening_picture
    jmp next_opening_to_left
draw_opening_state_empty:
    jsr draw_empty_opening
    jmp next_opening_to_left
draw_opening_state_one:
    lda #$3D                            // first of 6 characters: the bonus picture
    sta param__opening_char
    jsr draw_opening_picture
    jmp next_opening_to_left
draw_opening_state_two:
    lda #$43                            // first of 6 characters: the crocodile coming in
    sta param__opening_char
    jsr draw_opening_picture
    jmp next_opening_to_left
draw_opening_state_fe:
    lda #$49                            // first of 6 characters: the crocodile all the way in, which loses the frog
    sta param__opening_char
    jsr draw_opening_picture
next_opening_to_left:
    dec data__opening_num
    ldy data__opening_num
    bpl draw_opening_by_state
    // Clear the road, screen rows 15 to 22. Both runs count Y down to 1, so each base address is one below the first
    // character it clears.
    lda #$11                            // the plain road character
    ldy #$FF
clear_road_first_run:
    sta $4657,y                         // Y from $FF down to $01, 255 passes; fills 255 bytes with $11
    dey
    bne clear_road_first_run
    ldy #$41
clear_road_second_run:
    sta $4756,y                         // Y from $41 down to $01, 65 passes; fills 65 bytes with $11
    dey
    bne clear_road_second_run
    lda #$01
    sta state__round
    rts

.segment Display3

//----------------------------------------------------------------------------------------------------------------------
// Draws one empty opening in the far bank at the top of the screen.
// Requires:
// - data__opening_num: which opening to draw, 0 for the leftmost to 4 for the rightmost
// Preserves:
// - X
// Mutates:
// - A
// - Y
// Notes:
// - An opening is 3 characters wide and 2 high, on screen rows 1 and 2. The openings start at column 3 and are 8
//   columns apart.
//----------------------------------------------------------------------------------------------------------------------
draw_empty_opening:
    lda data__opening_num
    asl
    asl
    asl
    tay
    iny
    iny
    iny
    lda #$03
    sta cnt__opening_columns_left
    lda #$34                            // first of the three characters of the opening's top row
    sta param__opening_char
draw_opening_column:
    lda #$0D                            // green (5) with bit 3 set: multicolor cells
    sta COLRAM+40,y                     // upper row of the opening
    sta COLRAM+80,y                     // lower row
    lda param__opening_char
    sta $4428,y
    lda #$5D                            // the blank character, in all three cells of the bottom row
    sta $4450,y
    inc param__opening_char
    iny
    dec cnt__opening_columns_left
    bne draw_opening_column
    rts

//----------------------------------------------------------------------------------------------------------------------
// Draws a picture, 3 characters wide and 2 high, in one of the five openings in the far bank.
// Requires:
// - data__opening_num: the opening to draw in, 0 (left) to 4 (right)
// - param__opening_char: the first of the picture's 6 character codes
// - data__opening_picture_color: the color RAM value for all 6 cells; bit 3 set makes them multicolor cells
// Preserves:
// - X
// Mutates:
// - param__opening_char: stepped past the picture, to its first code plus 6
// Notes:
// - The openings are 8 columns apart, the first at column 3, on screen rows 1 and 2.
// - The 6 codes run down each column in turn: top left, bottom left, top middle, and so on.
//----------------------------------------------------------------------------------------------------------------------
draw_opening_picture:
    lda #$03
    sta cnt__opening_columns_left       // 3 columns to draw
    lda data__opening_num
    asl
    asl
    asl
    tay                                 // openings are 8 columns apart, the first at column 3
    iny
    iny
    iny
draw_opening_picture_column:
    // One column of the picture: the color on both rows, then the top character and the one after it below.
    lda data__opening_picture_color
    sta COLRAM+40,y
    sta COLRAM+80,y
    lda param__opening_char
    sta $4428,y
    inc param__opening_char
    lda param__opening_char
    sta $4450,y
    inc param__opening_char
    iny
    dec cnt__opening_columns_left
    bne draw_opening_picture_column
    rts

.segment Display4

//----------------------------------------------------------------------------------------------------------------------
// Adds the waiting points to the score, then draws the changing parts of the status line at the top of the screen and
// of the text row at the bottom.
// Requires:
// - data__curr_player_num: the player shown before UP, counted from 0
// - data__waiting_points_lo: points not yet in the score, two decimal (BCD) bytes, low byte first
// - data__score_list: the score, two decimal (BCD) bytes, low byte first
// - cnt__frogs_left: the count of frogs, the one in play included
// - cnt__time_left: units of time left, a quarter of a character each in the TIME bar
// - cnt__round: the round shown after R=, one decimal (BCD) byte
// - data__home_delay_frames: not zero while the word TIMER and the time bonus are to be on the bottom row
// - data__time_bonus: the time bonus shown after TIMER, one decimal (BCD) byte
// - data__game_speed_setting: zero for the word FAST, anything else for SLOW
// Mutates:
// - data__score_list: the new score
// - data__waiting_points_lo: cleared, so the same points are not added twice
// - cnt__frogs_left: one more when the new points earn an extra frog
// Notes:
// - The fixed words UP, FROGS and TIME are not drawn here, only the values beside them.
// - The two rows use different character sets, so the digit 0 is character $5E in the top row and $3F in the bottom
//   row.
// - The frogs shown are one less than the count, and a count of 0 is also shown as 0.
// - With no time left, the first column of the TIME bar is not blanked and keeps its last quarter.
//----------------------------------------------------------------------------------------------------------------------
draw_status_lines:
    lda data__curr_player_num
    clc
    adc #$5F                            // character of the digit 1, so player 0 is shown as 1
    sta data__status_line_player_char
    jsr add_points_to_score
    ldx #$00
    ldy #$0C                            // last of four digits; the 0 after it is part of the fixed text
draw_score_digit_pair:
    lda data__score_list,x              // two digits a byte, drawn from the right: the low byte, then the high byte
    and #$0F
    clc
    adc #$5E
    sta $4400,y
    dey
    lda data__score_list,x
    lsr
    lsr
    lsr
    lsr
    clc
    adc #$5E
    sta $4400,y
    dey
    inx
    cpy #$08
    bne draw_score_digit_pair
    lda cnt__frogs_left
    clc
    adc #$5D                            // one below the digit 0: the frog in play is not counted
    cmp #$5D
    bne draw_frogs_digit
    lda #$5E
draw_frogs_digit:
    sta data__status_line_frogs_char
    // TIME bar, columns 32 to 39: each unit of time left fills one more quarter of a character, from the left, and the
    // columns after the bar are blanked.
    lda cnt__time_left
    sta cnt__time_to_draw
    ldx #$20                            // column 32, the left end of the TIME bar
start_time_bar_column:
    ldy #$52                            // bar character with one quarter filled; the three below it fill more
fill_time_bar_quarter:
    lda cnt__time_to_draw
    beq blank_rest_of_time_bar
    tya
    sta $4400,x
    dec cnt__time_to_draw
    dey
    cpy #$4E
    bne fill_time_bar_quarter
    lda cnt__time_to_draw
    beq blank_rest_of_time_bar
    inx
    jmp start_time_bar_column
blank_rest_of_time_bar:
    inx
    cpx #$28
    beq draw_round_number
    lda #$5D                            // blank character of the top row
    sta $4400,x
    jmp blank_rest_of_time_bar
draw_round_number:
    ldx #$00
copy_round_text:
    lda txt__r_equals,x                 // X from $00 up to $01, 2 passes
    sta $47E2,x                         // copies 2 bytes from txt__r_equals
    inx
    cpx #$02
    bne copy_round_text
    clc
    lda cnt__round
    and #$0F
    adc #$3F                            // digit 0 in the character set of the bottom row
    sta data__screen_round_ones_digit
    lda cnt__round
    lsr
    lsr
    lsr
    lsr
    clc
    adc #$3F
    sta data__screen_round_tens_digit
    // Middle of the bottom row: the word TIMER and the time bonus during the delay after a frog has reached an opening,
    // otherwise eight plain characters.
    lda data__home_delay_frames
    beq hide_timer
    ldx #$00
copy_timer_text:
    lda txt__timer,x                    // X from $00 up to $04, 5 passes
    sta $47D0,x                         // copies 5 bytes from txt__timer
    inx
    cpx #$05
    bne copy_timer_text
    lda data__time_bonus
    and #$0F
    clc
    adc #$3F
    sta data__screen_time_bonus_ones_digit
    lda data__time_bonus
    lsr
    lsr
    lsr
    lsr
    clc
    adc #$3F
    sta data__screen_time_bonus_tens_digit
    jmp draw_speed_word
hide_timer:
    ldx #$00
copy_timer_blanks:
    lda data__timer_cover_char_list,x   // X from $00 up to $07, 8 passes
    sta $47D0,x                         // copies 8 bytes from data__timer_cover_char_list
    inx
    cpx #$08
    bne copy_timer_blanks
draw_speed_word:
    lda data__game_speed_setting
    beq draw_fast_word
    ldx #$00
copy_slow_text:
    lda txt__slow,x                     // X from $00 up to $03, 4 passes
    sta $47C1,x                         // copies 4 bytes from txt__slow
    inx
    cpx #$04
    bne copy_slow_text
    rts
draw_fast_word:
    ldx #$00
copy_fast_text:
    lda txt__fast,x                     // X from $00 up to $03, 4 passes
    sta $47C1,x                         // copies 4 bytes from txt__fast
    inx
    cpx #$04
    bne copy_fast_text
    rts

//----------------------------------------------------------------------------------------------------------------------
// Adds the waiting points to the score and gives an extra frog each time the score's top digit changes.
// Requires:
// - data__waiting_points_lo: points to add, two decimal (BCD) bytes, low byte first; zero when there are none
// Preserves:
// - Y
// Mutates:
// - data__score_list: the new score, two decimal (BCD) bytes, low byte first
// - data__waiting_points_lo: cleared, so the same points are not added twice
// - data__prev_score_top_digit: the score's top digit, in the high four bits, as last seen here
// - cnt__frogs_left: one more when the top digit changed, but never more than 9
// Notes:
// - The status line shows a fixed 0 after the four digits kept here, so one unit is 10 points on the screen and the top
//   digit counts ten thousands.
// - The test is for a changed digit, not a higher one: a score that runs past its last value back to zero also gives a
//   frog.
//----------------------------------------------------------------------------------------------------------------------
add_points_to_score:
    clc
    sed
    php                                 // carry travels between the bytes on the stack: CPX changes it
    ldx #$00
add_score_byte:
    plp                                 // X from $00 up to $01, 2 passes
    lda data__score_list,x
    adc data__waiting_points_lo,x
    sta data__score_list,x
    php
    inx
    cpx #$02
    bne add_score_byte
    plp
    cld
    lda #$00
    sta data__waiting_points_lo
    sta data__waiting_points_hi
    // Extra frog: compare the top digit of the score with the one seen last time, and count one more frog when it is
    // different.
    lda data__score_list+1
    and #$F0                            // top digit only: ten thousands on the screen
    cmp data__prev_score_top_digit
    beq !return+
    sta data__prev_score_top_digit
    ldx cnt__frogs_left
    inx
    cpx #$0A
    bne store_frog_count
    ldx #$09                            // status line has room for one digit
store_frog_count:
    stx cnt__frogs_left
!return:
    rts

.segment Display5

//----------------------------------------------------------------------------------------------------------------------
// Tries the next of the five openings in the far bank and, when it is empty and chance allows, chooses it for a new
// picture.
// Requires:
// - data__last_tried_opening_num: the opening (0-4) tried by the call before
// Preserves:
// - Y
// Mutates:
// - X: the opening chosen (0-4), or $FF when none is chosen
// - N: set when none is chosen
// - data__opening_num: the opening chosen; unchanged when none is chosen
// - data__last_tried_opening_num: the opening tried by this call, chosen or not
// Notes:
// - The interrupt handler calls it once every 60 frames for the bonus picture and once for the crocodile, each while
//   there is none on the screen.
// - Each call tries one opening only. The openings are tried in turn, so one that is refused is not tried again until
//   the other four have been.
//----------------------------------------------------------------------------------------------------------------------
choose_next_opening:
    ldx data__last_tried_opening_num
    inx
    cpx #$05
    bne check_opening_empty
    ldx #$00
check_opening_empty:
    lda data__opening_state_list,x      // 0 = empty opening
    bne refuse_opening
    lda #$05                            // highest chance number that still lets it happen
    jsr game_flow.take_chance
    bne refuse_opening
    stx data__opening_num
    stx data__last_tried_opening_num
    rts
refuse_opening:
    stx data__last_tried_opening_num
    ldx #$FF
    rts
