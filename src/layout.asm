#importonce
// Where each piece lies in memory
//
// Pieces follow one another; one with a start address must stay there, for the reason
// beside it. Code may grow: the pieces behind it move up into the next free bytes.
// The assembler reports an overlap when there are too few.

.segmentdef Common1 [start=$4896]                    // data__first_char_set_rest; fixed: the VIC reads characters here
.segmentdef Resources1 [start=$5000]                 // data__second_char_set; fixed: the VIC reads characters here
.segmentdef Lanes1 [start=$5D40]                     // data__lane_screen_addr_list; behind memory the program fills itself
.segmentdef GameFlow1 [startAfter="Lanes1"]          // data__screen_color_run_list
.segmentdef Lanes2 [startAfter="GameFlow1"]          // data__lane_layout_addr_list
.segmentdef GameFlow2 [startAfter="Lanes2"]          // data__graphics_block_list
.segmentdef Display1 [startAfter="GameFlow2"]        // txt__fast
.segmentdef GameFlow3 [startAfter="Display1"]        // data__text_char_code_list
.segmentdef Lanes3 [startAfter="GameFlow3"]          // data__swimming_turtle_first_char_list
.segmentdef Frog1 [startAfter="Lanes3"]              // data__opening_x_pos_list
.segmentdef Common2 [startAfter="Frog1"]             // data__lane_layout_list
.segmentdef Resources2 [startAfter="Common2"]        // data__turtle_char_list
.segmentdef GameFlow4 [startAfter="Resources2"]      // start_program
.segmentdef Frog2 [startAfter="GameFlow4"]           // move_frog_up
.segmentdef GraphicsSetup1 [startAfter="Frog2"]      // fill_runs_with_gaps
.segmentdef GameFlow5 [startAfter="GraphicsSetup1"]  // start_next_round
.segmentdef Display2 [startAfter="GameFlow5"]        // clear_river
.segmentdef Lanes4 [startAfter="Display2"]           // draw_lane_objects
.segmentdef Display3 [startAfter="Lanes4"]           // draw_empty_opening
.segmentdef GraphicsSetup2 [startAfter="Display3"]   // make_shifted_graphics
.segmentdef GameFlow6 [startAfter="GraphicsSetup2"]  // clear_game_variables
.segmentdef GraphicsSetup3 [startAfter="GameFlow6"]  // mirror_sprite_shape
.segmentdef GameFlow7 [startAfter="GraphicsSetup3"]  // reset_game_before_play
.segmentdef Frog3 [startAfter="GameFlow7"]           // place_frog_at_start
.segmentdef Display4 [startAfter="Frog3"]            // draw_status_lines
.segmentdef Frog4 [startAfter="Display4"]            // check_frog_lost_or_home
.segmentdef Lanes5 [startAfter="Frog4"]              // get_lane_speed
.segmentdef Sound1 [startAfter="Lanes5"]             // start_sound
.segmentdef Display5 [startAfter="Sound1"]           // choose_next_opening
.segmentdef GameFlow8 [startAfter="Display5"]        // take_chance
.segmentdef Lanes6 [startAfter="GameFlow8"]          // move_sprite_with_lane
.segmentdef GameFlow9 [startAfter="Lanes6"]          // swap_or_save_game_state
.segmentdef Lanes7 [startAfter="GameFlow9"]          // get_lane_layout
.segmentdef Sound2 [startAfter="Lanes7"]             // ptr__snd__sound_list

// the program: every piece in one file
.var SEGMENTS = ""
.eval SEGMENTS += "Common1,Resources1,Lanes1,GameFlow1,Lanes2,GameFlow2,"
.eval SEGMENTS += "Display1,GameFlow3,Lanes3,Frog1,Common2,Resources2,"
.eval SEGMENTS += "GameFlow4,Frog2,GraphicsSetup1,GameFlow5,Display2,Lanes4,"
.eval SEGMENTS += "Display3,GraphicsSetup2,GameFlow6,GraphicsSetup3,GameFlow7,"
.eval SEGMENTS += "Frog3,Display4,Frog4,Lanes5,Sound1,Display5,GameFlow8,"
.eval SEGMENTS += "Lanes6,GameFlow9,Lanes7,Sound2"
#if !RUN
*=$4896
.segmentout [segments=SEGMENTS]
#endif
