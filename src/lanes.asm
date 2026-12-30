#importonce
.filenamespace lanes
//----------------------------------------------------------------------------------------------------------------------
// Lanes and the sprites they carry
// Moves the nine lanes of the river and the road and draws the logs, crocodiles, turtles and vehicles in them. A river
// lane also carries the frog and the sprites that ride on it; one of these, sprite 3, is a snake that walks by itself
// as well.
//----------------------------------------------------------------------------------------------------------------------

.segment Lanes1

//----------------------------------------------------------------------------------------------------------------------
// Screen addresses of the nine lanes, one word each, low byte first: the first column of the upper of the two character
// rows a lane takes up.
// The index is the lane number times two. The lanes lie on screen rows 3, 5, 7, 9 and 11 for the river and 15, 17, 19
// and 21 for the road; rows 13 and 14 between them are the bank and have no entry.
// Read by clear_lane_column, which copies the entry to the pointer to the lane's upper row.
//----------------------------------------------------------------------------------------------------------------------
data__lane_screen_addr_list:
    .word data__game_screen+3*40
    .word data__game_screen+5*40
    .word data__game_screen+7*40
    .word data__game_screen+9*40
    .word data__game_screen+11*40
    .word data__game_screen+15*40
    .word data__game_screen+17*40
    .word data__game_screen+19*40
    .word data__game_screen+21*40

.segment Lanes2

//----------------------------------------------------------------------------------------------------------------------
// Addresses of the five sets of lane layouts, low byte first. Each set is 72 bytes: nine lanes of eight bytes.
// get_lane_layout copies the entry for the current round into its zero page pointer and finds the wanted lane from
// there. The index is the round's layout number times two.
//----------------------------------------------------------------------------------------------------------------------
data__lane_layout_addr_list:
    .for (var i = 0; i < LAYOUT_SET_COUNT; i++) {
        .word common.data__lane_layout_list + i*LANE_COUNT*LANE_LAYOUT_SIZE
    }

.segment Lanes3

//----------------------------------------------------------------------------------------------------------------------
// First character code of a swimming turtle, one byte for each of the four shifts of a lane within a character column;
// idx__lane_object_shift is the index.
// A turtle takes eight codes from there: four columns of an upper and a lower character.
// Shifts 0 and 1 show one picture of the turtle, shifts 2 and 3 another, so a turtle changes its look as it swims
// along. That is why the three shifted codes do not run in order as they do in the tables for the dive.
// Read by draw_turtle_group for a group that is not in a dive.
//----------------------------------------------------------------------------------------------------------------------
data__swimming_turtle_first_char_list:
    .byte CHAR_TURTLE
    .byte CHAR_TURTLE_SHIFTED + 2*LANE_ROWS*TURTLE_COLUMNS
    .byte CHAR_TURTLE_SHIFTED
    .byte CHAR_TURTLE_SHIFTED + LANE_ROWS*TURTLE_COLUMNS

//----------------------------------------------------------------------------------------------------------------------
// First character code of a log, one byte for each of the four shifts of a lane within a character column;
// idx__lane_object_shift is the index. Each shift moves the picture two pixels further, so that a log glides instead of
// jumping from column to column.
// A log takes 12 codes: two columns for the left end, one for the middle and three for the right end, each an upper and
// a lower character. The 14 codes of the crocodile follow, so the shifted copies lie 26 codes apart, the last shift
// first.
// Read by draw_log.
//----------------------------------------------------------------------------------------------------------------------
data__log_first_char_list:
    .byte CHAR_LOG
    .byte shifted_floating_char(CHAR_LOG, 1)
    .byte shifted_floating_char(CHAR_LOG, 2)
    .byte shifted_floating_char(CHAR_LOG, 3)

//----------------------------------------------------------------------------------------------------------------------
// First character code of a turtle that is half under water, one byte for each of the four shifts of a lane within a
// character column; idx__lane_object_shift is the index.
// The eight codes of the turtle are followed by the eight of the fully dived turtle, so each entry is 8 less than its
// partner in data__dived_turtle_first_char_list. The shifted copies lie 16 codes apart, the last shift first.
// Read by draw_turtle_group for dive stages 7, 8, 10 and 11.
//----------------------------------------------------------------------------------------------------------------------
data__half_dived_turtle_first_char_list:
    .byte CHAR_TURTLE_HALF_DIVED
    .byte shifted_diving_char(CHAR_TURTLE_HALF_DIVED, 1)
    .byte shifted_diving_char(CHAR_TURTLE_HALF_DIVED, 2)
    .byte shifted_diving_char(CHAR_TURTLE_HALF_DIVED, 3)

//----------------------------------------------------------------------------------------------------------------------
// First character code of a fully dived turtle, one byte for each of the four shifts of a lane within a character
// column; idx__lane_object_shift is the index.
// Read by draw_turtle_group for dive stage 9, the deepest one.
//----------------------------------------------------------------------------------------------------------------------
data__dived_turtle_first_char_list:
    .byte CHAR_TURTLE_DIVED
    .byte shifted_diving_char(CHAR_TURTLE_DIVED, 1)
    .byte shifted_diving_char(CHAR_TURTLE_DIVED, 2)
    .byte shifted_diving_char(CHAR_TURTLE_DIVED, 3)

//----------------------------------------------------------------------------------------------------------------------
// First character code of the crocodile, one byte for each of the four shifts of a lane within a character column;
// idx__lane_object_shift is the index.
// The crocodile takes 14 codes: three columns for the left end, one for the middle and three for the right end, each an
// upper and a lower character. They follow the 12 codes of the log at the same shift.
// Read by draw_crocodile.
//----------------------------------------------------------------------------------------------------------------------
data__crocodile_first_char_list:
    .byte CHAR_CROCODILE
    .byte shifted_floating_char(CHAR_CROCODILE, 1)
    .byte shifted_floating_char(CHAR_CROCODILE, 2)
    .byte shifted_floating_char(CHAR_CROCODILE, 3)

//----------------------------------------------------------------------------------------------------------------------
// First character codes of the road vehicles, four rows of four bytes. The row is the kind of vehicle, one for each
// road lane from the top; the byte in the row is the shift of the lane within a character column,
// idx__lane_object_shift.
// The first byte of a row is the picture as it was drawn, the others are the copies shifted by two, four and six
// pixels. The copies lie end to end with the last shift first: three of 28 characters for kinds 0 and 2, which run
// right, then three of 20 for kinds 1 and 3, which run left.
// Read by draw_road_vehicle.
//----------------------------------------------------------------------------------------------------------------------
data__road_vehicle_first_char_list:
    .byte CHAR_LORRY
    .byte shifted_right_char(CHAR_LORRY, 1)
    .byte shifted_right_char(CHAR_LORRY, 2)
    .byte shifted_right_char(CHAR_LORRY, 3)
    .byte CHAR_RACING_CAR
    .byte shifted_left_char(CHAR_RACING_CAR, 1)
    .byte shifted_left_char(CHAR_RACING_CAR, 2)
    .byte shifted_left_char(CHAR_RACING_CAR, 3)
    .byte CHAR_BULLDOZER
    .byte shifted_right_char(CHAR_BULLDOZER, 1)
    .byte shifted_right_char(CHAR_BULLDOZER, 2)
    .byte shifted_right_char(CHAR_BULLDOZER, 3)
    .byte CHAR_CAR
    .byte shifted_left_char(CHAR_CAR, 1)
    .byte shifted_left_char(CHAR_CAR, 2)
    .byte shifted_left_char(CHAR_CAR, 3)

