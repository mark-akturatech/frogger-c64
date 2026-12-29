#importonce
.filenamespace game_flow
//----------------------------------------------------------------------------------------------------------------------
// Interrupt handler and game flow
// Runs the game from the raster interrupt and steps it from the reset before play to a new game, a new round and a
// change of player. The main line only sets up and then idles in a jump to itself.
//----------------------------------------------------------------------------------------------------------------------

.segment GameFlow1

//----------------------------------------------------------------------------------------------------------------------
// Colors of the whole screen, packed as runs. Each entry is two bytes: the number of cells, then the color RAM value
// for them. A count of 0 ends the list.
// The 13 runs add up to 1000 cells, one screen of 25 rows of 40: the top status row is 32 white cells and 8 red ones,
// and every later run covers two whole rows (one covers four).
// Color values of 8 and above show the cell in multicolor with the color of the value less 8; 1, 2 and 5 are plain
// high-resolution colors.
// The start-up code reads the list one entry at a time and passes each to the routine that fills the runs.
//----------------------------------------------------------------------------------------------------------------------
data__screen_color_run_list:
    .byte $20,$01,$08,$02,$50,$0D,$50,$0F,$50,$0D,$A0,$0F,$50,$0D,$50,$0A
    .byte $50,$09,$50,$0C,$50,$0F,$50,$0A,$50,$05,$00

.segment GameFlow2

//----------------------------------------------------------------------------------------------------------------------
// Nine groups of characters for set-up to copy into the character sets, and a closing entry; 3 bytes each.
// - Bytes 0 and 1: address of the group's first byte, low byte first.
// - Byte 2, high four bits: the number of characters, 8 bytes each.
// - Byte 2, low four bits: the character set the group goes to, 1 for the first and 0 for the second. The last entry
//   has 2 here, which ends the list.
// The groups in order are the second picture of a swimming turtle, the first picture, the half-dived turtle, the dived
// turtle, the log, and the road vehicles of kinds 0, 2, 1 and 3. The first group goes to the 64 bytes before the first
// set, because only its shifted copies are shown. The vehicles that run right, kinds 0 and 2, come before the two that
// run left, so that each pair can be shifted as one block.
// The start-up code reads the list one byte at a time with X.
//----------------------------------------------------------------------------------------------------------------------
data__graphics_block_list:
    .word common.data__turtle_char_list+$18
    .byte $31
    .word common.data__turtle_char_list
    .byte $31
    .word common.data__turtle_char_list+$30
    .byte $31
    .word common.data__turtle_char_rest_list+8
    .byte $31
    .word common.data__log_char_list
    .byte $51
    .word common.data__road_vehicle_shape_list
    .byte $80
    .word common.data__road_vehicle_shape_list+$60
    .byte $40
    .word common.data__road_vehicle_shape_list+$40
    .byte $40
    .word common.data__road_vehicle_shape_list+$80
    .byte $40,$00,$00,$02

//----------------------------------------------------------------------------------------------------------------------
// First 32 characters of the status line in the top screen row, copied there by the start-up code; an index is the
// screen column.
// The codes belong to the first character set, where set-up puts the characters of data__text_char_code_list in order
// from code $53: U E F G I M O R S T, a blank ($5D), the digits from 0 ($5E) and P ($68).
// Columns 4-7 read 1 UP, columns 9-13 the score 00000, columns 17-21 FROGS, column 23 the count of frogs (5) and
// columns 27-30 TIME.
// The last 8 columns of the row, where the time bar is, are not part of this data.
//----------------------------------------------------------------------------------------------------------------------
data__status_line_char_list:
    .byte $5D,$5D,$5D,$5D,$5F,$5D,$53,$68,$5D,$5E,$5E,$5E,$5E,$5E,$5D,$5D
    .byte $5D,$55,$5A,$59,$56,$5B,$5D,$63,$5D,$5D,$5D,$5C,$57,$58,$54,$5D

.segment GameFlow3

//----------------------------------------------------------------------------------------------------------------------
// Screen codes of 22 plain characters, one byte each: U E F G I M O R S T, space, the digits 0 to 9, then P.
// Set-up reads the list from index 0 to 21 and copies the shape of each from the character ROM to the end of the first
// character set.
// The letters are those of 1 UP, FROGS and TIME in the status line.
//----------------------------------------------------------------------------------------------------------------------
data__text_char_code_list:
    .byte $15,$05,$06,$07,$09,$0D,$0F,$12,$13,$14,$20,$30,$31,$32,$33,$34
    .byte $35,$36,$37,$38,$39,$10

//----------------------------------------------------------------------------------------------------------------------
// Screen codes of 22 reversed characters (bit 7 set), one byte each: A F L O S T W I M E R, the equals sign, then the
// digits 0 to 9.
// Set-up reads the list from index 0 to 21 and copies the shape of each from the character ROM to the end of the second
// character set.
// The characters are those of Fast, Slow, Timer and R= with its number in the bottom row.
//----------------------------------------------------------------------------------------------------------------------
data__reverse_text_char_code_list:
    .byte $81,$86,$8C,$8F,$93,$94,$97,$89,$8D,$85,$92,$BD,$B0,$B1,$B2,$B3
    .byte $B4,$B5,$B6,$B7,$B8,$B9

.segment GameFlow4

//----------------------------------------------------------------------------------------------------------------------
// Thirty characters of 8 bytes each. Set-up copies the first 28, together with data__river_and_bank_char_list before
// them, to the first character set, and the last three to the second set.
// - 0 to 23: four pictures for an opening in the far bank, 6 characters each, a column at a time: a frog that got home,
//   a bonus, and a crocodile coming in and all the way in
// - 24 to 27: a full, three-quarter, half and quarter piece of the TIME bar
// - 28: a solid block, for the bottom two rows
// - 29: bricks, for the middle bank
// The bricks have the code 50 in both sets, because the screen changes from one set to the other in the middle bank.
// Character 27 goes to the second set only to fill the code that puts them there.
//----------------------------------------------------------------------------------------------------------------------
data__opening_picture_char_list:
    .byte $FF,$CF,$FC,$31,$F7,$C6,$07,$03
    .byte $7B,$79,$7D,$7F,$3F,$3D,$1F,$0F
    .byte $FF,$C3,$00,$81,$E7,$66,$FF,$FF
    .byte $BD,$C3,$FF,$FF,$FF,$C3,$C3,$C3
    .byte $FF,$F3,$3F,$8C,$EF,$63,$E0,$C0
    .byte $DE,$9E,$BE,$FE,$FC,$BC,$F8,$F0
    .byte $FF,$EF,$FC,$B0,$F0,$C0,$01,$09
    .byte $1A,$2A,$1A,$09,$00,$00,$00,$00
    .byte $FF,$C3,$00,$05,$15,$55,$55,$5A
    .byte $AA,$AA,$5A,$55,$55,$15,$05,$00
    .byte $FF,$FB,$3F,$4F,$4F,$43,$00,$00
    .byte $80,$80,$00,$00,$40,$40,$40,$00
    .byte $FF,$EF,$FC,$B0,$F0,$C0,$00,$00
    .byte $00,$80,$AA,$AA,$55,$AA,$00,$00
    .byte $FF,$C3,$00,$00,$00,$00,$00,$00
    .byte $08,$26,$AA,$AA,$55,$AA,$0A,$00
    .byte $FF,$FB,$3F,$0F,$0F,$03,$00,$00
    .byte $00,$00,$00,$00,$00,$00,$00,$00
    .byte $FF,$EF,$FC,$B0,$F0,$C0,$20,$A8
    .byte $9A,$9A,$AA,$AA,$A9,$AA,$80,$00
    .byte $FF,$C3,$00,$00,$00,$00,$00,$00
    .byte $02,$AA,$A8,$84,$51,$AA,$00,$00
    .byte $FF,$FB,$3F,$0F,$0F,$0B,$2A,$A6
    .byte $AA,$44,$00,$00,$11,$AA,$0A,$00
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
    .byte $FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC
    .byte $F0,$F0,$F0,$F0,$F0,$F0,$F0,$F0
    .byte $C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0
    .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
    .byte $00,$FC,$FC,$FC,$00,$CF,$CF,$CF

