# Decisions

- **Deliverable:** still — one PNG, background of the "Geko" upgrade strip in a Godot clicker (shown at 2x, 520x144; cover-cropped to ~482 wide).
- **Budget:** 30 min.
- **Frame:** 260x72. Smallest thing that must read: a cactus, 6 px wide (8 % of the short side). Output 1x; locked camera, side view.
- **Input:** words only: "a stone terrace in the desert at sunset where geckos live". Icons (48 px game sprites) are placed on top in Godot, so the bottom 40 % is a calm floor with nothing tall on it.
- **Planes:** sky (0–0.62, L 63–79, lightest light: low sun glow) · far: mesas (0.22–0.62, L 41–57, haze 60 %, detail .4) · mid: dunes, two cacti, one rock (0.47–0.68, L 41–71) · play: stone terrace floor (0.6–1.0, L 64–80). No near plane on purpose: the game's icons are the nearest plane (PLAN line kept).
- **Shapes:** mesas as a stepped skyline; dunes as a wave; 2 saguaros with arms (outlines, a recipe group); a low sun disc; 1 rock; the floor full width. (Rework: the first version's box cacti and flagstone floor go.)
- **Forms:** sky flat; mesas relief + step edge; dunes relief; cacti round cylinder; rock relief; floor plane pitch 60 to horizon .5.
- **Materials:** mesas: streaks 0.07 (strata); dunes: streaks 0.04; cacti: streaks 0.025; rock: clumps; floor: cells 0.26 (dry cracked earth, large and calm).
- **Light:** key low sun from the left-top (azimuth 160, elevation 30, #ffc890, 1.15); fill .42 / .52; haze #e8a080 20–60 %. No lamps, no reflections.
- **Motion:** none: still.
- **Palette:** warm terracotta, sand, sage cactus, peach sky; ≤ 64 colours; the accent is the sage green of the cacti (rare: under 3 %).
- **Anchor:** none
- **Regions to check:** floor (flagstones, lit top), mesas (strata, haze), dunes (streaked sand).
- **Out of scope:** figures/animals (the game supplies the gecko icons), motion, any near-plane framing.
