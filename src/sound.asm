#importonce
.filenamespace sound
//----------------------------------------------------------------------------------------------------------------------
// Sound
// Starts a sound by its number, which is also its priority, plays it on the SID one call a frame, and holds the data of
// the nine sounds.
//----------------------------------------------------------------------------------------------------------------------

.segment Sound1

//----------------------------------------------------------------------------------------------------------------------
// Starts the sound whose number is in A, unless a sound with a higher number is still playing.
// Requires:
// - A: sound number (0 to 8), as listed at ptr__snd__sound_list
// - flag__is_sound_playing: 1 while a sound is playing, 0 when none is
// - data__curr_sound_number: number of the sound that is playing
// Mutates:
// - flag__is_sound_playing: 1 when the sound is started
// - data__curr_sound_number: the number of the sound started
// - ptr__sound_data_lo: the sound's three voice bytes, just past its first two bytes
// - data__sound_frames_per_step: player calls from one step of the sound to the next
// - data__sound_bytes_per_step: number of note bytes in one step
// - data__sound_note_form: how the sound's note bytes give the frequency, 0 or 128
// - cnt__sound_step_frames: one less than the delay, so that the first step is due at once
// - flag__is_sound_new: 1, the voices are still to be set up for the sound
// - flag__is_sound_change_pending: 1 when the sound takes over from one that was playing
// Notes:
// - The sound number is also its priority: a sound gives way to the same or a higher number, and a lower number is
//   ignored.
// - Nothing is heard yet: play_current_sound, called from the raster interrupt, does the playing.
//----------------------------------------------------------------------------------------------------------------------
start_sound:
    sta data__new_sound_number
    lda flag__is_sound_playing
    bne check_sound_priority
begin_requested_sound:
    lda data__new_sound_number
    sta data__curr_sound_number
    lda #$01
    sta flag__is_sound_playing
    sta flag__is_sound_new
    lda data__curr_sound_number
    asl
    tax
    lda ptr__snd__sound_list,x
    sta ptr__sound_data_lo
    lda ptr__snd__sound_list+1,x
    sta ptr__sound_data_hi
    // The sound's first byte holds the frames of a step in bits 0-6 and, in bit 7, how its note bytes give the
    // frequency; its second byte is the number of note bytes in a step.
    ldy #$00
    lda (ptr__sound_data_lo),y
    and #SOUND_STEP_FRAMES_MASK
    sta data__sound_frames_per_step
    sta cnt__sound_step_frames
    dec cnt__sound_step_frames          // one short of the delay: the first step is due at once
    lda (ptr__sound_data_lo),y
    and #SOUND_NOTE_IS_HIGH_BYTE
    sta data__sound_note_form
    iny
    lda (ptr__sound_data_lo),y
    sta data__sound_bytes_per_step
    lda #SOUND_HEADER_SIZE
    jsr advance_sound_pointer
keep_curr_sound:
    rts
check_sound_priority:
    lda data__new_sound_number
    cmp data__curr_sound_number
    bcc keep_curr_sound                 // lower number than the sound playing: ignored
    lda #$01
    sta flag__is_sound_change_pending
    bne begin_requested_sound           // always taken

//----------------------------------------------------------------------------------------------------------------------
// Plays the sound that start_sound chose, one call a frame: sets up the three SID voices for a new sound, then plays
// its notes step by step until the end mark.
// Requires:
// - flag__is_sound_playing: 1 while a sound plays; with 0 the call does nothing
// - flag__is_sound_change_pending: 1 when the new sound cut off another one
// - flag__is_sound_new: 1 when the voices are not yet set up for the sound
// - ptr__sound_data_lo: the sound's three voice bytes when it is new, its next step of notes after that
// - data__sound_frames_per_step: frames from one step to the next
// - data__sound_bytes_per_step: notes in a step, one for each voice from voice 1 up
// - data__sound_note_form: how a note byte gives the frequency, 0 for the byte times 64, else the byte times 256
// Mutates:
// - flag__is_sound_playing: 0 once the end mark is reached
// - flag__is_sound_change_pending: 0 after the old sound is silenced
// - flag__is_sound_new: 0 after the voices are set up
// - cnt__sound_step_frames: counts the frames up to the next step
// - ptr__sound_data_lo: moved past the voice bytes or the step just played
// - param__lane_object_col: 0 after a new sound is set up, most likely by mistake
// - cnt__copy_bytes_left_hi: 0 after a new sound is set up, by the same mistake
// Notes:
// - A voice byte holds the sustain level in its high nibble and the waveform in its low nibble. Every sound uses
//   waveform 4, the pulse wave, and a sustain level of 0 for a voice it leaves silent.
// - The gates stay on from the set-up to the end of the sound, so a step changes only the frequencies: the notes run
//   into each other without a new attack.
// - A note byte of 0 sets the frequency to 0, which stops the voice's tone: that is how a sound writes a rest.
// - No other code plays notes on the voices, so only one sound is heard at a time.
//----------------------------------------------------------------------------------------------------------------------
play_current_sound:
    lda flag__is_sound_playing
    beq !return+
    lda flag__is_sound_change_pending
    beq check_new_sound
    lda #$00
    sta flag__is_sound_change_pending
    jmp silence_voices                  // one silent frame, so the new sound's gates start a fresh attack
