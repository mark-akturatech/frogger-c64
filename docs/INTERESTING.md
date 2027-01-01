# Frogger: interesting discoveries

What the code shows of its developer, surprises, tricks and things worth changing. All addresses are those of the program this source builds. Tables show the original bytes.

## Developer characteristics

What the code shows of the way the program was made. It records what was done and what that costs or saves; where a reason is given, it is only a possible one.

The idea behind most of the program is to do the work before play starts. The file holds each picture only once. With the display off, set-up makes the lower halves, the versions shifted sideways and the sprites that face the other way. In play, moving an object by two pixels is then only a matter of picking another first character code. This keeps the file small and the drawing quick, and it is paid for in character codes: the last version of the crocodile starts at code $F1 and takes 14 codes, which leaves one code after it in the first set.[^1]

Smooth movement is traded for room and time. Logs, turtles and vehicles are made of characters, so a lane can hold several wide objects, and only four sprites are ever switched on, for the frogs, the crocodile's head and the snake. The price is in the motion. A lane gets its turn in every third frame only, and the fastest entry of the speed table moves it a whole column, eight pixels, in one go.[^2]

What differs from round to round is kept in data, not in code. The routines that move and draw a lane never ask which round it is; a layout number and a speed level pick rows from two tables. Exceptions go into spare bits of the same bytes: the top bit of a position marks a crocodile or a diving group, and a speed entry holds a wait and a step in its two halves. Another round of this kind takes more bytes but hardly any code.[^3]

One value often does two jobs. A sound's number is also its rank, the sprite pointer of the crocodile's head is also the record of which picture comes next, and the first picture of a lost frog tells `lose_frog` which sound to play. This saves variables and tests. It also ties things together out of sight: with another first picture for a frog that was hit, the sound would change as well, because `lose_frog` compares the picture number with 107.[^4]

A new case is often dressed up so that an existing routine can handle it. The river moves the frog through the joystick's routines, the snake's turning points are stored in the form of a sprite position, and a second player is the same set of variables with other contents. The rules are then written only once. The cost is some care around the call, such as saving the frog's step count and putting it back, or exchanging 60 bytes when the turn passes.[^5]

In the small, the code is plain rather than tight. Of 145 subroutine calls, 22 are followed directly by a return, as at $6F88, where a single jump would save a byte and a few cycles. `draw_openings_and_clear_road` writes out the same few lines for each picture instead of looking up its first character. `draw_status_lines` copies R= and FAST or SLOW to the screen every time it runs, changed or not. One effect is that each routine can be read on its own.[^6]

Almost everything passes through zero page, which takes 794 of the program's 1,258 memory accesses. Routines are handed their values in fixed cells there, such as the character code and the number of columns for `draw_lane_columns`, and X is set aside in a cell too; registers seldom go to the stack. That makes for short, fast instructions, but cells have to be shared. The direction that steers the lane drawing in play, for example, steers the shifting of the graphics during set-up.[^7]

Some things are done in two ways. `draw_log` tests one limit with BCC and, a few instructions later, another with BPL, which is right only because the columns stay small. Fills count down from an address one byte too low, so that the loop can end at zero, while copies of text count up and compare. `advance_zp_pointer` can move any pointer in zero page, yet three pointers have a routine of their own for it. This may show parts written at different times, but the code does not settle that.[^8]

Not every idea here is the developer's own. The game is a licensed conversion of Konami's arcade game, so its basic idea was given. No source found names the programmer of this version or says who drew its pictures.[^9]

## The screen

Nine lanes slide past at different speeds, with sprites riding on some of them. How little machinery that takes is the most instructive part of the program.

One screen uses two character sets. `run_game_from_irq` runs twice a frame, at raster lines 161 and 252, and switches the set each time: the one at $4800 for the river half, the one at $5000 for the road half. The same character code is therefore a piece of a log in one half and a piece of a lorry in the other. A memory viewer that knows only one set shows half of the picture as garbage.[^10]

