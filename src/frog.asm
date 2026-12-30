#importonce
.filenamespace frog
//----------------------------------------------------------------------------------------------------------------------
// Frog movement and checks
// Places and moves the frog, and decides whether it is lost, rides on a floating object or has reached an opening, with
// the points that earns.
//----------------------------------------------------------------------------------------------------------------------

.segment Frog1

//----------------------------------------------------------------------------------------------------------------------
// The x positions of the frog that count as inside each of the five openings in the far bank.
// One row per opening, from left to right: the lowest x position that fits, then the first one too far right. The frog
// is in an opening when its sprite x position is at least the first and below the second, a span of 14 pixels. The
// openings are 64 pixels apart.
// get_opening_at_frog steps through the bytes, so its index is twice the opening number, plus 1 for the second byte.
// The fifth row equals the first: 64 pixels past the fourth opening is $12A, and only the low 8 bits are kept here.
//----------------------------------------------------------------------------------------------------------------------
data__opening_x_pos_list:
    .for (var i = 0; i < OPENING_COUNT; i++) {
        .byte <(OPENING_X_FIRST + i*OPENING_X_SPACING), <(OPENING_X_FIRST + i*OPENING_X_SPACING + OPENING_X_WIDTH)
    }

.segment Frog2

//----------------------------------------------------------------------------------------------------------------------
// Moves the frog up one pixel and, on the last step of the move, puts it in the next row up and awards points for new
// ground.
// Requires:
// - cnt__frog_move_steps: steps left in the move, less one
// - idx__frog_row: row the frog is leaving
// - data__frog_farthest_row: lowest row number reached so far
// Mutates:
// - SP0Y: one line less, but never above line 56, the far bank
// - cnt__frog_move_steps: one less; negative once the move is over
// - idx__frog_row: one less when the move ends
// - data__frog_farthest_row: the new row, when it is farther than any before
// - data__waiting_points_lo: 1, worth 10 points on the status line, when the frog reaches a new farthest row
// - flag__is_frog_moving: 0 when the move ends
// - data__chance_number: the turtle dive delay when the move ends
// Notes:
// - The interrupt handler calls this twice a frame, so the frog moves two pixels a frame.
// - Rows are numbered downwards: a frog put at the start is on row 10, and the number falls as it goes up.
// - Going back over rows already reached earns nothing.
//----------------------------------------------------------------------------------------------------------------------
move_frog_up:
    ldy SP0Y
    dey
    cpy #FROG_Y_FAR_BANK - 1
    bne store_frog_up_position
    ldy #FROG_Y_FAR_BANK                // highest position allowed: the frog stays on this line
store_frog_up_position:
    sty SP0Y
    dec cnt__frog_move_steps
    bmi finish_move_up
    rts
finish_move_up:
    // The move is over: the frog gets its shape and its new row, and a row nearer the far bank than any before is worth
    // points.
    ldx #SHAPE_FROG_UP                  // shape of the frog at rest after a move up
    jsr finish_frog_move
    dec idx__frog_row
    lda idx__frog_row
    cmp data__frog_farthest_row
    bpl !return+                        // no points for a row reached before
    sta data__frog_farthest_row
    lda #POINTS_NEW_ROW
    sta data__waiting_points_lo
!return:
    rts

//----------------------------------------------------------------------------------------------------------------------
// Moves the frog down one pixel and, on the last step of the move, puts it in the next row down.
// Requires:
// - cnt__frog_move_steps: steps left in the move, less one
// - idx__frog_row: row the frog is leaving
// Mutates:
// - SP0Y: one line more, but never below line 232, the start position
// - cnt__frog_move_steps: one less; negative once the move is over
// - idx__frog_row: one more when the move ends, never above 10
// - flag__is_frog_moving: 0 when the move ends
// - data__chance_number: the turtle dive delay when the move ends
// Notes:
// - The interrupt handler calls this twice a frame, so the frog moves two pixels a frame.
//----------------------------------------------------------------------------------------------------------------------
move_frog_down:
    ldy SP0Y
    iny
    cpy #FROG_Y_START_BANK + 1
    bne place_frog_lower
    ldy #FROG_Y_START_BANK              // lowest line the frog may stand on
