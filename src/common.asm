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
    .byte $01,$07,$02,$11,$20,$00,$00,$00
    .byte $02,$02,$0B,$1A,$A9,$00,$00,$00
    .byte $01,$0D,$01,$1A,$00,$00,$00,$00
    .byte $01,$05,$02,$14,$26,$00,$00,$00
    .byte $02,$03,$10,$A0,$30,$00,$00,$00
    .byte $03,$09,$19,$00,$00,$00,$00,$00
    .byte $03,$05,$0B,$1F,$00,$00,$00,$00
    .byte $03,$05,$0E,$18,$22,$2C,$00,$00
    .byte $03,$05,$0F,$19,$23,$2D,$00,$00
    .byte $01,$07,$82,$11,$20,$00,$00,$00
    .byte $02,$02,$0B,$15,$9F,$00,$00,$00
    .byte $01,$0D,$1A,$00,$00,$00,$00,$00
    .byte $01,$05,$02,$14,$26,$00,$00,$00
    .byte $02,$03,$10,$A0,$00,$00,$00,$00
    .byte $03,$09,$0F,$1E,$00,$00,$00,$00
    .byte $03,$05,$0B,$1F,$00,$00,$00,$00
    .byte $03,$05,$0E,$18,$22,$2C,$00,$00
    .byte $03,$05,$0F,$19,$23,$2D,$00,$00
    .byte $01,$07,$82,$11,$00,$00,$00,$00
    .byte $02,$02,$0B,$15,$9F,$00,$00,$00
    .byte $01,$0D,$1A,$00,$00,$00,$00,$00
    .byte $01,$05,$02,$14,$26,$00,$00,$00
    .byte $02,$03,$10,$A0,$00,$00,$00,$00
    .byte $03,$09,$0F,$1E,$00,$00,$00,$00
    .byte $03,$05,$0B,$1F,$00,$00,$00,$00
    .byte $03,$05,$04,$0E,$18,$22,$2C,$00
    .byte $03,$05,$0F,$19,$23,$2D,$00,$00
    .byte $01,$07,$82,$11,$00,$00,$00,$00
    .byte $02,$02,$0B,$9F,$00,$00,$00,$00
    .byte $01,$0D,$1A,$00,$00,$00,$00,$00
    .byte $01,$05,$02,$14,$00,$00,$00,$00
    .byte $02,$03,$10,$A0,$00,$00,$00,$00
    .byte $03,$09,$01,$10,$1F,$00,$00,$00
    .byte $03,$05,$0B,$15,$1F,$00,$00,$00
    .byte $03,$05,$0E,$18,$22,$2C,$00,$00
    .byte $03,$05,$0F,$19,$23,$2D,$00,$00
    .byte $01,$07,$82,$00,$00,$00,$00,$00
    .byte $02,$02,$0B,$1A,$A9,$00,$00,$00
    .byte $01,$0D,$1A,$00,$00,$00,$00,$00
    .byte $01,$05,$02,$14,$00,$00,$00,$00
    .byte $02,$03,$10,$A0,$00,$00,$00,$00
    .byte $03,$09,$0F,$1E,$00,$00,$00,$00
    .byte $03,$05,$0B,$15,$1F,$00,$00,$00
    .byte $03,$05,$04,$0E,$18,$22,$2C,$00
    .byte $03,$05,$05,$0F,$19,$23,$2D,$00

//----------------------------------------------------------------------------------------------------------------------
// Multicolor characters of the turtles, 8 bytes each: the upper of their two screen rows, three characters to a
// picture. Set-up copies each picture into the first character set with an upside-down copy as the lower row;
// data__graphics_block_list holds the address of each.
// - Characters 0 to 2 and 3 to 5: a swimming turtle, two pictures
// - Characters 6 and 7: the first two of the three of a turtle half under water
// The third one and the turtle that is fully under water follow in data__turtle_char_rest_list.
//----------------------------------------------------------------------------------------------------------------------
data__turtle_char_list:
    .byte $55,$95,$A5,$65,$E5,$F5,$FD,$FD
    .byte $55,$56,$55,$BF,$FF,$FF,$FF,$FF
    .byte $55,$59,$69,$56,$56,$57,$A7,$AA
    .byte $55,$56,$5A,$65,$E5,$F5,$FD,$FD
    .byte $55,$69,$65,$BF,$FF,$FF,$FF,$FF
    .byte $55,$55,$55,$55,$55,$57,$A7,$AA
    .byte $55,$55,$55,$55,$55,$D5,$F5,$F5
    .byte $55,$55,$55,$7D,$7D,$FF,$FF,$FF

