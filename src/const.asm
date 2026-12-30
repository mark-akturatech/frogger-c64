#importonce
// Named constants
.const BOTTOM_ROW_LETTERS = "AFLOSTWIMER=0123456789"
.const REVERSE_LETTERS = "@ABCDEFGHIJKLMNOPQRSTUVWXYZ[~]~~ !~#$%&'()*+,-./0123456789:;<=>?"
.const SCREEN_LETTERS = "@ABCDEFGHIJKLMNOPQRSTUVWXYZ[~]~~ !~#$%&'()*+,-./0123456789:;<=>?"
.const TOP_ROW_LETTERS = "UEFGIMORST 0123456789P"
.macro bottom_row_text(text) { .for (var i = 0; i < text.size(); i++) { .byte letter_code(BOTTOM_ROW_LETTERS, $33, text.charAt(i)) } }
.function chars_for_set(chars, set) { .return chars*16 + set }
.function crocodile_at(column) { .return POSITION_SPECIAL_MARK | column }
.function diving_at(column) { .return POSITION_SPECIAL_MARK | column }
.function lane_speed(step, delay) { .return step*16 + delay }
.function letter_code(letters, first, char) { .for (var i = 0; i < letters.size(); i++) { .if (letters.charAt(i) == char) { .return first + i } } .error "no such letter: " + char }
.macro reverse_text(text) { .for (var i = 0; i < text.size(); i++) { .byte letter_code(REVERSE_LETTERS, $80, text.charAt(i)) } }
.macro screen_text(text) { .for (var i = 0; i < text.size(); i++) { .byte letter_code(SCREEN_LETTERS, $00, text.charAt(i)) } }
.function shifted_diving_char(char, shift) { .return CHAR_DIVING_TURTLE_SHIFTED + (COLUMN_STEPS - 1 - shift)*LANE_ROWS*2*TURTLE_COLUMNS + char - CHAR_TURTLE_HALF_DIVED }
.function shifted_floating_char(char, shift) { .return CHAR_LOG_SHIFTED + (COLUMN_STEPS - 1 - shift)*LANE_ROWS*(LOG_PICTURE_COLUMNS + CROCODILE_PICTURE_COLUMNS) + char - CHAR_LOG }
.function shifted_left_char(char, shift) { .return CHAR_LEFT_VEHICLE_SHIFTED + (COLUMN_STEPS - 1 - shift)*LANE_ROWS*2*VEHICLE_COLUMNS_OTHERS + char - CHAR_RACING_CAR }
.function shifted_right_char(char, shift) { .return CHAR_RIGHT_VEHICLE_SHIFTED + (COLUMN_STEPS - 1 - shift)*LANE_ROWS*(VEHICLE_COLUMNS_LORRY + VEHICLE_COLUMNS_OTHERS) + char - CHAR_LORRY }
.function sustain_wave(sustain, wave) { .return sustain*16 + wave }
.macro top_row_text(text) { .for (var i = 0; i < text.size(); i++) { .byte letter_code(TOP_ROW_LETTERS, $53, text.charAt(i)) } }

// graphics block code values
.const GRAPHICS_LIST_END = $02

// the offset of a voice's registers in the SID
.const SID_VOICE_1 = 0
.const SID_VOICE_2 = 7

// sound
.const SOUND_FROG_MOVE = 0
.const SOUND_SPRITE_1_BONUS = 1
.const SOUND_OPENING_FILLED = 2
.const SOUND_FROG_LOST_IN_RIVER = 3
.const SOUND_FROG_LOST = 4
.const SOUND_TIME_WARNING = 5
.const SOUND_GAME_OVER = 6
.const SOUND_ROUND_COMPLETE = 7
.const SOUND_GAME_OR_ROUND_START = 8

// how many entries the tables have
.const CHARACTER_COUNT = 22
.const OPENING_COUNT = 5

// kinds of object in a lane, byte 0 of a lane layout
.const OBJECT_LOG = 1
.const OBJECT_TURTLES = 2
.const OBJECT_VEHICLE = 3