place_frog_lower:
    sty SP0Y
    dec cnt__frog_move_steps
    bmi finish_move_down                // below zero: that was the last step
    rts
finish_move_down:
    ldx #SHAPE_FROG_DOWN                // shape of the frog at rest after a move down
    jsr finish_frog_move
    inc idx__frog_row
    lda #ROW_START_BANK
    cmp idx__frog_row
    bpl return_with_valid_row
    lda #ROW_START_BANK
    sta idx__frog_row
return_with_valid_row:
    rts

//----------------------------------------------------------------------------------------------------------------------
// Moves the frog one pixel to the left, stopping it at the left edge, and gives it its left shape when the move is
// over.
// Requires:
// - cnt__frog_move_steps: steps left in the move, less one
// Preserves:
// - Y
// Mutates:
// - SP0X, MSIGX: the frog's new x position, bit 8 in bit 0 of MSIGX, never below 17
// - cnt__frog_move_steps: one less; negative once the move is over
// - flag__is_frog_moving: 0 when the move ends
// - data__chance_number: the turtle dive delay when the move ends
// Notes:
// - The interrupt handler calls this twice a frame, so the frog moves two pixels a frame.
// - A river lane that carries the frog to the left calls it too, with the step count at 2 each time, so that call never
//   ends a move or changes the shape.
//----------------------------------------------------------------------------------------------------------------------
move_frog_left:
    sec
    lda SP0X
    sbc #$01
    sta temp__frog_new_x_pos
    bcs check_frog_left_edge
    lda MSIGX
    and #$FF - SPRITE_BIT_FROG
    sta MSIGX                           // x went from 256 to 255: bit 8 of the frog's position goes
    jmp place_frog_left_step
check_frog_left_edge:
    lda MSIGX
    and #SPRITE_BIT_FROG
    bne place_frog_left_step
    lda temp__frog_new_x_pos
    cmp #FROG_X_LEFT_STOP - 1
    bne keep_frog_left_x
    lda #FROG_X_LEFT_STOP               // left edge: the frog never gets below x = 17
keep_frog_left_x:
    sta temp__frog_new_x_pos
place_frog_left_step:
    lda temp__frog_new_x_pos
    sta SP0X
    dec cnt__frog_move_steps
    bmi finish_move_left
    rts
finish_move_left:
    ldx #SHAPE_FROG_LEFT                // shape of the frog at rest after a move to the left
    jsr finish_frog_move
    rts

//----------------------------------------------------------------------------------------------------------------------
// Moves the frog one pixel to the right, stopping it at x position 327, and gives it its right shape when the move is
// over.
// Requires:
// - cnt__frog_move_steps: steps left in the move, less one
// Preserves:
// - Y
// Mutates:
// - SP0X, MSIGX: the frog's new x position, bit 8 in bit 0 of MSIGX
// - cnt__frog_move_steps: one less; negative once the move is over
// - flag__is_frog_moving: 0 when the move ends
// - data__chance_number: the turtle dive delay when the move ends
// Notes:
// - The interrupt handler calls this twice a frame, so the frog moves two pixels a frame.
// - A river lane that carries the frog to the right calls it too, with the step count at 2 each time, so that call
//   never ends a move or changes the shape.
//----------------------------------------------------------------------------------------------------------------------
move_frog_right:
    clc
    lda SP0X
    adc #$01
    sta temp__frog_new_x_pos
    bcc check_frog_right_limit
    lda MSIGX
    ora #SPRITE_BIT_FROG
    sta MSIGX                           // x went from 255 to 256: bit 8 of the frog's position is set
    jmp write_frog_right_x_pos