//----------------------------------------------------------------------------------------------------------------------
// Speeds of the lanes, six rows of nine bytes with one byte for each lane. Rows 0 to 2 are the three speed levels of
// the setting Fast, rows 3 to 5 those of the setting Slow.
// The low four bits are the delay: 1 moves the lane on every turn it gets, 2 on every second one. The high four bits
// are the step it then makes, in quarters of a column: 1, 2 or 4.
// Read by get_lane_speed, which puts the two halves in cnt__lane_move_delay_list and data__lane_step_size_list.
//----------------------------------------------------------------------------------------------------------------------
data__lane_speed_list:
    .byte lane_speed(1, 1), lane_speed(2, 1), lane_speed(2, 1), lane_speed(1, 2), lane_speed(1, 1)
    .byte lane_speed(2, 1), lane_speed(2, 1), lane_speed(1, 1), lane_speed(1, 1)
    .byte lane_speed(2, 1), lane_speed(1, 1), lane_speed(1, 2), lane_speed(2, 1), lane_speed(1, 1)
    .byte lane_speed(2, 1), lane_speed(4, 1), lane_speed(1, 1), lane_speed(2, 1)
    .byte lane_speed(2, 1), lane_speed(1, 1), lane_speed(1, 1), lane_speed(1, 2), lane_speed(1, 1)
    .byte lane_speed(4, 1), lane_speed(4, 1), lane_speed(1, 1), lane_speed(1, 1)
    .byte lane_speed(1, 2), lane_speed(1, 1), lane_speed(1, 1), lane_speed(1, 2), lane_speed(1, 2)
    .byte lane_speed(2, 1), lane_speed(1, 1), lane_speed(1, 1), lane_speed(1, 1)
    .byte lane_speed(1, 1), lane_speed(1, 2), lane_speed(1, 2), lane_speed(1, 1), lane_speed(1, 1)
    .byte lane_speed(1, 1), lane_speed(2, 1), lane_speed(1, 1), lane_speed(1, 1)
    .byte lane_speed(1, 1), lane_speed(1, 2), lane_speed(1, 1), lane_speed(1, 2), lane_speed(1, 2)
    .byte lane_speed(2, 1), lane_speed(2, 1), lane_speed(1, 1), lane_speed(1, 2)

//----------------------------------------------------------------------------------------------------------------------
// Direction of each lane: 1 moves right, 0 moves left. One byte per lane, indexed by lane number: 0 to 4 are the river
// lanes, 5 to 8 the road lanes.
// Read when a lane is moved, cleared and drawn, and when a sprite is moved sideways along with its lane.
//----------------------------------------------------------------------------------------------------------------------
flag__is_lane_moving_right_list:
    .byte LANE_RUNS_RIGHT, LANE_RUNS_LEFT, LANE_RUNS_RIGHT, LANE_RUNS_RIGHT, LANE_RUNS_LEFT
    .byte LANE_RUNS_RIGHT, LANE_RUNS_LEFT, LANE_RUNS_RIGHT, LANE_RUNS_LEFT

.segment Lanes4

//----------------------------------------------------------------------------------------------------------------------
// Draws every object of one lane: the logs, crocodiles or turtles of a river lane, or the vehicles of a road lane.
// Requires:
// - idx__curr_lane: the lane, 0 to 8 from the top of the screen
// - data__round_layout_num: the round's layout set, 0 to 4
// - idx__lane_object_shift: the lane's shift within a column, 0 to 3, which picks the version of each shape to draw
// Mutates:
// - A, X, Y: hold nothing for the caller
// Notes:
// - All objects of a lane have the same kind and size; only their positions differ.
// - A position is where the object's back end is: its left end in a lane that runs right, its right end in a lane that
//   runs left. Each object is drawn from there in the direction the lane runs.
// - The list of positions ends at the first zero, so no object can have position 0.
// - Bit 7 of a position is a mark, not part of the place: in a log lane it makes the object a crocodile, in a turtle
//   lane it makes the group dive.
//----------------------------------------------------------------------------------------------------------------------
draw_lane_objects:
    lda idx__curr_lane
    sta param__layout_lane
    jsr get_lane_layout
next_lane_object:
    // One pass for each position in the lane's layout. The size byte comes just before the first position, so stepping
    // the offset first lands on it.
    iny
    lda (ptr__lane_layout_lo),y
    bne draw_object_by_kind             // a zero position ends the lane's list
    rts
draw_object_by_kind:
    sta param__lane_object_col
    lda data__lane_object_kind
    stx temp__saved_x_register
    sty temp__lane_layout_pos
    cmp #OBJECT_LOG
    bne check_turtle_kind
    lda param__lane_object_col
    and #POSITION_SPECIAL_MARK          // bit 7 marks a crocodile in place of a log
    beq draw_log_object
    lda param__lane_object_col
    and #POSITION_COLUMN_MASK
    sta param__lane_object_col
    jsr draw_crocodile
    jmp restore_layout_offset
draw_log_object:
    jsr draw_log
    jmp restore_layout_offset
check_turtle_kind:
    cmp #OBJECT_TURTLES
    bne draw_vehicle_object
    jsr draw_turtle_group
    jmp restore_layout_offset
draw_vehicle_object:
    sec
    lda idx__curr_lane
    sbc #LANE_FIRST_ROAD                // the first road lane is lane 5
    sta param__road_vehicle_kind
    jsr draw_road_vehicle
restore_layout_offset:
    ldy temp__lane_layout_pos
    ldx temp__saved_x_register
    jmp next_lane_object

//----------------------------------------------------------------------------------------------------------------------
// Clears the column behind a lane object, which the object has moved out of, on both screen rows of the lane, and gives
// back the column where the object starts.
// Requires:
// - idx__curr_lane: the lane, 0 to 8 from the top of the screen (0 to 4 river, 5 to 8 road)
// - param__lane_object_col: the object's offset in the lane in bits 0-6; bit 7 is ignored
// Mutates:
// - Y: the object's column, the lane's position plus the offset, not wrapped to the lane's length
// - ptr__lane_upper_row_lo: start of the lane's upper screen row
// - ptr__lane_lower_row_lo: start of the lane's lower screen row, 40 characters further on
// Notes:
// - A lane is 50 columns long and wraps round; only columns 0 to 39 are on the screen, so nothing is written for the
//   other ten.
// - Behind is the column to the left in a lane that moves right, and the column to the right in a lane that moves left.
//   flag__is_lane_moving_right_list says which.
// - The column to the left never falls below 0, because no object has an offset of 0; that is why only the other end of
//   the lane is tested.
//----------------------------------------------------------------------------------------------------------------------
clear_lane_column:
    lda idx__curr_lane
    asl
    tax
    lda data__lane_screen_addr_list,x
    clc
    sta ptr__lane_upper_row_lo
    adc #SCREEN_COLUMNS
    sta ptr__lane_lower_row_lo
    inx
    lda data__lane_screen_addr_list,x
    sta ptr__lane_upper_row_hi
    adc #$00
    sta ptr__lane_lower_row_hi
    // The object's column is the lane's position plus the object's offset. The column to clear is the one before it
    // when the lane moves right and the one after it when the lane moves left.
    lda param__lane_object_col
    and #POSITION_COLUMN_MASK
    clc
    ldx idx__curr_lane
    adc data__lane_col_list,x
    sta temp__lane_object_start_col
    ldy flag__is_lane_moving_right_list,x
    beq take_column_to_right
    sec
    sbc #$01
    jmp wrap_lane_column