// parts of an object position in a lane layout: the mark of a crocodile or a diving group, and the column
.const POSITION_SPECIAL_MARK = $80
.const POSITION_COLUMN_MASK = $7F

// what state__round says is to be done
.const ROUND_DUE = $00
.const ROUND_RUNNING = $01
.const ROUND_ROAD_TO_DRAW = $FE
.const ROUND_RIVER_TO_CLEAR = $FF

// states of an opening in the far bank
.const OPENING_EMPTY = $00
.const OPENING_BONUS = $01
.const OPENING_CROCODILE_COMING = $02
.const OPENING_CROCODILE_IN = $FE
.const OPENING_FILLED = $FF

// opening number that stands for no opening
.const NO_OPENING = $FF

// shapes of the sprites, as the sprite pointers hold them
.const SHAPE_FROG_UP = 96
.const SHAPE_FROG_RIGHT = 97
.const SHAPE_FROG_MOVE_UP = 98
.const SHAPE_FROG_MOVE_RIGHT = 99
.const SHAPE_SKULL = 100
.const SHAPE_BONUS_SINGLE = 101
.const SHAPE_BONUS_DOUBLE = 102
.const SHAPE_CROCODILE_MOUTH_OPEN = 103
.const SHAPE_CROCODILE_MOUTH_CLOSED = 104
.const SHAPE_SNAKE_RIGHT = 105
.const SHAPE_SNAKE_RIGHT_NEXT = 106
.const SHAPE_FROG_LOST = 107
.const SHAPE_FROG_LOST_NEXT = 108
.const SHAPE_FROG_LOST_IN_RIVER = 109
.const SHAPE_FROG_LOST_IN_RIVER_NEXT = 110
.const SHAPE_FROG_DOWN = 111
.const SHAPE_FROG_LEFT = 112
.const SHAPE_FROG_MOVE_DOWN = 113
.const SHAPE_FROG_MOVE_LEFT = 114
.const SHAPE_SNAKE_LEFT = 115
.const SHAPE_SNAKE_LEFT_NEXT = 116

// bit of each sprite in the registers that have one bit for a sprite
.const SPRITE_BIT_FROG = $01
.const SPRITE_BIT_BONUS_FROG = $02
.const SPRITE_BIT_CROCODILE_HEAD = $04
.const SPRITE_BIT_SNAKE = $08
.const SPRITE_BIT_UNUSED = $10

// raster lines of the two parts of the interrupt handler
.const IRQ_LINE_RULES_PART = 161
.const IRQ_LINE_LANES_PART = 252

// function keys, as the row byte of their keyboard column reads when only that key is down
.const F1_KEY = $EF
.const F3_KEY = $DF
.const F5_KEY = $BF

// fire button bit of the joystick, 0 when pressed
.const JOYSTICK_FIRE_BUTTON = $10

// value of the pause switch while the game is paused
.const PAUSE_SWITCH_ON = $0F

// volume at which the sounds play
.const VOLUME_FULL = 15

// direction of a move of the frog
.const DIRECTION_UP = $01
.const DIRECTION_DOWN = $02
.const DIRECTION_LEFT = $04
.const DIRECTION_RIGHT = $08

// step counts of a move of the frog: at its start, and held while a lane carries the frog
.const MOVE_STEPS_START = 15
.const MOVE_STEPS_CARRIED = 2

// frames the frog is out of play, and the counts at which a lost frog changes its shape
.const OUT_OF_PLAY_LOST = 90
.const OUT_OF_PLAY_SECOND_SHAPE = 65
.const OUT_OF_PLAY_LAST_SHAPE = 40
.const OUT_OF_PLAY_HOME = 5
.const OUT_OF_PLAY_NO_GAME = 255

// units of time for one frog: at the start, and when the warning sounds
.const TIME_AT_START = 30
.const TIME_AT_WARNING = 5

// frames the time bonus stays on the bottom row after a frog fills an opening
.const HOME_DELAY_START = 96

// time the bonus picture stays in an opening, in steps of 60 frames
.const BONUS_PICTURE_DELAY = 4