The handler remembers which raster line it asked for. It stores the line in `data__irq_raster_line` as well as in the video chip, and on the next entry compares that copy with 252 to choose its half of the work. One interrupt vector serves both halves and never has to be changed.[^11]

The lanes move in steps of two pixels, yet the scroll register plays no part in it. Set-up makes copies of every log, crocodile, turtle and vehicle shifted sideways by two, four and six pixels. Each lane keeps a place from 0 to 3 within a character column, which picks the copy to draw. Only when that place reaches 4 does the lane go on by a whole column.[^12]

The nine lanes are not all moved in one frame. `move_next_lane` handles one lane per call and is called three times a frame, so every lane gets its turn once in three frames and the work is spread evenly.[^13]

A lane is a ring of 50 columns, of which the screen shows 40. An object that leaves at one edge spends ten columns out of sight before it returns at the other, and objects that are only partly on the screen need no special case: columns outside the 40 are simply not drawn.[^14]

The turtles, the log and the vehicles are stored as upper halves only. While `copy_chars_with_upside_down_copy` copies a character, it writes the same byte through a second pointer whose index runs backwards, which gives the lower half as an upside-down copy. That is why all of them look the same above and below the middle.[^15]

The first turtle picture is built in the wrong place on purpose. It is needed only as the source of its shifted copies, so set-up puts it in the 64 bytes just before the first character set, where it uses up no character codes. Those bytes are the end of the bottom screen row and the sprite pointers. The display is still off, and the real contents are written over it before anyone can see it.[^16]

## The creatures and the rules

The river carries the frog with the joystick's own routines. When a lane moves under the frog, `move_next_lane` calls `move_frog_left` or `move_frog_right` for each pixel. Those routines end a move when their step count runs out, so the count is saved, held at 2 during the ride and put back afterwards.[^17]

The road and the river judge the frog in opposite ways. On the road it is lost when the video chip reports that its sprite touches the characters. In the river that report would be useless, because touching something is what keeps the frog alive. `check_frog_in_river` works out the edges of every object from the lane's layout and position instead, and loses the frog when it lies between none of them.[^18]

The snake walks to and fro on a moving log without knowing about the log. `carry_sprite_3_with_lane` moves its two turning points along with the lane, using the same routine that moves sprites. That works because the turning points are stored exactly like a sprite position: a low byte, and a second byte with the sprite's own ninth bit.[^19]

One 12-step counter makes all the turtles dive. Each lane adds an offset of its own to `cnt__turtle_dive_cycle` and wraps the sum at 12; stages 7 to 11 are the dive, and stage 9 drowns the frog. Lane 1 has the offset 8, so its turtles are always eight stages ahead of the counter.[^20]

There is no random number generator; the player is the source of chance. Whenever a move of the frog ends, `finish_frog_move` copies a delay counter that is always running from 30 down to 1. `take_chance` compares the copy with a limit and lets each number allow one event only. A player who sits still gets no new flies or crocodiles in the openings once the number is used up.[^21]

Points for moving forward cannot be farmed. The game keeps the farthest row of the current frog, and only a move past it stores a new row and earns 10 points. Moving back and forth earns nothing, but every new frog starts again from the bottom.[^22]

The extra frog at every 10,000 points is given without comparing the score with any limit. `add_points_to_score` keeps a copy of the score's top digit; when the digit differs from the copy, the player gets a frog, up to a count of 9, and the copy is renewed.[^23]

## Tables and values to change

The game keeps most of its difficulty in a few small tables, which makes it easy to retune.

`data__lane_speed_list` sets how fast each lane runs. It has six rows of nine lanes, river first: three speed levels for FAST, then three for SLOW. The low four bits are the turns a lane waits, with one turn every three frames; the high four bits are the step in units of two pixels. $11 is two pixels every turn, $12 the same every second turn, and $41, the fastest entry, a whole column every turn.[^24]