check_frog_right_limit:
    lda MSIGX
    and #SPRITE_BIT_FROG
    beq write_frog_right_x_pos
    lda temp__frog_new_x_pos
    cmp #FROG_X_RIGHT_STOP + 1          // with bit 8 set this is x position 328, one past the limit
    bne keep_frog_right_x_pos
    lda #FROG_X_RIGHT_STOP
keep_frog_right_x_pos:
    sta temp__frog_new_x_pos
write_frog_right_x_pos:
    lda temp__frog_new_x_pos
    sta SP0X
    dec cnt__frog_move_steps
    bmi finish_move_right
    rts
finish_move_right:
    ldx #SHAPE_FROG_RIGHT               // shape of the frog at rest after a move to the right
    jsr finish_frog_move
    rts

.segment Frog3

//----------------------------------------------------------------------------------------------------------------------
// Puts the frog at its start position at the bottom of the screen and gives it a full count of time.
// Preserves:
// - X
// - Y
// Mutates:
// - A
// - cnt__time_left: 30, the full count
// - idx__frog_row: 10, the start row
// - data__frog_farthest_row: 10, the same row, so no progress yet
// - flag__is_frog_lost: 0
// - cnt__frog_bonus: 0
// - flag__was_sprite_1_enabled: 0, but only while sprite 1 is off
// - SP0X, SP0Y, MSIGX: sprite 0, the frog, at x 160, y 232
// - SP0COL and the pointer of sprite 0: light green, the first frog shape
// - SPENA: sprite 0 switched on, the other sprites as they were
// - SPSPCL: old sprite collisions cleared
//----------------------------------------------------------------------------------------------------------------------
place_frog_at_start:
    lda #TIME_AT_START
    sta cnt__time_left
    lda #ROW_START_BANK
    sta idx__frog_row
    sta data__frog_farthest_row
    // When sprite 1 is off, let the interrupt handler switch it on again for this frog.
    lda SPENA
    and #SPRITE_BIT_BONUS_FROG          // sprite 1
    bne show_frog_at_start
    lda #$00
    sta flag__was_sprite_1_enabled
show_frog_at_start:
    lda #$00
    sta flag__is_frog_lost
    sta cnt__frog_bonus
    lda #FROG_X_START
    sta SP0X
    lda #FROG_Y_START_BANK
    sta SP0Y
    lda #SHAPE_FROG_UP                  // first frog shape: at rest, facing up
    sta state__frog_sprite_shape
    lda #LIGHT_GREEN
    sta SP0COL
    lda SPENA
    ora #SPRITE_BIT_FROG
    sta SPENA                           // bits %.......1
    lda SPSPCL                          // reading clears the latch, so an old hit does not count against this frog
    lda MSIGX
    and #$FF - SPRITE_BIT_FROG
    sta MSIGX                           // bits %.......0
    rts

.segment Frog4

