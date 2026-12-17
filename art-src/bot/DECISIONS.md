# Decisions

- **Deliverable:** still — one PNG, background of the "BasingaBOT" upgrade strip in a Godot clicker (shown at 2x, 520x144, cover-cropped to ~482 wide). File: out/still.png -> assets/scenes/bot.png.
- **Budget:** 30 min.
- **Frame:** 260x72. Smallest thing that must read: a 2 px message line or LED. Output 1x; locked side view.
- **Input:** words only: inside a blurple chat server: a chat window with channels and messages, two speech bubbles, small servers. No logo. The icon is peach and white, so the floor stays deep blurple. Godot lays the user's 16 px icon on top (48 px) on the bottom 40 %, so the floor stays calm.
- **Planes:** far: panelled blurple wall · mid: chat window, bubbles, servers · play: tiled floor.
- **Light:** see brief.json; fill near 0.32, far 0.4.
- **Motion:** none: still.
- **Palette:** from the subject; <= 128 colours.
- **Anchor:** none
- **Regions to check:** floor, wall, window.
- **Out of scope:** figures (the game supplies them), motion. No near plane: the icons are the nearest plane.
