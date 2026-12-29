# Frogger Terminology

The following terms are used in every label and comment. Each comes from the program's own text or screens; a banned synonym (`Not:`) is never used.

- `Frogs`: The count in the middle of the status line of the frogs still waiting; the one in play is not counted. Not: lives.
- `Time`: The bar at the right of the status line, labelled TIME, that gets shorter as the current frog's time runs out.
- `Fast`: The word at the bottom left of the screen that names the speed setting; F3 changes it to SLOW and back.
- `Frog`: The animal the player moves up the screen, shown by sprite 0.
- `Lane`: One of the nine strips, two character rows high, whose objects move sideways together: 0 to 4 in the river and 5 to 8 on the road.
- `River`: The water in the upper half of the screen, with five lanes of logs, crocodiles and turtles that a frog must ride on.
- `Opening`: One of the five gaps in the far bank at the top of the screen that the frogs have to fill. Not: bay.
- `Turtle`: An animal that floats in groups in a river lane, carries the frog and can dive.
- `Dive`: The repeating cycle of 12 steps in which a group of turtles goes under water and comes up again.
- `Swimming`: What a group of turtles does when it is not in a dive.
- `Crocodile`: A floating object ten columns long that takes the place of the first log in the top river lane; its body is made of characters and its head is a sprite whose open mouth costs the frog. Another one comes into an opening of the far bank.
- `Snake`: The white creature of sprite 3 that costs the frog. It walks to and fro on the long log of the third river lane or crosses the middle bank, from the third round on.
- `Vehicle`: An object that moves along a road lane.
- `Bonus`: Extra points for a frog that reaches an opening, such as those for the time left or for the picture in the opening.
- `Chance number`: A copy of the turtle dive delay, taken when the frog's shape is set, that decides whether a random event may happen.
- `Farthest row`: The lowest row number the current frog has reached; only a move past it earns points.
- `Upside-down copy`: A copy of a character or sprite shape with its rows in reverse order. A mirrored copy is turned left to right instead.
- `Fly`: The picture in an opening of the far bank that earns a bonus for the frog that gets there.

## Published by others

These are other people's statements, not checked against the program; the numbers are those of the sources in the [README](../README.md#published-sources).

- **home bay**: A home bay is one of the five places at the top that a frog must reach, as named in the publisher's Atari 5200 and ColecoVision manuals. (s7, s8) The sources disagree: C64-Wiki calls the five places goals and, in its tips, caves.
- **time band**: The time band is the bar beside the word TIME that shows how much time the current frog has left, as named in the publisher's Atari 5200 and ColecoVision manuals. (s7, s8)
- **diving turtles**: Diving turtles are the turtles in the river that go under; the C64 packaging uses the term. (s4, s8)
- **alligators**: Alligators are among the river hazards the C64 packaging names. (s4, s1) The sources disagree: C64-Wiki's description also calls them crocodiles.
- **snakes**: Snakes are a hazard the C64 packaging names; they join in the later stages. (s4, s2)
- **otters**: Otters are river animals that attack the frog at the ends of logs and turtle rows, as named in the publisher's ColecoVision manual. (s8) The sources disagree: C64-Wiki lists beavers among the river hazards of the C64 version, not otters.
- **lady frog**: The lady frog is the second frog on a log that scores a bonus when taken home, as named in the publisher's Atari 5200 manual. (s7) The sources disagree: C64-Wiki describes a green female frog; the Atari 5200 manual a pink one.
