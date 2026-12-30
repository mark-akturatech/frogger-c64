#importonce
.filenamespace common
// Code and data that several modules share

.segment Common1

//----------------------------------------------------------------------------------------------------------------------
// First character set, from the seventh row of character 18 to the last character, 255. The interrupt handler shows
// this set from raster line 252 to line 161 of the next frame: the status line, the far bank and the river.
// All bytes are 0 in the program file: the start-up code builds the characters here.
//----------------------------------------------------------------------------------------------------------------------
data__first_char_set_rest:
    .fill 1898, $00

.segment Common2

//----------------------------------------------------------------------------------------------------------------------
// Lane layouts: five sets of nine lanes, 8 bytes to a lane. data__lane_layout_addr_list holds the address of each set,
// and get_lane_layout finds the lane in it.
// - Byte 0: kind of the objects: 1 logs, 2 turtles, 3 road vehicles
// - Byte 1: their size: the middle pieces of a log, the turtles in a group, or the width of a vehicle in columns, the
//   blank one at its end included
// - Bytes 2 to 7: the positions of the objects in the lane, up to five in rising order, then 0. A position is the
//   column of the object's back end.
// Bit 7 of a position marks a special object: a crocodile in place of a log, or a group of turtles that dives.
// Later sets have fewer logs and turtles, and more vehicles in some lanes.
// Three sprites depend on these positions. The crocodile is always the first object of lane 0, in every set but the
// first; sprite 2 is its head and is off with the first set. Sprite 3, the snake, walks along the log at position 26 of
// lane 2, and sprite 1, the frog that earns a bonus, sits on the first log of lane 3; all five sets keep those two
// logs.
//----------------------------------------------------------------------------------------------------------------------
data__lane_layout_list:
    .byte OBJECT_LOG, 7, 2, 17, 32, 0, 0, 0
    .byte OBJECT_TURTLES, 2, 11, 26, diving_at(41), 0, 0, 0
    .byte OBJECT_LOG, 13, 1, 26, 0, 0, 0, 0
    .byte OBJECT_LOG, 5, 2, 20, 38, 0, 0, 0
    .byte OBJECT_TURTLES, 3, 16, diving_at(32), 48, 0, 0, 0
    .byte OBJECT_VEHICLE, VEHICLE_COLUMNS_LORRY, 25, 0, 0, 0, 0, 0
    .byte OBJECT_VEHICLE, VEHICLE_COLUMNS_OTHERS, 11, 31, 0, 0, 0, 0
    .byte OBJECT_VEHICLE, VEHICLE_COLUMNS_OTHERS, 14, 24, 34, 44, 0, 0
    .byte OBJECT_VEHICLE, VEHICLE_COLUMNS_OTHERS, 15, 25, 35, 45, 0, 0
    .byte OBJECT_LOG, 7, crocodile_at(2), 17, 32, 0, 0, 0
    .byte OBJECT_TURTLES, 2, 11, 21, diving_at(31), 0, 0, 0
    .byte OBJECT_LOG, 13, 26, 0, 0, 0, 0, 0
    .byte OBJECT_LOG, 5, 2, 20, 38, 0, 0, 0
    .byte OBJECT_TURTLES, 3, 16, diving_at(32), 0, 0, 0, 0
    .byte OBJECT_VEHICLE, VEHICLE_COLUMNS_LORRY, 15, 30, 0, 0, 0, 0
    .byte OBJECT_VEHICLE, VEHICLE_COLUMNS_OTHERS, 11, 31, 0, 0, 0, 0
    .byte OBJECT_VEHICLE, VEHICLE_COLUMNS_OTHERS, 14, 24, 34, 44, 0, 0
    .byte OBJECT_VEHICLE, VEHICLE_COLUMNS_OTHERS, 15, 25, 35, 45, 0, 0
    .byte OBJECT_LOG, 7, crocodile_at(2), 17, 0, 0, 0, 0
    .byte OBJECT_TURTLES, 2, 11, 21, diving_at(31), 0, 0, 0
    .byte OBJECT_LOG, 13, 26, 0, 0, 0, 0, 0
    .byte OBJECT_LOG, 5, 2, 20, 38, 0, 0, 0
    .byte OBJECT_TURTLES, 3, 16, diving_at(32), 0, 0, 0, 0
    .byte OBJECT_VEHICLE, VEHICLE_COLUMNS_LORRY, 15, 30, 0, 0, 0, 0
    .byte OBJECT_VEHICLE, VEHICLE_COLUMNS_OTHERS, 11, 31, 0, 0, 0, 0
    .byte OBJECT_VEHICLE, VEHICLE_COLUMNS_OTHERS, 4, 14, 24, 34, 44, 0
    .byte OBJECT_VEHICLE, VEHICLE_COLUMNS_OTHERS, 15, 25, 35, 45, 0, 0
    .byte OBJECT_LOG, 7, crocodile_at(2), 17, 0, 0, 0, 0
    .byte OBJECT_TURTLES, 2, 11, diving_at(31), 0, 0, 0, 0
    .byte OBJECT_LOG, 13, 26, 0, 0, 0, 0, 0
    .byte OBJECT_LOG, 5, 2, 20, 0, 0, 0, 0
    .byte OBJECT_TURTLES, 3, 16, diving_at(32), 0, 0, 0, 0
    .byte OBJECT_VEHICLE, VEHICLE_COLUMNS_LORRY, 1, 16, 31, 0, 0, 0
    .byte OBJECT_VEHICLE, VEHICLE_COLUMNS_OTHERS, 11, 21, 31, 0, 0, 0
    .byte OBJECT_VEHICLE, VEHICLE_COLUMNS_OTHERS, 14, 24, 34, 44, 0, 0
    .byte OBJECT_VEHICLE, VEHICLE_COLUMNS_OTHERS, 15, 25, 35, 45, 0, 0
    .byte OBJECT_LOG, 7, crocodile_at(2), 0, 0, 0, 0, 0
    .byte OBJECT_TURTLES, 2, 11, 26, diving_at(41), 0, 0, 0
    .byte OBJECT_LOG, 13, 26, 0, 0, 0, 0, 0
    .byte OBJECT_LOG, 5, 2, 20, 0, 0, 0, 0
    .byte OBJECT_TURTLES, 3, 16, diving_at(32), 0, 0, 0, 0
    .byte OBJECT_VEHICLE, VEHICLE_COLUMNS_LORRY, 15, 30, 0, 0, 0, 0
    .byte OBJECT_VEHICLE, VEHICLE_COLUMNS_OTHERS, 11, 21, 31, 0, 0, 0
    .byte OBJECT_VEHICLE, VEHICLE_COLUMNS_OTHERS, 4, 14, 24, 34, 44, 0
    .byte OBJECT_VEHICLE, VEHICLE_COLUMNS_OTHERS, 5, 15, 25, 35, 45, 0
