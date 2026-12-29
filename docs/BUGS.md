# Frogger: bugs

Bugs found in the original program. All addresses are those of the program this source builds. Each bug says how it was tested on VICE: reproduced from the program's own start and input, reproduced only with the machine put into the state the bug needs (forced), or not reproduced (suspected).

## Bugs you can see

### The fire button makes the frog hop while the stick is held[^1]

A player who holds the stick in one direction and ends a pause with fire sees the frog hop again, although the stick has not moved. It can hop once when the button goes down and once more when it is let go, which is enough to put it under a vehicle or into the river. A stick that is held without touching fire gives one hop only. Underneath, the change of the fire button is taken for a new push of the stick.

The compare at $6B7F looks at the whole joystick byte, the fire bit included, and not at the four directions alone. When only fire has changed, the byte still differs from data__prev_joystick_move, so run_game_from_irq goes on to the direction tests from $6B88, finds the direction that is still held and starts a new move.

Where: `$6B7F`.

### A frog that is home can vanish from the first opening[^2]

Once after the program has started, some five minutes on a PAL machine or later, the first opening is emptied, even when a frog has filled it. The frog that was home disappears from the screen, and the opening can be filled again. The round has already counted that frog, so it can end with an opening that looks empty. Until then no fly appears in any opening. Underneath, the program starts out as if the first opening held a fly, and takes that fly away when its time is up.

data__bonus_opening_num is 0 when the program starts, which names the first opening, and no reset sets it to $FF for none. cnt__bonus_picture_delay starts at 0 as well, so the countdown at $6A25 goes round through 255 and needs 256 steps, one every 60 frames while the frog is not in a move. When it reaches 0, the code from $6A29 draws that opening empty and stores 0 as its state at $6A32, without testing whether a frog has filled it since. Only then does $6A36 store $FF, and from there on real flies can come.

Where: `$6A25`, `$6A29`, `$6A32`.

### Moving the stick with fire held switches the pause off and on[^3]

A player who pauses with fire and keeps the button down sees the game go on as soon as the stick is moved, and stop again when the stick is let go. Underneath, each new position of the stick is taken for a new press of fire, and each one turns the pause over.

The compare at $697F looks at the whole joystick byte, directions included, and not at the fire bit alone. The test at $6985 then asks only whether fire is down now, not whether it was up before. So any change of direction with fire held reaches $698B, which turns the pause over.

Where: `$697F`, `$6985`, `$698B`.

### The TIME bar keeps its last quarter when the time is up[^4]

When a frog runs out of time, the TIME bar does not become empty: a quarter of a character stays at its left end while the frog is shown being lost, until the next frog is put at the start. The time left is already 0 then. The status line is drawn again and again during that sequence, but each draw leaves the first column of the bar as it was when one unit was left.

With no time left, the branch at $73FE in draw_status_lines goes to the blanking loop at $7413 while the draw is still at the first column, $4420. That loop steps to the next column before it writes a blank, which is right only after a column that has something in it. So $4420 keeps the character $52, the quarter column, from the last unit.

Where: `$73FE`, `$7413`.

## Suspected bugs (not reproduced)

### The double bonus shows 400 but pays 340[^5]

A frog that picks up the second frog and then reaches the opening with the fly turns into the number 400, but the score gets only 340 points for it, the points for the time left not counted. With one bonus the number and the points agree: 200 is shown and 200 is paid. Underneath, the bonus adds 290 points to the fixed 50 for the opening, where 350 would be needed.

calc_opening_points counts in tens and in decimal mode, and the compare at $76A0 leaves the carry set, so each addition gives one more than the number written in it. The $14 at $76A9 adds 15, which with the fixed 5 makes the 20 that is shown as 200. The $28 at $76B3 adds 29, which makes only 34. It is most likely a mistake in that one value: $34 there would give 400.

Where: `$76B3`.

### One touch of the crocodile's head can be counted as two losses[^6]

A frog lost to the open mouth of the crocodile's head can cost two frogs from the count instead of one. It takes a rare meeting: the snake has to be touching another sprite, such as the second frog, in the same reading of the collision register. That most likely happens seldom, if at all, in play, so a player would hardly notice it.

