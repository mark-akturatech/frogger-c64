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
#import "../assets/charset.asm"
#import "../assets/sprites.asm"