check_new_sound:
    lda flag__is_sound_new
    beq count_sound_delay
    // Set up the voices for a new sound with the volume off. The two zero page stores after the one to ATDCY1 are most
    // likely a mistake: their addresses are the low bytes of ATDCY2 and ATDCY3, so attack and decay are cleared for
    // voice 1 only, and param__lane_object_col and cnt__copy_bytes_left_hi are cleared instead. Neither does harm. The
    // two registers are 0 from the start and nothing else writes them. The lanes are drawn before the sound player runs
    // and set the column again for each object, and only set-up uses the copy count, loading it before each copy.
    lda #$00
    sta SIGVOL                          // voice 3 audible, high-pass off, band-pass off, low-pass off, VOL 0
    sta ATDCY1                          // ATTACK 0, DECAY 0
    sta data__unused_voice_2_attack_decay
    sta data__unused_voice_3_attack_decay
    // RES 0, external unfiltered, voice 3 unfiltered, voice 2 unfiltered, voice 1 unfiltered
    sta RESON
    lda #$08                            // pulse about half the cycle wide: close to a square wave
    sta PWHI1                           // PW1HI 8
    sta PWHI2                           // PW2HI 8
    sta PWHI3                           // PW3HI 8
    ldx #SID_VOICE_1
    ldy #$00
set_up_sound_voice:
    lda (ptr__sound_data_lo),y          // one voice byte for each voice, Y from 0 to 2
    and #$F0                            // sustain level; the release is always 0
    sta SUREL1,x                        // SUREL1, SUREL2 and SUREL3 in turn
    lda (ptr__sound_data_lo),y
    asl
    asl
    asl
    asl
    ora #$01                            // low nibble is now the waveform; bit 0 opens the gate
    sta VCREG1,x                        // VCREG1, VCREG2 and VCREG3 in turn
    txa
    clc
    adc #SID_VOICE_2
    tax
    iny
    cpy #SOUND_VOICE_COUNT
    bne set_up_sound_voice
    lda #SOUND_VOICE_COUNT
    jsr advance_sound_pointer
    lda #$00
    sta flag__is_sound_new
!return:
    rts
count_sound_delay:
    // Wait until the step's frames have passed, then give each voice its next note. start_sound leaves the count one
    // short of the delay, so the first notes come on the first call after the set-up.
    inc cnt__sound_step_frames
    lda cnt__sound_step_frames
    cmp data__sound_frames_per_step
    bne !return-
    lda #$00
    sta cnt__sound_step_frames
    lda #VOLUME_FULL                    // the set-up left the volume at 0 until these first notes
    sta SIGVOL                          // VOL 15, voice 3 audible, high-pass off, band-pass off, low-pass off
    ldx #SID_VOICE_1
    ldy #$00
play_voice_note:
    lda (ptr__sound_data_lo),y
    cmp #SOUND_END_MARK                 // end mark, so no note can have this value
    beq end_sound
    lda data__sound_note_form
    beq split_note_byte
    lda (ptr__sound_data_lo),y
    sta FREHI1,x                        // the note byte is the high byte of the frequency
    lda #$00
    sta FRELO1,x                        // X is 0, 7 or 14: the registers of voice 1, 2 or 3
    beq next_voice_note                 // always taken
