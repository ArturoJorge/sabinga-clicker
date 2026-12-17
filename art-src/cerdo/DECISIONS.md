# Decisions

- **Deliverable:** still — one PNG, background of the "Cerdo" upgrade strip in a Godot clicker (shown at 2x, 520x144, cover-cropped to ~482 wide). File: out/still.png -> assets/scenes/cerdo.png.
- **Budget:** 30 min.
- **Frame:** 260x72. Smallest thing that must read: a 3x4 px light or prop. Output 1x; locked side view.
- **Input:** words only: "a farm in the morning, with a mud pen". The user's 128 px icon is laid on top by Godot (48 px) on the bottom 40 %, so the floor stays calm.
- **Planes:** sky with a cloud · far: green rolling hills · mid: a red barn with roof and door, two hay bales, a wooden fence · play: muddy ground with a dark puddle.
- **Shapes:** as listed in the planes; recurring things are recipe groups with varied size.
- **Forms:** sky flat; masses round, relief or plane; the floor a plane pitch 65 to horizon .5.
- **Materials:** clumps, streaks, boards or tiles sized to 2-5 % of the short side.
- **Light:** key: morning sun (az 140, el 45, #fff4d0, 1.4); fill .32/.44; no lamps.
- **Motion:** none: still.
- **Palette:** from the subject; <= 128 colours; the light colour is the accent.
- **Anchor:** none
- **Regions to check:** floor (calm), and the two main masses named in brief.json.
- **Out of scope:** figures (the game supplies them), motion. No near plane (PLAN line kept on purpose): the icons are the nearest plane.
