#importonce
.filenamespace graphics_setup
//----------------------------------------------------------------------------------------------------------------------
// Graphics set-up
// Builds the two character sets and the sprite shapes once, before the game runs: copies, mirrored copies, upside-down
// copies and shifted copies of the graphics in the program.
//----------------------------------------------------------------------------------------------------------------------

.segment GraphicsSetup1

//----------------------------------------------------------------------------------------------------------------------
// Fills a stretch of memory with one byte value, in runs separated by gaps that are left as they were.
// Requires:
// - A: the byte value to write
// - ptr__dst_lo: pointer to the first byte of the stretch
// - data__fill_run_len: number of bytes written in each run
// - data__fill_gap_len: number of bytes skipped after each run, 0 for a solid fill
// - cnt__num_bytes_lo: length of the whole stretch in bytes, runs and gaps together
// Preserves:
// - X
// Notes:
// - The stretch may end inside a run or inside a gap; its length is tested after every byte.
// - Set-up draws the far bank with runs of 5 and gaps of 3 over 82 characters: the gaps are the five openings.
// - With no gap it is a plain fill: for the colors of the whole screen, for two more strips of 82 characters, and for
//   the blank characters that end a group in a character set.
//----------------------------------------------------------------------------------------------------------------------
fill_runs_with_gaps:
    sta data__fill_value
    lda #$00
    sta cnt__fill_run_byte
    sta cnt__fill_gap_byte
    tay
write_run_byte:
    lda data__fill_value
    sta (ptr__dst_lo),y
    inc cnt__fill_run_byte
    iny
    cpy cnt__num_bytes_lo
    bne check_run_end
    rts
check_run_end:
    lda cnt__fill_run_byte
    cmp data__fill_run_len
    bne write_run_byte
    lda #$00
    sta cnt__fill_run_byte
check_gap_end:
    // Step over the gap without writing. A gap length of 0 falls straight through to the next run, so the fill is
    // solid.
    lda cnt__fill_gap_byte
    cmp data__fill_gap_len
    bne step_over_gap_byte
    lda #$00
    sta cnt__fill_gap_byte
    beq write_run_byte                  // always taken: the gap is over, the next run starts at this offset
step_over_gap_byte:
    iny
    inc cnt__fill_gap_byte
    cpy cnt__num_bytes_lo
    bne check_gap_end
    rts

//----------------------------------------------------------------------------------------------------------------------
// Copies a group of characters into one of the two character sets at set-up, each followed by its upside-down copy, and
// ends the group with two blank characters.
// Requires:
// - ptr__gfx_src_lo: first of the characters to copy, 8 bytes each
// - data__graphics_block_len: number of bytes to copy, a multiple of 8
// - data__char_set_choice: which character set the group goes to, 0 for the second set, any other value for the first
// - data__first_char_set_next_addr_lo: with data__first_char_set_next_addr_hi, the next free address in the first set
// - data__second_char_set_next_addr_lo: with data__second_char_set_next_addr_hi, the next free address in the second
//   set
// Preserves:
// - X
// Mutates:
// - data__first_char_set_next_addr_lo: with data__first_char_set_next_addr_hi, moved past the group when it went to the
//   first set
// - data__second_char_set_next_addr_lo: with data__second_char_set_next_addr_hi, moved past the group when it went to
//   the second set
// - ptr__gfx_src_lo: left on the last character copied
// Notes:
// - One source character takes 16 bytes in the set, so its upside-down copy always has the next character code. The two
//   are the upper and the lower half of one column of a turtle, log or vehicle.
// - The two blank characters are one more column. It gives the picture room to move into when make_shifted_graphics
//   rotates it, which is why a turtle of three drawn columns is four columns wide on the screen.
// - The first set is shown in the upper part of the screen, with the river, and its blank characters are filled with
//   $55, the color of the water. The second set is shown from the road down, and its blank characters are $00, the
//   black background.
//----------------------------------------------------------------------------------------------------------------------
copy_chars_with_upside_down_copy:
    lda #$00
    sta cnt__copied_char_rows
    sta data__fill_value                // fill value for the blank characters of the second set
    lda data__second_char_set_next_addr_lo
    sta ptr__dst_lo
    lda data__second_char_set_next_addr_hi
    sta ptr__dst_hi
    lda data__char_set_choice
    beq copy_next_char_pair
    lda data__first_char_set_next_addr_lo
    sta ptr__dst_lo
    lda data__first_char_set_next_addr_hi
    sta ptr__dst_hi
    lda #WATER_PIXELS                   // %01 in every pixel pair shows BGCOL1, the light blue of the water
    sta data__fill_value                // fill value for the blank characters of the first set