//----------------------------------------------------------------------------------------------------------------------
// Checks whether the frog is lost, has met another sprite or has reached an opening in the far bank, and acts on it.
// Requires:
// - cnt__time_left: units of time left, paid out as points when the frog reaches an opening
// - cnt__empty_opening: openings still to be filled in this round
// - data__opening_state_list: for each opening 0 when empty, 1 when it holds the bonus picture, 2 while a crocodile is
//   coming in, $FE when it is all the way in, $FF when a frog has filled it
// Mutates:
// - cnt__frog_bonus: 1 when the frog meets sprite 1, one more when it reaches the opening with the bonus picture
// - cnt__frog_lost_shape: $6B, the first shape for every loss found here
// - cnt__empty_opening: one less when the frog fills an opening
// - data__opening_state_list: $FF for the opening filled
// - data__bonus_opening_num: $FF when the frog reaches the bonus picture
// - data__score_list: the points for the opening added, and 1000 points more for the last one
// - data__home_delay_frames: 96 when the frog fills an opening
// - state__round: 0 when the last opening is filled, which lets the next round start once sound 7 is over
// - flag__is_round_complete: 1 when the last opening is filled
// - SPENA: sprite 1 switched off when the frog meets it
// - SP0COL: yellow when the frog meets sprite 1, light green again at the far bank
// Notes:
// - The frog's vertical position decides which test applies: the far bank at 71 or less, the river from 72 to 151, the
//   middle bank from 152 to 167, the road from 168 to 231, and the start bank from 232 on, where nothing is tested.
// - Nothing is tested while the count that follows a lost frog or a filled opening is running, and only the side limits
//   are tested while the frog is in the middle of a move.
// - A frog at the far bank fills the opening it is in line with when the state is 0, 1 or 2. It is lost when it is in
//   line with none, and when the state is $FE or $FF: the test is for a negative state, so it does not tell the
//   crocodile and a filled opening apart.
// - The interrupt handler gives an opening the states 2 and $FE and later clears $FE to 0, so an opening that loses the
//   frog can be free again afterwards.
// - After a loss to sprite 2 the test for sprite 3 still follows, so a frog that touches both at once is taken from the
//   count twice.
// - The test for sprite 4 never costs a frog: the shape it asks for is never set.
// - Whether the frog has fallen into the river is not tested here but in check_frog_in_river.
//----------------------------------------------------------------------------------------------------------------------
check_frog_lost_or_home:
    lda cnt__frog_out_of_play
    bne return_frog_not_checked
    lda #SHAPE_FROG_LOST
    sta cnt__frog_lost_shape            // the same lost sequence for every loss found here
    lda SP0Y
    cmp #FROG_Y_MIDDLE_BANK             // no side limits on the middle bank and the road
    bpl check_frog_on_road
    ldx SP0X
    lda MSIGX
    and #SPRITE_BIT_FROG
    beq check_left_limit
    cpx #FROG_X_RIGHT_LOST              // lost at x position 324 or more
    bcc check_frog_on_road
    jsr lose_frog
    rts
check_left_limit:
    cpx #FROG_X_LEFT_LOST               // lost left of x position 20
    bcs check_frog_on_road
    jsr lose_frog
return_frog_not_checked:
    rts
check_frog_on_road:
    // On the road the vehicles are characters, so a hit shows as sprite 0 over the foreground. The register is read
    // before the test for a move, so hits from the middle of a move are cleared and not counted.
    lda SPBGCL
    ldx flag__is_frog_moving            // not 0 while the frog is in the middle of a move
    bne return_frog_checked
    ldx SP0Y
    cpx #FROG_Y_START_BANK              // start bank: nothing to test
    bcs return_frog_checked
    cpx #FROG_Y_ROAD
    bmi check_frog_above_road
    and #SPRITE_BIT_FROG
    beq return_frog_checked
    jsr lose_frog
    rts
check_frog_above_road:
    cpx #FROG_Y_MIDDLE_BANK
    bpl check_frog_met_sprite
    cpx #FROG_Y_RIVER                   // beyond the river: the far bank
    bmi check_frog_at_opening
check_frog_met_sprite:
    // River and middle bank: which other sprite did the frog meet? Reading the register clears it, so its value is kept
    // for the tests that follow. Sprite 1 is a yellow frog that is worth a bonus. Sprite 2, the crocodile's head with
    // its mouth open, and sprite 3, the snake, cost the frog.
    lda SPSPCL
    sta data__sprite_collision_bits
    and #SPRITE_BIT_FROG
    beq return_frog_checked
    lda data__sprite_collision_bits
    and #SPRITE_BIT_BONUS_FROG
    beq check_frog_met_sprite_2
    lda #$01
    sta cnt__frog_bonus
    lda SPENA
    and #$FF - SPRITE_BIT_BONUS_FROG
    sta SPENA                           // sprite 1 is picked up
    lda #YELLOW
    sta SP0COL
    lda #SOUND_SPRITE_1_BONUS
    jsr sound.start_sound
