# Frogger: cheats

All addresses are those of the program this source builds. Each cheat was tested on VICE from the program's own start, unless its row says otherwise.

To use a cheat, load the program, open the VICE monitor (`ALT+H`), enter `> address value` (several values fill the bytes from the address on) and `x` to go back. For a program file the BASIC `POKE` line does the same before `RUN`.

## Game flow

| Cheat | Address | Change to | Original | POKE | Tested on VICE |
| --- | --- | --- | --- | --- | --- |
| A player with no frogs left is not marked as out, so the next frog is placed and play goes on. The count of frogs then runs below zero and its digit is wrong. | `$6B37` | `EA EA` | `95 82` | `POKE 27447,234: POKE 27448,234` | not confirmed (not exercised by the test input: the baseline never ran $6B49) |
| Time does not run out. Both the count-down and the loss of a frog at zero are removed. | `$6AAF` | `EA EA` | `C6 47` | `POKE 27311,234: POKE 27312,234: POKE 27319,234: POKE 27320,234: POKE 27321,234` | yes |
| (and) | `$6AB7` | `EA EA EA` | `20 E9 76` |  |  |
| The program starts at the slow speed and set for two players. One value starts both settings; F3 and F5 still switch them. | `$68EA` | `01` | `00` | `POKE 26858,1` | yes |
| F3 no longer changes the speed setting. | `$695F` | `EA EA` | `85 5B` | `POKE 26975,234: POKE 26976,234` | yes |
| F5 no longer changes the number of players; it only ends the game and goes back to the state before play. | `$696C` | `EA EA` | `85 5E` | `POKE 26988,234: POKE 26989,234` | yes |
| The fire button no longer pauses the game. | `$698D` | `EA EA` | `85 7E` | `POKE 27021,234: POKE 27022,234` | yes |
| A new game shows R=05 as its first round. Only the number changes: the lanes and their speed are still those of the first round. | `$736E` | `05` | `01` | `POKE 29550,5` | yes |
| The round number shown at the bottom right never goes up. The rounds themselves still change. | `$6E05` | `EA EA` | `85 AF` | `POKE 28165,234: POKE 28166,234` | yes |
| Every round keeps the lane layout and lane speed of the first one, while the round number still goes up. | `$6DF2` | `EA EA` | `84 AC` | `POKE 28146,234: POKE 28147,234: POKE 28157,234: POKE 28158,234` | yes |
| (and) | `$6DFD` | `EA EA` | `86 AD` |  |  |
| A round is complete as soon as one frog reaches an opening, in the first round and in every later one. | `$736A` | `01` | `05` | `POKE 29546,1: POKE 28198,1` | yes |
| (and) | `$6E26` | `01` | `05` |  |  |

## Display

| Cheat | Address | Change to | Original | POKE | Tested on VICE |
| --- | --- | --- | --- | --- | --- |
| The extra frog is given every time the status line is drawn, so the count fills up to nine and is refilled after each lost frog. | `$74BA` | `EA EA` | `F0 0D` | `POKE 29882,234: POKE 29883,234` | yes |
| Points are never added, so the score stays at zero and no extra frog is given. | `$74A4` | `EA EA` | `95 87` | `POKE 29860,234: POKE 29861,234` | not confirmed (not exercised by the test input: the baseline never changed $0087 (up) apart from 1 change(s) both runs make alike) |

## Frog

| Cheat | Address | Change to | Original | POKE | Tested on VICE |
| --- | --- | --- | --- | --- | --- |
| Losing a frog does not lower the count of frogs, so the game never ends. | `$7701` | `EA EA` | `C6 B3` | `POKE 30465,234: POKE 30466,234` | not confirmed (not exercised by the test input: the baseline never changed $00B3 (down) apart from 1 change(s) both runs make alike) |
| Each frog starts with 32 units of time instead of 30, the most the TIME bar can draw. | `$7378` | `20` | `1E` | `POKE 29560,32` | yes |
| Each frog starts in the usual place but is counted as being in row 16 instead of 10, so on the way up it never counts as in the river: it can walk on water, is not carried by logs or turtles, and still earns points for each new row. Hopping back down on the road or the bank sets the count to 10 again and spoils this until the next frog. | `$737C` | `10` | `0A` | `POKE 29564,16` | yes |
| The game keeps counting the frog as being in the bottom row, so the river check is skipped and it can walk on water. It is not carried by logs or turtles and earns no points for new rows. | `$6C5A` | `EA EA` | `C6 4A` | `POKE 27738,234: POKE 27739,234` | not confirmed (not exercised by the test input: the baseline never changed $004A (down) apart from 1 change(s) both runs make alike) |

## Tables and start values

| Cheat | Address | Change to | Original | POKE | Tested on VICE |
| --- | --- | --- | --- | --- | --- |
| Start with nine frogs, the most the one-digit count allows. | `$72FE` | `09` | `05` | `POKE 29438,9` | yes |

## Game variables

Set one in the monitor to change the game while it runs.

| Address | What it holds |
| --- | --- |
| `cnt__time_left` (`$0047`) | Set to 30 for each frog placed at the start, stepped down by one in the interrupt handler with separate tests for 0 and for 5 left, drawn as the TIME bar, and handed to the routine that works out the points for reaching an opening. (time) |
| `idx__frog_row` (`$004A`) | The frog's row on the screen: set to 10 at the start position, one less after each move up and one more after each move down, never above 10. |
| `data__time_bonus` (`$0059`) | Worked out in decimal when a frog fills an opening and shown as a two-digit number after TIMER in the bottom text row: 2 for each unit of time left, worth 20 points. |
| `data__game_speed_setting` (`$005B`) | The speed setting: cleared at start-up, flipped between 0 and 1 in the interrupt handler, and tested where the lane speeds are looked up and where the status lines are drawn. |
| `flag__is_two_player_game` (`$005E`) | Number of players: 0 at start-up for one player, switched between 0 and 1 in the interrupt handler, which then resets the game to the state before play. |
| `data__waiting_player` (`$005F`) | Starts at 1; at a change of player it is set to a player number with its lowest bit flipped, just before the stored game state is swapped in. (player) |
| `data__pause_state` (`$007E`) | Pause switch: switched between 0 and 15 in the input part of the interrupt handler and tested in both of the handler's parts. |
| `data__curr_player_num` (`$0081`) | The current player, 0 or 1: switched over in the interrupt handler, set to the waiting player when that player is not out, and used to pick a character for the status lines. (player) |
| `cnt__round` (`$00AF`) | The round number shown at the bottom right of the screen; each new round adds one to it in decimal. (level) |
| `cnt__empty_opening` (`$00B2`) | Openings still to be filled: set to 5 at a reset and at the start of each round, when the five openings are emptied, then counted down by one and tested for zero in the check for a lost or home frog. |
| `cnt__frogs_left` (`$00B3`) | Set to 5 by the reset, one taken each time a frog is lost, one added for points while the count stays a single digit, drawn in the status line and tested for zero by the interrupt handler. (lives) |
