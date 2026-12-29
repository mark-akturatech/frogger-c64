// Frogger: a Commodore 64 game
// Assembles to the program without the bytes it does not need; README.md says more. run.asm then makes the file that is
// opened to play it.
// README.md says how to build it, docs/WORKINGS.md how it works.

#import "src/layout.asm"                // where each piece lies in memory
#import "src/io.asm"                    // chip registers and ROM entries
#import "src/const.asm"                 // named constants
#import "src/variables.asm"             // cells outside the program and every zero-page name
#import "src/game_flow.asm"             // Interrupt handler and game flow
#import "src/graphics_setup.asm"        // Graphics set-up
#import "src/lanes.asm"                 // Lanes and the sprites they carry
#import "src/display.asm"               // Playfield, openings and status line
#import "src/frog.asm"                  // Frog movement and checks
#import "src/sound.asm"                 // Sound
#import "src/common.asm"                // code and data that several modules share
#import "src/resources.asm"             // graphics, text and music
