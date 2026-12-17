# Decisions

- **Deliverable:** still — one PNG, background of the "Ajolote" upgrade strip in a Godot clicker (shown at 2x, 520x144, cover-cropped to ~482 wide). File: out/still.png -> assets/scenes/ajolote.png.
- **Budget:** 30 min.
- **Frame:** 260x72. Smallest thing that must read: a lily pad, 6x2 px (3 % of the short side); the trajinera's arch letters are dropped (too small). Output 1x; locked side view.
- **Input:** words only: "a canal of Xochimilco at dawn where axolotls live". Axolotl icons (48 px in game) are laid on top by Godot on the bottom 40 %, so the water there stays calm: no tall shapes below y .6.
- **Planes:** sky (0-0.5, L 70-88, lightest light: the dawn glow low on the left) · far: a row of ahuejote poplars, tall and narrow (0.08-0.55, L 45-60, haze 55 %, detail .4) · mid: the chinampa bank with a flower bed and a moored trajinera (0.42-0.62, L 30-65, holds the darkest dark under the boat) · play: canal water (0.58-1.0, L 40-62, reflective).
- **Shapes:** poplars as one scalloped outline; bank as a low wave; trajinera hull + painted arch (a box with an arch top); 3 lily pads on the far edge of the water; flower bed as a clumped strip.
- **Forms:** sky flat; poplars relief; bank relief; hull round cylinderX; arch flat; water plane pitch 70 to horizon 0.58; pads flat.
- **Materials:** poplars clumps .05; bank clumps .04; hull boards .05; arch panels .06 (accent colours); water streaks .08, reflect .55, gloss .5, receive .7.
- **Light:** key low dawn sun from the left behind the poplars (azimuth 165, elevation 18, #ffc8a8, 1.3); fill .42 / .55; haze #f0c0c8 20-55 %. Reflection of the far and mid planes in the water about y .58. No lamps.
- **Motion:** none: still.
- **Palette:** dawn pinks and peaches, sage-green poplars, teal water, the trajinera's magenta/yellow arch as the accent (under 4 %); <= 96 colours.
- **Anchor:** none
- **Regions to check:** water (streaked, mirrors the bank), poplars (clumped, hazed), bank (lit top, shade below), trajinera (reads as a boat at 1x).
- **Out of scope:** figures and animals (the game supplies the axolotls), motion. No near plane (PLAN line kept on purpose): the axolotl icons Godot lays on the water ARE the nearest plane; a fore frame would hide them.