//----------------------------------------------------------------------------------------------------------------------
// Multicolor characters of 8 bytes each, top row first, which continue data__turtle_char_list. Set-up copies them into
// the first character set with an upside-down copy as the lower screen row; data__graphics_block_list holds the address
// of each picture.
// - Character 0: the last of the three of a turtle half under water
// - Characters 1 to 3: a turtle fully under water
//----------------------------------------------------------------------------------------------------------------------
data__turtle_char_rest_list:
    .byte $55,$55,$55,$55,$55,$55,$55,$55,$55,$55,$55,$55,$55,$55,$51,$55
    .byte $55,$41,$55,$55,$41,$55,$55,$55,$55,$55,$55,$55,$55,$55,$45,$55

//----------------------------------------------------------------------------------------------------------------------
// Multicolor characters of a log, 8 bytes each: the upper of its two screen rows. Set-up copies them as one group into
// the first character set with an upside-down copy as the lower row.
// - 0: the left end
// - 1 to 3: middle pieces; draw_log repeats the second one to make a log longer
// - 4: the right end
//----------------------------------------------------------------------------------------------------------------------
data__log_char_list:
    .byte $55,$56,$5A,$5A,$6A,$6A,$6F,$6A
    .byte $55,$A6,$EA,$EA,$BA,$AA,$AF,$AA
    .byte $55,$A6,$EA,$EA,$BA,$AA,$AF,$AA
    .byte $55,$9A,$AA,$AA,$FB,$AB,$AF,$AB
    .byte $55,$B5,$FD,$FD,$EF,$AB,$AB,$BB

//----------------------------------------------------------------------------------------------------------------------
// Characters of the four road vehicles, 8 bytes each: the upper of their two screen rows. Set-up copies each vehicle
// into the second character set with an upside-down copy as the lower row; data__graphics_block_list holds the address
// of each vehicle.
// - Characters 0 to 7: a lorry with its cab at the right, for lane 5
// - Characters 8 to 11: a racing car, for lane 6
// - Characters 12 to 15: a bulldozer with its blade at the right, for lane 7
// - Characters 16 to 19: a car, for lane 8
//----------------------------------------------------------------------------------------------------------------------
data__road_vehicle_shape_list:
    .byte $00,$00,$0A,$0A,$FF,$FF,$FF,$FF
    .byte $00,$00,$A0,$A0,$FF,$FF,$FF,$FF
    .byte $00,$00,$00,$00,$FF,$FF,$FF,$FF
    .byte $00,$00,$00,$00,$FF,$FF,$FF,$FF
    .byte $00,$00,$02,$02,$FF,$FF,$FF,$FF
    .byte $00,$00,$A8,$A8,$FF,$FF,$FF,$FF
    .byte $00,$00,$02,$0F,$CF,$CF,$DF,$DF
    .byte $00,$00,$80,$F0,$F4,$F4,$F4,$F4
    .byte $00,$AA,$AA,$AA,$28,$FC,$5F,$EF
    .byte $00,$00,$00,$00,$00,$FF,$FD,$FE
    .byte $00,$00,$AA,$AA,$A8,$FF,$F7,$DF
    .byte $00,$00,$02,$02,$00,$0F,$3F,$FF
    .byte $00,$0B,$0B,$03,$03,$0F,$3F,$3F
    .byte $00,$BB,$BB,$CF,$CF,$FF,$F7,$F5
    .byte $00,$80,$80,$00,$01,$FD,$FC,$7C
    .byte $00,$3C,$30,$7C,$70,$3C,$30,$3C
    .byte $00,$00,$80,$80,$F0,$F0,$74,$70
    .byte $00,$00,$0A,$0A,$7F,$FF,$F5,$F5
    .byte $00,$00,$80,$80,$FD,$FF,$DF,$DF
    .byte $00,$00,$02,$02,$07,$1F,$1F,$1F
