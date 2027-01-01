# Frogger

The source of Frogger, a Commodore 64 game, worked out from the finished program: it assembles to the program, with its routines and variables named and explained.

![Round 1 in play. The frog waits below the road, a second frog in yellow rides a log in the river, and only a short piece of the TIME bar is left.](resources/screenshots/round-1-in-play.png)

This is Frogger, a game for one or two players on a single screen. The game itself shows no title, author or publisher. It is most likely the version that Parker Brothers published on cartridge in 1983; the programmer is not credited anywhere. According to published sources it is a licensed conversion of the arcade game developed by Konami.[^1]

You take a frog across a road full of traffic and then over a river, riding on logs, turtles and crocodiles. Each frog has 30 units of time to reach one of the five openings in the far bank. Filling all five completes the round, and the rounds never end.[^2]

The whole game runs inside one raster interrupt, without a main loop. The character set changes halfway down the screen, so the same character code is a piece of a log in the river and a piece of a lorry on the road. The lanes move in steps of two pixels without the scroll register, by switching between shifted copies of the graphics. There is no random number generator: chance comes from the moment at which the player's hops end.[^3]

The program and the published descriptions differ in places. According to one source the joystick goes in port 1 and two players use both ports; in this program both players use port 2. According to another, each unit of time left scores 10 points; this program gives 20.[^4]

## Running it