check_frog_met_sprite_2:
    lda data__sprite_collision_bits
    and #SPRITE_BIT_CROCODILE_HEAD
    beq check_frog_met_sprite_3
    lda data__sprite_2_shape
    cmp #SHAPE_CROCODILE_MOUTH_CLOSED   // shape 104, the mouth closed, does no harm
    beq check_frog_met_sprite_3
    jsr lose_frog
check_frog_met_sprite_3:
    lda data__sprite_collision_bits
    and #SPRITE_BIT_SNAKE
    beq check_frog_met_sprite_4
    jsr lose_frog
    rts
check_frog_met_sprite_4:
    lda data__sprite_collision_bits
    and #SPRITE_BIT_UNUSED
    beq return_frog_checked
    lda data__sprite_4_shape
    cmp #$76                            // never true: the shape of sprite 4 stays at 85
    bne return_frog_checked
    jsr lose_frog
return_frog_checked:
    rts
check_frog_at_opening:
    // The far bank: the frog is home if it is in line with an opening whose state is 0, 1 or 2. It is lost if it is in
    // line with none, or if the opening is filled already or a crocodile is all the way in.
    lda #LIGHT_GREEN
    sta SP0COL
    jsr get_opening_at_frog
    bmi lose_frog_at_far_bank
    tax
    lda data__opening_state_list,x
    bmi lose_frog_at_far_bank           // negative: filled ($FF) or the crocodile is in ($FE)
    bne check_opening_bonus
fill_opening:
    stx data__opening_num
    lda #CHAR_OPENING_FILLED            // first character of the picture for a filled opening
    sta param__opening_char
    lda #PICTURE_COLOR_HIRES
    sta data__opening_picture_color
    jsr display.draw_opening_picture
    lda #OPENING_FILLED
    sta data__opening_state_list,x
    lda #SOUND_OPENING_FILLED
    jsr sound.start_sound
    ldx cnt__time_left
    jsr calc_opening_points
    sta data__waiting_points_lo
    lda #HOME_DELAY_START
    sta data__home_delay_frames
    sta data__prev_home_delay_frames
    jsr display.add_points_to_score
    dec cnt__empty_opening
    bne return_opening_filled
    // The last opening is filled: flag the end of the round, so that the next one starts once sound 7 is over, and pay
    // the extra points for it.
    lda #ROUND_DUE
    sta state__round
    lda #SOUND_ROUND_COMPLETE
    jsr sound.start_sound
    lda #$01
    sta flag__is_round_complete
    sta data__waiting_points_hi         // 100 units, which the status line shows as 1000 points
    jsr display.add_points_to_score
return_opening_filled:
    rts
lose_frog_at_far_bank:
    jsr lose_frog
    rts
check_opening_bonus:
    cmp #OPENING_BONUS                  // 1 is the bonus picture; 2, a crocodile coming in, is filled
    bne fill_opening
    lda #NO_OPENING
    sta data__bonus_opening_num
    inc cnt__frog_bonus
    jmp fill_opening