```
$5E1C: 11 21 21 12 11 21 21 11 11 21 11 12 21 11 21 41
$5E2C: 11 21 21 11 11 12 11 41 41 11 11 12 11 11 12 12
$5E3C: 21 11 11 11 11 12 12 11 11 11 21 11 11 11 12 11
$5E4C: 12 12 21 21 11 12
```

Keep the step of a speed entry between 1 and 4 and its wait between 1 and 15. A step above 4 gains nothing, since a step is always cut short at the next whole column. A wait of 0 does not mean no wait: the counter is lowered before it is tested, so the lane stands still for 256 turns. A step of 0 in a river lane sends whatever rides on it round for 256 pixels, because those counters too are tested only after the first step.[^25]

`data__lane_layout_list` holds the lanes themselves: five sets of nine records, eight bytes each. A record starts with the kind of object (1 log, 2 turtles, 3 vehicle) and its size, followed by the starting columns and a zero to end the list. The first set, shown here, is the first round. Bit 7 of a column makes the object special: a crocodile in place of a log, or a group of turtles that dives.[^26]

```
$5E65: 01 07 02 11 20 00 00 00 02 02 0B 1A A9 00 00 00
$5E75: 01 0D 01 1A 00 00 00 00 01 05 02 14 26 00 00 00
$5E85: 02 03 10 A0 30 00 00 00 03 09 19 00 00 00 00 00
$5E95: 03 05 0B 1F 00 00 00 00 03 05 0E 18 22 2C 00 00
$5EA5: 03 05 0F 19 23 2D 00 00
```

The zero at the end of a lane's list is needed. The drawing and the river check both read on until they find one, so a record filled with six columns would run into the next lane's record and take its kind and size for columns. Five objects are the safe limit for a lane.[^27]

`flag__is_lane_moving_right_list` gives the direction of each lane, 1 for right and 0 for left. Turning a lane round takes more than its entry here. The shifted copies are made for the original direction, so the objects would jump back and forth within a column. Lane 2 must run right in any case, because the snake is always carried to the right with it.[^28]

```
$5E52: 01 00 01 01 00 01 00 01 00
```

`data__opening_x_pos_list` decides how well a frog must be lined up with an opening. Each pair is the lowest x position that fits and the first one too far right, which leaves 14 pixels per opening. Lower the first value or raise the second of a pair to make the game kinder, but keep the first four pairs in rising order: the search gives up at the first pair that starts to the right of the frog. The last pair looks like the first because it holds only the low bytes of positions past 255.[^29]

```
$5E5B: 2A 38 6A 78 AA B8 EA F8 2A 38
```

The time for each frog is the 30 at $7378, and 32 is the most it can be. The TIME bar has eight columns of four units and never checks for the end of the row. With 33 units it runs past column 39, and the loop that blanks the rest of the bar misses its stopping point: it goes all the way round a page and wipes the top of the screen, in every frame until the time is down to 32.[^30]

`ptr__snd__sound_list` leads to the nine sounds, and the order matters: a sound's number is also its priority, so a sound is never cut off by one with a lower number. From 0 up they are the frog's move, the second frog, an opening filled, lost in the river, lost otherwise, the time warning, game over, round complete, and the start of a game or round.[^31]

```
$7AA2: 98 9E 93 9F 5B 9F 13 9F B6 9E E2 9F DA 9D 58 9E
$7AB2: 7D 9D
```

A sound is easy to write by hand. The first byte is the number of frames per step, the second the number of voices, and the next three give each voice its sustain level and waveform. After that comes one note byte per voice and step, until $FF. With bit 7 of the first byte clear, a note byte is multiplied by 64 to get the frequency; with it set, the byte is the high byte of the frequency. The sound of the frog's move is a small example.[^32]

```
$7BCF: 81 03 84 44 24 09 24 17 26 FE FE 2F FE FE 30 FE
$7BDF: FE 39 FE FE 3A FE FE 4B E2 FE 42 4C E3 FF
```