After check_frog_lost_or_home has called lose_frog for the crocodile's head at $7547, it does not return but runs on to the test for the snake at $754A. That test uses the same stored copy of the collision register, which says which sprites were touched but not by whom. If the snake's bit is set as well, $7550 calls lose_frog a second time.

Where: `$7547`, `$754A`, `$7550`.

## Looked at and not bugs

- **The sound player clears the lane drawing's column**: The store at $790C most likely lost the high byte of its address, but nothing comes of it. draw_lane_objects stores the column again at $6EC0 before it draws an object, and the sound player runs after the lanes have been drawn. The register that was most likely meant, the attack and decay of voice 2, is never written and keeps the 0 it has from the start.[^7]

- **Attack and decay of voices 2 and 3 are not cleared for a new sound**: The stores at $790C and $790E most likely lost the high byte of their addresses, but the slip has no consequence. No instruction stores to the attack and decay registers of voices 2 and 3, so they keep the 0 they have from the start, which is the value meant. The two variables that are cleared instead are both stored again before they are read: the column before each lane object, the high byte of the copy count before each copy at set-up.[^8]

## Notes

The notes say how each statement is known. An input such as `joystick` is a fixed sequence of stick or key presses, the same in every test; `idle` is none.

[^1]: **Observed, forced**. Tested on VICE with the `joystick` input for 500 frames with `$694E` set to `$FF`, `$6972` set to `$F0`, expecting `$0079` holds `$01` while `$004A` = `$09` and `$0031` = `$01`: confirmed ($0079 held $01 within 500 frames of the `joystick` input (forced: the overrides put the machine in the claimed state)). Rests on `$6B7C`, `$6B7F`, `$6B86`, `$6B88`, `$6B89`, `$6BC6`, `$694D`, `$6976`.
[^2]: **Observed, forced**. Tested on VICE with the `idle` input for 500 frames with `$6E2A` set to `$FF`, `$00B5` set to `$02`, expecting `$00A7` holds `$FF` when `$6A32` first runs while `$00B4` = `$00` and `$00B5` = `$00`: confirmed ($00A7 held $FF when $6A32 first ran (forced: the overrides put the machine in the claimed state)). Rests on `data__bonus_opening_num` (`$00B4`), `cnt__bonus_picture_delay` (`$00B5`), `$6A00`, `$6A21`, `$6A25`, `$6A27`, `$6A29`, `$6A2B`, `$6A2D`, `$6A32`, `$6A36`, `$725F`, `$7585`, `$759C`.
[^3]: **Observed, forced**. Tested on VICE with the `joystick` input for 500 frames with `$6972` set to `$EF`, expecting `$007E` changes (down) while `$0055` = `$FF`: confirmed ($007E changed 10 time(s) (down) within 500 frames of the `joystick` input (forced: the overrides put the machine in the claimed state)). Rests on `$697F`, `$6985`, `$698B`.
[^4]: **Observed, forced**. Tested on VICE with the `idle` input for 6000 frames with `$694E` set to `$FF`, `$0055` set to `$00`, expecting `$4420` holds `$52` when `$6B18` first runs while `$0047` = `$00` and `$007D` = `$28` and `$4421` = `$5D`: confirmed ($4420 held $52 when $6B18 first ran (forced: the overrides put the machine in the claimed state)). Rests on `$73FE`, `$7413`, `$741A`, `$6AAF`, `$7379`.
[^5]: **Conclusion**. No VICE test: needs a frog that picks up the second frog and then reaches the opening with the fly, which no input script does. Rests on `$76A0`, `$76A9`, `$76B3`, `$768D`, `$76AE`.
[^6]: **Conclusion**. No VICE test: needs the frog on the crocodile's open mouth while the snake touches another sprite in the same frame, which no input script reaches. Rests on `$7547`, `$754A`, `$7550`, `$7561`, `lose_frog` (`$76E9`), `$7701`.
[^7]: **Code**. No VICE test: nothing goes wrong, so there is no fault to reproduce. From the code at `$7909`, `$790C`, `$6EC0`, `$6C32`, `$6C35`.
[^8]: **Code**. No VICE test: nothing goes wrong, so there is no fault to reproduce. From the code at `$7909`, `$790C`, `$790E`, `$6EC0`, `$6C32`, `$6C35`, `$6707`, `$672A`, `$679B`, `$6DD6`, `$663D`.