split_note_byte:
    // The note byte times 64 is the frequency: its upper six bits go to the high byte and its two lowest bits to the
    // top of the low byte. This gives finer pitches than the other form, where the byte is the high byte itself.
    lda (ptr__sound_data_lo),y
    lsr
    lsr
    sta FREHI1,x                        // the note's upper six bits
    lda (ptr__sound_data_lo),y
    ror
    ror
    ror
    and #SOUND_NOTE_LOW_BITS_MASK       // the note's two lowest bits, now at the top of the low byte
    sta FRELO1,x                        // a note of 0 leaves the frequency at 0: a rest
next_voice_note:
    txa
    clc
    adc #SID_VOICE_2
    tax
    iny
    cpy data__sound_bytes_per_step
    bne play_voice_note
    lda data__sound_bytes_per_step
    jsr advance_sound_pointer
    rts
end_sound:
    lda #$00
    sta flag__is_sound_playing
silence_voices:
    lda #$00
    sta SIGVOL                          // voice 3 audible, high-pass off, band-pass off, low-pass off, VOL 0
    sta VCREG1                          // waveform goes off with the gate: the voice is cut, not released
    sta VCREG2                          // voice 2 is cut the same way
    sta VCREG3                          // voice 3 is cut the same way
    rts

//----------------------------------------------------------------------------------------------------------------------
// Moves the sound data pointer forward by the number of bytes in A.
// Requires:
// - A: number of bytes to move past (0 to 255)
// - ptr__sound_data_lo: address in the sound data to move on from
// Preserves:
// - X
// - Y
// Mutates:
// - ptr__sound_data_lo: moved forward by A bytes
//----------------------------------------------------------------------------------------------------------------------
advance_sound_pointer:
    clc
    adc ptr__sound_data_lo
    sta ptr__sound_data_lo
    lda #$00                            // only the carry goes into the high byte
    adc ptr__sound_data_hi
    sta ptr__sound_data_hi
    rts

.segment Sound2

//----------------------------------------------------------------------------------------------------------------------
// Addresses of the data of the nine sounds, low byte first, by sound number. start_sound copies the entry of the sound
// it starts to ptr__sound_data_lo.
// A higher number has priority over a lower one:
// - 0: the frog starts a move
// - 1: the frog meets sprite 1 and earns a bonus
// - 2: the frog fills an opening
// - 3: the frog is lost in the river, on no floating object
// - 4: the frog is lost in any other way
// - 5: five units of time are left
// - 6: the last frog of the game is lost
// - 7: the last opening of the round is filled
// - 8: a new game or the next round starts
// The data of every sound has the same form:
// - Byte 0: the frames a step lasts in bits 0-6; bit 7 is set when a note byte is the high byte of the frequency, and
//   clear when it is multiplied by 64.
// - Byte 1: the number of note bytes in a step, one for each voice from voice 1 up.
// - Bytes 2 to 4: one byte for each voice, the sustain level in the high nibble and the waveform in the low nibble.
// - Then the steps, closed by $FF. A note of 0 is a rest.
//----------------------------------------------------------------------------------------------------------------------
ptr__snd__sound_list:
    .word snd__frog_move
    .word snd__sprite_1_bonus
    .word snd__opening_filled
    .word snd__frog_lost_in_river
    .word snd__frog_lost
    .word snd__time_warning
    .word snd__game_over
    .word snd__round_complete
    .word snd__game_or_round_start