// time each picture of the crocodile stays in an opening, in steps of 60 frames, less one
.const CROCODILE_DELAY_COMING = 2
.const CROCODILE_DELAY_IN = 4

// highest chance number, of 1 to 30, that lets an event happen
.const CHANCE_OPENING_PICTURE = 5
.const CHANCE_SNAKE_ROW_CHANGE = 16

// dive of the turtles: frames in a step, steps in a cycle, and the first stage of each shape
.const DIVE_STEP_FRAMES = 30
.const DIVE_CYCLE_STEPS = 12
.const DIVE_STAGE_GOING_DOWN = 7
.const DIVE_STAGE_UNDER_WATER = 9
.const DIVE_STAGE_COMING_UP = 10

// count of frogs, the one in play included
.const FROGS_AT_START = 5
.const FROGS_AT_MOST = 9

// points in decimal digits, ten points to a unit; each bonus pays one unit more, from the carry
.const POINTS_NEW_ROW = $01
.const POINTS_TIME_UNIT = $02
.const POINTS_OPENING = $05
.const POINTS_SINGLE_BONUS = $14
.const POINTS_DOUBLE_BONUS = $28

// layout sets of the rounds: the first with the crocodile, with the snake and before play, and their number
.const LAYOUT_WITHOUT_CROCODILE = 0
.const LAYOUT_FIRST_CROCODILE = 1
.const LAYOUT_FIRST_SNAKE = 2
.const LAYOUT_BEFORE_PLAY = 3
.const LAYOUT_SET_COUNT = 5

// speed levels of the rounds for each speed setting
.const SPEED_LEVEL_COUNT = 3

// lanes with a part of their own, counted from the top
.const LANE_CROCODILE = 0
.const LANE_SNAKE = 2
.const LANE_BONUS_FROG = 3
.const LANE_FIRST_ROAD = 5
.const LANE_LAST = 8

// rows of the frog that are no lane, counted from the top river lane
.const ROW_MIDDLE_BANK = 5
.const ROW_START_BANK = 10

// columns round a lane and across the screen, rows of the river and of the road, steps in a column and pixels in a step
.const LANE_COLUMNS = 50
.const SCREEN_COLUMNS = 40
.const COLUMN_STEPS = 4
.const RIVER_ROWS = 10
.const ROAD_ROWS = 8
.const STEP_PIXELS = 2

// columns of the two ends of a log
.const LOG_LEFT_COLUMNS = 2
.const LOG_RIGHT_COLUMNS = 3

// columns of each end and of the middle of a crocodile
.const CROCODILE_END_COLUMNS = 3
.const CROCODILE_MIDDLE_COLUMNS = 4

// columns of one turtle, the blank one beside it included
.const TURTLE_COLUMNS = 4

// columns of an opening in the far bank and of the bank between two openings
.const OPENING_COLUMNS = 3
.const BANK_COLUMNS = 5

// columns of the status line: the last score digit drawn and the start of the TIME bar
.const STATUS_COLUMN_SCORE_END = 12
.const STATUS_COLUMN_TIME_BAR = 32

// characters of the first set, shown down to the river: the first code of each picture and of its shifted copies
.const CHAR_TURTLE = $00
.const CHAR_WATER = $07
.const CHAR_TURTLE_HALF_DIVED = $08
.const CHAR_TURTLE_DIVED = $10
.const CHAR_LOG = $18
.const CHAR_CROCODILE = $24
.const CHAR_BRICKS = $32
.const CHAR_FAR_BANK = $33
.const CHAR_OPENING_EMPTY = $34
.const CHAR_OPENING_FILLED = $37
.const CHAR_OPENING_BONUS = $3D
.const CHAR_CROCODILE_COMING = $43
.const CHAR_CROCODILE_IN = $49
.const CHAR_TIME_BAR_FULL = $4F
.const CHAR_TIME_BAR_QUARTER = $52
.const CHAR_TOP_BLANK = $5D
.const CHAR_TOP_DIGIT_ZERO = $5E
.const CHAR_TURTLE_SHIFTED = $69
.const CHAR_DIVING_TURTLE_SHIFTED = $81
.const CHAR_LOG_SHIFTED = $B1