## Unused and cut features

A second joystick was most likely planned for the second player. Just before the stick is read for a move, `data__waiting_player` is loaded into X: 1 while the first player plays, 0 while the second does. As an index on the read it would give port 1 to the first player and port 2 to the second, but the read has no index, and both players share port 2.[^33]

One byte brings the second joystick back. With $BD at $6B7C the read becomes indexed by X. The first player's frog then no longer listens to port 2. The fire button that pauses the game is read elsewhere and stays on port 2.[^34]

Sprite 4 is most likely what is left of a creature that was cut. The collision check loses the frog when it touches sprite 4 with shape 118, and `switch_sprite_3_row` gives sprite 4 the same height as the snake when that goes to the middle bank. But nothing ever switches the sprite on, and set-up makes no shape 118, so there is no creature to bring back.[^35]

## Oddities

The bonus for one extra comes out right only because of the carry flag. `calc_opening_points` adds 14 in decimal, but the comparison just before it has set the carry, so 15 is added: 150 points, which with the fixed 50 make the 200 that the frog's shape shows. The second bonus adds 28 the same way. That gives 340 points while the shape shows 400, most likely a mistake.[^36]

The rounds follow two cycles that do not match. The lane layout goes round in five and the speed level in three, so the same pair of the two comes back only after 15 rounds. The snake is allowed from the third round on and never forbidden again within a game, so the first two layouts have it too on every later visit.[^37]

The display before a game announces the wrong round. The reset stores 3 both as the round number and as the layout number, and the round that starts at once raises both to 4. Layouts count from 0, so the bottom row says R=04 while the lanes are the fifth layout, the one of round 5.[^38]

The fire button is the pause switch, and it works even before the playfield is there. When it is held from the start, the program pauses between clearing the river and drawing the openings and the road. The half-built screen then stays, and the river is cleared again in every frame.[^39]

Time is counted in frames, 60 to a unit, so a frog's 30 units are 1,800 frames. That is 30 seconds on an NTSC machine and 36 on a PAL one. The same slow beat, at which the TIME bar shrinks, also opens and closes the crocodile's mouth.[^40]

The last 0 of the score is painted on. The score is kept in tens as four decimal digits, and the fifth digit on the screen is part of the fixed text of the status line. A single 1 added to the score is 10 points.[^41]

## Notes

The notes say how each statement is known. An input such as `joystick` is a fixed sequence of stick or key presses, the same in every test; `idle` is none.

