# Decisions

- **Deliverable:** still — one PNG, background of the "Halcón" upgrade strip in a Godot clicker (shown at 2x, 520x144, cover-cropped to ~482 wide). File: out/still.png -> assets/scenes/halcon.png.
- **Budget:** 30 min.
- **Frame:** 260x72. Smallest thing that must read: a 3x4 px light or prop. Output 1x; locked side view.
- **Input:** words only: "a pine forest in daylight where the hawk hunts". The user's 128 px icon is laid on top by Godot (48 px) on the bottom 40 %, so the floor stays calm.
- **Planes:** sky with two light rays (0-0.62) · far: a pine ridge (0.2-0.62, haze 45 %) · mid: four pines (one cone recipe), two trunks, two bushes, a fallen log · play: mossy ground (0.6-1.0) with a sun pool.
- **Shapes:** as listed in the planes; recurring things are recipe groups with varied size.
- **Forms:** sky flat; masses round, relief or plane; the floor a plane pitch 65 to horizon .5.
- **Materials:** clumps, streaks, boards or tiles sized to 2-5 % of the short side.
- **Light:** key: sun upper left (az 150, el 40, #fff0c0, 1.45); fill .3/.42; one warm pool on the ground.
- **Motion:** none: still.
- **Palette:** from the subject; <= 128 colours; the light colour is the accent.
- **Anchor:** none
- **Regions to check:** floor (calm), and the two main masses named in brief.json.
- **Out of scope:** figures (the game supplies them), motion. No near plane (PLAN line kept on purpose): the icons are the nearest plane.