.segment GameFlow5

//----------------------------------------------------------------------------------------------------------------------
// The frog's other six stored sprite shapes, 64 bytes each. They follow data__frog_sprite, and set-up copies them with
// it to the memory the VIC shows them from, where they are shapes 97 to 102.
// - 0: the frog at rest, facing right. Set-up mirrors it for facing left.
// - 1: the frog in a move up. Set-up turns it upside down for a move down.
// - 2: the frog in a move right. Set-up mirrors it for a move left.
// - 3: the last shape of a lost frog.
// - 4 and 5: the frog's shapes for a bonus at an opening.
//----------------------------------------------------------------------------------------------------------------------
data__frog_sprite_list:
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$78,$00,$01,$F8,$C0,$03,$E3,$C0,$07,$F7,$00,$07,$FF,$E0,$03,$FF,$F0,$03,$FF,$F0,$07,$FF,$E0,$07,$F7,$00,$03,$E3,$C0,$01,$F8,$C0,$00,$78,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
    .byte $00,$00,$00,$00,$00,$00,$03,$81,$C0,$03,$00,$C0,$07,$3C,$E0,$07,$7E,$E0,$07,$7E,$E0,$03,$FF,$C0,$00,$FF,$00,$00,$7E,$00,$00,$7E,$00,$00,$7E,$00,$00,$FF,$00,$00,$FF,$00,$00,$FF,$00,$00,$E7,$00,$00,$E7,$00,$00,$C3,$00,$00,$C3,$00,$00,$C3,$00,$01,$81,$80,$00
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$FE,$CF,$E1,$C3,$79,$FF,$F0,$03,$FF,$F8,$03,$FF,$F8,$79,$FF,$F0,$CF,$E1,$C3,$00,$00,$FE,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
    .byte $00,$7E,$00,$01,$FF,$80,$03,$FF,$C0,$03,$FF,$C0,$07,$FF,$E0,$07,$FF,$E0,$07,$FF,$E0,$07,$18,$E0,$03,$3C,$C0,$01,$E7,$80,$00,$F7,$00,$00,$FF,$00,$18,$DB,$18,$3C,$6C,$3C,$3E,$00,$7C,$03,$C3,$C0,$00,$7E,$00,$03,$C3,$C0,$3E,$00,$7C,$3C,$00,$3C,$18,$00,$18,$00
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$1E,$1C,$1C,$33,$36,$36,$63,$63,$63,$03,$63,$63,$06,$63,$63,$0C,$63,$63,$18,$63,$63,$30,$36,$36,$7F,$1C,$1C,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$CC,$1C,$1C,$CC,$36,$36,$CC,$63,$63,$CC,$63,$63,$FF,$63,$63,$0C,$63,$63,$0C,$63,$63,$0C,$36,$36,$0C,$1C,$1C,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00

.segment GameFlow6

//----------------------------------------------------------------------------------------------------------------------
// Four sprite shapes for a lost frog, 64 bytes each, shown in pairs before its last shape. They are the last of the
// shapes that set-up copies to the memory the VIC shows them from, where they are shapes 107 to 110.
// cnt__frog_lost_shape holds the first shape of the pair and steps to the second. A frog lost in the river starts at
// entry 2, a frog lost in any other way at entry 0.
//----------------------------------------------------------------------------------------------------------------------
data__lost_frog_sprite_list:
    .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$07,$00,$E0,$0F,$3C,$F0,$0F,$7E,$F0,$0F,$FF,$F0,$07,$FF,$E0,$03,$FF,$C0,$03,$FF,$C0,$03,$FF,$C0,$0F,$FF,$F0,$3F,$FF,$FC,$3F,$FF,$FC,$1F,$FF,$F8,$1F,$FF,$F0,$0F,$FF,$E0,$03,$FF,$80,$00,$FE,$00,$00,$00,$00,$00,$00,$00,$00
    .byte $00,$00,$00,$00,$00,$00,$38,$78,$70,$7C,$FC,$F8,$7F,$FF,$F8,$7F,$FF,$F8,$3F,$FF,$F0,$3F,$FF,$F0,$3F,$FF,$F0,$1F,$FF,$E0,$0F,$FF,$C0,$7F,$FF,$F8,$7F,$FF,$F8,$7F,$FF,$F8,$3F,$FF,$F0,$3F,$FF,$F0,$1F,$FF,$E0,$0F,$FF,$C0,$03,$FF,$00,$00,$00,$00,$00,$00,$00,$00
    .byte $00,$00,$00,$00,$00,$00,$0C,$01,$80,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$6C,$00,$18,$00,$30,$00,$00,$00,$00,$00,$00,$01,$83,$00,$00,$00,$00,$00,$00,$00,$18,$00,$30,$00,$6C,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$06,$01,$80,$00,$00,$00,$00,$00,$00,$00
    .byte $06,$01,$80,$00,$00,$00,$00,$00,$00,$00,$C3,$03,$C0,$00,$00,$00,$00,$00,$18,$6C,$30,$00,$00,$00,$00,$00,$00,$00,$00,$00,$31,$83,$18,$00,$00,$00,$00,$00,$00,$00,$00,$00,$18,$6C,$33,$00,$00,$00,$C0,$00,$00,$00,$C3,$00,$00,$00,$00,$00,$00,$00,$03,$00,$C0,$00

