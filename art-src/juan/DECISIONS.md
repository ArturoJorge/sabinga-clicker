# Decisions

- **Deliverable:** still — one PNG, background of the "Juan" upgrade strip in a Godot clicker (shown at 2x, 520x144, cover-cropped to ~482 wide). File: out/still.png -> assets/scenes/juan.png.
- **Budget:** 30 min.
- **Frame:** 260x72. Smallest thing that must read: a 3x4 px light or prop. Output 1x; locked side view.
- **Input:** words only: "a volcano erupting, as angry as Juan". The user's 128 px icon is laid on top by Godot (48 px) on the bottom 40 %, so the floor stays calm.
- **Planes:** red sky with a smoke band · far: the volcano cone with a glowing crater and a lava flow · mid: jagged rocks left and right, two lava pools at the horizon (lights) · play: cracked basalt.
- **Shapes:** as listed in the planes; recurring things are recipe groups with varied size.
- **Forms:** sky flat; masses round, relief or plane; the floor a plane pitch 65 to horizon .5.
- **Materials:** clumps, streaks, boards or tiles sized to 2-5 % of the short side.
- **Light:** key: dim red (az 60, el 30, #ff9070, .8); fill .3/.4; lamps: the crater on far, the lava pools on the floor.
- **Motion:** none: still.
- **Palette:** from the subject; <= 128 colours; the light colour is the accent.
- **Anchor:** none
- **Regions to check:** floor (calm), and the two main masses named in brief.json.
- **Out of scope:** figures (the game supplies them), motion. No near plane (PLAN line kept on purpose): the icons are the nearest plane.
