"""Arma los íconos del árbol de renacer (assets/perks/<id>.png) combinando los sprites
de assets/ a 1 px por píxel de arte. Correr desde la raíz: python art-src/perks/make.py
Para usar un dibujo propio alcanza con reemplazar el png."""
import os
from PIL import Image

OUT = 'assets/perks'
os.makedirs(OUT, exist_ok=True)


def spr(name):
    """Un sprite de assets/ en su tamaño real de 16x16."""
    return Image.open(f'assets/{name}.png').convert('RGBA').resize((16, 16), Image.NEAREST)


def tint(im, dark, light):
    """Repinta un sprite con dos colores según su brillo (el contorno negro queda)."""
    im = im.copy()
    for y in range(im.height):
        for x in range(im.width):
            r, g, b, a = im.getpixel((x, y))
            l = (r * 3 + g * 6 + b) / 2550
            if a and l > 0.08:
                im.putpixel((x, y), tuple(round(d + (c - d) * min(l * 1.15, 1)) for d, c in zip(dark, light)) + (a,))
    return im


def glyph(rows, pal):
    """Dibujo chico escrito con letras; pal: letra -> color. Le agrega contorno negro."""
    w, h = max(map(len, rows)) + 2, len(rows) + 2
    im = Image.new('RGBA', (w, h))
    for y, row in enumerate(rows):
        for x, c in enumerate(row):
            if c in pal:
                im.putpixel((x + 1, y + 1), pal[c] + (255,))
    src = im.copy()
    for y in range(h):
        for x in range(w):
            if src.getpixel((x, y))[3] == 0 and any(
                    0 <= x + i < w and 0 <= y + j < h and src.getpixel((x + i, y + j))[3] for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                im.putpixel((x, y), (0, 0, 0, 255))
    return im


def save(pid, *layers):
    """layers: (imagen, x, y), de atrás para adelante; se recorta a lo dibujado."""
    c = Image.new('RGBA', (40, 40))
    for im, x, y in layers:
        c.alpha_composite(im, (x + 8, y + 8))
    c.crop(c.getbbox()).save(f'{OUT}/{pid}.png')


def pair(pid, a, b, dx=7, dy=6):
    save(pid, (a, 0, 0), (b, dx, dy))


W, GOLD, RED, GREEN, BLUE, PINK = (255, 255, 255), (255, 211, 77), (230, 50, 60), (90, 200, 80), (90, 209, 255), (255, 106, 213)
FONT = {'x': ['   ', '# #', ' # ', '# #', '   '], '2': ['###', '  #', '###', '#  ', '###'], '3': ['###', '  #', '###', '  #', '###'],
        '4': ['# #', '# #', '###', '  #', '  #'], '5': ['###', '#  ', '###', '  #', '###'], 'z': ['###', '  #', ' # ', '#  ', '###'],
        '+': ['   ', ' # ', '###', ' # ', '   ']}


def text(s, col):
    return glyph([' '.join(FONT[c][y] for c in s) for y in range(5)], {'#': col})


def gold(im):
    return tint(im, (120, 55, 5), (255, 235, 130))


finger, geko, taco, fish, axo = spr('skeleton-finger'), spr('geko'), spr('taco'), spr('wale-fish'), spr('axolotl')
cat, mariachi, hawk, juan, pig = spr('femboy'), spr('mariachi'), spr('alcon'), spr('juan'), spr('pig')
dragon, ovni, papu, goat, clover = spr('dragon'), spr('ovni'), spr('elpapu'), spr('ofrenda'), spr('trevol')
soul, skull, amulet, clock, candle = spr('rebirth-point'), spr('amuleto-sabinga'), spr('amuleto-sabinga2'), spr('hourglass'), spr('black-candle')
hat = mariachi.crop((0, 0, 16, 7))
horns = goat.crop((0, 0, 16, 5))
tag = glyph(['  ########', ' #########', '#o##kkkk##', ' #########', '  ########'], {'#': GREEN, 'o': W, 'k': (15, 50, 15)})   # etiqueta con un menos
star = glyph(['   #   ', '   #   ', ' ##### ', '#######', ' ##### ', ' ## ## ', '#     #'], {'#': GOLD})
trophy = glyph(['#######', '# ### #', '# ### #', ' ##### ', '  ###  ', '   #   ', '  ###  ', ' ##### '], {'#': GOLD})
plus = text('+', GREEN)

# Producción
save('renacido', (soul, 0, 0))
save('medula', (glyph(['        ## ', '       ####', '       ####', '      #### ', '     ###   ', '    ###    ', '   ###     ', ' ####      ', '####       ', '####       ', ' ##        '],
                      {'#': (232, 226, 208)}), 0, 0))
pair('puno', finger, finger.transpose(Image.FLIP_LEFT_RIGHT))
pair('dedo_geko', finger, geko)
save('taco_pez', (fish, 5, -3), (taco, 0, 4))
save('legado', (amulet, 0, 0), (text('x2', W), 8, 11))
pair('geko_ajolote', geko, axo)
save('mariachi_cal', (cat, 0, 4), (hat, 0, 0))
pair('halcon_geko', hawk, geko)
pair('juan_ruido', mariachi, juan)
pair('cerdo_taco', pig, taco)
pair('dragon_halcon', hawk, dragon)
save('ovni_cerdo', (pig, 4, 8), (ovni, 0, -2))
save('papu_awards', (papu, 0, 0), (trophy, 9, 6))
# Ofrenda
pair('ofrenda_suerte', goat, clover)
save('ofrenda_catboy', (cat, 0, 3), (horns, 0, 0))
# Modificadores
save('ojo', (glyph(['    #####    ', '  ##ppppp##  ', ' ##ppkkkpp## ', '###pkkwkkp###', ' ##ppkkkpp## ', '  ##ppppp##  ', '    #####    '],
                   {'#': W, 'p': PINK, 'k': (40, 10, 40), 'w': W}), 0, 0))
save('estrella', (glyph(['     #     ', '     #     ', '    ###    ', '    ###    ', '###########', ' ######### ', '  #######  ', '  #######  ', ' #### #### ', ' ##     ## '], {'#': GOLD}), 0, 0))
save('exorcismo', (tint(skull, (90, 10, 20), (255, 90, 90)), 0, 0), (glyph(['  ##  ', '  ##  ', '######', '######', '  ##  ', '  ##  ', '  ##  ', '  ##  '], {'#': GOLD}), 9, 7))
save('espectral', (tint(skull, (30, 110, 110), (190, 255, 245)), 0, 0))
save('cosmico', (glyph(['    #####     ', '   ##o####   r', '  ##oo##### r ', '  ######### r ', '  ########rr  ', ' r######rr#   ', 'r ###rrr##    ', 'rrrrr####     '],
                       {'#': (106, 123, 255), 'o': (190, 200, 255), 'r': (255, 180, 240)}), 0, 0))
save('fortuna', (clover, 0, 0), (star, 8, 8))
save('ancestral', (tint(skull, (120, 40, 10), (255, 170, 80)), 0, 0))
save('critico', (glyph(['#     #     #', ' ##  ###  ## ', ' ########### ', '  ####o####  ', '  ##ooooo##  ', '###oowwwoo###', '  #oowwwoo#  ', '  ##ooooo##  ', '  ####o####  ', ' ########### ', ' ##  ###  ## ', '#     #     #'],
                       {'#': RED, 'o': (255, 150, 60), 'w': W}), 0, 0), (finger, 4, 5))
# Utilidad
save('bolsillo', (glyph(['   ######   ', '    ####    ', '   yyyyyy   ', '  ########  ', ' ###oooo### ', '####o##o####', '####oooo####', '####o##o####', ' ###oooo### ', '  ########  '],
                        {'#': (150, 95, 55), 'y': (210, 170, 90), 'o': (235, 225, 205)}), 0, 0))
save('regateo', (geko, 0, 0), (tag, 6, 9))
pair('fertil', soul, soul.transpose(Image.FLIP_LEFT_RIGHT), 8, 4)
save('eco', (candle, -2, 0), (tag, 5, 9))
METALS = [((70, 28, 12), (245, 165, 100)), ((60, 72, 100), (240, 246, 255)), ((120, 55, 5), (255, 225, 95)),
          ((20, 95, 155), (170, 245, 255)), ((45, 20, 110), (235, 130, 255))]   # bronce, plata, oro, diamante, cósmico
for n in range(2, 6):
    save(f'tier{n}', (tint(amulet, *METALS[n - 1]), 0, 0), (text(str(n), W), 11, 9))
for n, m in enumerate(METALS, 1):
    save(f'metal{n}', (tint(geko, *m), 0, 0), (tint(taco, *m), 7, 6))
# Taco dorado
pair('antojo', gold(taco), clock)
pair('festin', gold(taco), gold(taco), 6, 7)
save('memoria', (clock, 0, 0), (text('z', BLUE), 11, 0), (text('z', BLUE), 14, 6))
save('taquero', (gold(taco), 0, 2), (hat, 0, -1))
save('delivery', (glyph(['#####', '     ', ' ####', '     ', '#####'], {'#': W}), -6, 5), (gold(taco), 0, 0))
save('impulso', (finger, 0, 0), (clock, 8, 5))
bone = Image.open('assets/sabinga-skull.png').convert('RGBA').crop((25, 37, 91, 111)).resize((22, 25), Image.BOX)
bone.putalpha(bone.getchannel('A').point(lambda a: 255 if a > 110 else 0))
for n, (dark, light) in enumerate(METALS, 1):
    save(f'calavera{n}', (tint(bone, dark, light), 0, 0), *([(star, 15, 16)] if n == 5 else []))
# Estrellas del final de cada rama
save('hermandad', (cat, -7, 5), (pig, 7, 5), (geko, 0, -4))
save('misterio', (glyph(['  ######  ', ' ######## ', '###    ###', '###    ###', '       ###', '     #### ', '    ####  ', '    ###   ', '    ###   ', '          ', '    ###   ', '    ###   '], {'#': W}), 0, 0))
save('dedo_eterno', (gold(finger), 0, 0), (glyph([' ###   ### ', '#   # #   #', '#    #    #', '#   # #   #', ' ###   ### '], {'#': BLUE}), 5, 12))
save('coleccion', (tint(skull, (30, 110, 110), (190, 255, 245)), -6, 4), (tint(skull, (120, 90, 5), (255, 220, 90)), 6, 4), (tint(skull, (110, 20, 90), (255, 130, 225)), 0, -2))
save('herencia', (gold(clock), 0, 0), (soul, 9, 5))
save('mil_manos', (finger, 0, 0), (finger, 6, 4), (finger, 12, 0))
save('taco_suerte', (gold(taco), 0, 0), (clover, 7, 5))