//----------------------------------------------------------------------------------------------------------------------
// Checks whether a frog in one of the five river lanes is on a floating object, and loses the frog when it is not.
// Requires:
// - idx__frog_row: the frog's row; 0 to 4 are the river lanes, any other value ends the check at once
// - data__round_layout_num: the round's layout set, 0 to 4
// - SP0X, MSIGX: the frog's x position
// Mutates:
// - cnt__frog_lost_shape: $6D when the frog is lost
// - cnt__frogs_left: one less when the frog is lost
// - A, X, Y
// Notes:
// - Nothing is checked while the frog is in the middle of a move or out of play.
// - Positions are in steps of two pixels, four to a character column, so that a whole lane of 50 columns (200 steps)
//   fits in one byte.
// - An object that runs over the end of the lane has its right edge at a smaller position than its left edge; it is
//   tested as two pieces.
// - A crocodile is measured as a log of its lane, eleven and a half columns. That covers its body and the head, which
//   is sprite 2, so a frog on the head is not in the water; check_frog_lost_or_home loses it there when the mouth is
//   open.
// - A group of turtles that dives does not hold the frog at stage 9 of the dive, the only one drawn with the deepest
//   shape.
//----------------------------------------------------------------------------------------------------------------------
check_frog_in_river:
    lda flag__is_frog_moving
    bne skip_frog_not_in_river
    lda cnt__frog_out_of_play
    bne skip_frog_not_in_river
    lda idx__frog_row
    bmi skip_frog_not_in_river
    cmp #ROW_MIDDLE_BANK
    bmi check_river_lane
skip_frog_not_in_river:
    rts
check_river_lane:
    ldx idx__frog_row
    stx param__layout_lane
    jsr lanes.get_lane_layout
    // Widths for both kinds of object, in steps of two pixels: a group of turtles is 16 for each turtle less 4, a log
    // or crocodile is 4 for each unit of its size plus 18.
    lda data__lane_object_size
    asl
    asl
    asl
    asl
    sec
    sbc #TURTLE_GROUP_GAP
    sta data__turtle_group_width
    lda data__lane_object_size
    asl
    asl
    adc #LOG_ENDS_WIDTH
    sta data__log_width
check_next_river_object:
    // Try each object of the lane until one holds the frog; a zero position ends the list, and then the frog is in the
    // water. A log or crocodile is measured from its left edge, a group of turtles from its right edge.
    iny
    lda (ptr__lane_layout_lo),y
    beq lose_frog_in_water
    asl                                 // four steps to a column; bit 7, a mark on some objects, drops out
    asl
    ldx data__lane_object_kind
    cpx #OBJECT_LOG
    beq get_log_ends
    ldx idx__frog_row
    sec
    sbc data__lane_shift_list,x         // how far the lane has moved within a column, 0 to 3
    clc
    adc #COLUMN_STEPS
    sta data__lane_object_right_offset
    sec
    sbc data__turtle_group_width
    sta data__lane_object_left_offset
    jmp move_object_ends_with_lane
get_log_ends:
    ldx idx__frog_row
    clc
    adc data__lane_shift_list,x         // how far the lane has moved within a column, 0 to 3
    sta data__lane_object_left_offset
    adc data__log_width
    sta data__lane_object_right_offset
move_object_ends_with_lane:
    // Add the lane's position in columns, 0 to 49, to both edges and wrap them around at the end of the lane.
    lda data__lane_col_list,x
    asl
    asl
    sta temp__lane_x_pos
    clc
    adc data__lane_object_left_offset
    bcs wrap_object_left_end
    cmp #LANE_COLUMNS * COLUMN_STEPS    // 200 steps: 50 columns, where the lane wraps around
    bcc keep_object_left_end
wrap_object_left_end:
    sec
    sbc #LANE_COLUMNS * COLUMN_STEPS
keep_object_left_end:
    sta data__lane_object_left_x_pos
    lda temp__lane_x_pos
    clc
    adc data__lane_object_right_offset
    bcs wrap_object_right_end
    cmp #LANE_COLUMNS * COLUMN_STEPS
    bcc compare_frog_with_object
wrap_object_right_end:
    sec
    sbc #LANE_COLUMNS * COLUMN_STEPS
compare_frog_with_object:
    sta data__lane_object_right_x_pos
    lda MSIGX
    lsr
    lda SP0X
    ror
    sec                                 // half of x, less 6: the frog's middle, from the screen's left edge
    sbc #FROG_MIDDLE_OFFSET
    ldx data__lane_object_right_x_pos
    cpx data__lane_object_left_x_pos
    bcc check_wrapped_object
    cmp data__lane_object_left_x_pos
    bcc check_next_river_object
    cmp data__lane_object_right_x_pos
    bcs check_next_river_object
    jmp check_diving_turtles
