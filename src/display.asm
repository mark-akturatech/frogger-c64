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
    bottom_row_text("FAST")

//----------------------------------------------------------------------------------------------------------------------
// The word SLOW in the character codes of the bottom row: $37 S, $35 L, $36 O, $39 W.
// draw_status_lines copies it to the bottom row from column 1, the same four cells txt__fast is written to.
//----------------------------------------------------------------------------------------------------------------------
txt__slow:
    bottom_row_text("SLOW")

//----------------------------------------------------------------------------------------------------------------------
// The word TIMER in the character codes of the bottom row: $38 T, $3A I, $3B M, $3C E, $3D R.
// draw_status_lines copies it to the bottom row from column 16 and puts the two digits of the time bonus after it. When
// the word is not wanted, data__timer_cover_char_list goes over the same cells.
//----------------------------------------------------------------------------------------------------------------------
txt__timer:
    bottom_row_text("TIMER")

//----------------------------------------------------------------------------------------------------------------------
// The text "R=" in the character codes of the bottom row: $3D R, $3E the equals sign.
// draw_status_lines copies it to the bottom row at columns 34 and 35 and draws the two digits of the round number after
// it.
//----------------------------------------------------------------------------------------------------------------------
txt__r_equals:
    bottom_row_text("R=")

//----------------------------------------------------------------------------------------------------------------------
// Eight times character $31, the plain character that set-up fills the bottom two screen rows with.
// draw_status_lines copies them to the bottom row from column 16, over the five letters of txt__timer, the cell after
// them and the two digits of the time bonus, so that the row is plain there again.
//----------------------------------------------------------------------------------------------------------------------
data__timer_cover_char_list:
    .byte CHAR_BOTTOM_ROWS,CHAR_BOTTOM_ROWS,CHAR_BOTTOM_ROWS,CHAR_BOTTOM_ROWS,CHAR_BOTTOM_ROWS
    .byte CHAR_BOTTOM_ROWS,CHAR_BOTTOM_ROWS,CHAR_BOTTOM_ROWS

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
    lda #CHAR_WATER                     // character code of empty water
    // Ten rows of 40 characters are 400 bytes, too many for one 8-bit index: 255 are filled here and the other 145 by
    // the second loop.
    ldy #$FF
fill_upper_river:
    sta data__game_screen+2*40+39,y     // Y from $FF down to $01, 255 passes; fills 255 bytes with CHAR_WATER
    dey
    bne fill_upper_river
    ldy #RIVER_ROWS * SCREEN_COLUMNS - 255
fill_lower_river:
    sta data__game_screen+9*40+14,y     // Y from $91 down to $01, 145 passes; fills 145 bytes with CHAR_WATER
    dey
    bne fill_lower_river
    lda #ROUND_ROAD_TO_DRAW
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
    ldy #OPENING_COUNT - 1
    sty data__opening_num
draw_opening_by_state:
    lda #PICTURE_COLOR_MULTICOLOR       // green (5) with bit 3 set: multicolor cells, for states 1, 2 and $FE
    sta data__opening_picture_color
    lda data__opening_state_list,y
    beq draw_opening_state_empty
    bmi check_opening_state_fe
    cmp #OPENING_BONUS
    beq draw_opening_state_one
    cmp #OPENING_CROCODILE_COMING
    beq draw_opening_state_two
check_opening_state_fe:
    cmp #OPENING_CROCODILE_IN
    beq draw_opening_state_fe
    lda #CHAR_OPENING_FILLED            // first of 6 characters: an opening that a frog has filled
    sta param__opening_char
    lda #PICTURE_COLOR_HIRES            // the same green with bit 3 clear: hires cells
    sta data__opening_picture_color
    jsr draw_opening_picture
    jmp next_opening_to_left
draw_opening_state_empty:
    jsr draw_empty_opening
    jmp next_opening_to_left
draw_opening_state_one:
    lda #CHAR_OPENING_BONUS             // first of 6 characters: the bonus picture
    sta param__opening_char
    jsr draw_opening_picture
    jmp next_opening_to_left