copy_next_char_pair:
    // One source character per pass: its 8 rows go down the first character and, at the same time, up the second one,
    // which turns the copy upside down.
    lda #<data__second_char_set+7       // with an index of 8 down to 1 this reaches bytes 15 to 8 of the pair
    jsr calc_offset_pointer
    ldy #GRAPHICS_SIZE_CHAR
    sty idx__gfx_dst_offset
    ldy #$00
    sty idx__gfx_src_offset
copy_char_row_both_ways:
    ldy idx__gfx_src_offset
    lda (ptr__gfx_src_lo),y
    inc cnt__copied_char_rows
    sta (ptr__dst_lo),y
    ldy idx__gfx_dst_offset
    sta (ptr__offset_dst_lo),y
    inc idx__gfx_src_offset
    lda cnt__copied_char_rows
    cmp data__graphics_block_len
    beq add_blank_char_pair
    dec idx__gfx_dst_offset
    bne copy_char_row_both_ways
    lda #<data__second_char_set+16
    jsr advance_dst_pointer
    lda #GRAPHICS_SIZE_CHAR
    jsr advance_src_pointer
    jmp copy_next_char_pair
add_blank_char_pair:
    // All bytes are copied: close the group with the two blank characters and keep the address after them for the next
    // group of the same set.
    lda #GRAPHICS_SIZE_CHAR_PAIR        // two blank characters of 8 bytes
    sta cnt__num_bytes_lo
    lda #GRAPHICS_SIZE_CHAR_PAIR
    jsr advance_dst_pointer
    lda #$00
    sta data__fill_gap_len
    lda #$01
    sta data__fill_run_len
    lda data__fill_value
    jsr fill_runs_with_gaps
    lda #GRAPHICS_SIZE_CHAR_PAIR
    jsr calc_offset_pointer
    lda data__char_set_choice
    beq keep_second_set_next_addr
    lda ptr__offset_dst_lo
    sta data__first_char_set_next_addr_lo
    lda ptr__offset_dst_hi
    sta data__first_char_set_next_addr_hi
    rts
keep_second_set_next_addr:
    lda ptr__offset_dst_lo
    sta data__second_char_set_next_addr_lo
    lda ptr__offset_dst_hi
    sta data__second_char_set_next_addr_hi
    rts

//----------------------------------------------------------------------------------------------------------------------
// Calculates a second pointer that lies a given number of bytes past the destination pointer.
// Requires:
// - A: number of bytes to add (0-255)
// - ptr__dst_lo: destination pointer, low byte then high byte
// Preserves:
// - X
// - Y
// - ptr__dst_lo: the destination pointer itself does not move
// Mutates:
// - A: low byte of the second pointer
// - ptr__offset_dst_lo: low byte of the second pointer
// - ptr__offset_dst_hi: high byte of the second pointer
// Notes:
// - Only copy_chars_with_upside_down_copy uses it. With 7 the second pointer serves to write the upside-down copy just
//   after the upright one. With 16 it gives the address after the two blank characters, where the next group goes.
//----------------------------------------------------------------------------------------------------------------------
calc_offset_pointer:
    clc
    adc ptr__dst_lo
    sta ptr__offset_dst_lo
    lda ptr__dst_hi
    adc #$00
    sta ptr__offset_dst_hi
    lda ptr__offset_dst_lo
    rts

//----------------------------------------------------------------------------------------------------------------------
// Copies a block of graphics from the program to the memory it is shown from, during set-up.
// Requires:
// - ptr__gfx_src_lo: first byte to copy
// - ptr__dst_lo: where the first byte goes
// - cnt__num_bytes_lo, cnt__copy_bytes_left_hi: number of bytes to copy, less one
// Preserves:
// - X
// Mutates:
// - ptr__gfx_src_lo: the byte after the last one read
// - ptr__dst_lo: the byte after the last one written
// - cnt__num_bytes_lo, cnt__copy_bytes_left_hi: both left at $FF
// - Y: 0
// Notes:
// - Set-up calls it three times, for 376, 24 and 960 bytes. The last block is 15 sprite shapes of 64 bytes.
//----------------------------------------------------------------------------------------------------------------------
copy_graphics_bytes:
    ldy #$00
copy_next_graphics_byte:
    lda (ptr__gfx_src_lo),y
    sta (ptr__dst_lo),y
    inc ptr__gfx_src_lo
    bne advance_graphics_dst
    inc ptr__gfx_src_hi
advance_graphics_dst:
    inc ptr__dst_lo
    bne count_graphics_byte
    inc ptr__dst_hi