lose_frog_in_water:
    lda #SHAPE_FROG_LOST_IN_RIVER       // first shape of the lost sequence; also selects the sound
    sta cnt__frog_lost_shape
    jsr lose_frog
!return:
    rts
check_wrapped_object:
    cmp data__lane_object_left_x_pos
    bcs check_diving_turtles
    cmp data__lane_object_right_x_pos
    bcc check_diving_turtles
    jmp check_next_river_object
check_diving_turtles:
    lda data__lane_object_kind
    cmp #OBJECT_TURTLES
    bne !return-
    lda (ptr__lane_layout_lo),y         // bit 7 of the position marks a group that dives
    bpl return_frog_on_turtles
    ldx idx__frog_row
    lda data__turtle_dive_stage_list,x  // dive stage of the frog's lane
    cmp #DIVE_STAGE_UNDER_WATER         // the one stage drawn with the deepest shape: under water
    beq lose_frog_in_water
return_frog_on_turtles:
    rts

//----------------------------------------------------------------------------------------------------------------------
// Works out the points for a frog that reaches an opening, and switches the frog off or gives it a bonus shape.
// Requires:
// - X: units of time left, paid at 2 each (0 pays none)
// - cnt__frog_bonus: bonuses the frog has, 0 to 2
// Preserves:
// - Y
// Mutates:
// - A: the total in decimal (BCD), for the caller to add to the score
// - X: 5
// - data__time_bonus: the points for the time alone, in decimal, without the fixed 5 or the bonus
// - cnt__frog_out_of_play: 5
// - SPENA: sprite 0 switched off when there is no bonus
// - state__frog_sprite_shape: the shape for one bonus or for two, when there is one
// Notes:
// - The total is 2 for each unit of time, a fixed 5, and 15 for one bonus or 29 for two. The status line adds a 0, so
//   each of these counts ten.
// - Each bonus comes out one higher than the number in the code, because the compare before it leaves the carry set.
// - With one bonus the fixed 5 and the 15 make 200 points, the number the frog's shape shows. With two, 5 and 29 make
//   only 340 points, while the shape shows 400.
//----------------------------------------------------------------------------------------------------------------------
calc_opening_points:
    sed
    clc
    lda #$00
add_points_per_count:
    dex
    bmi add_fixed_points
    adc #POINTS_TIME_UNIT
    jmp add_points_per_count
add_fixed_points:
    sta data__time_bonus
    adc #POINTS_OPENING                 // fixed points, paid whatever the time left
    ldx cnt__frog_bonus
    bne check_single_bonus
    tax
    lda SPENA
    and #$FF - SPRITE_BIT_FROG          // sprite 0, the frog
    sta SPENA                           // bits %.......0
    txa
    jmp finish_opening_points
check_single_bonus:
    cpx #$01
    bne add_double_bonus
    ldx #SHAPE_BONUS_SINGLE             // the shape that shows 200
    stx state__frog_sprite_shape
    adc #POINTS_SINGLE_BONUS            // adds 15 in decimal: the compare left the carry set
    jmp finish_opening_points
add_double_bonus:
    ldx #SHAPE_BONUS_DOUBLE             // the shape that shows 400
    stx state__frog_sprite_shape
    adc #POINTS_DOUBLE_BONUS            // adds 29 in decimal: the carry is set here too
finish_opening_points:
    ldx #OUT_OF_PLAY_HOME
    stx cnt__frog_out_of_play
    cld
    rts

