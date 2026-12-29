#importonce
// Graphics, text and music

.segment Resources1

//----------------------------------------------------------------------------------------------------------------------
// Second character set: 256 characters of 8 bytes, shown as multicolor text. The interrupt handler shows it from raster
// line 161 to line 252: the road and the bottom text row. The rest of the screen uses the first set, so the same
// character code can be a different picture in each part.
// All bytes are 0 in the program file: the start-up code builds the characters here. An index is a character code times
// 8 plus the pixel row.
//----------------------------------------------------------------------------------------------------------------------
data__second_char_set:
    .fill 2048, $00

.segment Resources2

//----------------------------------------------------------------------------------------------------------------------
// Nineteen characters of 8 bytes each. Set-up copies these and the first 28 of data__opening_picture_char_list in one
// go to the first character set, as codes 36 to 82.
// - 0 to 11: a crocodile without its head, in pairs: the upper half of a column and then the lower half
// - 12 and 13: plain water, the crocodile's last column
// - 14: bricks, for the middle bank
// - 15: a nearly solid block, for the far bank
// - 16 to 18: the left, middle and right of an empty opening in the far bank
//----------------------------------------------------------------------------------------------------------------------
data__river_and_bank_char_list:
    .import binary "../assets/charset-river-and-bank.bin"

.segment Resources3
#import "../assets/sprites-frog.asm"

.segment Resources4
#import "../assets/sprites-crocodile-and-snake.asm"