draw_opening_state_two:
    lda #CHAR_CROCODILE_COMING          // first of 6 characters: the crocodile coming in
    sta param__opening_char
    jsr draw_opening_picture
    jmp next_opening_to_left
draw_opening_state_fe:
    lda #CHAR_CROCODILE_IN              // first of 6 characters: the crocodile all the way in, which loses the frog
    sta param__opening_char
    jsr draw_opening_picture
next_opening_to_left:
    dec data__opening_num
    ldy data__opening_num
    bpl draw_opening_by_state
    // Clear the road, screen rows 15 to 22. Both runs count Y down to 1, so each base address is one below the first
    // character it clears.
    lda #CHAR_ROAD                      // the plain road character
    ldy #$FF
clear_road_first_run:
    sta data__game_screen+14*40+39,y    // Y from $FF down to $01, 255 passes; fills 255 bytes with CHAR_ROAD
    dey
    bne clear_road_first_run
    ldy #ROAD_ROWS * SCREEN_COLUMNS - 255
clear_road_second_run:
    sta data__game_screen+21*40+14,y    // Y from $41 down to $01, 65 passes; fills 65 bytes with CHAR_ROAD
    dey
    bne clear_road_second_run
    lda #ROUND_RUNNING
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
    lda #OPENING_COLUMNS
    sta cnt__opening_columns_left
    lda #CHAR_OPENING_EMPTY             // first of the three characters of the opening's top row
    sta param__opening_char
draw_opening_column:
    lda #PICTURE_COLOR_MULTICOLOR       // green (5) with bit 3 set: multicolor cells
    sta COLRAM+40,y                     // upper row of the opening
    sta COLRAM+80,y                     // lower row
    lda param__opening_char
    sta data__game_screen+1*40,y
    lda #CHAR_TOP_BLANK                 // the blank character, in all three cells of the bottom row
    sta data__game_screen+2*40,y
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
    lda #OPENING_COLUMNS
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
    sta data__game_screen+1*40,y
    inc param__opening_char
    lda param__opening_char
    sta data__game_screen+2*40,y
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
    adc #CHAR_TOP_DIGIT_ZERO + 1        // character of the digit 1, so player 0 is shown as 1
    sta data__status_line_player_char
    jsr add_points_to_score
    ldx #$00
    ldy #STATUS_COLUMN_SCORE_END        // last of four digits; the 0 after it is part of the fixed text
draw_score_digit_pair:
    lda data__score_list,x              // two digits a byte, drawn from the right: the low byte, then the high byte
    and #$0F
    clc
    adc #CHAR_TOP_DIGIT_ZERO
    sta data__game_screen,y
    dey
    lda data__score_list,x
    lsr
    lsr
    lsr
    lsr
    clc
    adc #CHAR_TOP_DIGIT_ZERO
    sta data__game_screen,y
    dey
    inx
    cpy #STATUS_COLUMN_SCORE_END - 4
    bne draw_score_digit_pair
    lda cnt__frogs_left
    clc
    adc #CHAR_TOP_DIGIT_ZERO - 1        // one below the digit 0: the frog in play is not counted
    cmp #CHAR_TOP_DIGIT_ZERO - 1
    bne draw_frogs_digit
    lda #CHAR_TOP_DIGIT_ZERO
draw_frogs_digit:
    sta data__status_line_frogs_char
    // TIME bar, columns 32 to 39: each unit of time left fills one more quarter of a character, from the left, and the
    // columns after the bar are blanked.
    lda cnt__time_left
    sta cnt__time_to_draw
    ldx #STATUS_COLUMN_TIME_BAR         // column 32, the left end of the TIME bar
start_time_bar_column:
    ldy #CHAR_TIME_BAR_QUARTER          // bar character with one quarter filled; the three below it fill more