//----------------------------------------------------------------------------------------------------------------------
// The game's start-up code. The display goes off first, so only the green border color shows while everything is built.
//----------------------------------------------------------------------------------------------------------------------
start_program:
    sei
    ldx #$FF
    txs
    nop
    nop
    nop
    nop
    nop
    nop
    lda #$00
    sta SCROLY                          // RST8 0, ECM off, text mode, screen blanked, 24 rows, YSCROLL 0
    nop
    nop
    nop
    nop
    nop
    lda #$02
    sta CI2PRA                          // DATA released, CLK released, ATN released, RS-232 TXD 0
    lda #$18
    sta SCROLX                          // MCM on, 40 columns, XSCROLL 0
    lda #$05
    sta EXTCOL                          // green
    lda #$00
    sta BGCOL0                          // black
    lda #$0E
    sta BGCOL1                          // light blue
    lda #$09
    sta BGCOL2                          // brown
    lda #$07
    sta SP1COL                          // yellow
    lda #$09
    sta SP2COL                          // brown
    lda #$01
    sta SP3COL                          // white
    sta SPMC1                           // white
    lda #$04
    sta SPMC
    lda #$08
    sta XXPAND
    lda #$1F
    sta CIAICR                          // clear all masks (TA, TB, ALRM, SP, FLAG)
    sta CI2ICR                          // clear all masks (TA, TB, ALRM, SP, FLAG)
    lda CI2ICR
    lda CIAICR                          // reading both clears a request that is already waiting
    // Fill all 25 rows of color RAM from a table of pairs: a number of cells, then their color.
    lda #<COLRAM
    sta ptr__dst_lo
    lda #>COLRAM
    sta ptr__dst_hi
    lda #$00
    tax
    sta data__fill_gap_len
    lda #$01
    sta data__fill_run_len
fill_next_color_run:
    lda data__screen_color_run_list,x
    beq build_character_sets            // a run length of 0 ends the table
    sta cnt__num_bytes_lo
    inx
    lda data__screen_color_run_list,x
    jsr graphics_setup.fill_runs_with_gaps
    inx
    lda cnt__num_bytes_lo
    jsr graphics_setup.advance_dst_pointer
    jmp fill_next_color_run
build_character_sets:
    // Build the two character sets. The first group of characters fills the 64 bytes just before the first set. It
    // cannot be shown from there: it only serves as the source of rotated copies, and the bottom text row and the
    // sprite pointers take its place later.
    lda #$C0
    sta data__first_char_set_next_addr_lo
    lda #$47
    sta data__first_char_set_next_addr_hi
    lda #<data__second_char_set
    sta data__second_char_set_next_addr_lo
    lda #>data__second_char_set
    sta data__second_char_set_next_addr_hi
    ldx #$00
copy_next_char_group:
    lda data__graphics_block_list,x
    sta ptr__gfx_src_lo
    inx
    lda data__graphics_block_list,x
    sta ptr__gfx_src_hi
    inx
    lda data__graphics_block_list,x
    and #$F0
    lsr                                 // high half of the byte is the number of characters: times 8 for bytes
    sta data__graphics_block_len
    lda data__graphics_block_list,x
    inx
    and #$0F
    sta data__char_set_choice
    cmp #GRAPHICS_LIST_END              // low half: 0 or 1 is the character set, 2 ends the table
    beq copy_plain_char_blocks
    jsr graphics_setup.copy_chars_with_upside_down_copy
    jmp copy_next_char_group
copy_plain_char_blocks:
    lda #<data__river_and_bank_char_list
    sta ptr__gfx_src_lo
    lda #>data__river_and_bank_char_list
    sta ptr__gfx_src_hi
    lda #$77
    sta cnt__num_bytes_lo
    lda #$01
    sta cnt__copy_bytes_left_hi
    lda data__first_char_set_next_addr_lo
    sta ptr__dst_lo
    lda data__first_char_set_next_addr_hi
    sta ptr__dst_hi
    jsr graphics_setup.copy_graphics_bytes
    lda ptr__dst_lo
    sta data__first_char_set_next_addr_lo
    lda ptr__dst_hi
    sta data__first_char_set_next_addr_hi
    lda #<(data__opening_picture_char_list+216)
    sta ptr__gfx_src_lo
    lda #>(data__opening_picture_char_list+216)
    sta ptr__gfx_src_hi
    lda #$17
    sta cnt__num_bytes_lo
    lda #$00
    sta cnt__copy_bytes_left_hi
    lda data__second_char_set_next_addr_lo
    sta ptr__dst_lo
    lda data__second_char_set_next_addr_hi
    sta ptr__dst_hi
    jsr graphics_setup.copy_graphics_bytes
    lda ptr__dst_lo
    sta data__second_char_set_next_addr_lo
    lda ptr__dst_hi
    sta data__second_char_set_next_addr_hi
    // Add the letters and digits the text rows need to both sets, 22 characters each, from the character ROM. The ROM
    // hides the chip registers while it is visible, which is safe because interrupts are still off.
    lda #$33
    sta R6510
    lda #$07
    sta D6510
    lda data__first_char_set_next_addr_lo
    sta ptr__dst_lo
    lda data__first_char_set_next_addr_hi
    sta ptr__dst_hi
    ldx #$00
add_text_char_to_first_set:
    lda data__text_char_code_list,x     // X from $00 up to $15, 22 passes
    jsr graphics_setup.copy_char_shape
    inx
    cpx #CHARACTER_COUNT
    bne add_text_char_to_first_set
    lda ptr__dst_lo
    sta data__first_char_set_next_addr_lo
    lda ptr__dst_hi
    sta data__first_char_set_next_addr_hi
    lda data__second_char_set_next_addr_lo
    sta ptr__dst_lo
    lda data__second_char_set_next_addr_hi
    sta ptr__dst_hi
    ldx #$00