count_graphics_byte:
    lda cnt__num_bytes_lo
    sec
    sbc #$01
    sta cnt__num_bytes_lo
    bcs copy_next_graphics_byte         // borrow only after a pass at 0, so one byte more than the count is copied
    lda cnt__copy_bytes_left_hi
    sec
    sbc #$01
    sta cnt__copy_bytes_left_hi
    bcs copy_next_graphics_byte
    rts

.segment GraphicsSetup2

//----------------------------------------------------------------------------------------------------------------------
// Makes a copy of a 16-row graphics block with its picture rotated sideways by the number of bits in A.
// Requires:
// - A: number of bits to rotate by (0 would count as 256)
// - ptr__shift_src_lo: address of the block to copy, low byte first
// - ptr__graphics_block_lo: address the rotated copy is written to, low byte first
// - data__graphics_block_len: width of the block in columns of 16 bytes
// - flag__is_lane_moving_right: direction, 0 rotates each byte left, any other value right
// Preserves:
// - ptr__shift_src_lo: put back at the end, so the next call can start from the same block
// Mutates:
// - ptr__graphics_block_lo: moved forward to the first byte after the copy
// - data__shifted_block_len: size of the block in bytes
// Notes:
// - The first pass rotates the source into the copy by one bit; every later pass rotates the copy in place by one more.
// - A bit pushed out of one column enters the next one, and the bit pushed out of the last column comes back in the
//   first, so nothing of the picture is lost.
// - When rotating right the columns lie from left to right in memory, when rotating left from right to left. The lanes
//   draw them in the same order: draw_lane_columns goes left for turtles and for vehicles that run left.
// - The copies let a lane move by two pixels: idx__lane_object_shift picks the copy to draw.
//----------------------------------------------------------------------------------------------------------------------
make_shifted_graphics:
    sta cnt__bit_shifts_to_make
    lda ptr__shift_src_lo
    pha                                 // the source pointer is reused for the later passes
    lda ptr__shift_src_hi
    pha
rotate_block_one_bit:
    ldy #$00
    clc
rotate_pixel_row:
    // Rotate one pixel row by one bit, column by column: the same row of the next column is 16 bytes further on. Y
    // counts the 16 rows.
    lda #$00                            // Y from $00 up to $0F, 16 passes
    sta cnt__shifted_cols               // columns of this row rotated so far
    lda ptr__shift_src_lo
    sta ptr__gfx_src_lo
    lda ptr__shift_src_hi
    sta ptr__gfx_src_hi
    lda ptr__graphics_block_lo
    sta ptr__dst_lo
    lda ptr__graphics_block_hi
    sta ptr__dst_hi
rotate_column_byte:
    lda (ptr__gfx_src_lo),y
    ldx flag__is_lane_moving_right
    beq rotate_byte_left
    ror
    jmp store_rotated_byte
rotate_byte_left:
    rol
store_rotated_byte:
    php                                 // keeps the bit pushed out, for the next column
    sta (ptr__dst_lo),y
    inc cnt__shifted_cols
    lda cnt__shifted_cols
    cmp data__graphics_block_len
    beq wrap_last_bit
    lda #GRAPHICS_SIZE_CHAR_PAIR
    jsr advance_src_pointer
    lda #GRAPHICS_SIZE_CHAR_PAIR
    jsr advance_dst_pointer
    plp
    jmp rotate_column_byte
wrap_last_bit:
    lda #WRAPPED_BIT_LEFT               // lowest bit when rotating left, highest when rotating right
    ldx flag__is_lane_moving_right
    beq add_wrapped_bit
    lda #WRAPPED_BIT_RIGHT
add_wrapped_bit:
    plp
    bcc next_pixel_row
    ora (ptr__graphics_block_lo),y
    sta (ptr__graphics_block_lo),y
next_pixel_row:
    iny
    cpy #GRAPHICS_SIZE_CHAR_PAIR        // also leaves the carry clear for the next row's first column
    bne rotate_pixel_row
    // One bit done. Any further pass takes the copy as its own source.
    dec cnt__bit_shifts_to_make
    beq finish_shifted_copy
    lda ptr__graphics_block_lo
    sta ptr__shift_src_lo
    lda ptr__graphics_block_hi
    sta ptr__shift_src_hi
    jmp rotate_block_one_bit
finish_shifted_copy:
    pla
    sta ptr__shift_src_hi
    pla
    sta ptr__shift_src_lo
    lda data__graphics_block_len
    asl
    asl
    asl
    asl
    sta data__shifted_block_len
    ldx #<ptr__graphics_block_lo        // selects ptr__graphics_block_lo
    jsr advance_zp_pointer
    rts

