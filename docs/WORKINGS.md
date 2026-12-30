# How Frogger works

How the program works and where to find the code. All addresses are those of the program this source builds. Each statement ends with a note saying how it is known: Observed (seen on VICE), Code (read from the instructions) or Conclusion (inferred from what the code is for).

| Module | What it does | Routines |
| --- | --- | --- |
| `game_flow` | Runs the game from the raster interrupt and steps it from the reset before play to a new game, a new round and a change of player. The main line only sets up and then idles in a jump to itself. | 10 |
| `graphics_setup` | Builds the two character sets and the sprite shapes once, before the game runs: copies, mirrored copies, upside-down copies and shifted copies of the graphics in the program. | 11 |
| `lanes` | Moves the nine lanes of the river and the road and draws the logs, crocodiles, turtles and vehicles in them. A river lane also carries the frog and the sprites that ride on it; one of these, sprite 3, is a snake that walks by itself as well. | 16 |
| `display` | Draws the parts of the screen that do not move with a lane: the empty river and road, the five openings in the far bank with their pictures, the status line and the bottom text row. It also adds points to the score, gives the extra frogs and chooses the opening for a new picture. | 7 |
| `frog` | Places and moves the frog, and decides whether it is lost, rides on a floating object or has reached an opening, with the points that earns. | 11 |
| `sound` | Starts a sound by its number, which is also its priority, plays it on the SID one call a frame, and holds the data of the nine sounds. | 3 |

## Building the graphics

The program stores as little artwork as it can and makes the rest once, before the screen is switched on. These routines run only then.

Turtles, logs and road vehicles are stored as upper halves only. `copy_chars_with_upside_down_copy` writes each character twice from one read, once upright and once with its rows in reverse order. The upside-down copy is the lower half of the same object.[^1]

`make_shifted_graphics` then makes copies of every moving object, rotated by 2, 4 and 6 bits. With the original that gives four versions, each two pixels further along, and the lanes scroll by switching between them.[^2]

There are 21 sprite shapes, but only 15 are stored. `copy_sprite_upside_down` makes the two frogs that face down the screen, and `mirror_sprite_shape` makes the two frogs and the two snakes that face left.[^3]

The letters and digits come from the character ROM. Set-up switches it in for a moment and copies 22 plain shapes to the first character set, for the top row, and 22 reversed ones to the second, for the bottom row.[^4]

## Sound

Everything heard in the game, from the opening tune to the hop, is one of nine sounds played by the same small player.

`start_sound` takes a sound number that is also its priority. While a sound plays, a request with a lower number is ignored; one with the same or a higher number takes over.[^5]

In rising priority the sounds are: 0 a hop, 1 meeting the second frog, 2 filling an opening, 3 a frog lost in the river, 4 a frog lost in any other way, 5 the time warning, 6 game over, 7 round complete, 8 the tune that opens a game or a round.[^6]

Starting a game with F1 starts sound 8, the opening tune.[^7]

`play_current_sound` is called once a frame. It counts frames until the next step is due, then writes one note byte to each voice the sound uses. The byte $FF ends the sound and closes all three voices.[^8]

## From start-up to the attract display

The start-up code at $663D blanks the screen, sets the colors, builds the graphics and draws the parts that never move. It installs `run_game_from_irq` as the raster interrupt, resets the game and then jumps to itself at $6913 for good. There is no main loop: the whole game runs inside the interrupt.[^9]

The first thing shown is an attract display: logs, turtles and traffic move, but there is no frog and no time runs. It uses the fifth lane layout and the bottom row says R=04.[^10]

The time stands still in the attract display because `cnt__frog_out_of_play` is $FF, and the countdown runs only when that cell is 0.[^11]

F1 starts a new game at once, whatever is on the screen: five frogs, a score of zero and round 1.[^12]

F3 switches between FAST and SLOW. The change is picked up lane by lane, the next time each lane moves.[^13]

F5 switches between one and two players. It also ends any game in progress and goes back to the attract display.[^14]

The fire button switches the pause on and off. While the button is held, each new position of the stick switches it over as well. A pause stops the lanes, the time and the sound player, but the keys are still read.[^15]

## The two halves of a frame

The handler runs twice a frame. Each time it sets the raster line for its next visit and keeps a copy of it, which tells that visit which half to run.

The rules part runs at raster line 161 and the lanes part at line 252. Each arms the other's line.[^16]

The split also changes the character set. The river half of the screen uses the set at $4800 and the road half the one at $5000, so the same character code is a different picture in the river and on the road.[^17]

In play the rules part works in this order: function keys, fire button, the slow events and the time, the status lines, the snake's own walk, the river check, the collision and opening check, and last the joystick and the frog's hop.[^18]

The lanes part moves three lanes and then plays one frame of sound.[^19]

A new playfield is drawn in steps steered by `state__round`. At $FF the rules part clears the river and leaves $FE; at $FE the lanes part draws the openings, clears the road and leaves 1; at 1 the lanes run.[^20]

Slow events hang on one countdown of 30 frames. Each time it runs out, the turtles take a step of their dive. Every second time, once in 60 frames, the crocodile's mouth opens or closes, the pictures in the openings are updated and the frog loses a unit of time.[^21]