add_text_char_to_second_set:
    lda data__reverse_text_char_code_list,x  // X from $00 up to $15, 22 passes
    jsr graphics_setup.copy_char_shape
    inx
    cpx #CHARACTER_COUNT
    bne add_text_char_to_second_set
    lda ptr__dst_lo
    sta data__second_char_set_next_addr_lo
    lda ptr__dst_hi
    sta data__second_char_set_next_addr_hi
    lda #$36
    sta R6510
    // Build the sprite shapes: 15 are copied as they are stored, then six more are made from stored ones, two upside
    // down and four mirrored.
    lda #$00
    sta ptr__sprite_shape_dst_lo
    lda #$58
    sta ptr__sprite_shape_dst_hi
    lda #<data__frog_sprite
    sta ptr__gfx_src_lo
    lda #>data__frog_sprite
    sta ptr__gfx_src_hi
    lda #$BF
    sta cnt__num_bytes_lo
    lda #$03
    sta cnt__copy_bytes_left_hi
    lda ptr__sprite_shape_dst_lo
    sta ptr__dst_lo
    lda ptr__sprite_shape_dst_hi
    sta ptr__dst_hi
    jsr graphics_setup.copy_graphics_bytes
    lda ptr__dst_lo
    sta ptr__sprite_shape_dst_lo
    lda ptr__dst_hi
    sta ptr__sprite_shape_dst_hi
    lda #<data__frog_sprite
    sta ptr__gfx_src_lo
    lda #>data__frog_sprite
    sta ptr__gfx_src_hi
    jsr graphics_setup.copy_sprite_upside_down
    lda #<data__frog_sprite_list
    sta ptr__gfx_src_lo
    lda #>data__frog_sprite_list
    sta ptr__gfx_src_hi
    jsr graphics_setup.mirror_sprite_shape
    lda #<(data__frog_sprite_list+64)
    sta ptr__gfx_src_lo
    lda #>(data__frog_sprite_list+64)
    sta ptr__gfx_src_hi
    jsr graphics_setup.copy_sprite_upside_down
    lda #<(data__frog_sprite_list+128)
    sta ptr__gfx_src_lo
    lda #>(data__frog_sprite_list+128)
    sta ptr__gfx_src_hi
    jsr graphics_setup.mirror_sprite_shape
    lda #<data__snake_sprite
    sta ptr__gfx_src_lo
    lda #>data__snake_sprite
    sta ptr__gfx_src_hi
    jsr graphics_setup.mirror_sprite_shape
    lda #<data__snake_next_sprite
    sta ptr__gfx_src_lo
    lda #>data__snake_next_sprite
    sta ptr__gfx_src_hi
    jsr graphics_setup.mirror_sprite_shape
    // Make copies of the moving graphics rotated sideways by 2, 4 or 6 bits, the steps between one character position
    // and the next. Each group is rotated the way its lanes run: turtles left, logs and the crocodile right, then the
    // vehicles of road lanes 5 and 7 right and those of lanes 6 and 8 left.
    lda #$C0
    sta ptr__shift_src_lo
    lda #$47
    sta ptr__shift_src_hi
    lda data__first_char_set_next_addr_lo
    sta ptr__graphics_block_lo
    lda data__first_char_set_next_addr_hi
    sta ptr__graphics_block_hi
    lda #$00
    sta flag__is_lane_moving_right
    lda #$04
    sta data__graphics_block_len
    lda #$04
    jsr graphics_setup.make_shifted_graphics
    lda #$06
    jsr graphics_setup.make_shifted_graphics
    lda data__shifted_block_len
    ldx #$04
    jsr graphics_setup.advance_zp_pointer
    lda #$02
    jsr graphics_setup.make_shifted_graphics
    lda data__shifted_block_len
    ldx #$04
    jsr graphics_setup.advance_zp_pointer
    ldx #$03
    stx cnt__shifted_copies_left
    lda #$08
    sta data__graphics_block_len
rotate_first_set_left:
    lda cnt__shifted_copies_left
    asl                                 // rotates by 6, 4 and then 2 bits
    jsr graphics_setup.make_shifted_graphics
    dec cnt__shifted_copies_left
    bne rotate_first_set_left
    lda data__shifted_block_len
    ldx #$04
    jsr graphics_setup.advance_zp_pointer
    ldx #$03
    stx cnt__shifted_copies_left
    lda #$01
    sta flag__is_lane_moving_right
    lda #$0D
    sta data__graphics_block_len
rotate_first_set_right:
    lda cnt__shifted_copies_left
    asl
    jsr graphics_setup.make_shifted_graphics
    dec cnt__shifted_copies_left
    bne rotate_first_set_right
    lda #<data__second_char_set
    sta ptr__shift_src_lo
    lda #>data__second_char_set
    sta ptr__shift_src_hi
    lda data__second_char_set_next_addr_lo
    sta ptr__graphics_block_lo
    lda data__second_char_set_next_addr_hi
    sta ptr__graphics_block_hi
    ldx #$03
    stx cnt__shifted_copies_left
    lda #$0E
    sta data__graphics_block_len
rotate_second_set_right:
    lda cnt__shifted_copies_left
    asl
    jsr graphics_setup.make_shifted_graphics
    dec cnt__shifted_copies_left
    bne rotate_second_set_right
    lda data__shifted_block_len
    ldx #$04
    jsr graphics_setup.advance_zp_pointer
    lda #$0A
    sta data__graphics_block_len
    ldx #$03
    stx cnt__shifted_copies_left
    lda #$00
    sta flag__is_lane_moving_right
rotate_second_set_left:
    lda cnt__shifted_copies_left
    asl
    jsr graphics_setup.make_shifted_graphics
    dec cnt__shifted_copies_left
    bne rotate_second_set_left
    // Draw the fixed parts of the screen: the far bank in runs of 5 characters with gaps of 3 for the openings, the
    // bricks of the middle bank, the plain bottom two rows, and the text of the top row.
    lda #$26
    sta ptr__dst_lo
    lda #$44
    sta ptr__dst_hi
    lda #$05
    sta data__fill_run_len
    lda #$03
    sta data__fill_gap_len
    lda #$52
    sta cnt__num_bytes_lo
    lda #$33
    jsr graphics_setup.fill_runs_with_gaps
    lda #$08
    sta ptr__dst_lo
    lda #$46
    sta ptr__dst_hi
    lda #$00
    sta data__fill_gap_len
    lda #$32
    jsr graphics_setup.fill_runs_with_gaps
    lda #$98
    sta ptr__dst_lo
    lda #$47
    sta ptr__dst_hi
    lda #$31
    jsr graphics_setup.fill_runs_with_gaps
    ldx #$00
draw_top_row_text:
    lda data__status_line_char_list,x   // X from $00 up to $1F, 32 passes
    sta $4400,x                         // copies 32 bytes from data__status_line_char_list
    inx
    cpx #$20
    bne draw_top_row_text
    lda #$FF
    sta cnt__frog_out_of_play
    lda #$03
    sta data__round_layout_num
    lda SPENA
    and #$FE
    sta SPENA                           // the frog stays hidden until a game starts
    lda #$00
    sta data__game_speed_setting
    sta flag__is_two_player_game
    // Install the raster interrupt, the only interrupt in use, and turn the display on. From here on the handler runs
    // the game.
    lda #<run_game_from_irq
    sta CINV
    lda #>run_game_from_irq
    sta CINV_hi
    lda #$01
    sta IRQMASK                         // raster IRQ on, light pen IRQ off, sprite-sprite IRQ off, sprite-bg IRQ off
    lda #$FF
    sta VICIRQ                          // acknowledge all (IRST, IMBC, IMMC, ILP)
    lda #$A1
    sta RASTER
    sta data__irq_raster_line           // copy the handler tests to know which of its two parts is due
    lda #$1B
    sta SCROLY                          // screen on, 25 rows, YSCROLL 3, RST8 0, ECM off, text mode
    jsr reset_game_before_play
    cli
wait_for_interrupts:
    jmp wait_for_interrupts

