# Decisions

- **Deliverable:** still — one PNG, background of the "Mariachi esqueleto" upgrade strip in a Godot clicker (shown at 2x, 520x144, cover-cropped to ~482 wide). File: out/still.png -> assets/scenes/mariachi.png.
- **Budget:** 30 min.
- **Frame:** 260x72. Smallest thing that must read: a candle flame, 2x3 px (lone glints allowed: under 1 %). Output 1x; locked side view.
- **Input:** words only: "a town plaza on the Day of the Dead at night, where skeleton mariachis play". Mariachi icons (48 px in game) are laid on top by Godot on the bottom 40 %, so the plaza floor stays calm.
- **Planes:** sky (0-0.5, L 12-25: deep violet night, the darkest darks) · far: a bandstand (kiosko) dome and town roofs (0.18-0.56, L 20-35, haze 40 %) · mid: a marigold arch over the plaza, an ofrenda table with candles, papel picado bunting across the top (0.0-0.62, L 30-80, holds the lightest light: the candles) · play: plaza flagstones (0.6-1.0, L 30-55).
- **Shapes:** bunting as three scalloped strips in pink, orange and purple; kiosko dome + roof line; roofs as a stepped skyline; marigold arch (two posts + a curved top) on the left; ofrenda table on the right with candles; floor full width.
- **Forms:** sky flat; kiosko round dome; roofs relief; arch round cylinder with scallop edge; table plane pitch 40 top; floor plane pitch 65 to horizon .5.
- **Materials:** bunting flat paper (translucent .5); roofs courses .05; arch clumps .03 (marigold heads); table panels; floor tiles .12 big flagstones.
- **Light:** key: cool moon from the upper right (azimuth 40, elevation 40, #8a90d0, 0.7); fill .3 / .4; lamps: candles on the ofrenda (#ffb050, radius .6) and a warm lantern under the arch (#ffa040, radius .7) landing on the floor.
- **Motion:** none: still.
- **Palette:** night violet, marigold orange, papel picado pink and purple, candle yellow as the accent; <= 128 colours.
- **Anchor:** none
- **Regions to check:** floor (flagstones, warm pools, calm), arch (marigold clumps, lit side), kiosko (reads in the dark), bunting (paper in three colours).
- **Out of scope:** figures (the game supplies the mariachis), motion. No near plane (PLAN line kept on purpose): the icons are the nearest plane.