## Lanes

The river has five lanes, numbered 0 to 4 from the far bank down, and the road has four, 5 to 8. All nine are moved by `move_next_lane`.

Each call handles one lane and steps the lane number down, from 8 to 0 and round again. With three calls a frame every lane gets a turn once in three frames.[^22]

One byte holds a lane's speed. The low half is how many turns it waits, the high half how far it then goes, in quarters of a character column of two pixels each. The entry $11 is therefore two pixels every three frames, and $41, the fastest, eight pixels every three frames.[^23]

The table `data__lane_speed_list` has six rows of nine lanes: three speed levels for FAST, then three for SLOW. On SLOW more lanes wait two turns and fewer take long steps.[^24]

```
$5E1C: 11 21 21 12 11 21 21 11 11 21 11 12 21 11 21 41
$5E2C: 11 21 21 11 11 12 11 41 41 11 11 12 11 11 12 12
$5E3C: 21 11 11 11 11 12 12 11 11 11 21 11 11 11 12 11
$5E4C: 12 12 21 21 11 12
```

A lane is a ring of 50 columns, of which 40 are on the screen. Objects leave at one edge, spend ten columns out of sight and come back at the other.[^25]

Lanes 0, 2, 3, 5 and 7 run to the right; lanes 1, 4, 6 and 8 run to the left. This is the same in every round.[^26]

```
$5E52: 01 00 01 01 00 01 00 01 00
```

When a lane moves, all its objects are drawn again at the new place. `draw_lane_objects` reads them from the round's layout: eight bytes a lane, giving the kind of object, its size and up to six starting columns, ended by a zero.[^27]

The top bit of a starting column marks a special object. In a log lane it puts a crocodile in the log's place; in a turtle lane it marks a group that dives. Turtles without it always swim.[^28]

The dive has 12 stages of 30 frames each. A diving group swims in stages 0 to 6, is half under in 7 and 8, fully under in 9 and half under again in 10 and 11. Lane 1 runs eight stages ahead of lane 4, so the two lanes never go under together.[^29]

## Moving the frog

A hop starts only when the joystick reading differs from the last one and the frog is at rest. Holding the stick therefore gives one hop, not a run of them, as long as the fire button is left alone: a change of the button counts as a new reading too, so ending a pause with the stick held makes the frog hop again. If two directions are pressed together, up wins over down, down over left and left over right.[^30]

A hop is 16 pixels long, two pixels a frame, and the player cannot stop it halfway. Up or down it is exactly one row.[^31]

Rows are counted down from 10 at the start: 9 to 6 are the road, 5 the middle bank, 4 to 0 the river. In the river the row number is also the lane number.[^32]

Each row reached for the first time by the current frog is worth 10 points. Going back and forth over the same rows earns nothing.[^33]

In the river the lane carries the frog by the same number of pixels as its objects. It does so while the frog sits still and during a hop to the side, but not during a hop up or down.[^34]

## How a frog is lost

Three different tests watch the frog: one for the road, one for the river and one for the creatures. None of them acts while the frog is in the middle of a hop.

Contact with a vehicle during a hop is forgotten, so a frog can brush past one if it lands clear of it. Contact with a creature is not: the VIC's sprite-to-sprite register keeps it until it is read, and the first test after the landing finds it.[^35]

On the road the VIC's sprite-to-character register decides: a frog at rest that touches a vehicle is lost.[^36]

Whether the frog floats is worked out without a collision register. `check_frog_in_river` finds the left and right edge of every object in the frog's lane and compares them with the frog's x position. A frog on none of them is lost in the water.[^37]

Diving turtles hold the frog in every stage but stage 9, when they are fully under. Half-dived turtles are safe.[^38]

In the river a frog carried to the side of the screen is lost too, at an x position below 20 or from 324 on.[^39]

In the river and on the middle bank the sprite-to-sprite register finds the creatures. The snake always costs the frog, the crocodile's head only with its mouth open. The second frog is a bonus.[^40]

At the far bank the frog must land in line with an opening. If it lands on the bricks, in an opening that is already filled, or on a crocodile that is all the way in, it is lost.[^41]

## Time

Each frog gets 30 units of time and loses one every 60 frames, so 1800 frames in all: 30 seconds on an NTSC machine and 36 on a PAL one.[^42]

When five units are left a warning sounds.[^43]

At zero the frog is lost, with the same pictures and sound as one that is hit.[^44]

The time stands still in a pause, while a frog is being lost, for the 96 frames after a frog has filled an opening, and between rounds.[^45]

## Openings, points and extra frogs

The score is kept in tens. The last 0 on the screen is a fixed character, so a stored 1 is worth 10 points.

A frog that fills an opening earns 50 points plus 20 for each unit of time left. A frog that got there with all 30 units would earn 650.[^46]

For the next 96 frames the bottom row shows TIMER and the time bonus, still in tens: 60 stands for 600 points.[^47]

There are two extra bonuses: bringing home the second frog, and landing on a fly. One of them adds 150 points, both together 290. With the 50 for the opening that makes 200 or 340, although the number the frog turns into then reads 200 or 400.[^48]