//----------------------------------------------------------------------------------------------------------------------
// Runs the whole game from the raster interrupt, in two parts a frame: input, rules and status line in one, the lanes
// and the sound in the other.
// Requires:
// - X: no value needed; it belongs to the interrupted code, and the KERNAL has already pushed A, X and Y
// - data__irq_raster_line: the line this interrupt was armed for, which selects the part to run
// - state__round: 0 when the next round is due, negative while the river is still to be cleared, 1 while the lanes run
// Mutates:
// - data__irq_raster_line, RASTER: the line of the other part, 252 or 161
// - VMCSB: the character set for the part of the screen that follows
// - data__game_speed_setting: switched between FAST and SLOW by F3
// - flag__is_two_player_game: switched by F5
// - cnt__time_left: one less every 60 frames while a frog is in play
// - data__frog_move_direction: 1 up, 2 down, 4 left, 8 right, from the joystick
// - cnt__frog_move_steps: 15 when a move starts
// - state__round: $FF when the other player takes over, so that the river, the openings and the road are drawn again
// Notes:
// - The start-up code leaves the main line in an endless jump to itself, so everything after it happens here.
// - Raster interrupt split: the interrupt at line 161 selects the character set for the lower part of the screen and
//   runs the rules, the one at line 252 selects the set for the upper part and runs the lanes.
// - F1 starts a new game, F3 changes the speed and F5 changes between one and two players, which also ends the game in
//   play. A key held down counts once, and only while it is the only key down in its keyboard column.
// - The fire button pauses the game and lets it go on again. Both parts stop, the sound player with them.
// - With two players the turn passes after each lost frog, unless the other player has no frogs left. The game is over
//   when both are out; a game for one player counts the second as out from the start.
// - Ends with RTI, after pulling the registers of the interrupted code from the stack.
//----------------------------------------------------------------------------------------------------------------------
run_game_from_irq:
    lda #$14
    sta VMCSB                           // VM +$0400, CB +$1000
    lda data__irq_raster_line
    cmp #$FC                            // armed for line 252: this is the lanes part
    bne run_rules_part
    jmp run_lanes_part
run_rules_part:
    // The rules part, at line 161. It arms line 252 for the lanes part, then reads the function keys straight from the
    // keyboard matrix.
    lda #$FC
    sta RASTER
    sta data__irq_raster_line
    lda #$1B
    sta SCROLY                          // screen on, 25 rows, YSCROLL 3, RST8 0, ECM off, text mode
    lda #$FF
    sta CIDDRB
    lda #$FF
    sta CIDDRA
    lda #$00
    sta CIDDRB
    lda #$FE
    sta CIAPRA                          // keyboard column with the function keys
    lda CIAPRB
    cmp data__prev_key_reading          // only a change counts, so a held key acts once
    beq check_fire_button
    sta data__prev_key_reading
    cmp #$EF                            // F1: new game
    bne check_f3_key
    jsr start_new_game
    jmp check_fire_button
check_f3_key:
    cmp #$DF                            // F3: FAST or SLOW
    bne check_f5_key
    lda #$01
    eor data__game_speed_setting
    sta data__game_speed_setting
    jmp check_fire_button
check_f5_key:
    cmp #$BF                            // F5: one or two players
    bne check_fire_button
    lda flag__is_two_player_game
    eor #$01
    sta flag__is_two_player_game
    jsr reset_game_before_play
check_fire_button:
    lda #$FF
    sta CIDDRB
    sta CIAPRA
    sta CIAPRB
    lda CIAPRA
    cmp data__prev_joystick_fire
    beq check_round_state
    sta data__prev_joystick_fire
    and #$10                            // fire button, 0 when pressed
    bne check_round_state
    lda data__pause_state
    eor #$0F
    sta data__pause_state
    ldx flag__is_sound_playing
    beq check_round_state
    eor #$0F                            // volume 0 while paused, 15 when the game goes on
    sta SIGVOL
    .for (var i = 0; i < 9; i++) {
        nop
        nop
        nop
    }
check_round_state:
    lda state__round
    bne clear_river_if_due
    lda flag__is_sound_playing
    beq begin_next_round
    lda data__curr_sound_number
    cmp #$07                            // sound 7 plays out before the next round starts
    beq leave_if_paused
begin_next_round:
    jsr start_next_round
    jmp !return+
clear_river_if_due:
    bpl leave_if_paused
    jsr display.clear_river
    jmp !return+
leave_if_paused:
    lda data__pause_state
    beq count_frames_to_time_step
    jmp !return+
count_frames_to_time_step:
    // Slow events, once every 60 frames: the shape of sprite 2, the pictures in the openings and the time. The bonus
    // picture stays in its opening for 4 of these steps. The opening with the crocodile coming in can still be filled
    // for 3 steps, then the crocodile is all the way in and the opening loses the frog for 5 more.
    dec cnt__turtle_dive_delay
    beq step_half_time_unit
    jmp update_every_frame
step_half_time_unit:
    lda #$1E                            // 30 frames, half a unit of time
    sta cnt__turtle_dive_delay
    inc cnt__turtle_dive_cycle
    lda cnt__turtle_dive_cycle
    cmp #$0C
    bmi store_time_step
    lda #$00
store_time_step:
    sta cnt__turtle_dive_cycle
    and #$01
    beq animate_sprite_2
    jmp update_every_frame
animate_sprite_2:
    lda #$67                            // the crocodile's head: 103 mouth open, 104 closed and harmless
    cmp data__sprite_2_shape
    bne store_sprite_2_shape
    lda #$68
store_sprite_2_shape:
    sta data__sprite_2_shape
    lda data__bonus_opening_num
    bpl count_down_bonus_picture
    jsr display.choose_next_opening
    bmi update_crocodile_picture
    stx data__bonus_opening_num
    lda #$3D                            // first of 6 characters: the bonus picture
    sta param__opening_char
    lda #$0D
    sta data__opening_picture_color
    jsr display.draw_opening_picture
    lda #$04
    sta cnt__bonus_picture_delay
    lda #$01
    sta data__opening_state_list,x
    jmp update_crocodile_picture
count_down_bonus_picture:
    lda flag__is_frog_moving            // the picture is never taken away during a frog's move
    bne update_crocodile_picture
    dec cnt__bonus_picture_delay
    bne update_crocodile_picture
    ldx data__bonus_opening_num
    stx data__opening_num
    jsr display.draw_empty_opening
    lda #$00
    sta data__opening_state_list,x
    lda #$FF
    sta data__bonus_opening_num
update_crocodile_picture:
    lda cnt__crocodile_picture_stages_left
    bne count_down_crocodile_picture
    jsr display.choose_next_opening
    bmi show_scores_in_turn
    stx idx__crocodile_opening_num
    lda #$43                            // first of 6 characters: the crocodile coming in
    sta param__opening_char
    lda #$0D
    sta data__opening_picture_color
    jsr display.draw_opening_picture
    lda #$02
    sta cnt__crocodile_picture_delay
    lda #$02
    sta cnt__crocodile_picture_stages_left
    sta data__opening_state_list,x
    jmp show_scores_in_turn
count_down_crocodile_picture:
    dec cnt__crocodile_picture_delay
    bpl show_scores_in_turn
    dec cnt__crocodile_picture_stages_left
    beq clear_crocodile_picture
    ldx idx__crocodile_opening_num
    lda data__opening_state_list,x
    bmi end_crocodile_picture           // a frog has taken this opening
    stx data__opening_num
    lda #$49                            // first of 6 characters: the crocodile all the way in
    sta param__opening_char
    lda #$0D
    sta data__opening_picture_color
    jsr display.draw_opening_picture
    lda #$FE                            // from now on this opening loses the frog
    sta data__opening_state_list,x
    lda #$04
    sta cnt__crocodile_picture_delay
    jmp show_scores_in_turn