//----------------------------------------------------------------------------------------------------------------------
// Sound 8, the tune that opens a new game and each next round: 29 steps of 12 frames and three notes.
// Voice 1 has the melody and voices 2 and 3 the accompaniment; voice 3 rests in every other step.
//----------------------------------------------------------------------------------------------------------------------
snd__game_or_round_start:
    .byte 12, 3
    .byte sustain_wave(9, WAVE_PULSE), sustain_wave(9, WAVE_PULSE), sustain_wave(9, WAVE_PULSE)
    .byte NOTE_A4, NOTE_F3, NOTE_REST, NOTE_F4, NOTE_F3, NOTE_A3
    .byte NOTE_F4, NOTE_C3, NOTE_REST, NOTE_F4, NOTE_F3, NOTE_A3
    .byte NOTE_A4, NOTE_F3, NOTE_REST, NOTE_F4, NOTE_F3, NOTE_A3
    .byte NOTE_F4, NOTE_C3, NOTE_REST, NOTE_F4, NOTE_F3, NOTE_A3
    .byte NOTE_B_FLAT_4, NOTE_G3, NOTE_REST, NOTE_B_FLAT_4, NOTE_G3, NOTE_B_FLAT_3
    .byte NOTE_A4, NOTE_D3, NOTE_REST, NOTE_A4, NOTE_G3, NOTE_B_FLAT_3
    .byte NOTE_G4, NOTE_G3, NOTE_REST, NOTE_REST, NOTE_G3, NOTE_B_FLAT_3
    .byte NOTE_REST, NOTE_C3, NOTE_REST, NOTE_REST, NOTE_G3, NOTE_B_FLAT_3
    .byte NOTE_B_FLAT_4, NOTE_G3, NOTE_REST, NOTE_B_FLAT_4, NOTE_G3, NOTE_B_FLAT_3
    .byte NOTE_A4, NOTE_C3, NOTE_REST, NOTE_A4, NOTE_G3, NOTE_B_FLAT_3
    .byte NOTE_G4, NOTE_G3, NOTE_REST, NOTE_G4, NOTE_G3, NOTE_B_FLAT_3
    .byte NOTE_D5, NOTE_C3, NOTE_REST, NOTE_D5, NOTE_G3, NOTE_B_FLAT_3
    .byte NOTE_C5, NOTE_G3, NOTE_REST, NOTE_B_FLAT_4, NOTE_G3, NOTE_B_FLAT_3
    .byte NOTE_A4, NOTE_C3, NOTE_REST, NOTE_G4, NOTE_G3, NOTE_B_FLAT_3
    .byte NOTE_F4, NOTE_F3, NOTE_A3
    .byte SOUND_END_MARK

//----------------------------------------------------------------------------------------------------------------------
// Sound 6, the tune for the end of the game, when no player has a frog left: 60 steps of 4 frames and two notes, the
// melody and its accompaniment.
//----------------------------------------------------------------------------------------------------------------------
snd__game_over:
    .byte 4, 2
    .byte sustain_wave(9, WAVE_PULSE), sustain_wave(9, WAVE_PULSE), sustain_wave(0, WAVE_PULSE)
    .byte NOTE_G4, NOTE_E3, NOTE_G4, NOTE_E3, NOTE_G4, NOTE_E3, NOTE_G4, NOTE_E3
    .byte NOTE_REST, NOTE_G3, NOTE_REST, NOTE_G3, NOTE_G4, NOTE_G3, NOTE_G4, NOTE_G3
    .byte NOTE_C5, NOTE_E3, NOTE_C5, NOTE_E3, NOTE_C5, NOTE_E3, NOTE_REST, NOTE_REST
    .byte NOTE_C5, NOTE_G3, NOTE_C5, NOTE_G3, NOTE_C5, NOTE_G3, NOTE_C5, NOTE_G3
    .byte NOTE_E5, NOTE_C3, NOTE_E5, NOTE_C3, NOTE_E5, NOTE_C3, NOTE_E5, NOTE_C3
    .byte NOTE_D5, NOTE_G3, NOTE_C5, NOTE_G3, NOTE_B4, NOTE_G3, NOTE_A4, NOTE_G3
    .byte NOTE_G4, NOTE_E3, NOTE_G4, NOTE_E3, NOTE_G4, NOTE_E3, NOTE_G4, NOTE_E3
    .byte NOTE_G4, NOTE_G3, NOTE_G4, NOTE_G3, NOTE_G4, NOTE_G3, NOTE_G4, NOTE_G3
    .byte NOTE_F4, NOTE_D3, NOTE_F4, NOTE_D3, NOTE_F4, NOTE_D3, NOTE_REST, NOTE_REST
    .byte NOTE_G4, NOTE_G3, NOTE_G4, NOTE_G3, NOTE_G4, NOTE_G3, NOTE_REST, NOTE_REST
    .byte NOTE_D4, NOTE_F3, NOTE_D4, NOTE_F3, NOTE_D4, NOTE_F3, NOTE_REST, NOTE_REST
    .byte NOTE_G4, NOTE_G3, NOTE_G4, NOTE_G3, NOTE_G4, NOTE_G3, NOTE_REST, NOTE_REST
    .byte NOTE_E4, NOTE_C3, NOTE_E4, NOTE_C3, NOTE_E4, NOTE_C3, NOTE_REST, NOTE_REST
    .byte NOTE_G4, NOTE_G3, NOTE_G4, NOTE_G3, NOTE_G4, NOTE_G3, NOTE_REST, NOTE_REST
    .byte NOTE_C4, NOTE_E3, NOTE_C4, NOTE_E3, NOTE_C4, NOTE_E3, NOTE_C4, NOTE_E3
    .byte SOUND_END_MARK