// characters of the second set, shown from the road down: first codes, as for the first set
.const CHAR_LORRY = $00
.const CHAR_ROAD = $11
.const CHAR_BULLDOZER = $12
.const CHAR_RACING_CAR = $1C
.const CHAR_CAR = $26
.const CHAR_BOTTOM_ROWS = $31
.const CHAR_BOTTOM_DIGIT_ZERO = $3F
.const CHAR_RIGHT_VEHICLE_SHIFTED = $49
.const CHAR_LEFT_VEHICLE_SHIFTED = $9D

// green for the pictures in the openings, for multicolor and for hires cells
.const PICTURE_COLOR_MULTICOLOR = $0D
.const PICTURE_COLOR_HIRES = $05

// y positions of the frog: the highest and lowest it may have, and the first of each zone between them
.const FROG_Y_FAR_BANK = 56
.const FROG_Y_RIVER = 72
.const FROG_Y_MIDDLE_BANK = 152
.const FROG_Y_ROAD = 168
.const FROG_Y_START_BANK = 232

// x positions of the frog: its start, its limits and where it is lost; right ones are low bytes, with bit 8 set
.const FROG_X_LEFT_STOP = 17
.const FROG_X_LEFT_LOST = 20
.const FROG_X_RIGHT_LOST = 68
.const FROG_X_RIGHT_STOP = 71
.const FROG_X_START = 160

// y positions of the two rows of the snake
.const SNAKE_Y_UPPER_ROW = 104
.const SNAKE_Y_LOWER_ROW = 152

// low byte of the first x position past the right edge, where the snake may appear, change its row or turn
.const SNAKE_X_OUT_OF_SIGHT = 90

// calls between two shapes of the snake
.const SNAKE_SHAPE_DELAY = 12

// direction of the snake when it goes right; 0 is left
.const SNAKE_MOVES_RIGHT = 1

// low byte of the last x position of a sprite before it wraps to 0
.const SPRITE_X_LAST = $8F

// what the shared set-up code prepares, given in X
.const SETUP_NEW_GAME = 0
.const SETUP_BEFORE_PLAY = 1

// what is done with the game state of the waiting player, given in X
.const STATE_SWAP = 0
.const STATE_SAVE = 1

// sizes of the sets that are swapped or cleared, in bytes
.const SIZE_SCORE_SET = 4
.const SIZE_SPRITE_REGISTER_SET = 21
.const SIZE_GAME_VARIABLES = 59
.const SIZE_GAME_STATE_SET = 60

// sizes of graphics in bytes, and how many characters and sprite shapes set-up copies as they are
.const GRAPHICS_SIZE_CHAR = 8
.const GRAPHICS_SIZE_CHAR_PAIR = 16
.const GRAPHICS_SIZE_SPRITE = 64
.const GRAPHICS_COUNT_RIVER_CHARS = 47
.const GRAPHICS_COUNT_BOTTOM_CHARS = 3
.const GRAPHICS_COUNT_STORED_SPRITES = 15

// shifted copies set-up makes of each block of moving graphics
.const SHIFTED_COPY_COUNT = 3

// parts of the data of a sound: its end mark, the two parts of its first byte, the low bits of a note
.const SOUND_END_MARK = $FF
.const SOUND_NOTE_IS_HIGH_BYTE = $80
.const SOUND_STEP_FRAMES_MASK = $7F
.const SOUND_NOTE_LOW_BITS_MASK = $C0

// columns of characters built for a log and a crocodile: one middle piece each, and the blank column
.const LOG_PICTURE_COLUMNS = 6
.const CROCODILE_PICTURE_COLUMNS = 7

// columns of the road vehicles, the blank one at the end included
.const VEHICLE_COLUMNS_LORRY = 9
.const VEHICLE_COLUMNS_OTHERS = 5

