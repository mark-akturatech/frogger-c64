#importonce
// Cells outside the program, and every zero-page name
// module display
.label cnt__opening_columns_left = $26
.label data__screen_time_bonus_tens_digit = $47D6
.label data__screen_time_bonus_ones_digit = $47D7
.label data__screen_round_tens_digit = $47E4
.label data__screen_round_ones_digit = $47E5
// module frog
// Lowest row number the current frog has reached; only a move past it earns points.
.label data__frog_farthest_row = $4B
// Bonuses the current frog has: one for meeting sprite 1, one for the opening with the bonus picture.
.label cnt__frog_bonus = $4F
// Copy of SPSPCL, one bit per sprite, kept because reading the register clears it.
.label data__sprite_collision_bits = $5A
// Left and right edge of the floating object being checked against the frog, in steps of two pixels.
.label data__lane_object_left_x_pos = $60
.label data__lane_object_right_x_pos = $61
// The same two edges before the lane's position in columns is added.
.label data__lane_object_left_offset = $62
.label data__lane_object_right_offset = $63
// Width of a log or crocodile in the lane being checked, in steps of two pixels.
.label data__log_width = $65
// Width of a group of turtles in the lane being checked, in steps of two pixels.
.label data__turtle_group_width = $66
.label data__sprite_4_shape = $47FC
// module game_flow
.label data__irq_raster_line = $2E
.label data__unused_start_value = $44
.label data__prev_joystick_move = $46
.label data__prev_key_reading = $55
.label data__prev_joystick_fire = $58
.label data__prev_chance_number = $5C
.label flag__is_two_player_game = $5E
.label data__waiting_player = $5F
.label data__pause_state = $7E
.label data__player_is_out_list = $82
.label flag__is_player_2_out = $83
.label cnt__crocodile_picture_stages_left = $AE
.label cnt__bonus_picture_delay = $B5
.label cnt__crocodile_picture_delay = $B7
.label idx__crocodile_opening_num = $B8
// The game of the waiting player: a second set of the 60 bytes of game state that lie directly below it, from
// data__score_list to cnt__sprite_3_animation_delay. Each cell here has the meaning of the cell 60 bytes lower: score,
// lanes, turtles, openings, round, frogs left and the turning points of sprite 3.
// swap_or_save_game_state exchanges the two sets when the turn passes, so the game always works on the lower one. A
// reset stores a copy of the new game here, from which the second player starts. Before play swap_player_scores
// exchanges only the first four bytes.
// The values in the program file are not a game state: they are what the KERNAL's screen editor had left in these zero
// page cells, such as its table of screen lines and its color RAM pointer.
.label data__swapped_game_state_list = $C3
// Stored copy of the VIC registers $D001-$D015, one byte each, kept at the bottom of the stack page.
// Entry 0 belongs to SP0Y (sprite 0 y position) and entry 20 to SPENA (sprite enable). Between them are the other
// sprite positions, the ninth x bits, the screen control register SCROLY, the raster line and the light pen. The x
// position of sprite 0 (SP0X) is not included.
// swap_or_save_game_state walks it from the last entry to the first and stores every register here. In a swap it also
// writes the old entry to the chip, except for SCROLY and RASTER.
// The bytes loaded here are not register values: they are the start of the decruncher's bit reader, which goes on in
// unused_read_packed_byte. The reset at the end of set-up overwrites them with the first real copy.
.label data__vic_register_save_list = $0100
.label CINV = $0314
.label CINV_hi = $0315
.label data__sprite_1_shape = $47F9
// The 21 sprite shapes of the game, 64 bytes each (63 bytes of picture and a spare one). All bytes are 0 in the program
// file: the start-up code copies 15 shapes here and then makes six more from them. Shape 0 is number 96 to the VIC.
// - 0 and 1: the frog at rest, facing up and sideways; sprite 1 uses shape 0 too
// - 2 and 3: the frog in a move, up and sideways
// - 4: a skull and crossbones, for a lost frog
// - 5 and 6: the numbers 200 and 400, for a frog that has earned a bonus
// - 7 and 8: the head of a crocodile, multicolor, shown by sprite 2
// - 9 and 10: a snake, shown by sprite 3
// - 11 to 14: the pictures of a frog that is being lost
// - 15 to 18: shapes 0 to 3 turned over: 0 and 2 upside down to face down, 1 and 3 mirrored to face the other side
// - 19 and 20: shapes 9 and 10 mirrored
.label data__sprite_shape_list = $5800
// module graphics_setup
.label idx__gfx_src_offset = $20
// Shared: every use of this cell.
// - Character copy: offset in the upside-down copy and count of rows left, 8 down to 1
// - Sprite copies: offset in the mirrored or upside-down shape, 62 down to 0
.label idx__gfx_dst_offset = $21
.label cnt__fill_run_byte = $29
.label cnt__fill_gap_byte = $2A
// Shared: every use of this cell.
// - In copy_chars_with_upside_down_copy: bytes read from the source graphics so far, counted up from 0 until it equals
//   data__graphics_block_len
// - In make_shifted_graphics: one-bit sideways shifts still to make, set from A and counted down to 0
.label cnt__copied_char_rows = $2C
// module lanes
.label cnt__lane_columns_left = $14
.label ptr__lane_upper_row_lo = $15
.label ptr__lane_upper_row_hi = $16
.label ptr__lane_lower_row_lo = $17
.label ptr__lane_lower_row_hi = $18
.label param__lane_object_char = $19
// Shared: every use of this cell.
// - X during the drawing of one lane object, loaded back before the loop goes on to the next
// - the caller's X while the lane speed is looked up with X as the lane number
// - the caller's X while a sprite is moved sideways with wrap-around
.label temp__saved_x_register = $23
.label data__turtle_dive_stage = $30
// Turns left until each lane moves again, one byte per lane. A lane gets one turn in every three frames.
.label cnt__lane_move_delay_list = $32
// Size of each lane's current step, one byte per lane, in quarters of a column of two pixels each.
.label data__lane_step_size_list = $3B
.label data__saved_frog_move_steps = $4C
.label param__road_vehicle_kind = $50
.label cnt__frog_carry_steps = $51
.label data__sprite_3_move_steps = $52
.label ptr__sprite_x_pos_lo = $67
.label ptr__sprite_x_pos_hi = $68
.label ptr__sprite_x_high_bit_lo = $69
.label ptr__sprite_x_high_bit_hi = $6A
.label data__sprite_x_high_bit_mask = $6B
.label data__sprite_move_direction = $6C
.label cnt__sprite_move_steps = $6D
.label state__sprite_3_shape = $47FB
// module sound
.label ptr__sound_data_lo = $56
.label ptr__sound_data_hi = $57
.label data__sound_frames_per_step = $70
.label data__sound_bytes_per_step = $71
.label cnt__sound_step_frames = $72
.label flag__is_sound_new = $73
.label flag__is_sound_change_pending = $74
.label data__new_sound_number = $75
.label data__sound_note_form = $76
// shared by several modules
.label ptr__gfx_src_lo = $02
.label ptr__gfx_src_hi = $03
// Shared: every use of this cell.
// - In play: the lane layouts of the current round, taken from data__lane_layout_addr_list by get_lane_layout
// - During set-up, as ptr__shift_src_lo: the graphics block that make_shifted_graphics copies from
.label ptr__lane_layout_lo = $04
// Shared: every use of this cell.
// - In play: the lane layouts of the current round, taken from data__lane_layout_addr_list by get_lane_layout
// - During set-up, as ptr__shift_src_hi: the graphics block that make_shifted_graphics copies from
.label ptr__lane_layout_hi = $05
// Shared: every use of this cell.
// - where color memory and runs of screen characters are filled during set-up
// - where characters, sprite shapes and shifted graphics are written during set-up
// - the start of the zero-page game variables while they are cleared
.label ptr__dst_lo = $06
// Shared: every use of this cell.
// - where color memory and runs of screen characters are filled during set-up
// - where characters, sprite shapes and shifted graphics are written during set-up
// - the zero page, as a high byte of 0, while the game variables are cleared
.label ptr__dst_hi = $07
// Shared: every use of this cell.
// - The start of the block make_shifted_graphics fills: loaded into its destination pointer, and later into its source
//   pointer
// - As ptr__offset_dst_lo: the result of calc_offset_pointer, which copy_chars_with_upside_down_copy works with
.label ptr__graphics_block_lo = $08
// Shared: every use of this cell.
// - The start of the block make_shifted_graphics fills: loaded into its destination pointer, and later into its source
//   pointer
// - As ptr__offset_dst_hi: the result of calc_offset_pointer, which copy_chars_with_upside_down_copy works with
.label ptr__graphics_block_hi = $09
// Shared: every use of this cell.
// - The size in bytes of the character group that copy_chars_with_upside_down_copy copies, taken from
//   data__graphics_block_list
// - The width, in columns of 16 bytes, of the block that make_shifted_graphics shifts sideways, set to a constant for
//   each kind of block
.label data__graphics_block_len = $0A
// Shared: every use of this cell. 1 is right and 0 is left in all of them.
// - While a lane is drawn: 1 for logs and crocodiles, 0 for turtles, the lane's entry in
//   flag__is_lane_moving_right_list for road vehicles; draw_lane_columns tests it
// - During set-up: the way make_shifted_graphics shifts the picture of a graphics block
.label flag__is_lane_moving_right = $0B
// Shared: every use of this cell.
// - Bits 0 to 6: the object's column within its lane, added to the lane's position to find where to draw
// - Bit 7: the object's special form, a crocodile instead of a log, or a turtle group that dives
// - As data__unused_voice_2_attack_decay: a 0 that play_current_sound stores and nothing reads
.label param__lane_object_col = $0C
.label data__lane_object_kind = $0D
// The size that the lane layout gives for the objects of a lane. Its unit depends on the kind of object:
// - Logs: the number of middle pieces between the two ends
// - Turtles: the number of turtles in a group
// - Road vehicles: the width in columns
// check_frog_in_river works out the width of a log or a turtle group from it.
.label data__lane_object_size = $0E
.label idx__curr_lane = $0F
.label data__fill_run_len = $10
.label data__fill_gap_len = $11
// Shared: every use of this cell.
// - bytes left to copy, low byte, counted down by copy_graphics_bytes
// - low byte of the fill length, compared with the Y offset by fill_runs_with_gaps
.label cnt__num_bytes_lo = $12
.label cnt__copy_bytes_left_hi = $13
.label data__char_set_choice = $1B
.label data__first_char_set_next_addr_lo = $1C
.label data__first_char_set_next_addr_hi = $1D
.label data__second_char_set_next_addr_lo = $1E
.label data__second_char_set_next_addr_hi = $1F
.label temp__lane_layout_pos = $22
.label ptr__sprite_shape_dst_lo = $24
.label ptr__sprite_shape_dst_hi = $25
// Shared: every use of this cell.
// - Status line: a copy of the time left, taken down by one for each step of the TIME bar until it is zero
// - As temp__turtle_char: the character code draw_turtle_group draws next, kept while clear_lane_column runs
.label cnt__time_to_draw = $27
// Shared: every use of this cell.
// - Shifted copies of a graphics block still to make, 3 to 1; twice the count is the shift in pixels handed to
//   make_shifted_graphics
// - As cnt__mirror_row_bytes_left: bytes still to mirror in the current three-byte row of a sprite shape
.label cnt__shifted_copies_left = $28
// Shared: every use of this cell.
// - Middle parts of a log drawn so far, up to the object size of the lane
// - Middle parts of a crocodile drawn so far, up to 4
// - Turtles of a group drawn so far, up to the object size of the lane
// - As cnt__shifted_cols: columns of a graphics block that make_shifted_graphics has shifted so far
.label cnt__lane_object_part = $2B
// Shared: every use of this cell. Many routines keep a value here that they need again a few instructions later.
// - The byte mirror_sprite_shape builds bit by bit
// - As data__fill_value: the byte value that fill_runs_with_gaps writes, chosen beforehand by
//   copy_chars_with_upside_down_copy: $00 for the second character set, $55 for the first
// - As data__shifted_block_len: the length of a shifted graphics block in bytes
// - As temp__frog_new_x_pos: the low byte of the frog's new x position
// - As temp__lane_object_start_col: the column clear_lane_column gives back in Y
// - As temp__lane_x_pos: the lane's position in check_frog_in_river, in units of two pixels
// - As temp__lane_speed_row: the row of the speed table in get_lane_speed
// - As temp__saved_sprite_3_direction: the sprite's own direction while a lane carries it
// - As temp__swapped_byte: the byte held while two bytes are exchanged
.label data__mirrored_byte = $2D
.label data__frog_move_direction = $31
// Shared: every use of this cell.
// - steps left in the frog's own move, 15 at its start and negative when no move is under way
// - held at 2 while a river lane carries the frog sideways, so that the shared left and right routines do not end a
//   move; the frog's own count is put back afterwards
.label cnt__frog_move_steps = $45
.label cnt__time_left = $47
// Shared: every use of this cell.
// - the delay between two steps of the turtles' dive cycle, counted down from 30 in the interrupt handler; every second
//   step is also a unit of the frog's time
// - a source of chance: its value at the moment a move of the frog ends is kept as data__chance_number
.label cnt__turtle_dive_delay = $48
.label data__opening_num = $49
.label idx__frog_row = $4A
.label data__opening_picture_color = $4D
.label param__opening_char = $4E
// Shared: every use of this cell.
// - the next shape number for sprite 0 while the lost frog's pictures play
// - the way the frog was lost, which lose_frog tests before any picture is shown: 107 for a loss set up by the
//   interrupt handler or the collision check, 109 for a loss in the river
.label cnt__frog_lost_shape = $53
.label data__time_bonus = $59
.label data__game_speed_setting = $5B
.label data__chance_number = $5D
.label param__layout_lane = $64
.label flag__is_sound_playing = $6E
.label data__curr_sound_number = $6F
.label state__round = $77
.label idx__lane_object_shift = $78
.label flag__is_frog_moving = $79
.label data__waiting_points_lo = $7A
.label data__waiting_points_hi = $7B
// Shared: every use of this cell.
// - countdown after the frog's turn ends: starts at 90 for a lost frog and at 5 for one that reaches an opening
// - in-play test: the checks for a lost frog, for an opening and for the river run only while it is 0
// - no-game mark: $FF, stored at set-up, by the reset before play and when the game is over, and tested by its sign
.label cnt__frog_out_of_play = $7D
.label data__home_delay_frames = $7F
.label data__last_tried_opening_num = $80
.label data__curr_player_num = $81
.label flag__is_frog_lost = $84
.label flag__is_round_complete = $85
.label data__prev_home_delay_frames = $86
// Two bytes of decimal (BCD) digits, low byte first, two digits to a byte. The waiting points are added to them in
// decimal and the status line draws the digits. The upper digit of the second byte is compared with the one kept from
// before to decide on an extra frog. The other player's score is exchanged with it when the players change over.
.label data__score_list = $87
.label data__prev_score_top_digit = $8A
// Position of each of the nine lanes in whole character columns, 0 to 49, indexed by lane number; move_next_lane steps
// it up or down by one in the lane's direction. An object of the lane stands at this column plus its own offset from
// the lane layout.
.label data__lane_col_list = $8B
// Position of each of the nine lanes within a character column, 0 to 3 in steps of two pixels, indexed by lane number
// and always counted in the direction the lane runs. move_next_lane steps it and copies it to idx__lane_object_shift
// for the drawing.
.label data__lane_shift_list = $94
// Offset of each of the five river lanes in the dive cycle of the turtles, added to cnt__turtle_dive_cycle to get the
// lane's dive stage. The reset sets the one of lane 1 to 8 and leaves the others at 0, so that lane dives out of step
// with lane 4, the other lane with turtles.
.label data__turtle_dive_offset_list = $9D
// Dive stage, 0 to 11, of the turtles in each of the five river lanes, indexed by lane number; the entry for lane 4 is
// data__lane_4_turtle_dive_stage, the next byte. draw_turtle_group stores it when it draws the lane, and
// check_frog_in_river loses a frog that is on a diving group at stage 9.
.label data__turtle_dive_stage_list = $A2
// Fifth and last entry of data__turtle_dive_stage_list, for river lane 4. Reached only through that table's lane index.
.label data__lane_4_turtle_dive_stage = $A6
// One byte for each of the five openings in the far bank, indexed by opening number 0 to 4 from the left.
// - 0: empty
// - 1: holds the bonus picture
// - 2: a crocodile is coming in; the opening can still be filled
// - $FE: the crocodile is all the way in
// - $FF: filled by a frog that got home
// A frog that gets there while the top bit is set is lost. The interrupt handler puts the bonus picture and the
// crocodile in and takes them out, the drawing routine picks the picture from the value, and all five are set to 0 when
// a round starts. The table is exchanged with the other player's when the players change over.
.label data__opening_state_list = $A7
.label data__round_layout_num = $AC
.label data__lane_speed_level = $AD
.label cnt__round = $AF
.label flag__is_sprite_3_allowed = $B0
.label cnt__turtle_dive_cycle = $B1
.label cnt__empty_opening = $B2
.label cnt__frogs_left = $B3
// Number of the opening that holds the bonus picture, $FF when there is none.
// No reset sets it, and it is 0 when the program starts, as if the first opening held the picture.
// cnt__bonus_picture_delay is 0 then too, so its countdown runs through 256 steps of 60 frames before that opening is
// emptied and the first real bonus picture can come. A frog that has filled the first opening by then is taken off the
// screen, and the opening is empty again although it has been counted.
.label data__bonus_opening_num = $B4
.label flag__was_sprite_1_enabled = $B6
.label data__sprite_3_start_x_pos = $B9
.label data__sprite_3_start_x_high_bit = $BA
.label data__sprite_3_turn_x_pos = $BB
.label data__sprite_3_turn_x_high_bit = $BC
.label data__sprite_3_upper_left_turn_x_pos = $BD
.label data__sprite_3_upper_left_turn_x_high_bit = $BE
.label data__sprite_3_upper_right_turn_x_pos = $BF
.label data__sprite_3_upper_right_turn_x_high_bit = $C0
.label data__sprite_3_move_direction = $C1
.label cnt__sprite_3_animation_delay = $C2
// High byte of the address the decruncher wrote to before the game started. The game does not use it.
.label data__decruncher_dst_hi = $FF
// End of the bit reader of the decruncher that unpacked the program into memory. The game never runs it.
// Notes:
// - The first instruction steps the address in the load after it back by one: the packed data was read from its end to
//   its start.
// - The start of the routine is what data__vic_register_save_list holds in the program file; the game overwrites it
//   with the registers.
.label unused_read_packed_byte = $0115
.label data__game_screen = $4400
.label data__status_line_player_char = $4404
.label data__status_line_frogs_char = $4417
.label state__frog_sprite_shape = $47F8
.label data__sprite_2_shape = $47FA
// names for one use of a cell whose other uses never share its value
.label ZERO_PAGE = $00
.label ptr__shift_src_lo = $04
.label ptr__shift_src_hi = $05
.label ptr__offset_dst_lo = $08
.label ptr__offset_dst_hi = $09
.label data__unused_voice_2_attack_decay = $0C
.label data__unused_voice_3_attack_decay = $13
.label temp__turtle_char = $27
.label cnt__mirror_row_bytes_left = $28
.label cnt__shifted_cols = $2B
.label cnt__bit_shifts_to_make = $2C
.label data__fill_value = $2D
.label data__shifted_block_len = $2D
.label temp__frog_new_x_pos = $2D
.label temp__lane_object_start_col = $2D
.label temp__lane_speed_row = $2D
.label temp__lane_x_pos = $2D
.label temp__saved_sprite_3_direction = $2D
.label temp__swapped_byte = $2D