Filling the fifth opening adds 1000 points and completes the round.[^49]

`add_points_to_score` gives an extra frog whenever the ten-thousands digit of the score changes, up to a count of nine.[^50]

## Creatures and chance

Nothing in the game hunts the frog. The creatures follow fixed paths, and the little chance there is comes from the player's own timing.

When a hop ends, `finish_frog_move` copies the 30-frame countdown and keeps it as the chance number, 1 to 30. `take_chance` allows an event if the number is no higher than a limit, and each number is good for one event only. A frog that sits still brings no new events.[^51]

A new picture in an opening needs a chance number of 5 or less. The openings are tried in turn, one a try, and a try at an opening that is not empty is wasted.[^52]

A crocodile comes into an opening in two stages. For 180 frames only its snout shows and the opening can still be filled. Then it is all the way in, and deadly, for 300 frames.[^53]

A fly stays for four counts of 60 frames. A count that falls during a hop is skipped, so a fly does not vanish under a frog that is about to land on it.[^54]

The first fly keeps the player waiting. No reset sets the two cells that time it, and with both at 0 after loading the program acts as if a fly were already there, with 256 counts of 60 frames to go. That is more than 15,000 frames, over four minutes, before the first fly can appear.[^55]

The second frog, sprite 1, rides lane 3 and is switched on as it comes in at the left edge. Once picked up, it does not come back for the same frog.[^56]

The snake, sprite 3, walks one pixel a frame between two turning points. On the middle bank these lie past the right edge, so it crosses the whole screen, turns out of sight and comes back.[^57]

The snake's other place is the log of lane 2, where the turning points move along with the log. It changes places only while it is out of sight past the right edge, and only on a chance number of 16 or less.[^58]

## Rounds

After the fifth opening the game waits for the round-complete tune to end. Then `start_next_round` raises the round number, empties the openings and has the playfield drawn again.[^59]

Two counters set the difficulty: one steps through five lane layouts, the other through three speed levels. Because they turn separately, the same layout comes back at another speed, and the full pattern repeats only after 15 rounds. The rounds never end.[^60]

The first layout is the easiest: three logs in lane 0, two long logs in lane 2 and one lorry in lane 5. By the third, lane 0 has a crocodile and a single log, lane 2 has one log and lane 5 has two lorries.[^61]

```
$5E65: 01 07 02 11 20 00 00 00 02 02 0B 1A A9 00 00 00
$5E75: 01 0D 01 1A 00 00 00 00 01 05 02 14 26 00 00 00
$5E85: 02 03 10 A0 30 00 00 00 03 09 19 00 00 00 00 00
$5E95: 03 05 0B 1F 00 00 00 00 03 05 0E 18 22 2C 00 00
$5EA5: 03 05 0F 19 23 2D 00 00
```

The crocodile's head is switched on with every layout but the first. The snake joins from the third round of a game and from then on stays in it, also when the first layouts come round again.[^62]

## Losing frogs, changing players and game over

`lose_frog` takes one from the count and starts a wait of 90 frames. The frog's sprite shows two pictures of its end and then a skull and crossbones, after which the next frog is placed.[^63]

In a two-player game the turn passes after every lost frog, as long as the other player still has frogs. `swap_or_save_game_state` exchanges the sprite registers and 60 bytes of game state with a stored set, so each player comes back to their own score, round and openings.[^64]

Both players use the joystick in port 2.[^65]

A player with no frogs left is out. When nobody is left in, the game-over tune plays and the lanes run on without a frog.[^66]

With two players chosen and no game running, the status line shows the two scores in turn, 60 frames each.[^67]

## The status lines

`draw_status_lines` redraws the changing parts of the top and bottom rows in every frame in which the lanes run. Any points waiting to be counted are added to the score first.[^68]

The number after FROGS leaves out the one in play. A new game counts five frogs in memory and shows 4.[^69]

The TIME bar is up to eight characters long. A full character stands for four units of time, and the last one is drawn in quarters, one for each unit. When the time is up the last quarter stays on the screen until the next frog is put at the start.[^70]

## The sound player, its data and every sound

### The player

Kind: own; init $78AA, play $78F1, rate frame.

The program has one small player of its own for tunes and effects alike. A sound is started by its number, 0 to 8, in A. The number is also its priority: while a sound plays, a lower number is ignored, and the same or a higher number takes over. The start routine only notes the sound: it looks up the address of its data, takes the frames per step, the notes per step and the note form from the first two bytes, and sets a flag. Nothing is heard until the player runs.

The player is called once a frame from the part of the raster interrupt that also moves the lanes (line 252). Its first call for a new sound sets the volume to 0, all three pulse widths to about half a cycle, attack and decay of voice 1 to 0, and gives each voice its sustain level and waveform with the gate open. The next call sets the volume to 15 and writes the first notes. From then on the notes of the next step are written each time the frames of a step have passed. The gates stay open for the whole sound, so a step changes only the frequencies. At the end mark the volume and the three control registers go to 0, which cuts the sound at once.

When a sound takes over from one that is still playing, the player first spends one call on silencing the voices, so that the gates of the new sound open afresh.