//----------------------------------------------------------------------------------------------------------------------
// Moves the pointer that set-up writes graphics and screen colors through forward by the number of bytes in A.
// Requires:
// - A: number of bytes to move forward (8 or 16 when copying graphics, the length of the run when filling color RAM)
// - ptr__dst_lo: address to move on from, low byte first
// Preserves:
// - X
// - Y
// Mutates:
// - ptr__dst_lo: moved forward by A, with the carry taken into the high byte
// - A: high byte of the new address
//----------------------------------------------------------------------------------------------------------------------
advance_dst_pointer:
    clc
    adc ptr__dst_lo
    sta ptr__dst_lo
    lda ptr__dst_hi
    adc #$00
    sta ptr__dst_hi
    rts

//----------------------------------------------------------------------------------------------------------------------
// Moves the source pointer of the graphics set-up loops forward by the number of bytes in A.
// Requires:
// - A: bytes to move forward (the callers pass 8 or 16)
// - ptr__gfx_src_lo: the 16-bit source address
// Preserves:
// - X
// - Y
// Mutates:
// - A: high byte of the new source address
// - ptr__gfx_src_lo: the source address moved forward
//----------------------------------------------------------------------------------------------------------------------
advance_src_pointer:
    clc
    adc ptr__gfx_src_lo
    sta ptr__gfx_src_lo
    lda ptr__gfx_src_hi
    adc #$00                            // only the carry out of the low byte
    sta ptr__gfx_src_hi
    rts

//----------------------------------------------------------------------------------------------------------------------
// Moves the zero page pointer chosen by X forward by the number of bytes in A.
// Requires:
// - A: number of bytes to move forward (0 to 255)
// - X: zero page address of the pointer's low byte; the high byte follows it
// Preserves:
// - Y
// Mutates:
// - the two-byte pointer at X: moved forward by A
// - A: high byte of the moved pointer
// - X: one higher, at the pointer's high byte
// Notes:
// - Used while the graphics are set up, for ptr__shift_src_lo, ptr__graphics_block_lo and ptr__sprite_shape_dst_lo.
//----------------------------------------------------------------------------------------------------------------------
advance_zp_pointer:
    clc
    adc ZERO_PAGE,x                     // ZERO_PAGE is address 0, so X alone picks the pointer
    sta ZERO_PAGE,x
    inx
    lda ZERO_PAGE,x
    adc #$00                            // only the carry out of the low byte
    sta ZERO_PAGE,x
    rts

//----------------------------------------------------------------------------------------------------------------------
// Copies the eight-byte shape of the character whose code is in A from the character ROM to the character set being
// built.
// Requires:
// - A: character code; bit 7 picks the reversed shapes, bit 6 is ignored
// - ptr__dst_lo: address the shape is written to, low byte first
// - R6510: $33, which puts the character ROM at SP0X in place of the chip registers
// Preserves:
// - X
// Mutates:
// - ptr__dst_lo: moved forward by 8, ready for the next shape
// - ptr__gfx_src_lo: address of the shape that was copied
// - A: high byte of the new ptr__dst_lo
// - Y: 8
// Notes:
// - The shape's address is SP0X + 8 * (code AND 63), and 1024 bytes further on when bit 7 of the code is set.
// - Bit 6 is shifted out and never used, so codes 64 to 127 give the same shapes as codes 0 to 63.
//----------------------------------------------------------------------------------------------------------------------
copy_char_shape:
    clc
    asl
    php                                 // keeps bit 7 of the code, now in the carry, for later
    asl
    asl
    sta ptr__gfx_src_lo
    lda #$00
    adc #CHAR_ROM_PAGE                  // carry is bit 5 of the code: codes 32 to 63 lie 256 bytes further on
    sta ptr__gfx_src_hi
    pla
    and #$01                            // the carry bit of the saved status: bit 7 of the code
    asl
    asl
    adc ptr__gfx_src_hi                 // reversed shapes start at +$0400
    sta ptr__gfx_src_hi
    ldy #$00
copy_char_shape_row:
    lda (ptr__gfx_src_lo),y             // Y from $00 up to $07, 8 passes
    sta (ptr__dst_lo),y
    iny
    cpy #GRAPHICS_SIZE_CHAR
    bne copy_char_shape_row
    lda #GRAPHICS_SIZE_CHAR
    jsr advance_dst_pointer
    rts

.segment GraphicsSetup3