clear_crocodile_picture:
    ldx idx__crocodile_opening_num
    stx data__opening_num
    jsr display.draw_empty_opening
    lda #$00
    sta data__opening_state_list,x
    jmp show_scores_in_turn
end_crocodile_picture:
    dec cnt__crocodile_picture_stages_left
show_scores_in_turn:
    lda cnt__frog_out_of_play
    bpl count_down_time
    lda flag__is_two_player_game
    beq update_every_frame
    lda data__curr_player_num
    eor #$01
    sta data__curr_player_num
    ldx #$00
    jsr swap_player_scores
    jmp update_every_frame
count_down_time:
    lda cnt__frog_out_of_play
    ora flag__is_round_complete
    ora data__prev_home_delay_frames
    bne update_every_frame
    dec cnt__time_left
    bne check_time_warning
    lda #$6B
    sta cnt__frog_lost_shape
    jsr frog.lose_frog
check_time_warning:
    lda cnt__time_left
    cmp #$05                            // warning sound at 5 units left
    bne update_every_frame
    lda #SOUND_TIME_WARNING
    jsr sound.start_sound
update_every_frame:
    // Every frame: the status line, sprite 3 and the two checks on the frog. Then sprite 1 is switched on, if it is
    // due, while it is near the left edge.
    jsr display.draw_status_lines
    jsr lanes.walk_sprite_3
    jsr frog.check_frog_in_river
    jsr frog.check_frog_lost_or_home
    ldx data__home_delay_frames
    stx data__prev_home_delay_frames
    beq switch_on_sprite_1
    dex
    stx data__home_delay_frames
switch_on_sprite_1:
    lda flag__was_sprite_1_enabled
    bne check_frog_waiting
    lda MSIGX
    and #$02
    bne check_frog_waiting
    lda SP1X
    cmp #$0F
    bcs check_frog_waiting
    lda SPENA
    ora #$02
    sta SPENA                           // bits %......1.
    lda SPSPCL                          // reading clears old collisions, so sprite 1 starts with none
    lda #$01
    sta flag__was_sprite_1_enabled
check_frog_waiting:
    lda flag__is_round_complete
    bne leave_while_waiting
    lda data__prev_home_delay_frames
    bne leave_while_waiting
    lda cnt__frog_out_of_play
    beq read_joystick_for_move
    bpl step_lost_sequence
leave_while_waiting:
    jmp !return+
step_lost_sequence:
    cmp #$5A                            // 90 frames in all: a new shape at 90, 65 and 40
    beq show_next_lost_shape
    cmp #$41
    beq show_next_lost_shape
    cmp #$28
    bne count_down_lost_delay
    lda #$64                            // skull and crossbones, the last shape of a lost frog
    sta state__frog_sprite_shape
    jmp count_down_lost_delay
show_next_lost_shape:
    lda cnt__frog_lost_shape
    sta state__frog_sprite_shape
    inc cnt__frog_lost_shape
count_down_lost_delay:
    dec cnt__frog_out_of_play
    bne keep_current_move
    // The wait after a lost frog or a filled opening is over. A player without frogs is marked as out, the other player
    // takes over if there is one still in the game, and the next frog is put at the start.
    lda flag__is_frog_lost              // 0 after a filled opening: no frog lost, same player goes on
    beq put_next_frog_at_start
    ldx data__curr_player_num
    lda cnt__frogs_left
    bne change_player
    lda #$01
    sta data__player_is_out_list,x
    lda SPENA
    and #$FE
    sta SPENA                           // bits %.......0
    lda data__player_is_out_list
    beq change_player
    lda flag__is_player_2_out
    beq change_player
    lda #$FF
    sta cnt__frog_out_of_play           // negative: no game in play
    lda #SOUND_GAME_OVER
    jsr sound.start_sound
    jmp read_joystick_for_move
change_player:
    lda flag__is_two_player_game
    beq put_next_frog_at_start
    txa
    eor #$01
    tax
    ldy data__player_is_out_list,x
    bne put_next_frog_at_start
    stx data__curr_player_num
    eor #$01
    sta data__waiting_player
    ldx #$00
    jsr swap_or_save_game_state
    lda #$FF
    sta state__round
put_next_frog_at_start:
    jsr frog.place_frog_at_start
    jmp !return+
read_joystick_for_move:
    // Joystick in port 2: a new direction starts a move, and a move once started runs to its end by itself, two pixels
    // a frame.
    lda flag__is_frog_moving
    bne keep_current_move
    ldx data__waiting_player            // not used: both players move with the joystick in port 2
    lda CIAPRA
    cmp data__prev_joystick_move        // the stick must change before the next move, so holding it moves once
    bne decode_joystick_direction
keep_current_move:
    jmp continue_frog_move
decode_joystick_direction:
    sta data__prev_joystick_move
    ror
    bcc start_move_up
    ror
    bcc start_move_down
    ror
    bcc start_move_left
    ror
    bcc start_move_right
    jmp continue_frog_move
start_move_up:
    lda #$01
    sta data__frog_move_direction
    lda #$62
    sta state__frog_sprite_shape
    jmp start_frog_move
start_move_down:
    lda #$02
    sta data__frog_move_direction
    lda #$71
    sta state__frog_sprite_shape
    jmp start_frog_move
start_move_left:
    lda #$04
    sta data__frog_move_direction
    lda #$72
    sta state__frog_sprite_shape
    jmp start_frog_move
start_move_right:
    lda #$08
    sta data__frog_move_direction
    lda #$63
    sta state__frog_sprite_shape
start_frog_move:
    lda #$01
    sta flag__is_frog_moving
    lda #SOUND_FROG_MOVE
    jsr sound.start_sound
continue_frog_move:
    lda flag__is_frog_moving
    beq !return+
    lda cnt__frog_move_steps
    bpl step_move_up
    lda #$0F                            // 16 steps, two a frame: a move takes 8 frames
    sta cnt__frog_move_steps
step_move_up:
    lda data__frog_move_direction
    ror
    bcc step_move_down
    jsr frog.move_frog_up
    jsr frog.move_frog_up
    jmp !return+
step_move_down:
    ror
    bcc step_move_left
    jsr frog.move_frog_down
    jsr frog.move_frog_down
    jmp !return+
step_move_left:
    ror
    bcc step_move_right
    jsr frog.move_frog_left
    jsr frog.move_frog_left
    jmp !return+
step_move_right:
    ror
    bcc !return+
    jsr frog.move_frog_right
    jsr frog.move_frog_right
    jmp !return+
run_lanes_part:
    // The lanes part, at line 252. Three of the nine lanes get their turn in each frame.
    lda #$12
    sta VMCSB                           // VM +$0400, CB +$0800
    lda #$A1
    sta RASTER
    sta data__irq_raster_line
    lda #$1B
    sta SCROLY                          // screen on, 25 rows, YSCROLL 3, RST8 0, ECM off, text mode
    lda data__pause_state
    bne !return+
    lda state__round
    cmp #$FE
    bne move_three_lanes
    jsr display.draw_openings_and_clear_road
    jmp !return+