take_column_to_right:
    adc #$01
wrap_lane_column:
    cmp #LANE_COLUMNS                   // a lane is 50 columns long, 10 of them off the screen
    bcc check_column_on_screen
    sbc #LANE_COLUMNS
check_column_on_screen:
    tay
    cpy #SCREEN_COLUMNS
    bpl return_object_column
    lda #CHAR_WATER                     // water, the character the whole river is cleared with
    cpx #LANE_FIRST_ROAD
    bmi write_cleared_column
    lda #CHAR_ROAD                      // lanes 5 to 8 are road and have their own character
write_cleared_column:
    sta (ptr__lane_upper_row_lo),y
    sta (ptr__lane_lower_row_lo),y
return_object_column:
    ldy temp__lane_object_start_col
    rts

//----------------------------------------------------------------------------------------------------------------------
// Draws one floating log in its river lane: a left end, a middle of variable length and a right end.
// Requires:
// - idx__curr_lane: the river lane, 0 to 4 from the top of the screen
// - param__lane_object_col: the log's offset in the lane in bits 0-6
// - data__lane_object_size: number of middle columns, at least 1
// - idx__lane_object_shift: the lane's shift within a column, 0 to 3, the index into data__log_first_char_list
// Mutates:
// - A, X, Y: hold nothing for the caller
// - flag__is_lane_moving_right: 1, so that draw_lane_columns works from left to right
// Notes:
// - The left end is 2 columns wide and the right end 3, so a log is 5 columns longer than its middle.
// - The middle repeats one pair of characters, so logs of every length share one set of characters.
// - A middle count of 0 would draw 256 columns, because the count is compared only after a column is drawn.
//----------------------------------------------------------------------------------------------------------------------
draw_log:
    jsr clear_lane_column
    lda #LANE_RUNS_RIGHT
    sta flag__is_lane_moving_right
    ldx idx__lane_object_shift
    lda data__log_first_char_list,x
    sta param__lane_object_char
    lda #LOG_LEFT_COLUMNS
    sta cnt__lane_columns_left
    jsr draw_lane_columns
    // The middle of the log: the same upper and lower character in every column, wrapped round the lane.
    lda #$00
    sta cnt__lane_object_part
draw_log_middle_column:
    tya
    cmp #LANE_COLUMNS
    bcc check_log_column_visible
    sbc #LANE_COLUMNS                   // one lap of the 50-column lane; the compare left C set
    tay
check_log_column_visible:
    cpy #SCREEN_COLUMNS
    bpl next_log_middle_column          // columns 40 to 49 are off the screen
    lda param__lane_object_char
    sta (ptr__lane_upper_row_lo),y
    clc
    adc #$01
    sta (ptr__lane_lower_row_lo),y
next_log_middle_column:
    inc cnt__lane_object_part
    iny
    lda cnt__lane_object_part
    cmp data__lane_object_size
    bne draw_log_middle_column
    // The right end: its characters follow the middle's pair.
    inc param__lane_object_char
    inc param__lane_object_char
    lda #LOG_RIGHT_COLUMNS
    sta cnt__lane_columns_left
    jsr draw_lane_columns
    rts

//----------------------------------------------------------------------------------------------------------------------
// Draws one crocodile, ten columns long, in its river lane: a left end, a middle and a right end.
// Requires:
// - idx__curr_lane: the river lane, 0 to 4 from the top of the screen
// - param__lane_object_col: the crocodile's offset in the lane, with bit 7 clear
// - idx__lane_object_shift: the lane's shift within a column, 0 to 3, the index into data__crocodile_first_char_list
// Mutates:
// - A, X, Y: hold nothing for the caller
// - flag__is_lane_moving_right: 1, so that draw_lane_columns works from left to right
// Notes:
// - The two ends are three columns each with characters of their own. The middle is one column drawn four times, so the
//   whole shape takes 14 character codes.
// - The head with the moving mouth is not drawn here: it is sprite 2, which the reset puts at the right end of this
//   shape and move_next_lane moves along with the lane. The layouts have one crocodile at most, always at offset 2 of
//   lane 0.
// - The lane wraps round after 50 columns and only 40 are on the screen, so the crocodile can slide on and off at the
//   edges.
// - Logs are drawn the same way by draw_log; draw_lane_objects picks one or the other for each object.
//----------------------------------------------------------------------------------------------------------------------
draw_crocodile:
    jsr clear_lane_column
    lda #LANE_RUNS_RIGHT
    sta flag__is_lane_moving_right      // nonzero: columns run from left to right
    ldx idx__lane_object_shift
    lda data__crocodile_first_char_list,x
    sta param__lane_object_char
    lda #CROCODILE_END_COLUMNS
    sta cnt__lane_columns_left
    jsr draw_lane_columns
    // The middle: the same two characters, one above the other, in four columns side by side. The character code is
    // stepped past them only once, after the last column.
    lda #$00
    sta cnt__lane_object_part
draw_crocodile_middle_column:
    tya
    cmp #LANE_COLUMNS
    bcc check_crocodile_column_on_screen
    sbc #LANE_COLUMNS
    tay
check_crocodile_column_on_screen:
    cpy #SCREEN_COLUMNS                 // columns 40 to 49 of the lane are off the screen
    bpl next_crocodile_middle_column
    lda param__lane_object_char
    sta (ptr__lane_upper_row_lo),y
    clc
    adc #$01
    sta (ptr__lane_lower_row_lo),y
next_crocodile_middle_column:
    inc cnt__lane_object_part
    iny
    lda cnt__lane_object_part
    cmp #CROCODILE_MIDDLE_COLUMNS
    bne draw_crocodile_middle_column
    inc param__lane_object_char
    inc param__lane_object_char
    lda #CROCODILE_END_COLUMNS
    sta cnt__lane_columns_left
    jsr draw_lane_columns
    rts