[^1]: **Code**. From the code at `$6649`, `$6D61`, `$71B7`, `$7280`, `$72AE`, `$70BC`, `$6F52`, `$6F95`, `$6F9E`, `$6FCB`, `data__crocodile_first_char_list` (`$5E08`).
[^2]: **Code**. From the code at `$6C2C`, `$6C2F`, `$6C32`, `$6FE5`, `$6AEF`, `$6E15`, `$73A9`, `$786B`, `$708B`, `data__lane_speed_list` (`$5E1C`).
[^3]: **Code**. From the code at `$7A83`, `$7A87`, `$7718`, `$772E`, `$6ECE`, `$703C`, `$7731`, `$7738`.
[^4]: **Code**. From the code at `$78E7`, `$78E9`, `$69F6`, `$69FD`, `$74CE`, `$76ED`, `$76EF`, `$76F3`, `$76F7`.
[^5]: **Code**. From the code at `$710A`, `$711C`, `$712A`, `$7133`, `$781B`, `$7826`, `$7A69`, `$00C3`.
[^6]: **Code**. From the code at `$6F88`, `$6F8B`, `$6CBF`, `$7254`, `$6E7B`, `$6E85`, `$6E8F`, `$7422`, `$7480`, `$748E`.
[^7]: **Code**. From the code at `$6F55`, `$6F59`, `$6FE3`, `$6FFC`, `$6EC4`, `$6EFA`, `$6FF3`, `$71B3`.
[^8]: **Code**. From the code at `$6F63`, `$6F65`, `$6F6A`, `$6F6C`, `$6E39`, `$6E3D`, `$7449`, `$7450`, `$7225`, `$720D`, `$7219`, `$79A8`.
[^9]: **Conclusion**. Rests on published research (s3).
[^10]: **Observed**. Tested on VICE with the `idle` input for 500 frames, expecting `$D018` is written by `$6918`, `$6C0D`: confirmed ($D018 was written by $6918, $6C0D). Rests on `$6918`, `$6C0D`, `$6924`, `$6926`, `$6C10`, `$6C12`.
[^11]: **Code**. From the code at `$691B`, `$691D`, `$691F`, `$6929`, `$6C15`.
[^12]: **Observed**. Tested on VICE with the `idle` input for 500 frames, expecting `$0094-$009C` is written by `$7092`, `$709A`: confirmed ($0094-$009C was written by $7092, $709A). Rests on `$7092`, `$7094`, `$709A`, `$70BC`, `$6F52`, `$6F95`, `$700C`, `$6832`, `$6871`.
[^13]: **Code**. From the code at `$6C2C`, `$6C2F`, `$6C32`, `$7076`, `$7135`, `$7139`, `$713B`.
[^14]: **Code**. From the code at `$6FD3`, `$6FDC`, `$6FDF`, `$70B2`, `$70A8`.
[^15]: **Code**. From the code at `$6D59`, `$6D5D`, `$6D61`, `$6D63`, `$6D6B`, `data__graphics_block_list` (`$5D77`).
[^16]: **Observed**. Tested on VICE with the `idle` input for 300 frames, expecting `$47C0-$47FF` is written by `$6D5D`, `$6D61`: confirmed ($47C0-$47FF was written by $6D5D, $6D61). Rests on `$66C3`, `$66C7`, `$67F2`, `$67F6`, `$680C`, `$68C9`.
[^17]: **Code**. From the code at `$710A`, `$710C`, `$711A`, `$711C`, `$7128`, `$712A`, `$7133`.
[^18]: **Code**. From the code at `$74F3`, `$7505`, `$7509`, `$75F0`, `$75F2`, `$764E`, `$7652`, `$765D`.
[^19]: **Observed**. Tested on VICE with the `idle` input for 500 frames, expecting `$00BD` is written by `$7A16`: confirmed ($00BD was written by $7A16). Rests on `$7809`, `$7811`, `$781B`, `$7820`, `$7826`, `$7A16`.
[^20]: **Observed**. Tested on VICE with the `idle` input for 500 frames, expecting `$009E` holds `$08`: confirmed ($009E held $08 within 500 frames of the `idle` input). Rests on `$7028`, `$702B`, `$702D`, `$7032`, `$7042`, `$704A`, `$767A`, `$72DE`, `$72E0`.
[^21]: **Observed, forced**. Tested on VICE with the `joystick` input for 500 frames with `$72CC` set to `$00`, `$698C` set to `$00`, expecting `$005D` is written by `$7714`: confirmed ($005D was written by $7714 (forced: the overrides put the machine in the claimed state)). Rests on `$7712`, `$7714`, `$69D6`, `$69DD`, `$79D1`, `$79DA`, `$79DE`.
[^22]: **Code**. From the code at `$6C5A`, `$6C5E`, `$6C60`, `$6C62`, `$6C66`, `$737F`.
[^23]: **Code**. From the code at `$74B4`, `$74B6`, `$74B8`, `$74BA`, `$74BC`, `$74C1`, `$74C7`.
[^24]: **Code**. From the code at `data__lane_speed_list` (`$5E1C`), `$7718`, `$771E`, `$7729`, `$772B`, `$7731`, `$773C`.
[^25]: **Code**. From the code at `$7078`, `$707A`, `$7085`, `$7087`, `$708D`, `$7111`, `$711F`, `$7A18`.
[^26]: **Code**. From the code at `data__lane_object_list` (`$5E65`), `$6EBB`, `$6EBD`, `$6EC8`, `$6ECE`, `$6ED8`, `$703C`, `$7A98`, `$7A9D`.
[^27]: **Code**. From the code at `data__lane_object_list` (`$5E65`), `$6EBB`, `$6EBD`, `$75F0`, `$75F2`.
[^28]: **Code**. From the code at `flag__is_lane_moving_right_list` (`$5E52`), `$709C`, `$6804`, `$6846`, `$6889`, `$7834`.
[^29]: **Code**. From the code at `data__opening_x_pos_list` (`$5E5B`), `$76BE`, `$76C7`, `$76CC`, `$76CF`, `$76D2`, `$76D5`.
[^30]: **Observed, forced**. Tested on VICE with the `idle` input for 500 frames with `$7378` set to `$21`, expecting `$4430-$443F` is written by `$741A`: confirmed ($4430-$443F was written by $741A (forced: the overrides put the machine in the claimed state)). Rests on `$7377`, `$7379`, `$73F8`, `$7401`, `$740F`, `$7413`, `$7414`, `$741A`.
[^31]: **Code**. From the code at `data__sound_pattern_addr_list` (`$7AA2`), `$78BE`, `$78E7`, `$78E9`, `$6BC8`, `$7535`, `$7587`, `$6AC0`, `$6B4D`, `$75A4`, `$72D0`.
[^32]: **Code**. From the code at `$7BCF`, `$78CC`, `$78D6`, `$78DD`, `$7924`, `$792F`, `$795F`, `$7969`, `$797F`.
[^33]: **Conclusion**. Rests on `$6B7A`, `$6B7C`, `$6B63`, `$6B65`, `$72ED`.
[^34]: **Observed, forced**. Tested on VICE with the `joystick` input for 500 frames with `$72CC` set to `$00`, `$698C` set to `$00`, `$6B7C` set to `$BD`, expecting `$6BC4` never runs: confirmed ($6BC4 never ran within 500 frames of the `joystick` input (forced: the overrides put the machine in the claimed state)). Rests on `$6B7A`, `$6B7C`, `$6BC4`, `$697C`.
[^35]: **Code**. From the code at `$7556`, `$755D`, `$7561`, `$7765`, `$6AEF`, `$6E15`, `$73A9`, `$786B`, `data__sprite_shape_list` (`$5800`).
[^36]: **Conclusion**. Rests on `$768D`, `$76A0`, `$76A4`, `$76A9`, `$76AE`, `$76B3`.
[^37]: **Code**. From the code at `$6DEC`, `$6DF0`, `$6DF2`, `$6DF7`, `$6DFB`, `$6DFD`, `$6E17`, `$6E1D`.
[^38]: **Observed**. Tested on VICE with the `idle` input for 500 frames, expecting `$00AC` holds `$04`: confirmed ($00AC held $04 within 500 frames of the `idle` input). Rests on `$7354`, `$7356`, `$7358`, `$6DF2`, `$6E05`, `$7A83`.
[^39]: **Observed**. Tested on VICE with the `fire` input for 500 frames, expecting `$6E4C` never runs: confirmed ($6E4C never ran within 500 frames of the `fire` input). Rests on `$697C`, `$6985`, `$698B`, `$698D`, `$69C9`, `$6C1C`, `$6C1E`, `$6C22`.
[^40]: **Observed**. Tested on VICE with the `idle` input for 500 frames, expecting `$47FA` is written by `$69FD`: confirmed ($47FA was written by $69FD). Rests on `$69D6`, `$69DD`, `$69ED`, `$69EF`, `$69FD`, `$6AAF`, `$7377`.
[^41]: **Code**. From the code at `$6C64`, `$6C66`, `$74A2`, `$73C7`, `$73D0`, `$73E2`, `data__status_line_char_list` (`$5D95`).