Open `frogger.prg` in [VICE](https://vice-emu.sourceforge.io/):

```
x64sc frogger.prg
```

On a real C64, copy the file to a disk, then `LOAD"FROGGER",8,1` and `RUN`.

### Controls

| Input | What it does |
| --- | --- |
| F5 | Switches between one and two players, and ends any game in progress.[^3] |
| F3 | Switches the speed between FAST and SLOW.[^3] |
| F1 | Starts a new game at once, with five frogs.[^3] |
| Joystick in port 2, up and down | Makes the frog hop one row up or down; each push gives one hop.[^5] |
| Joystick in port 2, left and right | Makes the frog hop 16 pixels to the side; each push gives one hop.[^5] |
| Joystick in port 2, fire button | Switches the pause on and off.[^3] |

## Building it

You need Java and [KickAssembler](https://theweb.dk/KickAssembler/) (made with version 5.25); nothing else. In this directory:

```
java -jar KickAss.jar main.asm -o main.prg
java -jar KickAss.jar run.asm -o frogger.prg
```

The first line gives `main.prg`, the program as it lies in memory. It was taken from the memory of a running machine, so nothing in it sets the machine up. The second line packs it into `frogger.prg`, which sets up what the program needs and starts it.

Change the source, run both lines, and the changed program is in `frogger.prg`.

The program itself is not in the repository: the build lines make it.

SHA-256 of `main.prg` from the unchanged source: `09ceed53a0a3824048af455f06e9f0c33dd43714613181a8356a07f1a7d6f74d`

## The source

| File | What it holds |
| --- | --- |
| [`main.asm`](main.asm) | Includes the others in the order they lie in memory |
| [`run.asm`](run.asm) | Makes `frogger.prg` |
| [`src/common.asm`](src/common.asm) | Code and data that several modules share |
| [`src/const.asm`](src/const.asm) | Named constants |
| [`src/display.asm`](src/display.asm) | Playfield, openings and status line |
| [`src/frog.asm`](src/frog.asm) | Frog movement and checks |
| [`src/game_flow.asm`](src/game_flow.asm) | Interrupt handler and game flow |
| [`src/graphics_setup.asm`](src/graphics_setup.asm) | Graphics set-up |
| [`src/io.asm`](src/io.asm) | Chip registers and ROM entries |
| [`src/lanes.asm`](src/lanes.asm) | Lanes and the sprites they carry |
| [`src/layout.asm`](src/layout.asm) | Where each piece lies in memory |
| [`src/resources.asm`](src/resources.asm) | Graphics, text and music |
| [`src/sound.asm`](src/sound.asm) | Sound |
| [`src/variables.asm`](src/variables.asm) | Cells outside the program and every zero-page name |
| `assets/` | Graphics and other data the source imports |

## Documentation

| Page | What it holds |
| --- | --- |
| [WORKINGS.md](docs/WORKINGS.md) | how the program works, system by system, with its sound and data formats |
| [INTERESTING.md](docs/INTERESTING.md) | developer characteristics, tricks, tables worth changing, unused content |
| [BUGS.md](docs/BUGS.md) | bugs in the original program and how each was tested |
| [CHEATS.md](docs/CHEATS.md) | memory changes that change the program, tested on an emulator |
| [TERMINOLOGY.md](docs/TERMINOLOGY.md) | the words the source and the docs use |

## Pictures and sound

- [The attract display, with the lanes of a later round: a crocodile swims in the top river lane and a white snake crosses the brick bank above the traffic.](resources/screenshots/the-attract-display-with-the-lanes.png)
- [A frog has been lost: a skull and crossbones stands at the edge of the road. The snout of a crocodile shows in the middle opening of the far bank.](resources/screenshots/a-frog-has-been-lost.png)
- [sprites.png](resources/sprites.png): The sprites as they lie in memory while the program runs, in the colors it gives them; one that did not appear in the runs has the colors of its neighbor.
- [charset.png](resources/charset.png): The character sets as the program shows them on the screen, every character at the place of its code; a grey place was not seen in use.
- [frogger.sid](resources/frogger.sid): its 9 tunes and sound effects for a SID player such as `vsid`, with [the length of each](resources/frogger.songlengths). Song 1 is Inu no Omawari-san (The Dog Policeman), a Japanese children's song; nobody is credited for the music

## The original

| | | Where this comes from |
| --- | --- | --- |
| Title | Frogger | [published sources](#published-sources) |
| Author | Most likely an uncredited programmer working for Parker Brothers | a guess: the program does not show it |
| Music | Not credited. The tune at the start of a game or round is the Japanese children's song Inu no Omawari-san (The Dog Policeman), as in the arcade game | [HVSC](https://www.hvsc.c64.org/), `/GAMES/A-F/Frogger_Parker_Bros.sid` |
| Publisher | Parker Brothers | [published sources](#published-sources) |
| Year | 1983 | [published sources](#published-sources) |

The source was made from the memory of a running machine, taken at the first instruction of the program itself (`$8906`).

Changes made to the program before it was packed cannot be seen: there is no unchanged original to compare with.

SHA-256 of the memory: `9dcf5bc5a3cf08c4386060f84e1d9d1a2b39a948fc8edb9b1b7d5460db4259dd`; of the file it was taken from: `942d701b9da738c154e0f9b616a8f361636c425581a6e32a2f97532599c102e5`

The code and text that a crack had added were removed, and what it had overwritten was put back where the original bytes are known; bytes that nothing in the program uses were removed. Everything else is the original's, and the program was compared with it step by step and on an emulator.

## Credits

The program does not say who made it. It was published by Parker Brothers (1983). This directory holds its code and data, taken from the finished program; the names, comments and pages were added.

## Published sources

Collected from the web on 2026-12-29. These are other people's statements in short; they were not used as facts about the code.

### Controls and rules

- F1 starts the game. (s1)
- F3 switches the game speed between slow and fast. (s1)
- F5 switches between a one-player and a two-player game; two players take turns. (s1)
- The published version is played with a joystick in port 1, and two players use both ports. (s1)
- The player takes frogs across a busy road and then a river of logs and turtles into one of five goals at the top of the screen; filling all five starts the next level. (s1)
- Being hit by a car, falling into the water and being carried off the screen each cost a frog. (s1)
- Each frog has a time limit, and each unit of time left when it reaches a goal scores 10 points. (s1)
- A jump forward scores 10 points, a frog in a goal 50, and all five frogs in their goals 1000. (s1)
- Reaching a goal that holds a fly scores a 200-point bonus, and so does bringing home a second frog picked up from a log. (s1)
- An extra frog is awarded every 10,000 points. (s1)
- An alligator in the river can be ridden on its back but its mouth is deadly, and a goal with an alligator in it must be avoided. (s1)
- Later levels bring more traffic, less time, higher speed and fewer logs. (s1)
- The levels never end. Difficulty rises through stage 7; stages 6 and 7 reuse the layouts of stages 1 and 2 with the snake added, and from stage 8 on earlier stages repeat. (s2)
- Where the cars stand when a stage starts depends on how long the stage before it lasted. (s2)
- The publisher's manuals for its Atari 5200 and ColecoVision versions start the player with five frogs; no page says so for the C64 version. (s7, s8)
- In the publisher's Atari 5200 version 2 UP appears on the screen in a two-player game, which suggests that 1 UP on the C64 names the first player. (s7)

### History

- The game is a licensed conversion of the arcade game developed by Konami; Parker Brothers held the licence from Sega for cartridge versions. (s3)
- Jingles play at the start and end of each level, with simple sound effects in between; the packaging promises the familiar Frogger theme song. (s1, s4)

### Versions

- The Parker Brothers C64 version came out on cartridge in 1983. (s1, s4, s6)
- Human Engineered Software is listed as a second publisher of the cartridge version. (s1)
- Sierra On-Line published a separate official C64 version on disk and tape, credited to Chuck Benton. (s5, s9)
- The Sierra version differs in its controls and scoring: it is single player, F5 switches the music, F7 pauses, and each unit of time left scores 5 points. (s5)
- A C64-Wiki reviewer found the Parker version harder than the Sierra one at first, but its slow mode noticeably easier from level 5 or 6 on. (s1)
- Parker Brothers followed it in 1984 with a C64 sequel, Frogger II: ThreeeDeep! (s10)

### Sources

- s1: [Frogger (Parker Brothers) - C64-Wiki](https://www.c64-wiki.com/wiki/Frogger_(Parker_Brothers))
- s2: [Submission #5598: DrD2k9's C64 Frogger in 03:31.30](https://tasvideos.org/5598S)
- s3: [Frogger - Wikipedia](https://en.wikipedia.org/wiki/Frogger)
- s4: [Frogger (C64, Cartridge) Parker Brothers - 1983 USA, Canada Release](https://elisoftware.org/wiki/Frogger_(C64,_Cartridge)_Parker_Brothers_-_1983_USA,_Canada_Release)
- s5: [Frogger (Sierra Online, Inc.) - C64-Wiki](https://c64-wiki.com/wiki/Frogger_(Sierra_Online,_Inc.))
- s6: [Frogger releases - Pixelated Arcade](https://pixelatedarcade.com/games/frogger/releases)
- s7: [Frogger manual text, Parker Brothers Atari 5200 version](https://discmaster.textfiles.com/view/1886/1000gamemanuals.iso/Atari%205200/Frogger.TXT)
- s8: [Frogger manual text, Parker Brothers ColecoVision version](https://discmaster.textfiles.com/view/1886/1000gamemanuals.iso/Colecovision/Frogger.txt)
- s9: [Frogger For The 64 - Compute's Gazette](https://www.computesgazette.com/2026/07/24/frogger-for-the-64/)
- s10: [Frogger II: ThreeeDeep! - C64-Wiki](https://c64-wiki.com/wiki/Frogger_II:_ThreeeDeep!)

## How this was made

This is not the source the program was written from. It was worked out from the finished program with rc64, a set of analysis tools, and an AI model (Claude) that chose the names and wrote the comments and pages. The source was first made to give the original byte for byte; then what is named above was removed. Statements marked as tested were tried on an emulator; the others are readings of the code, and names are the reader's choice, not the original author's.

[^1]: [published sources](#published-sources) (s3, s1, s4, s6).
[^2]: [Time](docs/WORKINGS.md#time) (tested on an emulator); [Openings, points and extra frogs](docs/WORKINGS.md#openings-points-and-extra-frogs) (tested on an emulator, with the machine first put into the state it needs).
[^3]: [From start-up to the attract display](docs/WORKINGS.md#from-start-up-to-the-attract-display) (tested on an emulator).
[^4]: [Losing frogs, changing players and game over](docs/WORKINGS.md#losing-frogs-changing-players-and-game-over) (read from the code); [Openings, points and extra frogs](docs/WORKINGS.md#openings-points-and-extra-frogs) (tested on an emulator, with the machine first put into the state it needs); [published sources](#published-sources) (s1).
[^5]: [Moving the frog](docs/WORKINGS.md#moving-the-frog) (tested on an emulator, with the machine first put into the state it needs; read from the code); [Losing frogs, changing players and game over](docs/WORKINGS.md#losing-frogs-changing-players-and-game-over) (read from the code).