//----------------------------------------------------------------------------------------------------------------------
// Draws a run of character columns, two characters high, into a lane that wraps around after 50 columns.
// Requires:
// - Y: lane column of the first character column; one lap below 0 or past 49 is wrapped back into the lane
// - cnt__lane_columns_left: number of columns to draw
// - param__lane_object_char: character code of the first column's first character; its second character is the next
//   code
// - flag__is_lane_moving_right: direction of the run, 0 draws from right to left, any other value from left to right
// - ptr__lane_upper_row_lo: pointer to column 0 of the line for each column's first character
// - ptr__lane_lower_row_lo: pointer to column 0 of the line for each column's second character
// Preserves:
// - X
// Mutates:
// - Y: the lane column after the last one drawn, in the direction of the run, not yet wrapped
// - cnt__lane_columns_left: counted down to 0
// - param__lane_object_char: stepped on by two codes for every column
// Notes:
// - The lane is 10 columns wider than the screen. Columns 40 to 49 are not drawn, but their characters are still
//   counted, so a shape can slide on and off at the screen edges.
// - The character codes run through both characters of one column first, then on to the next column.
//----------------------------------------------------------------------------------------------------------------------
draw_lane_columns:
    tya
    bpl wrap_past_lane_end
    clc
    adc #LANE_COLUMNS                   // one lap of the lane: 50 columns
    jmp draw_visible_column
wrap_past_lane_end:
    cmp #LANE_COLUMNS
    bcc draw_visible_column
    sbc #LANE_COLUMNS
draw_visible_column:
    tay
    cpy #SCREEN_COLUMNS                 // columns 40 to 49 lie off the screen
    bpl advance_to_next_column
    lda param__lane_object_char
    sta (ptr__lane_upper_row_lo),y
    inc param__lane_object_char
    lda param__lane_object_char
    sta (ptr__lane_lower_row_lo),y
    dec param__lane_object_char         // back to the first code, so drawn and hidden columns step alike
advance_to_next_column:
    inc param__lane_object_char
    inc param__lane_object_char
    lda flag__is_lane_moving_right
    beq step_column_left
    iny
    jmp count_column_drawn
step_column_left:
    dey
count_column_drawn:
    dec cnt__lane_columns_left
    bne draw_lane_columns
    rts

//----------------------------------------------------------------------------------------------------------------------
// Draws one road vehicle at its place in its lane and clears the column behind it.
// Requires:
// - idx__curr_lane: the lane, 5 to 8 for the road
// - param__road_vehicle_kind: the same lane counted from the first road lane, 0 to 3
// - idx__lane_object_shift: the lane's shift within a column, 0 to 3, which picks one of the vehicle's four versions
// - param__lane_object_col: the vehicle's offset in the lane
// - data__lane_object_size: the vehicle's width in columns
// Notes:
// - A vehicle is a run of consecutive character codes, two to a column, so its first code and its width are enough to
//   draw it.
// - Drawing starts at the back of the vehicle and goes the way the lane moves: to the right when the lane's entry in
//   flag__is_lane_moving_right_list is 1, to the left when it is 0.
//----------------------------------------------------------------------------------------------------------------------
draw_road_vehicle:
    jsr clear_lane_column
    lda param__road_vehicle_kind
    asl
    asl                                 // four first character codes for each road lane
    clc
    adc idx__lane_object_shift
    tax
    lda data__road_vehicle_first_char_list,x
    sta param__lane_object_char
    lda data__lane_object_size
    sta cnt__lane_columns_left
    ldx idx__curr_lane
    lda flag__is_lane_moving_right_list,x  // the same entry chose the side of the cleared column
    sta flag__is_lane_moving_right
    jsr draw_lane_columns
    rts

//----------------------------------------------------------------------------------------------------------------------
// Draws one group of turtles in its river lane, swimming or at some stage of a dive.
// Requires:
// - idx__curr_lane: the lane the group is in
// - param__lane_object_col: the group's offset in the lane in bits 0-6; bit 7 set when this group dives
// - data__lane_object_size: number of turtles in the group
// - idx__lane_object_shift: the lane's shift within a column, 0 to 3, which picks one of the four versions of the shape
// - cnt__turtle_dive_cycle: the place in the 12-step dive cycle that all lanes share
// Mutates:
// - data__turtle_dive_stage: the lane's dive stage, 0 to 11; also kept in a table with one entry for each lane
// - flag__is_lane_moving_right: 0, so that draw_lane_columns works from right to left
// Notes:
// - The lane's own offset is added to the shared place in the cycle, so lanes can dive at different times.
// - A diving group swims in stages 0 to 6, is half under in 7 and 8, fully under in 9 and half under again in 10 and
//   11.
// - Each turtle is 4 columns wide and 2 characters high, and all turtles of a group have the same shape.
//----------------------------------------------------------------------------------------------------------------------
draw_turtle_group:
    lda #$00
    sta flag__is_lane_moving_right      // 0: columns run from right to left
    sta cnt__lane_object_part
    ldx idx__curr_lane
    lda data__turtle_dive_offset_list,x
    clc
    adc cnt__turtle_dive_cycle
    cmp #DIVE_CYCLE_STEPS               // a dive cycle has 12 steps
    bmi store_dive_stage
    sec
    sbc #DIVE_CYCLE_STEPS
store_dive_stage:
    sta data__turtle_dive_stage_list,x
    sta data__turtle_dive_stage
    // Choose the shape: a group that does not dive always swims, a diving group goes down and comes up again with the
    // lane's dive stage.
    ldx idx__lane_object_shift
    ldy param__lane_object_col
    cpy #POSITION_SPECIAL_MARK          // bit 7 clear: this group never dives
    bmi get_swimming_shape
    lda data__turtle_dive_stage
    cmp #DIVE_STAGE_GOING_DOWN
    bmi get_swimming_shape
    cmp #DIVE_STAGE_UNDER_WATER
    bmi get_half_dived_shape
    cmp #DIVE_STAGE_COMING_UP
    bmi get_dived_shape
get_half_dived_shape:
    lda data__half_dived_turtle_first_char_list,x
    jmp clear_beside_turtles
get_dived_shape:
    lda data__dived_turtle_first_char_list,x
    jmp clear_beside_turtles
get_swimming_shape:
    lda data__swimming_turtle_first_char_list,x
clear_beside_turtles:
    sta temp__turtle_char               // first character of the shape, kept for every turtle of the group
    jsr clear_lane_column
draw_next_turtle:
    // Draw the turtles side by side, each starting again from the first character of the shape. The column carries on
    // from one turtle to the next.
    lda temp__turtle_char
    sta param__lane_object_char
    lda #TURTLE_COLUMNS
    sta cnt__lane_columns_left          // columns in one turtle
    jsr draw_lane_columns
    inc cnt__lane_object_part
    lda cnt__lane_object_part
    cmp data__lane_object_size
    bne draw_next_turtle
    rts

