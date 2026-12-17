# Decisions

- **Deliverable:** still — one PNG, background of the "Pez ballena" upgrade strip in a Godot clicker (shown at 2x, 520x144, cover-cropped to ~482 wide). File: out/still.png -> assets/scenes/pez.png.
- **Budget:** 30 min (a rework: the pipe-like kelp and the tile floor of the first version go).
- **Frame:** 260x72. Smallest thing that must read: a kelp ribbon, 4 px wide. Output 1x; locked side view.
- **Input:** words only: "the sea floor where the whale-fish live, light coming down from the surface". Whale-fish icons (48 px in game) are laid on top by Godot on the bottom 40 %, so the sand stays calm.
- **Planes:** sky = the water column (0-0.62, L 35-65) with the bright wavy surface on top and three light rays · far: a reef ridge (0.33-0.62, L 30-45, haze 50 %) · mid: kelp ribbons left and right, two rocks, a pink coral (0.04-0.64) · play: the sand (0.6-1.0, L 50-70).
- **Shapes:** surface band with a wobbly edge; 3 rays as slanted quads; reef as a wobbly ridge; 4 kelp ribbons (one recipe, sinuous, varied height); 2 rocks (ellipses); coral as a branching outline; sand full width.
- **Forms:** sky flat; reef relief; kelp round cylinders; rocks domes; coral cylinder; sand plane pitch 65 to horizon .5.
- **Materials:** reef clumps .05; kelp streaks .02 with a scalloped edge; rocks clumps .04; coral marks; sand clumps .12 (patches of lighter sand).
- **Light:** key straight down from the surface (azimuth 120, elevation 45, #d0f0ff, 1.3); fill .32 / .45; haze #1e6a8a 20-50 %. No lamps (point pools on the sand ringed).
- **Motion:** none: still.
- **Palette:** deep teal water, pale aqua surface, kelp greens, sand, the coral pink as the accent (under 3 %); <= 96 colours.
- **Anchor:** none
- **Regions to check:** sand (calm, patches), reef (clumped, hazed), rock (lit top, shade side), kelp (sinuous ribbon).
- **Out of scope:** figures (the game supplies the fish), motion. No near plane (PLAN line kept on purpose).