move_three_lanes:
    jsr lanes.move_next_lane
    jsr lanes.move_next_lane
    jsr lanes.move_next_lane
    jsr sound.play_current_sound
!return:
    lda #$01
    sta VICIRQ                          // acknowledge IRST
    pla
    tay
    pla
    tax
    pla
    rti

.segment GameFlow7

//----------------------------------------------------------------------------------------------------------------------
// Starts the next round: steps the round number and the round's settings, and empties the five openings.
// Mutates:
// - cnt__round: one more, in decimal
// - data__round_layout_num: steps 0 to 4 and back to 0
// - data__lane_speed_level: steps 0 to 2 and back to 0
// - flag__is_sprite_3_allowed: 1 from the third layout set on
// - SPENA: sprite 2 off with the first layout set, on with the other four
// - data__opening_state_list: 0 for all five openings
// - cnt__empty_opening: 5
// - flag__is_round_complete: 0
// - state__round: $FE, the river is cleared and the openings and the road are next
// Notes:
// - The round number is the one shown after R= in the bottom row.
// - The five layout sets and the three speed levels step side by side, so the same pair of them comes back after 15
//   rounds.
// - Sprite 2 is the head of the crocodile in lane 0. The first layout set has a log in the crocodile's place, so the
//   sprite is off in the first round of each five.
// - Round 1 of a game does not come through here: start_new_game sets it up. After reset_game_before_play this routine
//   runs once, so the screen before play shows R=04 with the fifth layout set.
// - Ends by running into the code that clears the river, so the new round starts with empty water.
//----------------------------------------------------------------------------------------------------------------------
start_next_round:
    lda cnt__frog_out_of_play
    bmi step_round_cycle_of_5
    lda #SOUND_GAME_OR_ROUND_START
    jsr sound.start_sound               // selects snd__game_or_round_start
step_round_cycle_of_5:
    ldy data__round_layout_num
    iny
    cpy #$05
    bne store_round_cycle_of_5
    ldy #$00
store_round_cycle_of_5:
    sty data__round_layout_num
    ldx data__lane_speed_level
    inx
    cpx #$03
    bne store_round_cycle_of_3
    ldx #$00
store_round_cycle_of_3:
    stx data__lane_speed_level
    lda cnt__round
    clc
    sed                                 // the round number is shown as two decimal digits
    adc #$01
    sta cnt__round
    cld
    // Sprite 2, the crocodile's head, is hidden with the first of the five layout sets, which has no crocodile, and
    // shown with the others. From the third set on sprite 3, the snake, is allowed.
    lda SPENA
    cpy #$00
    bne show_sprite_2_from_second_round
    and #$FB
show_sprite_2_from_second_round:
    cpy #$01
    bmi check_third_round_of_cycle
    ora #$04
check_third_round_of_cycle:
    cpy #$02
    bmi store_round_sprite_enable
    ldy #$01
    sty flag__is_sprite_3_allowed       // only a reset clears it, so the snake stays from round 3 on
store_round_sprite_enable:
    sta SPENA
    lda SPSPCL                          // reading drops collisions left over from the last round
    // All five openings are to be reached again: the count goes back to 5 and the mark of each opening is cleared.
    lda #$05
    sta cnt__empty_opening
    lda #$00
    sta flag__is_round_complete
    ldy #OPENING_COUNT - 1
clear_opening_marks:
    // Y from $04 down to $00, 5 passes; fills 5 bytes at data__opening_state_list with $00
    sta data__opening_state_list,y
    dey
    bpl clear_opening_marks
    // fall through to display.clear_river

.segment GameFlow8

//----------------------------------------------------------------------------------------------------------------------
// Clears a run of game variables in zero page, from state__round to the turtles' dive cycle when a game is reset.
// Requires:
// - A: zero-page address of the first variable to clear
// - Y: number of bytes to clear (0 clears 256)
// Preserves:
// - X
// Mutates:
// - A: 0
// - Y: 0
// - The variables in the run: all 0
// - ptr__dst_lo, ptr__dst_hi: the address of the first variable cleared
// Notes:
// - The only call clears 59 bytes, state__round to cnt__turtle_dive_cycle, with cnt__round and data__round_layout_num
//   among them.
//----------------------------------------------------------------------------------------------------------------------
clear_game_variables:
    sta ptr__dst_lo
    lda #$00
    sta ptr__dst_hi
clear_next_variable:
    dey                                 // Y from $3B down to $01, 59 passes
    sta (ptr__dst_lo),y                 // fills 59 bytes at state__round with $00
    bne clear_next_variable             // tests the DEY: STA leaves the flags alone, so offset 0 is cleared too
    rts

.segment GameFlow9

//----------------------------------------------------------------------------------------------------------------------
// Resets the game variables, the lanes and the sprites for the time before play, with the frog switched off.
// Requires:
// - flag__is_two_player_game: 0 for one player, which marks the second player as out from the start
// Mutates:
// - A
// - X: 1
// - Y
// - The game variables from state__round to cnt__turtle_dive_cycle: cleared, then given their starting values
// - The delay and step tables of the nine lanes: the speeds for the first speed level
// - idx__frog_row, data__frog_farthest_row: 10, the start row
// - cnt__frog_out_of_play: $FF, no game in play
// - state__round: 0, the next round is due
// - cnt__round, data__round_layout_num: 3
// - SPENA: sprite 0, the frog, is off
// - The stored second set of the game state: a copy of the new state
// Notes:
// - This is one of two entries to the same set-up code. The other one, start_new_game, starts a sound first and passes
//   0 in X; the set-up then leaves the frog on and sets state__round to $FF instead.
// - state__round stays 0 here, so the interrupt handler calls start_next_round, which steps the two 3s to 4: before
//   play the screen shows R=04 and the lanes of the fifth layout set.
// - The start-up code calls it once as its last step, and the interrupt handler calls it again when F5 changes the
//   number of players.
//----------------------------------------------------------------------------------------------------------------------
reset_game_before_play:
    ldx #$01                            // 1: before play, the frog is hidden; 0 is the other entry's value
    jmp set_up_new_game

//----------------------------------------------------------------------------------------------------------------------
// Starts a new game: starts its opening sound, then resets the game variables, the lanes and the sprites with the frog
// at its start position.
// Mutates:
// - A
// - X: 1
// - Y
// - state__round: $FF
// - cnt__round: 1
// - data__round_layout_num, data__lane_speed_level: 0, the first of each
// - cnt__frogs_left: 5, the first frog in play included
// - cnt__empty_opening: 5, all openings in the far bank still to be filled
// - cnt__time_left: 30, the full count
// - idx__frog_row, data__frog_farthest_row: 10, the start row
// - The stored second set of game state: a copy of the new game, from which the second player starts
// Notes:
// - Runs on into the reset code shared with reset_game_before_play. X tells the two apart there: 0 starts a game with
//   the frog switched on, 1 leaves the frog switched off.
// - The interrupt handler calls this when F1 is pressed.
//----------------------------------------------------------------------------------------------------------------------
start_new_game:
    lda #SOUND_GAME_OR_ROUND_START      // highest sound number, so no playing sound can block it
    jsr sound.start_sound               // selects snd__game_or_round_start
    ldx #$00                            // 0 = a game starts, for the shared reset code that follows