//----------------------------------------------------------------------------------------------------------------------
// Moves one of the nine lanes when its delay is over, and carries the frog and the other sprites along on a river lane.
// Requires:
// - idx__curr_lane: the lane whose turn it is, 0 to 8 from the top of the screen; 0 to 4 are the river, 5 to 8 the road
// - idx__frog_row: the row the frog is in, which is not always a lane number: rows 0 to 4 are the river lanes of the
//   same number, row 5 is the bank between river and road, rows 6 to 9 are road lanes 5 to 8 and row 10 is the start
// Mutates:
// - idx__curr_lane: the next lane up, or the bottom lane after the top one
// - cnt__lane_move_delay_list: one less for this lane, or its next delay once it has run out
// - data__lane_step_size_list: the step this lane has just made
// - data__lane_col_list, data__lane_shift_list: the lane's new place
// - idx__lane_object_shift: the lane's quarter, 0 to 3, which selects the version of the shapes to draw
// - SP0X, MSIGX: the frog's new x position when this lane carries it
// - the x positions of sprites 1, 2 and 3: moved with the lane each of them rides on
// Notes:
// - The interrupt handler calls this three times in a row, so each lane gets its turn once in three frames and its
//   delay counts in units of three frames.
// - The place of a lane is a column, 0 to 49, and a quarter of a column, 0 to 3. The quarter always counts in the
//   direction the lane runs.
// - Sprite 2, the crocodile's head, rides on lane 0, sprite 3, the snake, on lane 2 and sprite 1, the frog that earns a
//   bonus, on lane 3. The frog rides on any of the five river lanes.
// - These three lanes run right. A sprite that moves right goes round after 400 positions, as many pixels as the lane's
//   50 columns, so it always stays with the log or crocodile it was placed on.
// - The frog's row is compared with the lane number directly. That works because only river lanes get that far, and
//   only there do the two numbers agree.
// - A frog hopping up or down is not carried until the hop is over. A frog hopping left or right is carried during the
//   hop.
//----------------------------------------------------------------------------------------------------------------------
move_next_lane:
    ldx idx__curr_lane
    dec cnt__lane_move_delay_list,x
    beq start_lane_step
    jmp select_next_lane
start_lane_step:
    jsr get_lane_speed
    // Move the lane on by its step, in quarters of a column. A step that would pass the next whole column is cut short
    // to end on it, so four quarters always make exactly one column and the quarter starts again at 0. The shortened
    // step is kept, so that the sprites on the lane move just as far.
    lda #COLUMN_STEPS
    sec
    sbc data__lane_shift_list,x
    cmp data__lane_step_size_list,x
    bmi store_lane_step
    lda data__lane_step_size_list,x
store_lane_step:
    sta data__lane_step_size_list,x
    clc
    adc data__lane_shift_list,x
    sta data__lane_shift_list,x
    cmp #COLUMN_STEPS
    bmi draw_moved_lane
    lda #$00
    sta data__lane_shift_list,x
    lda flag__is_lane_moving_right_list,x
    bne move_lane_column_right
    lda data__lane_col_list,x
    sec
    sbc #$01
    bpl store_lane_column
    lda #LANE_COLUMNS - 1               // 49: a lane is 50 columns round
    jmp store_lane_column
move_lane_column_right:
    lda data__lane_col_list,x
    clc
    adc #$01
    cmp #LANE_COLUMNS
    bne store_lane_column
    lda #$00
store_lane_column:
    sta data__lane_col_list,x
draw_moved_lane:
    lda data__lane_shift_list,x
    sta idx__lane_object_shift
    jsr draw_lane_objects
    ldx idx__curr_lane
    cpx #LANE_FIRST_ROAD                // lanes 0 to 4 are the river; nothing rides on the road
    bpl select_next_lane
    // Carry the sprites that belong to one river lane each: sprite 1, the frog that earns a bonus, on lane 3, sprite 2,
    // the crocodile's head, on lane 0 and sprite 3, the snake, on lane 2.
    lda #<MSIGX
    sta ptr__sprite_x_high_bit_lo
    lda #>MSIGX
    sta ptr__sprite_x_high_bit_hi
    cpx #LANE_BONUS_FROG
    bne check_sprite_2_lane
    lda #<SP1X
    sta ptr__sprite_x_pos_lo
    lda #>SP1X
    sta ptr__sprite_x_pos_hi
    lda #SPRITE_BIT_BONUS_FROG
    sta data__sprite_x_high_bit_mask
    jsr move_sprite_with_lane           // selects SP1X, MSIGX
check_sprite_2_lane:
    cpx #LANE_CROCODILE
    bne check_sprite_3_lane
    lda #<SP2X
    sta ptr__sprite_x_pos_lo
    lda #>SP2X
    sta ptr__sprite_x_pos_hi
    lda #SPRITE_BIT_CROCODILE_HEAD
    sta data__sprite_x_high_bit_mask
    jsr move_sprite_with_lane
check_sprite_3_lane:
    cpx #LANE_SNAKE
    bne check_frog_in_lane
    jsr carry_sprite_3_with_lane
check_frog_in_lane:
    // Carry the frog when it is on this river lane, one pixel at a time through its own move routines. These count down
    // the steps of a hop, so the count of a hop in progress is put aside first and brought back after.
    cpx idx__frog_row
    bne select_next_lane
    lda flag__is_frog_moving
    beq carry_frog_with_lane
    lda data__frog_move_direction
    and #DIRECTION_UP | DIRECTION_DOWN  // up or down: such a hop is not carried along
    bne select_next_lane
carry_frog_with_lane:
    lda cnt__frog_move_steps
    sta data__saved_frog_move_steps
    lda data__lane_step_size_list,x
    asl                                 // two pixels for each quarter of a column
    sta cnt__frog_carry_steps
    lda flag__is_lane_moving_right_list,x
    beq carry_frog_left
carry_frog_right:
    lda #MOVE_STEPS_CARRIED             // never runs out here, so the frog keeps its shape
    sta cnt__frog_move_steps
    jsr frog.move_frog_right
    dec cnt__frog_carry_steps
    bne carry_frog_right
    jmp restore_frog_move_steps
carry_frog_left:
    lda #MOVE_STEPS_CARRIED             // as above: no change of shape
    sta cnt__frog_move_steps
    jsr frog.move_frog_left
    dec cnt__frog_carry_steps
    bne carry_frog_left
restore_frog_move_steps:
    lda data__saved_frog_move_steps
    sta cnt__frog_move_steps
select_next_lane:
    dec idx__curr_lane
    bpl return_with_next_lane
    ldx #LANE_LAST                      // bottom lane, after the top one
    stx idx__curr_lane
return_with_next_lane:
    rts

.segment Lanes5

//----------------------------------------------------------------------------------------------------------------------
// Gets the speed of the current lane for the round's speed level and the setting Fast or Slow: how long it waits before
// it moves and how far it then goes.
// Requires:
// - X: any value; it is put aside and loaded back before the return
// - idx__curr_lane: the lane, 0 to 8
// - data__lane_speed_level: the round's speed level, 0 to 2
// - data__game_speed_setting: 0 for Fast, 1 for Slow
// Mutates:
// - cnt__lane_move_delay_list: the lane's delay, from the low four bits of the speed byte
// - data__lane_step_size_list: the lane's step size, from the high four bits of the speed byte
// Notes:
// - data__lane_speed_list has nine bytes to a row, one for each lane, and six rows: three speed levels for Fast, then
//   three for Slow.
// - move_next_lane counts the delay down and calls here again when it has run out.
//----------------------------------------------------------------------------------------------------------------------
get_lane_speed:
    clc
    lda data__lane_speed_level
    ldy data__game_speed_setting
    beq find_lane_speed_entry
    adc #SPEED_LEVEL_COUNT              // the rows for Slow come after the three for Fast
