# Decisions

- **Deliverable:** still — one PNG, background of the "sABINGA" upgrade strip in a Godot clicker (shown at 2x, 520x144, cover-cropped to ~482 wide). File: out/still.png -> assets/scenes/hacker.png.
- **Budget:** 30 min.
- **Frame:** 260x72. Smallest thing that must read: a 2 px message line or LED. Output 1x; locked side view.
- **Input:** words only: a hacker's basement: server racks with LEDs, three green monitors on a desk, brick wall. The icon is near black, so the floor stays a light blue-grey. Godot lays the user's 16 px icon on top (48 px) on the bottom 40 %, so the floor stays calm.
- **Planes:** far: brick wall and pipe · mid: racks, desk, monitors · play: tiled floor.
- **Light:** see brief.json; fill near 0.34, far 0.4.
- **Motion:** none: still.
- **Palette:** from the subject; <= 128 colours.
- **Anchor:** none
- **Regions to check:** floor, wall, rack.
- **Out of scope:** figures (the game supplies them), motion. No near plane: the icons are the nearest plane.