// screen rows of a lane, which is also the number of characters in each column of an object
.const LANE_ROWS = 2

// lanes of the river and the road together, and bytes in the layout of one lane
.const LANE_COUNT = 9
.const LANE_LAYOUT_SIZE = 8

// direction of a lane
.const LANE_RUNS_LEFT = 0
.const LANE_RUNS_RIGHT = 1

// widths and offsets in the check of the frog in the river, in steps of two pixels
.const TURTLE_GROUP_GAP = 4
.const LOG_ENDS_WIDTH = 18
.const FROG_MIDDLE_OFFSET = 6

// x positions of the frog that fit an opening: the first, how many, and the distance to the next opening
.const OPENING_X_FIRST = 42
.const OPENING_X_WIDTH = 14
.const OPENING_X_SPACING = 64

// bytes in a row of a sprite shape and in its whole picture, and bits in a byte
.const SPRITE_ROW_BYTES = 3
.const SPRITE_PICTURE_BYTES = 63
.const BITS_IN_BYTE = 8

// bit that comes back into the first column of a picture when it is rotated left or right
.const WRAPPED_BIT_LEFT = $01
.const WRAPPED_BIT_RIGHT = $80

// four pixels in the color of the water, for the blank characters of the first set
.const WATER_PIXELS = $55

// high byte of the address of the character ROM
.const CHAR_ROM_PAGE = $D0

// character set a group of graphics goes to
.const CHAR_SET_SECOND = 0
.const CHAR_SET_FIRST = 1

// cells in each strip that set-up draws, two rows and two cells: the far bank, the middle bank and the bottom rows
.const BANK_STRIP_CELLS = 82

// parts of the status line in columns: the text, and the TIME bar after it
.const STATUS_TEXT_COLUMNS = 32
.const TIME_BAR_COLUMNS = 8

// characters in the texts of the bottom row
.const TEXT_LENGTH_ROUND = 2
.const TEXT_LENGTH_SPEED = 4
.const TEXT_LENGTH_TIMER = 5
.const TEXT_LENGTH_TIMER_COVER = 8

// bytes of the score, two decimal digits in each
.const SCORE_BYTES = 2

// bit of a cell's color that shows the cell in multicolor
.const MULTICOLOR_CELL = $08

// end of a list
.const END_OF_LIST = 0

// where the sprites that ride on a lane are when a game starts
.const BONUS_FROG_X_START = 50
.const BONUS_FROG_Y = 121
.const CROCODILE_HEAD_X_START = 109
.const CROCODILE_HEAD_Y = 74

// x position near the left edge below which the bonus frog is switched on
.const BONUS_FROG_X_SWITCH_ON_END = 15

// x positions where the snake turns or starts; all but the upper left one are low bytes, with bit 8 set
.const SNAKE_X_UPPER_LEFT_TURN = 208
.const SNAKE_X_UPPER_RIGHT_TURN = 90
.const SNAKE_X_LOWER_START = 130

// bytes at the start of a sound: before the voice bytes, and one voice byte for each voice
.const SOUND_HEADER_SIZE = 2
.const SOUND_VOICE_COUNT = 3

// waveform of a voice, as the low half of its voice byte has it
.const WAVE_PULSE = 4

// notes of the tunes: the frequency divided by 64, for the clock of an NTSC machine
.const NOTE_REST = 0
.const NOTE_C3 = 34
.const NOTE_D3 = 38
.const NOTE_E_FLAT_3 = 40
.const NOTE_E3 = 42
.const NOTE_F3 = 45
.const NOTE_G3 = 50
.const NOTE_A3 = 56
.const NOTE_B_FLAT_3 = 60
.const NOTE_C4 = 67
.const NOTE_D4 = 75
.const NOTE_E4 = 85
.const NOTE_F4 = 89
.const NOTE_G4 = 100
.const NOTE_A4 = 113
.const NOTE_B_FLAT_4 = 119
.const NOTE_B4 = 127
.const NOTE_C5 = 134
.const NOTE_D5 = 150
.const NOTE_E5 = 169