find_lane_speed_entry:
    sta temp__lane_speed_row
    stx temp__saved_x_register
    ldx idx__curr_lane
    asl
    asl
    asl
    adc temp__lane_speed_row
    adc idx__curr_lane                  // row * 9 + lane
    tay
    lda data__lane_speed_list,y
    and #$0F
    sta cnt__lane_move_delay_list,x
    lda data__lane_speed_list,y
    lsr
    lsr
    lsr
    lsr
    sta data__lane_step_size_list,x
    ldx temp__saved_x_register
    rts

//----------------------------------------------------------------------------------------------------------------------
// Moves sprite 3, the snake, to its other row of the screen, at that row's start position, and leaves it switched off.
// Requires:
// - SP3Y: the row sprite 3 is in now, $68 for the upper row; any other value counts as the lower row
// - data__sprite_3_upper_left_turn_x_pos, data__sprite_3_upper_left_turn_x_high_bit: for a move to the upper row, the
//   start position
// - data__sprite_3_upper_right_turn_x_pos, data__sprite_3_upper_right_turn_x_high_bit: for a move to the upper row, the
//   second turning point
// Preserves:
// - X
// - Y
// Mutates:
// - A: the new value of SPENA
// - data__sprite_3_start_x_pos, data__sprite_3_start_x_high_bit: the start position of the new row, which is also its
//   first turning point
// - data__sprite_3_turn_x_pos, data__sprite_3_turn_x_high_bit: the second turning point of the new row
// - data__sprite_3_move_direction: 1, to the right
// - state__sprite_3_shape: the first shape for moving right
// - SP3X, SP3Y, MSIGX: sprite 3 at the start of its new row
// - SP4Y: the lower row, only when sprite 3 moves there
// - SPENA: sprite 3 off, the other sprites unchanged
// Notes:
// - The upper row is river lane 2, whose log carries the sprite. The lower row is the bank between river and road.
// - In the lower row the sprite walks between x positions 386 and 346, both past the right edge of the picture. It
//   starts to the right from 386 and the position wraps to 0 after 399, so on its way to 346 it crosses the whole
//   picture.
//----------------------------------------------------------------------------------------------------------------------
switch_sprite_3_row:
    lda SP3Y
    cmp #SNAKE_Y_UPPER_ROW
    beq use_lower_sprite_3_row
    lda #SNAKE_Y_UPPER_ROW
    sta SP3Y
    lda data__sprite_3_upper_left_turn_x_pos
    sta data__sprite_3_start_x_pos
    lda data__sprite_3_upper_left_turn_x_high_bit
    sta data__sprite_3_start_x_high_bit
    lda data__sprite_3_upper_right_turn_x_pos
    sta data__sprite_3_turn_x_pos
    lda data__sprite_3_upper_right_turn_x_high_bit
    sta data__sprite_3_turn_x_high_bit
    jmp place_sprite_3_at_start
use_lower_sprite_3_row:
    lda #SNAKE_Y_LOWER_ROW
    sta SP3Y
    sta SP4Y
    lda #SNAKE_X_LOWER_START
    sta data__sprite_3_start_x_pos      // SP3X = $82: S3X $82 (copied to SP3X)
    lda #SPRITE_BIT_SNAKE               // bit 8 of x, in sprite 3's place in MSIGX: start at x 386
    sta data__sprite_3_start_x_high_bit
    lda #SNAKE_X_OUT_OF_SIGHT
    sta data__sprite_3_turn_x_pos
    lda #SPRITE_BIT_SNAKE               // bit 8 again: the second position is x 346
    sta data__sprite_3_turn_x_high_bit
place_sprite_3_at_start:
    // Both rows: place sprite 3 at the start position, give it its first shape and switch it off.
    lda data__sprite_3_start_x_pos
    sta SP3X
    lda MSIGX
    and #$FF - SPRITE_BIT_SNAKE
    ora data__sprite_3_start_x_high_bit
    sta MSIGX
    lda #SNAKE_MOVES_RIGHT
    sta data__sprite_3_move_direction
    lda #SHAPE_SNAKE_RIGHT              // first shape for moving right
    sta state__sprite_3_shape
    lda SPENA
    and #$FF - SPRITE_BIT_SNAKE
    sta SPENA                           // bits %....0...
    rts

//----------------------------------------------------------------------------------------------------------------------
// Moves sprite 3, the snake, one pixel on its way, turns it around when it reaches either of its two turning points,
// and steps its two-shape animation.
// Requires:
// - data__sprite_3_move_direction: 0 while the sprite moves left, 1 while it moves right
// - data__sprite_3_start_x_pos, data__sprite_3_start_x_high_bit: the first turning point, its high bit as 0 or 8 to
//   match the bit of sprite 3 in MSIGX
// - data__sprite_3_turn_x_pos, data__sprite_3_turn_x_high_bit: the second turning point, in the same form
// - cnt__sprite_3_animation_delay: calls left until the next change of shape
// Preserves:
// - X
// Mutates:
// - SP3X, MSIGX: sprite 3 one pixel further
// - data__sprite_3_move_direction: switched when a turning point is reached
// - cnt__sprite_3_animation_delay: stepped down, and back to 12 when it runs out; left alone on a call that turns the
//   sprite
// - state__sprite_3_shape: the shape to show
// Notes:
// - Each direction has its own pair of shapes, which take turns every 12 calls. A turn shows the first shape of the new
//   direction at once.
// - A turning point counts only when the x position equals it exactly, so the sprite is moved a single pixel at a time.
//----------------------------------------------------------------------------------------------------------------------
walk_sprite_3:
    lda #$01
    sta data__sprite_3_move_steps
    jsr move_sprite_3_sideways
    // At the first turning point the sprite turns around; otherwise the second one is tried.
    lda MSIGX
    and #SPRITE_BIT_SNAKE               // bit 3: ninth x bit of sprite 3
    cmp data__sprite_3_start_x_high_bit
    bne check_second_turning_point
    lda SP3X
    cmp data__sprite_3_start_x_pos
    bne check_second_turning_point
turn_sprite_3_around:
    lda #$01
    eor data__sprite_3_move_direction
    sta data__sprite_3_move_direction
    beq show_sprite_3_facing_left
    lda #SHAPE_SNAKE_RIGHT              // first shape for moving right
    sta state__sprite_3_shape
    rts
show_sprite_3_facing_left:
    lda #SHAPE_SNAKE_LEFT               // first shape for moving left
    sta state__sprite_3_shape
    rts
check_second_turning_point:
    lda MSIGX
    and #SPRITE_BIT_SNAKE
    cmp data__sprite_3_turn_x_high_bit
    bne step_sprite_3_shape
    lda SP3X
    cmp data__sprite_3_turn_x_pos
    beq turn_sprite_3_around