//----------------------------------------------------------------------------------------------------------------------
// Sound 7, the tune for a completed round, when the last opening is filled: 29 steps of 12 frames and two notes, the
// melody and its accompaniment.
// The rising phrase of the first eight steps comes back after the sixteenth, and the last five steps fall to the note
// the tune starts on. The next round waits for the end of the tune.
//----------------------------------------------------------------------------------------------------------------------
snd__round_complete:
    .byte 12, 2
    .byte sustain_wave(9, WAVE_PULSE), sustain_wave(9, WAVE_PULSE), sustain_wave(0, WAVE_PULSE)
    .byte NOTE_F4, NOTE_A3, NOTE_G4, NOTE_C4, NOTE_A4, NOTE_A3, NOTE_B_FLAT_4, NOTE_C4
    .byte NOTE_C5, NOTE_A3, NOTE_REST, NOTE_C4, NOTE_A4, NOTE_A3, NOTE_REST, NOTE_C4
    .byte NOTE_F4, NOTE_A3, NOTE_G4, NOTE_C4, NOTE_A4, NOTE_A3, NOTE_G4, NOTE_C4
    .byte NOTE_F4, NOTE_A3, NOTE_REST, NOTE_C4, NOTE_F4, NOTE_A3, NOTE_REST, NOTE_C4
    .byte NOTE_F4, NOTE_A3, NOTE_G4, NOTE_C4, NOTE_A4, NOTE_A3, NOTE_B_FLAT_4, NOTE_C4
    .byte NOTE_C5, NOTE_A3, NOTE_REST, NOTE_C4, NOTE_A4, NOTE_A3, NOTE_REST, NOTE_C4
    .byte NOTE_C5, NOTE_B_FLAT_3, NOTE_B_FLAT_4, NOTE_C4, NOTE_A4, NOTE_B_FLAT_3, NOTE_G4, NOTE_C4
    .byte NOTE_F4, NOTE_A3
    .byte SOUND_END_MARK

//----------------------------------------------------------------------------------------------------------------------
// Sound 0, played each time the frog starts a move: 8 steps of one frame and three notes. $FE is a note like any other,
// close to the highest frequency the SID can play.
//----------------------------------------------------------------------------------------------------------------------
snd__frog_move:
    .byte SOUND_NOTE_IS_HIGH_BYTE | 1, 3
    .byte sustain_wave(8, WAVE_PULSE), sustain_wave(4, WAVE_PULSE), sustain_wave(2, WAVE_PULSE)
    .byte $09,$24,$17, $26,$FE,$FE, $2F,$FE,$FE, $30,$FE,$FE
    .byte $39,$FE,$FE, $3A,$FE,$FE, $4B,$E2,$FE, $42,$4C,$E3
    .byte SOUND_END_MARK

//----------------------------------------------------------------------------------------------------------------------
// Sound 4, for a frog that is lost in any way but in the water of the river: 29 steps of one frame and three notes.
// Voice 1 jumps up after the first step and then falls almost without a break.
//----------------------------------------------------------------------------------------------------------------------
snd__frog_lost:
    .byte SOUND_NOTE_IS_HIGH_BYTE | 1, 3
    .byte sustain_wave(12, WAVE_PULSE), sustain_wave(2, WAVE_PULSE), sustain_wave(1, WAVE_PULSE)
    .byte $08,$2D,$E2, $1B,$FE,$FE, $18,$79,$FE, $16,$43,$FE
    .byte $14,$3D,$FE, $12,$FE,$FE, $10,$32,$FE, $10,$2E,$FE
    .byte $0F,$2B,$FE, $10,$43,$FE, $0D,$3F,$FE, $0B,$24,$FE
    .byte $0C,$21,$FE, $0B,$1F,$FE, $0A,$1E,$32, $0A,$1D,$30
    .byte $09,$1B,$2D, $09,$2C,$3E, $09,$19,$FE, $08,$19,$FE
    .byte $08,$17,$26, $07,$17,$43, $07,$17,$42, $07,$14,$3F
    .byte $06,$15,$2F, $07,$14,$2E, $13,$2C,$FE, $06,$13,$1E
    .byte $06,$12,$1D
    .byte SOUND_END_MARK