set_up_new_game:
    ldy #$3B
    lda #$77
    jsr clear_game_variables
    ldy #$08
    sty data__turtle_dive_offset_list+1
    sty idx__curr_lane
reset_next_lane_speed:
    jsr lanes.get_lane_speed
    dec idx__curr_lane
    bpl reset_next_lane_speed
    lda #$01
    sta data__waiting_player
    ldy flag__is_two_player_game
    bne set_starting_values
    sta flag__is_player_2_out
set_starting_values:
    sta data__frog_move_direction
    sta data__unused_start_value
    lda #$FF
    sta cnt__frog_move_steps
    lda #$05
    sta cnt__frogs_left
    lda #$32
    sta SP1X
    lda #$6D
    sta SP2X
    lda #$4A
    sta SP2Y
    lda #$D0
    sta data__sprite_3_upper_left_turn_x_pos
    lda #$00
    sta data__sprite_3_upper_left_turn_x_high_bit
    lda #$5A
    sta data__sprite_3_upper_right_turn_x_pos
    lda #$08
    sta data__sprite_3_upper_right_turn_x_high_bit
    sta idx__curr_lane
    lda #$68
    sta SP3Y
    jsr lanes.switch_sprite_3_row
    lda #$00
    sta SPENA
    sta MSIGX                           // S0-7X8 $00
    lda #$79
    sta SP1Y
    lda #$60
    sta data__sprite_1_shape
    lda #$68
    sta data__sprite_2_shape
    lda #$1E
    sta cnt__turtle_dive_delay
    lda #$0C
    sta cnt__sprite_3_animation_delay
    jsr frog.place_frog_at_start
    cpx #$00
    beq set_lanes_for_play
    lda #$FF
    sta cnt__frog_out_of_play
    lda #$03
    sta data__round_layout_num
    sta cnt__round
    lda SPENA
    and #$FE
    sta SPENA                           // bits %.......0
    jmp store_second_game_state
set_lanes_for_play:
    lda #$FF
    sta state__round
    lda #$05
    sta cnt__empty_opening
    lda #$01
    sta cnt__round
store_second_game_state:
    ldx #$01
    jsr swap_or_save_game_state
    rts

.segment GameFlow10

//----------------------------------------------------------------------------------------------------------------------
// Decides by chance whether an event may happen now, allowing at most one event for each new chance number.
// Requires:
// - A: highest chance number that lets the event happen, so a larger value makes it more likely
// - data__chance_number: the current chance number
// Preserves:
// - X
// - Y
// Mutates:
// - A: 0 when the event may happen, 1 when it may not
// - Z: set when the event may happen
// - data__prev_chance_number: the chance number just used, when the event may happen
// Notes:
// - The chance number, 1 to 30, is a copy of cnt__turtle_dive_delay taken each time a move of the frog ends. The timing
//   of the player's moves is what makes it vary.
// - The callers pass 5 for a new picture in an opening and 16 for the snake's change of row.
// - A number that is too high is not marked as used, so a later call with a higher limit can still accept it.
// - A new number equal to the last one used counts as already used.
//----------------------------------------------------------------------------------------------------------------------
take_chance:
    cmp data__chance_number
    bcs check_chance_number_is_new
refuse_event:
    lda #$01
    rts
check_chance_number_is_new:
    lda data__chance_number
    cmp data__prev_chance_number
    beq refuse_event                    // this number has already allowed an event
    sta data__prev_chance_number
    lda #$00
    rts

.segment GameFlow11

//----------------------------------------------------------------------------------------------------------------------
// Swaps the sprite registers and 60 bytes of game state, the score among them, with a stored second set, or only saves
// them there.
// Requires:
// - X: 0 to swap the live set with the stored one, any other value to save the live set and leave it as it is
// Preserves:
// - X
// Mutates:
// - A
// - Y
// - The stored set: always takes the live values
// - The sprite registers and the live game state: take the stored values when X is 0
// Notes:
// - The stored set is the game of the waiting player. The interrupt handler asks for the swap when the turn passes to
//   that player, and the code that sets up a game asks for the save, so that both players start from the same state.
// - The stored registers lie in the lowest 21 bytes of the stack page, the stored game state in zero page right after
//   the live one.
// - The low byte of sprite 0's X position is not part of the set: the loop ends one register before it.
//----------------------------------------------------------------------------------------------------------------------
swap_or_save_game_state:
    // The 21 chip registers from the sprite enable bits down to sprite 0's Y position: sprite positions, their high X
    // bits and the enable bits. The screen control and raster registers in between are never written, so a swap cannot
    // disturb the display or the raster interrupt.
    ldy #$15
swap_or_save_sprite_register:
    lda SP0X,y                          // Y from $15 down to $01, 21 passes
    cpy #$11
    beq save_sprite_register            // SCROLY and RASTER are saved but never put back
    cpy #$12
    beq save_sprite_register
    cpx #$00
    bne save_sprite_register
    sta temp__swapped_byte
    lda data__decruncher_dst_hi,y
    sta SP0X,y                          // writes 21 registers $D001-$D015; copies 21 bytes to SP0Y
    lda temp__swapped_byte
save_sprite_register:
    sta data__decruncher_dst_hi,y
    dey
    bne swap_or_save_sprite_register
    jmp swap_or_save_state_bytes

//----------------------------------------------------------------------------------------------------------------------
// Swaps the score on show with the stored score of the other player.
// Requires:
// - X: 0 to swap; any other value only copies the score on show over the stored one
// Preserves:
// - X
// Mutates:
// - data__score_list: the other player's score
// - data__prev_score_top_digit: the top digit that belongs to that score
// - the stored score: the score that was on show
// Notes:
// - Called while no game is running and two players are chosen, each time the player number on the status line changes,
//   so that the line shows the two players' scores in turn.
// - It is the short form of swap_or_save_game_state: it enters that routine's last loop with a count of 4 instead of
//   60, so only the score changes places, not the rest of the game state or the sprites.
//----------------------------------------------------------------------------------------------------------------------
swap_player_scores:
    ldy #$04                            // 4 bytes: the score's 2, the byte after them and its top digit
    jmp swap_or_save_state_byte
swap_or_save_state_bytes:
    // Then the 60 bytes of game state, in the loop shared with the routine that handles only the first 4 of them.
    ldy #$3C
swap_or_save_state_byte:
    lda data__prev_home_delay_frames,y  // Y from $3C down to $01, 60 passes; Y from $04 down to $01, 4 passes
    cpx #$00
    bne save_state_byte
    sta temp__swapped_byte
    lda cnt__sprite_3_animation_delay,y
    sta data__prev_home_delay_frames,y  // copies 60 bytes to data__score_list
    lda temp__swapped_byte
save_state_byte:
    sta cnt__sprite_3_animation_delay,y
    dey
    bne swap_or_save_state_byte
    rts