step_sprite_3_shape:
    // No turn on this call: when the delay runs out, change to the other shape of the pair for the current direction.
    dec cnt__sprite_3_animation_delay
    bne keep_sprite_3_shape
    lda #SNAKE_SHAPE_DELAY              // 12 calls between changes of shape
    sta cnt__sprite_3_animation_delay
    lda data__sprite_3_move_direction
    beq step_left_shape
    lda #SHAPE_SNAKE_RIGHT
    cmp state__sprite_3_shape
    bne show_first_right_shape
    lda #SHAPE_SNAKE_RIGHT_NEXT
    sta state__sprite_3_shape
keep_sprite_3_shape:
    rts
show_first_right_shape:
    sta state__sprite_3_shape
    rts
step_left_shape:
    lda #SHAPE_SNAKE_LEFT
    cmp state__sprite_3_shape
    bne show_first_left_shape
    lda #SHAPE_SNAKE_LEFT_NEXT
    sta state__sprite_3_shape
    rts
show_first_left_shape:
    sta state__sprite_3_shape
    rts

//----------------------------------------------------------------------------------------------------------------------
// Carries sprite 3, the snake, along with a moving lane while it is in its upper row, and switches it on or sends it to
// its other row only while it is out of sight past the right edge.
// Requires:
// - X: lane number, the index into the lane step sizes and lane directions
// - data__sprite_3_upper_left_turn_x_pos, data__sprite_3_upper_right_turn_x_pos: the two turning points of sprite 3 in
//   the upper row, each followed by its bit 8 as sprite 3's bit of MSIGX
// - SP3Y: the row sprite 3 is in now, 152 for the lower row; any other value counts as the upper row
// - flag__is_sprite_3_allowed: 0 keeps sprite 3 from being switched on
// Preserves:
// - X
// Mutates:
// - data__sprite_3_upper_left_turn_x_pos, data__sprite_3_upper_right_turn_x_pos: both turning points moved with the
//   lane, in either row
// - data__sprite_3_start_x_pos, data__sprite_3_turn_x_pos: the turning points in use, each with its high bit, a fresh
//   copy of the two above while sprite 3 is in the upper row
// - SP3X, MSIGX: sprite 3 moved to the right by twice the lane's step size, in the upper row only
// - SPENA: sprite 3 switched on when it is off, allowed and past the right edge; switched off when it changes rows
// Notes:
// - Sprite 3 also walks to and fro by itself between two turning points. Moving those points by the same amount as the
//   sprite keeps its walk in place on the log that carries it.
// - The turning points of the upper row keep moving while sprite 3 is in the lower row, so they still fit the lane when
//   it comes back.
// - Past the right edge means an x position of 346 or more. Appearing and changing rows only there keeps the player
//   from seeing sprite 3 pop in or out.
// - Changing rows is also left to chance, so sprite 3 may pass the edge without changing.
//----------------------------------------------------------------------------------------------------------------------
carry_sprite_3_with_lane:
    // Both turning points of the upper row move one step with the lane, whichever row sprite 3 is in.
    lda data__lane_step_size_list,x
    asl                                 // two pixels for each unit of step size, as for every lane sprite
    sta data__sprite_3_move_steps
    lda #<data__sprite_3_upper_left_turn_x_pos
    sta ptr__sprite_x_pos_lo
    lda #>data__sprite_3_upper_left_turn_x_pos
    sta ptr__sprite_x_pos_hi
    lda #<data__sprite_3_upper_left_turn_x_high_bit
    sta ptr__sprite_x_high_bit_lo
    lda #>data__sprite_3_upper_left_turn_x_high_bit
    sta ptr__sprite_x_high_bit_hi
    lda #SPRITE_BIT_SNAKE
    sta data__sprite_x_high_bit_mask
    jsr move_sprite_with_lane
    lda #<data__sprite_3_upper_right_turn_x_pos  // now the right turning point; both high bytes stay zero page
    sta ptr__sprite_x_pos_lo
    lda #<data__sprite_3_upper_right_turn_x_high_bit
    sta ptr__sprite_x_high_bit_lo
    jsr move_sprite_with_lane
    // In the upper row the moved turning points come into use and sprite 3 itself moves by the same amount. Its own
    // walking direction is put aside for the move and given back afterwards.
    lda #SNAKE_Y_LOWER_ROW              // y position of the lower row, which no lane carries
    cmp SP3Y
    beq check_sprite_3_is_on
    lda data__sprite_3_move_direction
    sta temp__saved_sprite_3_direction
    lda #SNAKE_MOVES_RIGHT              // right, the way lane 2 runs; only that lane calls this
    sta data__sprite_3_move_direction
    lda data__sprite_3_upper_left_turn_x_pos
    sta data__sprite_3_start_x_pos
    lda data__sprite_3_upper_left_turn_x_high_bit
    sta data__sprite_3_start_x_high_bit
    lda data__sprite_3_upper_right_turn_x_pos
    sta data__sprite_3_turn_x_pos
    lda data__sprite_3_upper_right_turn_x_high_bit
    sta data__sprite_3_turn_x_high_bit
    jsr move_sprite_3_sideways
    lda temp__saved_sprite_3_direction
    sta data__sprite_3_move_direction
check_sprite_3_is_on:
    // Sprite 3 is only switched on, or sent to its other row, while it is past the right edge.
    lda SPENA
    and #SPRITE_BIT_SNAKE
    bne try_sprite_3_row_change
    lda flag__is_sprite_3_allowed
    beq leave_sprite_3_as_it_is
    lda MSIGX
    and #SPRITE_BIT_SNAKE
    beq leave_sprite_3_as_it_is
    lda SP3X
    cmp #SNAKE_X_OUT_OF_SIGHT           // with bit 8 set this is x position 346, past the right edge
    bcc leave_sprite_3_as_it_is
    lda SPENA
    ora #SPRITE_BIT_SNAKE
    sta SPENA                           // bits %....1...
    rts
try_sprite_3_row_change:
    lda MSIGX
    and #SPRITE_BIT_SNAKE
    beq leave_sprite_3_as_it_is
    lda SP3X
    cmp #SNAKE_X_OUT_OF_SIGHT
    bcc leave_sprite_3_as_it_is
    lda #CHANCE_SNAKE_ROW_CHANGE        // chance numbers up to 16 allow the change of row
    jsr game_flow.take_chance
    bne leave_sprite_3_as_it_is
    jsr switch_sprite_3_row
leave_sprite_3_as_it_is:
    rts