The tunes hold no commands that drive the game. The player itself changes only its own cells ($56, $57 and $6E to $76) and clears two zero page cells of the graphics code ($0C and $13), most likely by mistake. In the export there is no graphics code, so that does nothing.

The export holds the player and its data unchanged at their own addresses. The init routine added to it runs the player's own code for the end of a sound, clears the flag for a change of sound, turns the song number into the sound number and jumps to the program's own start routine. The play address is the program's own player.

### Data format

A list of nine addresses, low byte first, one for each sound number. Each sound is one stream of bytes:
- Byte 0: bits 0 to 6 are the frames a step lasts; bit 7 is the note form.
- Byte 1: the notes in a step, 1 to 3, for voice 1 upwards.
- Bytes 2 to 4: one byte for each voice; the high half is the sustain level, the low half the waveform, written as the high half of the control register with the gate bit set. Every sound uses 4, the pulse wave. A voice that is not used has sustain level 0.
- Then the steps, each with as many note bytes as byte 1 says.
- $FF in the place of a note ends the sound. No sound loops.
A note byte in the form with bit 7 set (sounds 0 to 4) is the high byte of the frequency, with 0 as the low byte. In the other form (sounds 5 to 8) the frequency is the byte times 64. A note of 0 sets the frequency to 0 and is a rest. $FE is a very high note, not a command. There are no patterns, instruments, slides or other commands.

### Sounds

The number is the song in [frogger.sid](../resources/frogger.sid).

| number | sound | kind | group | trigger | sites | voices | loops | length |
| ---: |---|---|---|---|---|---|---|---|
| 1 | game_or_round_start | music | ingame | F1 starts a new game, or the next round starts after a completed one (sound 8) | $72D2, $6DE6 | 1, 2, 3 | no | 0:05.9 |
| 2 | round_complete | music | ingame | a frog fills the last of the five openings; the next round waits for the end of the tune (sound 7) | $75A6 | 1, 2 | no | 0:05.9 |
| 3 | game_over | music | outro | the lost sequence of the last frog is over and no player has a frog left (sound 6) | $6B4F | 1, 2 | no | 0:04.0 |
| 4 | frog_move | effect | player | the joystick starts a hop of the frog in any direction (sound 0) | $6BCA | 1, 2, 3 | no | 0:00.2 |
| 5 | second_frog_bonus | effect | player | the frog meets the yellow second frog on a log and earns a bonus (sound 1) | $7537 | 1 | no | 0:01.3 |
| 6 | opening_filled | effect | player | a frog fills an opening in the far bank (sound 2) | $7589 | 1, 2 | no | 0:00.5 |
| 7 | frog_lost_in_river | effect | player | the frog is in the river on no floating object, or its turtles are under water (sound 3) | $76F9 | 1, 2 | no | 0:00.6 |
| 8 | frog_lost | effect | player | the frog is lost in any other way: hit, bitten, off the side, no free opening, or out of time (sound 4) | $76F9 | 1, 2, 3 | no | 0:00.5 |
| 9 | time_warning | effect | world | five units of time are left for the current frog (sound 5) | $6AC2 | 1 | no | 0:00.9 |

### Notes

- Only one sound is heard at a time. A tune and an effect never share the voices: the sound number is the priority, so the tune for the start of a game or round (sound 8) keeps every other sound silent for its 350 frames, hops included.
- The setup of each reference is the state the player leaves at the end of a sound: no sound playing, no change pending, volume and gates off. Each song is therefore heard as it is when nothing played before it. When a sound cuts off another one in the game, one more silent frame comes first. That is always so for round_complete, because opening_filled is started just before it in the same frame, and it is not in the export.
- The clock is set to NTSC because the notes are tuned for it: times 64, the note bytes $71, $59, $86 and $A9 give 440.9, 347.2, 522.8 and 659.3 Hz on an NTSC machine, within about 10 cents of A, F, C and E. On a PAL machine every note is about 65 cents lower. One unit of the game's time is also 60 frames, one second on NTSC. The code itself tests for neither and plays on both.
- game_or_round_start has two call sites, for a new game and for the next round, and both pass the same number. It is one song.
- frog_lost and frog_lost_in_river share the call site $76F9: the first shape of the lost sequence chooses between numbers 4 and 3.
- The fire button pauses the game by setting the volume to 0 and stopping the player, and sets it back to 15 afterwards. That is no sound of its own and is not in the export.
- The program plays no samples and uses no noise, no filter and no random pitch, and there is no silent tune: a sound ends by its own end mark.
- Checked against the program running on its own: game_or_round_start was heard whole in the keys run. The other eight songs were not reached by the scripts available here (the keys run ends its game early, and the idle run starts none). They rest on the frame by frame check of the export against the program's own routines and on the code of their call sites.

## Notes

The notes say how each statement is known. An input such as `joystick` is a fixed sequence of stick or key presses, the same in every test; `idle` is none.