fill_time_bar_quarter:
    lda cnt__time_to_draw
    beq blank_rest_of_time_bar
    tya
    sta data__game_screen,x
    dec cnt__time_to_draw
    dey
    cpy #CHAR_TIME_BAR_FULL - 1
    bne fill_time_bar_quarter
    lda cnt__time_to_draw
    beq blank_rest_of_time_bar
    inx
    jmp start_time_bar_column
blank_rest_of_time_bar:
    inx
    cpx #SCREEN_COLUMNS
    beq draw_round_number
    lda #CHAR_TOP_BLANK                 // blank character of the top row
    sta data__game_screen,x
    jmp blank_rest_of_time_bar
draw_round_number:
    ldx #$00
copy_round_text:
    lda txt__r_equals,x                 // X from $00 up to $01, 2 passes
    sta data__game_screen+24*40+34,x    // copies 2 bytes from txt__r_equals to data__game_screen+24*40+34
    inx
    cpx #TEXT_LENGTH_ROUND
    bne copy_round_text
    clc
    lda cnt__round
    and #$0F
    adc #CHAR_BOTTOM_DIGIT_ZERO         // digit 0 in the character set of the bottom row
    sta data__screen_round_ones_digit
    lda cnt__round
    lsr
    lsr
    lsr
    lsr
    clc
    adc #CHAR_BOTTOM_DIGIT_ZERO
    sta data__screen_round_tens_digit
    // Middle of the bottom row: the word TIMER and the time bonus during the delay after a frog has reached an opening,
    // otherwise eight plain characters.
    lda data__home_delay_frames
    beq hide_timer
    ldx #$00
copy_timer_text:
    lda txt__timer,x                    // X from $00 up to $04, 5 passes
    sta data__game_screen+24*40+16,x    // copies 5 bytes from txt__timer to data__game_screen+24*40+16
    inx
    cpx #TEXT_LENGTH_TIMER
    bne copy_timer_text
    lda data__time_bonus
    and #$0F
    clc
    adc #CHAR_BOTTOM_DIGIT_ZERO
    sta data__screen_time_bonus_ones_digit
    lda data__time_bonus
    lsr
    lsr
    lsr
    lsr
    clc
    adc #CHAR_BOTTOM_DIGIT_ZERO
    sta data__screen_time_bonus_tens_digit
    jmp draw_speed_word
hide_timer:
    ldx #$00
copy_timer_blanks:
    lda data__timer_cover_char_list,x   // X from $00 up to $07, 8 passes
    sta data__game_screen+24*40+16,x    // copies 8 bytes from data__timer_cover_char_list to data__game_screen+24*40+16
    inx
    cpx #TEXT_LENGTH_TIMER_COVER
    bne copy_timer_blanks
draw_speed_word:
    lda data__game_speed_setting
    beq draw_fast_word
    ldx #$00
copy_slow_text:
    lda txt__slow,x                     // X from $00 up to $03, 4 passes
    sta data__game_screen+24*40+1,x     // copies 4 bytes from txt__slow to data__game_screen+24*40+1
    inx
    cpx #TEXT_LENGTH_SPEED
    bne copy_slow_text
    rts
draw_fast_word:
    ldx #$00
copy_fast_text:
    lda txt__fast,x                     // X from $00 up to $03, 4 passes
    sta data__game_screen+24*40+1,x     // copies 4 bytes from txt__fast to data__game_screen+24*40+1
    inx
    cpx #TEXT_LENGTH_SPEED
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
    cpx #SCORE_BYTES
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
    cpx #FROGS_AT_MOST + 1
    bne store_frog_count
    ldx #FROGS_AT_MOST                  // status line has room for one digit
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
    cpx #OPENING_COUNT
    bne check_opening_empty
    ldx #$00
check_opening_empty:
    lda data__opening_state_list,x      // 0 = empty opening
    bne refuse_opening
    lda #CHANCE_OPENING_PICTURE         // highest chance number that still lets it happen
    jsr game_flow.take_chance
    bne refuse_opening
    stx data__opening_num
    stx data__last_tried_opening_num
    rts
refuse_opening:
    stx data__last_tried_opening_num
    ldx #NO_OPENING
    rts