//----------------------------------------------------------------------------------------------------------------------
// Moves sprite 3 left or right on the screen by a given number of pixels.
// Requires:
// - data__sprite_3_move_steps: number of pixels to move, at least 1 (0 would count as 256)
// - data__sprite_3_move_direction: 0 moves left, any other value moves right
// Preserves:
// - X
// Mutates:
// - Y: not kept, the move works in it
// - The x position of sprite 3, all nine bits: the new position
// Notes:
// - Only fills in the parameters of move_sprite_x_with_wrap, which does the move and wraps the position around past the
//   screen edges.
// - The pointers lead straight to the VIC registers, so the sprite moves at once, with no copy of the position in
//   memory.
//----------------------------------------------------------------------------------------------------------------------
move_sprite_3_sideways:
    lda #<SP3X
    sta ptr__sprite_x_pos_lo
    lda #>SP3X
    sta ptr__sprite_x_pos_hi
    lda #<MSIGX
    sta ptr__sprite_x_high_bit_lo
    lda #>MSIGX
    sta ptr__sprite_x_high_bit_hi
    lda #SPRITE_BIT_SNAKE               // bit 3: sprite 3's ninth x bit
    sta data__sprite_x_high_bit_mask
    lda data__sprite_3_move_steps
    sta cnt__sprite_move_steps
    lda data__sprite_3_move_direction
    sta data__sprite_move_direction
    jsr move_sprite_x_with_wrap         // selects SP3X, MSIGX
    rts

.segment Lanes6

//----------------------------------------------------------------------------------------------------------------------
// Moves one sprite sideways by one step of a lane, in the direction that lane runs.
// Requires:
// - X: lane number, the index into the lane step sizes and lane directions
// - ptr__sprite_x_pos_lo: address of the low byte of the sprite's x position
// - ptr__sprite_x_high_bit_lo: address of the byte that holds the ninth bit of the x position
// - data__sprite_x_high_bit_mask: the sprite's bit in that byte
// Preserves:
// - X
// Mutates:
// - The x position behind the two pointers: the new position
// - data__sprite_move_direction: the lane's direction, 0 for left and 1 for right
// - cnt__sprite_move_steps: twice the lane's step size, counted down to 0 by the move
// Notes:
// - The sprite moves two pixels for each unit of the lane's step size.
// - Runs on into move_sprite_x_with_wrap, which does the move and returns to the caller.
//----------------------------------------------------------------------------------------------------------------------
move_sprite_with_lane:
    lda data__lane_step_size_list,x
    asl                                 // two pixels for each unit of the lane's step
    sta cnt__sprite_move_steps
    lda flag__is_lane_moving_right_list,x
    sta data__sprite_move_direction
    // fall through

//----------------------------------------------------------------------------------------------------------------------
// Moves one sprite left or right a pixel at a time, over a nine-bit x position that wraps around past the screen edges.
// Requires:
// - X: any value; it is put aside and loaded back before the return
// - ptr__sprite_x_pos_lo: address of the low byte of the sprite's x position
// - ptr__sprite_x_high_bit_lo: address of the byte that holds the ninth bit of the x position
// - data__sprite_x_high_bit_mask: the sprite's bit in that byte
// - data__sprite_move_direction: 0 moves left, any other value moves right
// - cnt__sprite_move_steps: number of pixels to move, at least 1 (0 would count as 256)
// Mutates:
// - The x position behind the two pointers: the new position
// - cnt__sprite_move_steps: counted down to 0
// Notes:
// - Moving right, position 399 is followed by 0, so a lap is 400 pixels, the 50 columns of a lane. Moving left,
//   position 0 is followed by 398.
// - Only the snake ever moves left, on its own walk; the lanes that carry a sprite all run right, so the lap one pixel
//   shorter never puts a sprite out of step with its lane.
// - The position is reached through pointers, so the same code can move a sprite in the VIC registers or a position
//   held in memory.
//----------------------------------------------------------------------------------------------------------------------
move_sprite_x_with_wrap:
    stx temp__saved_x_register
    ldx #$00
move_sprite_one_pixel:
    lda (ptr__sprite_x_pos_lo,x)
    tay
    lda data__sprite_move_direction
    beq check_left_end
    // Moving right: the ninth bit goes on when the low byte passes 255, and off again when the position wraps from 399
    // to 0.
    lda (ptr__sprite_x_high_bit_lo,x)
    cpy #$FF
    bne check_right_end
    ora data__sprite_x_high_bit_mask
    sta (ptr__sprite_x_high_bit_lo,x)
check_right_end:
    and data__sprite_x_high_bit_mask
    beq step_sprite_right
    cpy #SPRITE_X_LAST                  // low byte of 399, the last position before the wrap
    bne step_sprite_right
    lda data__sprite_x_high_bit_mask
    eor #$FF
    and (ptr__sprite_x_high_bit_lo,x)
    sta (ptr__sprite_x_high_bit_lo,x)
    ldy #$FF                            // steps on to 0, the left end
step_sprite_right:
    iny
store_sprite_x_pos:
    tya
    sta (ptr__sprite_x_pos_lo,x)
    dec cnt__sprite_move_steps
    bne move_sprite_one_pixel
    ldx temp__saved_x_register
    rts
check_left_end:
    // Moving left: only a low byte of 0 needs care. With the ninth bit on, the position goes from 256 to 255; with it
    // off, the sprite is at the left end and wraps to the right end.
    cpy #$00
    bne step_sprite_left
    lda (ptr__sprite_x_high_bit_lo,x)
    and data__sprite_x_high_bit_mask
    beq wrap_to_right_end
    lda data__sprite_x_high_bit_mask
    eor #$FF
    and (ptr__sprite_x_high_bit_lo,x)
    sta (ptr__sprite_x_high_bit_lo,x)
    jmp step_sprite_left
wrap_to_right_end:
    lda (ptr__sprite_x_high_bit_lo,x)
    ora data__sprite_x_high_bit_mask
    sta (ptr__sprite_x_high_bit_lo,x)
    ldy #SPRITE_X_LAST                  // one more than the low byte of 398, the right end
step_sprite_left:
    dey
    jmp store_sprite_x_pos

.segment Lanes7

//----------------------------------------------------------------------------------------------------------------------
// Finds the layout of one lane for the current round and gets the kind and size of the objects in it.
// Requires:
// - param__layout_lane: the lane, 0 to 8 from the top of the screen
// - data__round_layout_num: the round's layout set, 0 to 4
// Mutates:
// - ptr__lane_layout_lo: pointer (low byte, high byte in the next cell) to the round's set of nine lane layouts
// - data__lane_object_kind: 1 for logs and crocodiles, 2 for turtles, 3 for road vehicles
// - data__lane_object_size: size of each object; for turtles, how many swim together
// - Y: offset in the set of the size byte just read; the lane's object positions follow it
// - A: the size
// - X: holds nothing for the caller
// Notes:
// - A layout is eight bytes: kind, size, then up to six object positions, filled up with zeros.
//----------------------------------------------------------------------------------------------------------------------
get_lane_layout:
    lda data__round_layout_num
    asl                                 // two bytes for each pointer in the table
    tax
    lda data__lane_layout_addr_list,x
    sta ptr__lane_layout_lo
    inx
    lda data__lane_layout_addr_list,x
    sta ptr__lane_layout_hi
    lda param__layout_lane
    asl                                 // eight bytes for each lane layout
    asl
    asl
    tay
    lda (ptr__lane_layout_lo),y
    sta data__lane_object_kind
    iny
    lda (ptr__lane_layout_lo),y
    sta data__lane_object_size
    rts