[^1]: **Code**. From the code at `$6D5D`, `$6D61`, `$6FE5`, `$6FEB`.
[^2]: **Observed**. Tested on VICE with the `idle` input for 120 frames, expecting `$688E` runs: confirmed ($688E ran within 120 frames of the `idle` input). Rests on `$680C`, `$6811`, `$681D`, `$6832`, `$684F`, `$6871`, `$688E`.
[^3]: **Code**. From the code at `$67A5`, `$67B8`, `$67C3`, `$67CE`, `$67D9`, `$67E4`, `$67EF`.
[^4]: **Code**. From the code at `$673F`, `$6754`, `$6771`, `$6783`, `data__text_char_code_list` (`$5DCC`), `data__reverse_text_char_code_list` (`$5DE2`).
[^5]: **Code**. From the code at `$78AC`, `$78AE`, `$78E5`, `$78E7`, `$78E9`.
[^6]: **Code**. From the code at `$6BC8`, `$7535`, `$7587`, `$76F7`, `$76F3`, `$6AC0`, `$6B4D`, `$75A4`, `$72D0`, `$6DE4`.
[^7]: **Observed**. Tested on VICE with the `keys` input for 400 frames, expecting `$006F` holds `$08`: confirmed ($006F held $08 within 400 frames of the `keys` input). Rests on `$6951`, `$72D0`, `$72D2`, `$78B2`.
[^8]: **Observed**. Tested on VICE with the `keys` input for 400 frames, expecting `$D401` is written by `$7969`, `$7977`: confirmed ($D401 was written by $7977). Rests on `$7948`, `$794C`, `$795F`, `$7969`, `$7977`, `$7996`, `$799D`. (This source leaves it out: nothing uses it.)
[^9]: **Observed**. Tested on VICE with the `idle` input for 200 frames, expecting `$6913` runs: confirmed ($6913 ran within 200 frames of the `idle` input). Rests on `$6649`, `$68F1`, `$68F6`, `$68FB`, `$690F`, `$6913`.
[^10]: **Observed**. Tested on VICE with the `idle` input for 400 frames, expecting `$00AF` holds `$04`: confirmed ($00AF held $04 within 400 frames of the `idle` input). Rests on `$72CB`, `$7358`, `$6DF2`, `$6E05`, `$742E`.
[^11]: **Observed**. Tested on VICE with the `idle` input for 500 frames, expecting `$6AAF` never runs: confirmed ($6AAF never ran within 500 frames of the `idle` input). Rests on `$68DB`, `$7352`, `$6AA7`, `$6AAD`, `$6AAF`.
[^12]: **Observed**. Tested on VICE with the `keys` input for 400 frames, expecting `$00AF` holds `$01`: confirmed ($00AF held $01 within 400 frames of the `keys` input). Rests on `$694D`, `$6951`, `$72FF`, `$736F`.
[^13]: **Observed**. Tested on VICE with the `keys` input for 600 frames, expecting `$005B` holds `$01`: confirmed ($005B held $01 within 600 frames of the `keys` input). Rests on `$6957`, `$695D`, `$695F`, `$707F`, `$771A`, `$771E`.
[^14]: **Observed**. Tested on VICE with the `keys` input for 600 frames, expecting `$696E` runs: confirmed ($696E ran within 600 frames of the `keys` input). Rests on `$6964`, `$696A`, `$696C`, `$696E`.
[^15]: **Observed**. Tested on VICE with the `fire` input for 400 frames, expecting `$6C2C` never runs: confirmed ($6C2C never ran within 400 frames of the `fire` input). Rests on `$6985`, `$698B`, `$698D`, `$69D1`, `$6C1E`. The last part is from BUGS.md (Observed, forced): Moving the stick with fire held switches the pause off and on.
[^16]: **Observed**. Tested on VICE with the `idle` input for 200 frames, expecting `$D012` is written by `$6926`, `$6C12`: confirmed ($D012 was written by $6926, $6C12). Rests on `$691B`, `$691D`, `$6926`, `$6929`, `$6C12`, `$6C15`. (This source leaves it out: nothing uses it.)
[^17]: **Observed**. Tested on VICE with the `idle` input for 200 frames, expecting `$D018` is written by `$6918`, `$6C0D`: confirmed ($D018 was written by $6918, $6C0D). Rests on `$6918`, `$6C0D`, `$4000`. (This source leaves it out: nothing uses it.)
[^18]: **Code**. From the code at `$6944`, `$697C`, `$69D6`, `$6AC5`, `$6AC8`, `$6ACB`, `$6ACE`, `$6B7C`, `$6BDE`.
[^19]: **Observed**. Tested on VICE with the `idle` input for 200 frames, expecting `$6C35` runs: confirmed ($6C35 ran within 200 frames of the `idle` input). Rests on `$6C2C`, `$6C2F`, `$6C32`, `$6C35`.
[^20]: **Observed**. Tested on VICE with the `idle` input for 200 frames, expecting `$0077` is written by `$6E49`, `$6EB0`: confirmed ($0077 was written by $6E49, $6EB0). Rests on `$69C9`, `$6E49`, `$6C22`, `$6C26`, `$6EB0`.
[^21]: **Observed**. Tested on VICE with the `idle` input for 400 frames, expecting `$47FA` is written by `$69FD`: confirmed ($47FA was written by $69FD). Rests on `$69D6`, `$69DD`, `$69EB`, `$69ED`, `$69FD`, `$6AAF`.
[^22]: **Observed**. Tested on VICE with the `idle` input for 200 frames, expecting `$000F` is written by `$7135`, `$713B`: confirmed ($000F was written by $7135, $713B). Rests on `$7076`, `$7135`, `$7139`, `$713B`, `$6C2C`.
[^23]: **Code**. From the code at `$7731`, `$7733`, `$7738`, `$773C`, `data__lane_speed_list` (`$5E1C`).
[^24]: **Code**. From the code at `$7718`, `$771E`, `$7729`, `$772B`, `$772E`, `data__lane_speed_list` (`$5E1C`).
[^25]: **Code**. From the code at `$70B2`, `$70A8`, `$6FD3`, `$6FDC`, `$6FDF`.
[^26]: **Code**. From the code at `$709C`, `$70A4`, `$70B0`, `flag__is_lane_moving_right_list` (`$5E52`).
[^27]: **Observed**. Tested on VICE with the `idle` input for 200 frames, expecting `$6EC0` runs: confirmed ($6EC0 ran within 200 frames of the `idle` input). Rests on `$70B8`, `$70BE`, `$6EBB`, `$6EBD`, `$7A98`, `$7A9D`.
[^28]: **Code**. From the code at `$6ECE`, `$6ED8`, `$6EDE`, `$703C`, `$703E`.
[^29]: **Code**. From the code at `$702B`, `$702D`, `$7042`, `$7046`, `$704A`, `$72DE`, `$72E0`.
[^30]: **Code**. From the code at `$6B76`, `$6B7F`, `$6B81`, `$6B89`, `$6B8C`, `$6B8F`, `$6B92`. The last part is from BUGS.md (Observed, forced): The fire button makes the frog hop while the stick is held.
[^31]: **Observed, forced**. Tested on VICE with the `idle` input for 200 frames with `$72CC` set to `$00`, `$6B89` set to `$B0`, `$0046` set to `$00`, expecting `$004A` holds `$09`: confirmed ($004A held $09 within 200 frames of the `idle` input (forced: the overrides put the machine in the claimed state)). Rests on `$6BD5`, `$6BD7`, `$6BDE`, `$6BE1`, `$6C50`, `$6C5A`.
[^32]: **Code**. From the code at `$737D`, `$6C5A`, `$75D0`, `$75D5`, `$75D7`, `idx__frog_row` (`$004A`).
[^33]: **Observed, forced**. Tested on VICE with the `idle` input for 200 frames with `$72CC` set to `$00`, `$6B89` set to `$B0`, `$0046` set to `$00`, expecting `$0087` holds `$01`: confirmed ($0087 held $01 within 200 frames of the `idle` input (forced: the overrides put the machine in the claimed state)). Rests on `$6C5E`, `$6C60`, `$6C62`, `$6C64`, `$6C66`.
[^34]: **Observed, forced**. Tested on VICE with the `idle` input for 300 frames with `$72CC` set to `$00`, `$737C` set to `$00`, `$7398` set to `$48`, expecting `$711C` runs: confirmed ($711C ran within 300 frames of the `idle` input (forced: the overrides put the machine in the claimed state)). Rests on `$70FC`, `$7100`, `$7106`, `$7108`, `$7110`, `$711C`, `$712A`.
[^35]: **Code**. From the code at `$74F3`, `$74F6`, `$74F8`, `$7515`, `$770B`.
[^36]: **Observed, forced**. Tested on VICE with the `idle` input for 500 frames with `$72CC` set to `$00`, `$737C` set to `$09`, `$7398` set to `$D8`, expecting `$7509` runs: confirmed ($7509 ran within 500 frames of the `idle` input (forced: the overrides put the machine in the claimed state)). Rests on `$74F3`, `$7505`, `$7507`, `$7509`.
[^37]: **Observed, forced**. Tested on VICE with the `idle` input for 300 frames with `$72CC` set to `$00`, `$737C` set to `$01`, `$7398` set to `$58`, expecting `$7659` runs: confirmed ($7659 ran within 300 frames of the `idle` input (forced: the overrides put the machine in the claimed state)). Rests on `$75F0`, `$75F2`, `$764E`, `$7652`, `$7659`, `$765D`.
[^38]: **Observed, forced**. Tested on VICE with the `idle` input for 500 frames with `$72CC` set to `$00`, `$737C` set to `$04`, `$7398` set to `$88`, `$7393` set to `$FF`, expecting `$00A6` holds `$09` when `$7659` first runs: confirmed ($00A6 held $09 when $7659 first ran (forced: the overrides put the machine in the claimed state)). Rests on `$7672`, `$7674`, `$7678`, `$767A`, `$767C`.
[^39]: **Observed, forced**. Tested on VICE with the `idle` input for 500 frames with `$72CC` set to `$00`, `$737C` set to `$00`, `$7398` set to `$48`, expecting `$74E7` runs: confirmed ($74E7 ran within 500 frames of the `idle` input (forced: the overrides put the machine in the claimed state)). Rests on `$74D5`, `$74E3`, `$74E7`, `$74EB`, `$74EF`.
[^40]: **Code**. No VICE test: needs the frog steered onto a moving creature, which no script does. From the code at `$7515`, `$7526`, `$7543`, `$7547`, `$7550`.
[^41]: **Observed, forced**. Tested on VICE with the `idle` input for 300 frames with `$72CC` set to `$00`, `$737C` set to `$FF`, `$7398` set to `$38`, expecting `$75B3` runs: confirmed ($75B3 ran within 300 frames of the `idle` input (forced: the overrides put the machine in the claimed state)). Rests on `$756A`, `$756D`, `$7570`, `$7572`, `$75B3`.
[^42]: **Observed**. Tested on VICE with the `keys` input for 400 frames, expecting `$0047` changes (down): confirmed ($0047 changed 2 time(s) (down) within 400 frames of the `keys` input). Rests on `$7377`, `$7379`, `$69DD`, `$69ED`, `$6AAF`.
[^43]: **Observed, forced**. Tested on VICE with the `idle` input for 300 frames with `$72CC` set to `$00`, `$7378` set to `$06`, expecting `$006F` holds `$05`: confirmed ($006F held $05 within 300 frames of the `idle` input (forced: the overrides put the machine in the claimed state)). Rests on `$6ABA`, `$6ABC`, `$6AC0`, `$6AC2`.
[^44]: **Observed, forced**. Tested on VICE with the `idle` input for 400 frames with `$72CC` set to `$00`, `$7378` set to `$02`, expecting `$6AB3` runs: confirmed ($6AB3 ran within 400 frames of the `idle` input (forced: the overrides put the machine in the claimed state)). Rests on `$6AB1`, `$6AB3`, `$6AB5`, `$6AB7`, `$74CE`.
[^45]: **Code**. From the code at `$69D1`, `$6AA7`, `$6AA9`, `$6AAB`, `$6AAD`.
[^46]: **Observed, forced**. Tested on VICE with the `idle` input for 300 frames with `$72CC` set to `$00`, `$737C` set to `$FF`, `$7398` set to `$38`, `$7393` set to `$B0`, expecting `$0087` holds `$65`: confirmed ($0087 held $65 within 300 frames of the `idle` input (forced: the overrides put the machine in the claimed state)). Rests on `$758C`, `$7686`, `$768B`, `$768D`, `$7591`, `$7599`.
[^47]: **Observed, forced**. Tested on VICE with the `idle` input for 300 frames with `$72CC` set to `$00`, `$737C` set to `$FF`, `$7398` set to `$38`, `$7393` set to `$B0`, expecting `$47D6` holds `$45`: confirmed ($47D6 held $45 within 300 frames of the `idle` input (forced: the overrides put the machine in the claimed state)). Rests on `$7593`, `$7595`, `$7443`, `$7449`, `$7454`, `$7467`.
[^48]: **Code**. From the code at `$7526`, `$75BF`, `$768D`, `$76A4`, `$76A9`, `$76AE`, `$76B3`.
[^49]: **Observed, forced**. Tested on VICE with the `idle` input for 300 frames with `$72CC` set to `$00`, `$737C` set to `$FF`, `$7398` set to `$38`, `$7393` set to `$B0`, `$736A` set to `$01`, expecting `$0088` holds `$01`: confirmed ($0088 held $01 within 300 frames of the `idle` input (forced: the overrides put the machine in the claimed state)). Rests on `$759C`, `$759E`, `$75A9`, `$75AB`, `$75AD`, `$75AF`.
[^50]: **Observed, forced**. Tested on VICE with the `idle` input for 300 frames with `$72CC` set to `$00`, `$737C` set to `$FF`, `$7398` set to `$38`, `$7393` set to `$B0`, `$736A` set to `$01`, `$75AA` set to `$10`, expecting `$00B3` holds `$06`: confirmed ($00B3 held $06 within 300 frames of the `idle` input (forced: the overrides put the machine in the claimed state)). Rests on `$74B4`, `$74B6`, `$74B8`, `$74C0`, `$74C1`, `$74C7`.
[^51]: **Code**. From the code at `$7712`, `$7714`, `$79D1`, `$79D8`, `$79DA`, `$79DE`.
[^52]: **Observed, forced**. Tested on VICE with the `idle` input for 300 frames with `$005D` set to `$03`, expecting `$6A41` runs: confirmed ($6A41 ran within 300 frames of the `idle` input (forced: the overrides put the machine in the claimed state)). Rests on `$79B5`, `$79BC`, `$79BE`, `$79C0`, `$79C2`.
[^53]: **Observed, forced**. Tested on VICE with the `idle` input for 500 frames with `$005D` set to `$03`, expecting `$00A8` holds `$FE`: confirmed ($00A8 held $FE within 500 frames of the `idle` input (forced: the overrides put the machine in the claimed state)). Rests on `$6A4E`, `$6A50`, `$6A56`, `$6A5B`, `$6A78`, `$6A7A`, `$6A8A`.
[^54]: **Observed, forced**. Tested on VICE with the `idle` input for 500 frames with `$005D` set to `$03`, `$00B4` set to `$FF`, expecting `$6A2D` runs: confirmed ($6A2D ran within 500 frames of the `idle` input (forced: the overrides put the machine in the claimed state)). Rests on `$6A16`, `$6A18`, `$6A21`, `$6A23`, `$6A25`, `$6A2D`.
[^55]: **Observed**. Tested on VICE with the `keys` input for 3900 frames, expecting `$6A04` never runs: confirmed ($6A04 never ran within 3900 frames of the `keys` input). Rests on `$6A00`, `$6A02`, `$6A25`, `$6A27`, `$6A36`, `data__bonus_opening_num` (`$00B4`), `cnt__bonus_picture_delay` (`$00B5`).
[^56]: **Observed**. Tested on VICE with the `idle` input for 500 frames, expecting `$6AF1` runs: confirmed ($6AF1 ran within 500 frames of the `idle` input). Rests on `$6ADA`, `$6AE5`, `$6AE8`, `$6AF1`, `$6AF9`, `$70DF`, `$752D`.
[^57]: **Observed**. Tested on VICE with the `idle` input for 550 frames, expecting `$47FB` holds `$73`: confirmed ($47FB held $73 within 550 frames of the `idle` input). Rests on `$7799`, `$776A`, `$7772`, `$77AC`, `$77B4`, `$77C0`, `$77D2`.
[^58]: **Observed, forced**. Tested on VICE with the `idle` input for 3000 frames with `$005D` set to `$10`, expecting `$7886` runs: confirmed ($7886 ran within 3000 frames of the `idle` input (forced: the overrides put the machine in the claimed state)). Rests on `$781B`, `$7826`, `$7876`, `$787B`, `$787F`, `$7881`, `$7886`.
[^59]: **Observed, forced**. Tested on VICE with the `idle` input for 1500 frames with `$72CC` set to `$00`, `$737C` set to `$FF`, `$7398` set to `$38`, `$7393` set to `$B0`, `$736A` set to `$01`, expecting `$00AF` holds `$02`: confirmed ($00AF held $02 within 1500 frames of the `idle` input (forced: the overrides put the machine in the claimed state)). Rests on `$69B7`, `$69BD`, `$69C1`, `$6E05`, `$6E27`, `$6E2F`.
[^60]: **Code**. From the code at `$6DEC`, `$6DF0`, `$6DF2`, `$6DF7`, `$6DFB`, `$6DFD`.
[^61]: **Code**. From the code at `data__lane_layout_list` (`$5E65`), `data__lane_layout_addr_list` (`$5D6D`), `$7A87`, `$7A98`.
[^62]: **Code**. From the code at `$6E0F`, `$6E15`, `$6E17`, `$6E1D`, `$7856`, `$7858`, `flag__is_sprite_3_allowed` (`$00B0`).
[^63]: **Observed, forced**. Tested on VICE with the `idle` input for 500 frames with `$72CC` set to `$00`, `$7378` set to `$02`, expecting `$47F8` holds `$64`: confirmed ($47F8 held $64 within 500 frames of the `idle` input (forced: the overrides put the machine in the claimed state)). Rests on `$76EB`, `$7701`, `$6B0C`, `$6B10`, `$6B18`, `$6B1A`, `$6B70`.
[^64]: **Observed, forced**. Tested on VICE with the `idle` input for 500 frames with `$72CC` set to `$00`, `$7378` set to `$02`, `$68EA` set to `$01`, expecting `$0081` holds `$01`: confirmed ($0081 held $01 within 500 frames of the `idle` input (forced: the overrides put the machine in the claimed state)). Rests on `$6B55`, `$6B5D`, `$6B61`, `$6B69`, `$7A56`, `$7A5B`, `$7A69`.
[^65]: **Code**. From the code at `$697C`, `$6B7C`.
[^66]: **Observed, forced**. Tested on VICE with the `idle` input for 500 frames with `$72CC` set to `$00`, `$7378` set to `$02`, `$72FE` set to `$01`, expecting `$6B4D` runs: confirmed ($6B4D ran within 500 frames of the `idle` input (forced: the overrides put the machine in the claimed state)). Rests on `$6B31`, `$6B37`, `$6B3E`, `$6B41`, `$6B45`, `$6B4B`, `$6B4F`.
[^67]: **Observed, forced**. Tested on VICE with the `idle` input for 400 frames with `$68EA` set to `$01`, expecting `$6AA1` runs: confirmed ($6AA1 ran within 400 frames of the `idle` input (forced: the overrides put the machine in the claimed state)). Rests on `$6A91`, `$6A95`, `$6A9D`, `$6AA1`.
[^68]: **Observed**. Tested on VICE with the `idle` input for 200 frames, expecting `$73C2` runs: confirmed ($73C2 ran within 200 frames of the `idle` input). Rests on `$6AC5`, `$73C2`, `$73D0`, `$73F1`, `$7401`.
[^69]: **Observed**. Tested on VICE with the `keys` input for 400 frames, expecting `$4417` holds `$62`: confirmed ($4417 held $62 within 400 frames of the `keys` input). Rests on `$73E6`, `$73E9`, `$73F1`, `$72FF`.
[^70]: **Code**. From the code at `$73F8`, `$73FA`, `$7401`, `$7406`, `$7407`, `$7414`. The last part is from BUGS.md (Observed, forced): The TIME bar keeps its last quarter when the time is up.