//----------------------------------------------------------------------------------------------------------------------
// Finds which of the five openings in the far bank the frog is lined up with, from its horizontal position.
// Preserves:
// - Y
// Mutates:
// - A: number of the opening, 0 (leftmost) to 4, or $FF when the frog is not in line with any
// - X: place in the table of limits where the search ended
// Notes:
// - Each opening has two limits in the table: the first position that counts as inside it and the first position past
//   it. That leaves 14 pixels to land in, and the openings are 64 pixels apart.
// - The limits are single bytes, so the search starts at the fifth opening when the frog is past position 255, and the
//   first four are tried only when it is not.
// - Only the horizontal position is looked at; the caller decides when the frog is at the far bank.
//----------------------------------------------------------------------------------------------------------------------
get_opening_at_frog:
    lda MSIGX
    and #SPRITE_BIT_FROG                // ninth bit of the frog's horizontal position
    bne start_at_fifth_opening
    ldx #$00
    jmp check_next_opening
start_at_fifth_opening:
    ldx #(OPENING_COUNT - 1) * 2
check_next_opening:
    // Go through the openings from left to right. The limits rise, so the first one above the frog's position settles
    // it: a left limit means the frog is between openings, a right limit means it is inside one.
    lda SP0X
    cmp data__opening_x_pos_list,x
    bcc return_no_opening               // left of this opening, so in the bank before it
    inx
    cmp data__opening_x_pos_list,x
    bcc return_opening_number
    inx
    cpx #(OPENING_COUNT - 1) * 2        // four openings tried: the fifth is past position 255
    beq return_no_opening
    cpx #OPENING_COUNT * 2
    beq return_no_opening
    jmp check_next_opening
return_no_opening:
    lda #NO_OPENING
    rts
return_opening_number:
    txa
    lsr                                 // two limits per opening: halving gives its number
    rts

//----------------------------------------------------------------------------------------------------------------------
// Takes one frog from the count of frogs, starts the sound for the way it was lost and begins the frog's lost sequence.
// Requires:
// - cnt__frog_lost_shape: first sprite shape of the lost sequence, set by the caller: $6D for a frog in the water, $6B
//   for any other loss; it also selects the sound
// Mutates:
// - A: 1
// - cnt__frog_out_of_play: 90, counted down by the interrupt handler
// - flag__is_frog_lost: 1
// - cnt__frogs_left: one less
// - SP0COL: light green
// Notes:
// - Nothing here checks whether that was the last frog; the interrupt handler reads the count when the lost sequence is
//   over.
//----------------------------------------------------------------------------------------------------------------------
lose_frog:
    lda #OUT_OF_PLAY_LOST
    sta cnt__frog_out_of_play
    lda cnt__frog_lost_shape
    cmp #SHAPE_FROG_LOST                // $6D: in the water; $6B: every other loss
    bne choose_other_lost_sound
    lda #SOUND_FROG_LOST
    bne start_frog_lost_sound           // always taken
choose_other_lost_sound:
    lda #SOUND_FROG_LOST_IN_RIVER
start_frog_lost_sound:
    jsr sound.start_sound
    lda #LIGHT_GREEN
    sta SP0COL
    dec cnt__frogs_left                 // one frog fewer on the status line
    lda #$01
    sta flag__is_frog_lost
    rts

//----------------------------------------------------------------------------------------------------------------------
// Finishes a move of the frog: gives it its shape at rest, marks it as no longer moving, discards older
// sprite-to-foreground hits and takes a new chance number.
// Requires:
// - X: sprite pointer value of the new shape
// - cnt__turtle_dive_delay: the countdown whose present value becomes the chance number
// Preserves:
// - X
// - Y
// Mutates:
// - state__frog_sprite_shape: the new shape
// - flag__is_frog_moving: 0
// - data__chance_number: the countdown's value at this move
// Notes:
// - The four frog movement routines each pass their own shape, one per direction.
//----------------------------------------------------------------------------------------------------------------------
finish_frog_move:
    stx state__frog_sprite_shape
    lda SPBGCL                          // read only to clear the latch; the value is not used
    lda #$00
    sta flag__is_frog_moving
    lda cnt__turtle_dive_delay
    sta data__chance_number
    rts