//----------------------------------------------------------------------------------------------------------------------
// Writes a left-to-right mirrored copy of one sprite shape and moves on to the place for the next one.
// Requires:
// - ptr__gfx_src_lo: the sprite shape to mirror
// - ptr__sprite_shape_dst_lo: where the mirrored shape goes
// Mutates:
// - ptr__sprite_shape_dst_lo: moved forward by 64 bytes, to the next sprite shape
// - A
// - X
// - Y
// Notes:
// - A sprite row is three bytes. Mirroring it takes two steps: the three bytes change places, and the eight bits in
//   each byte are reversed.
// - Single bits are reversed, not pairs, so the result is a true mirror image only for a hires shape.
// - Only the 63 shape bytes are written; the spare 64th byte is left alone.
// - Set-up uses it four times: for two shapes of the frog and for the two shapes of the snake.
//----------------------------------------------------------------------------------------------------------------------
mirror_sprite_shape:
    ldy #SPRITE_PICTURE_BYTES - 1       // last of the 63 shape bytes; the copy is filled backwards
    sty idx__gfx_dst_offset
    ldy #SPRITE_PICTURE_BYTES - SPRITE_ROW_BYTES  // left byte of the bottom row
    sty idx__gfx_src_offset
mirror_sprite_row:
    // One row at a time from the bottom up: the source row is read left to right while the copy is written right to
    // left.
    lda #SPRITE_ROW_BYTES
    sta cnt__mirror_row_bytes_left
mirror_sprite_byte:
    ldx #BITS_IN_BYTE
    ldy idx__gfx_src_offset
    lda (ptr__gfx_src_lo),y
reverse_next_bit:
    ror                                 // lowest bit leaves first and ends up highest in the copy
    rol data__mirrored_byte
    dex
    bne reverse_next_bit
    lda data__mirrored_byte
    ldy idx__gfx_dst_offset
    sta (ptr__sprite_shape_dst_lo),y
    dec idx__gfx_dst_offset
    bmi advance_to_next_sprite_shape
    inc idx__gfx_src_offset
    dec cnt__mirror_row_bytes_left
    bne mirror_sprite_byte
    lda idx__gfx_src_offset
    sec
    sbc #2 * SPRITE_ROW_BYTES           // from just past this row back to the left byte of the row above
    sta idx__gfx_src_offset
    jmp mirror_sprite_row
advance_to_next_sprite_shape:
    ldx #<ptr__sprite_shape_dst_lo      // selects ptr__sprite_shape_dst_lo
    lda #GRAPHICS_SIZE_SPRITE
    jsr advance_zp_pointer
    rts

//----------------------------------------------------------------------------------------------------------------------
// Copies one sprite shape with its rows in reverse order, so that the copy is upside down.
// Requires:
// - ptr__gfx_src_lo: first byte of the shape to copy (63 bytes: 21 rows of 3)
// - ptr__sprite_shape_dst_lo: pointer to the first byte of the copy
// Mutates:
// - ptr__sprite_shape_dst_lo: moved forward by 64 bytes, to the next sprite shape
// - A
// - X
// - Y
// Notes:
// - The three bytes of a row keep their order, so left and right are not swapped.
// - Only the 63 shape bytes are written; the spare 64th byte is left alone.
// - Set-up uses it twice, both times for a shape of the frog.
//----------------------------------------------------------------------------------------------------------------------
copy_sprite_upside_down:
    ldy #SPRITE_PICTURE_BYTES - 1       // last of the 63 bytes of a shape
    sty idx__gfx_dst_offset
    ldy #SPRITE_ROW_BYTES - 1           // last byte of the top row
    sty idx__gfx_src_offset
copy_flipped_sprite_row:
    // The copy is filled from its last byte back to its first, while the source is read from its top row down. Within a
    // row both go right to left.
    ldx #SPRITE_ROW_BYTES
copy_flipped_sprite_byte:
    ldy idx__gfx_src_offset
    lda (ptr__gfx_src_lo),y
    ldy idx__gfx_dst_offset
    sta (ptr__sprite_shape_dst_lo),y
    dec idx__gfx_dst_offset
    bmi advance_to_next_sprite_copy
    dec idx__gfx_src_offset
    dex
    bne copy_flipped_sprite_byte
    clc
    lda idx__gfx_src_offset
    adc #2 * SPRITE_ROW_BYTES           // from before this row's first byte to the next row's last
    sta idx__gfx_src_offset
    jmp copy_flipped_sprite_row
advance_to_next_sprite_copy:
    ldx #<ptr__sprite_shape_dst_lo      // selects ptr__sprite_shape_dst_lo
    lda #GRAPHICS_SIZE_SPRITE           // a shape takes 64 bytes, one more than its picture
    jsr advance_zp_pointer
    rts