//----------------------------------------------------------------------------------------------------------------------
// Sound 3, for a frog that is lost in the river because it is on no floating object: 33 steps of one frame and two
// notes. The notes of voice 1 rise and fall several times.
//----------------------------------------------------------------------------------------------------------------------
snd__frog_lost_in_river:
    .byte SOUND_NOTE_IS_HIGH_BYTE | 1, 2
    .byte sustain_wave(6, WAVE_PULSE), sustain_wave(1, WAVE_PULSE), sustain_wave(0, WAVE_PULSE)
    .byte $08,$0F, $07,$10, $1E,$27, $22,$65, $26,$74, $2B,$09
    .byte $32,$FE, $36,$FE, $2F,$38, $28,$31, $23,$2B, $1F,$2B
    .byte $1D,$58, $1E,$3B, $22,$65, $25,$73, $2B,$1E, $32,$27
    .byte $33,$1D, $2C,$1D, $26,$34, $22,$66, $1E,$2A, $1F,$57
    .byte $1E,$5E, $23,$6A, $28,$21, $2D,$1E, $1F,$34, $32,$27
    .byte $2B,$1D, $25,$31, $22,$11
    .byte SOUND_END_MARK

// Sound 2, for a frog that fills an opening in the far bank: 25 steps of one frame and two notes.
snd__opening_filled:
    .byte SOUND_NOTE_IS_HIGH_BYTE | 1, 2
    .byte sustain_wave(5, WAVE_PULSE), sustain_wave(2, WAVE_PULSE), sustain_wave(0, WAVE_PULSE)
    .byte $04,$0E, $17,$26, $16,$31, $16,$1C, $17,$28, $16,$2B
    .byte $18,$27, $1B,$28, $1C,$2A, $16,$1E, $18,$30, $1B,$34
    .byte $1C,$10, $1C,$40, $1F,$33, $1F,$44, $04,$1F, $03,$1B
    .byte $1D,$2E, $08,$23, $1B,$23, $1D,$2A, $13,$1D, $1D,$41
    .byte $1E,$44
    .byte SOUND_END_MARK

//----------------------------------------------------------------------------------------------------------------------
// Sound 1, for a frog that meets sprite 1 and earns a bonus: 73 steps of one frame and one note, climbing in short
// rising runs.
//----------------------------------------------------------------------------------------------------------------------
snd__sprite_1_bonus:
    .byte SOUND_NOTE_IS_HIGH_BYTE | 1, 1
    .byte sustain_wave(11, WAVE_PULSE), sustain_wave(0, WAVE_PULSE), sustain_wave(0, WAVE_PULSE)
    .byte $0A, $0B, $0B, $0C, $0E, $0B, $0C, $0C, $0D, $0D, $0B, $0C
    .byte $0D, $0C, $0E, $0F, $0E, $0C, $0E, $0F, $10, $0E, $0E, $0F
    .byte $0F, $10, $0D, $0F, $0F, $10, $12, $10, $0F, $10, $12, $13
    .byte $10, $10, $10, $12, $14, $12, $11, $12, $14, $16, $19, $12
    .byte $14, $16, $19, $1B, $13, $16, $18, $1A, $1D, $14, $18, $1A
    .byte $1D, $1E, $16, $19, $1D, $1F, $24, $2B, $1C, $1E, $24, $2B
    .byte $32
    .byte SOUND_END_MARK

//----------------------------------------------------------------------------------------------------------------------
// Sound 5, the warning when five units of time are left: 17 steps of 3 frames and one note. Three falling notes with
// rests between them, played three times.
//----------------------------------------------------------------------------------------------------------------------
snd__time_warning:
    .byte 3, 1
    .byte sustain_wave(9, WAVE_PULSE), sustain_wave(0, WAVE_PULSE), sustain_wave(0, WAVE_PULSE)
    .byte NOTE_F3, NOTE_REST, NOTE_E_FLAT_3, NOTE_REST, NOTE_D3, NOTE_REST
    .byte NOTE_F3, NOTE_REST, NOTE_E_FLAT_3, NOTE_REST, NOTE_D3, NOTE_REST
    .byte NOTE_F3, NOTE_REST, NOTE_E_FLAT_3, NOTE_REST, NOTE_D3
    .byte SOUND_END_MARK
