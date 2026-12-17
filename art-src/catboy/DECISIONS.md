# Decisions

- **Deliverable:** still — one PNG, background of the "Catboy" upgrade strip in a Godot clicker (shown at 2x, 520x144, cover-cropped to ~482 wide). File: out/still.png -> assets/scenes/catboy.png.
- **Budget:** 30 min.
- **Frame:** 260x72. Smallest thing that must read: the monitor, 30x11 px (15 % of the short side). Output 1x; locked side view of a room.
- **Input:** words only: "the cosy pink studio of a hard-working catboy, at night". The catboy icons (48 px in game) are laid on top by Godot on the bottom 40 %, so the floor there stays calm (a rug, boards).
- **Planes:** CLOSED interior, no sky. far: the back wall with a night window (0-0.62, L 35-60) · mid: shelf with books, plant, desk with a glowing monitor (0.12-0.62, L 15-80, holds the lightest light: the screen, and the darkest dark under the desk) · play: wooden floor with a round rug (0.6-1.0, L 30-55).
- **Shapes:** window (opening) with a moon; shelf + books; plant (round leaves, pot); desk top + side; monitor + screen; wall sconce; rug ellipse; floor full width.
- **Forms:** wall plane face-on with ridged stripes; window flat opening; books boards; plant dome; desk plane pitch 40 top + flat side; monitor flat; floor plane pitch 65 to horizon .5; rug flat.
- **Materials:** wall: boards (wallpaper stripes) .1, pink; books boards .03 in purples; plant clumps .03; desk boards .05 warm wood; floor boards .08 brown; rug weave .05 pastel pink.
- **Light:** key: cool moonlight through the window from the left (azimuth 170, elevation 30, #a8b8ff, 0.8); fill .3 / .4; lamps: the monitor (cool cyan #a0d8ff, radius .8, lands on the desk, the wall and the floor) and a warm wall sconce on the right (#ffb070, radius .7). Contact shade under the desk.
- **Motion:** none: still.
- **Palette:** pink wall, warm wood, cool moon blue, monitor cyan as the accent (under 3 %); <= 128 colours.
- **Anchor:** none
- **Regions to check:** wall (stripes, pools of both lamps), desk + monitor (reads at 1x, screen glows), floor (boards, rug, calm), window (night, moon).
- **Out of scope:** figures (the game supplies the catboys), motion. No near plane (PLAN line kept on purpose): the icons Godot lays on the floor are the nearest plane.
