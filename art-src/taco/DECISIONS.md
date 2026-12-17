# Decisions

- **Deliverable:** still — one PNG, background of the "Taco" upgrade strip in a Godot clicker (shown at 2x, 520x144, cover-cropped to ~482 wide). File: out/still.png -> assets/scenes/taco.png.
- **Budget:** 30 min (a rework of the first version: rectangles -> a real taquería).
- **Frame:** 260x72. Smallest thing that must read: the bulb, 3x4 px; the trompo (al pastor spit), 10x10 px. Output 1x; locked side view.
- **Input:** words only: "a street taco stand at night". Taco icons (48 px in game) are laid on top by Godot on the bottom 40 %, so the street there stays calm.
- **Planes:** sky (0-0.6, L 20-30) · far: town roofs with lit windows (0.1-0.58, L 15-30, haze 45 %) · mid: the stand: back wall, striped awning, lit sign, counter, pot and trompo (0.06-0.62, L 25-85, the lightest light: sign and bulb) · play: the street (0.6-1.0, L 25-50) with the stand's warm pool.
- **Shapes:** roofs as a stepped skyline; 4 windows (lights); awning as 8 alternating red/cream stripes with a scalloped hem (a recipe group); sign; counter + top; pot; trompo; floor.
- **Forms:** roofs relief; back wall plane; awning stripes plane pitch 30; counter plane; pot and trompo round cylinders; floor plane pitch 65 to horizon .5.
- **Materials:** roofs courses .06; back boards .06; counter tiles .06 (green talavera); trompo streaks .02; floor tiles .2 (big cobbles).
- **Light:** key: cool night sky from the upper right (azimuth 60, elevation 40, #8a98e0, 0.8); fill .34 / .44; lamps: the bulb under the awning (#ffb060, radius 1.2) and its pool on the street (radius .55). The sign glows (emis 90).
- **Motion:** none: still.
- **Palette:** night blues and violets, awning red and cream, talavera green, warm lamp orange as the accent; <= 128 colours.
- **Anchor:** none
- **Regions to check:** stand (reads as a taquería at 1x), street (calm, warm pool), roofs (skyline, windows).
- **Out of scope:** figures (the game supplies the tacos), motion. No near plane (PLAN line kept on purpose): the icons are the nearest plane.
