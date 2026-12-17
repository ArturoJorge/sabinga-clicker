extends RefCounted
## Datos de diseño del juego: generadores y modificadores.
## Para balancear, tocá solo este archivo.

# ---------------------------------------------------------------------------
# Generadores (lo que se compra en la tienda)
#   cost  = precio base (sube x1.15 por cada uno que ya tengas)
#   sps   = Sabinga Points por segundo que produce UNA unidad
#   click = puntos extra por click que da UNA unidad
# ---------------------------------------------------------------------------
const GENERATORS := [
	{"id": "dedo", "name": "Dedo esqueleto", "desc": "+1 Sabinga por click",        "cost": 15.0,    "sps": 0.0,  "click": 1.0, "icon": "res://assets/skeleton-finger.png"},
	{"id": "geko", "name": "Geko",           "desc": "Lame la calavera por vos",    "cost": 100.0,   "sps": 1.0,  "click": 0.0, "icon": "res://assets/geko.png"},
	{"id": "taco", "name": "Taco",           "desc": "Una taquería de huesos",      "cost": 1100.0,  "sps": 8.0,  "click": 0.0, "icon": "res://assets/taco.png"},
	{"id": "pancakes", "name": "Panqueques", "desc": "Con dulce de leche y mucha Sabinga", "cost": 3800.0, "sps": 20.0, "click": 0.0, "icon": "res://assets/pancakes.png"},
	{"id": "pez",  "name": "Pez ballena",    "desc": "Trae Sabinga del fondo del mar", "cost": 12000.0, "sps": 47.0, "click": 0.0, "icon": "res://assets/wale-fish.png"},
	{"id": "ajolote",  "name": "Ajolote",            "desc": "Sonríe y los puntos aparecen",   "cost": 130000.0,   "sps": 260.0,  "click": 0.0, "icon": "res://assets/axolotl.png"},
	{"id": "ofrenda",  "name": "Ofrenda",            "desc": "Los demonios pagan bien los sacrificios", "cost": 430000.0, "sps": 600.0, "click": 0.0, "icon": "res://assets/ofrenda.png"},
	{"id": "catboy",   "name": "Catboy",             "desc": "Un femboy muy trabajador",       "cost": 1400000.0,  "sps": 1400.0, "click": 0.0, "icon": "res://assets/femboy.png"},
	{"id": "mariachi", "name": "Mariachi esqueleto", "desc": "Toca hasta que llueven puntos",  "cost": 20000000.0, "sps": 7800.0, "click": 0.0, "icon": "res://assets/mariachi.png"},
	{"id": "fantasma", "name": "Fantasma Sabinga", "desc": "Murió clickeando y todavía no se enteró", "cost": 8.0e7, "sps": 18500.0, "click": 0.0, "icon": "res://assets/fantasma.png"},
	{"id": "halcon",   "name": "Halcón",   "desc": "El Sabinga más rico de todos. Caza en el bosque", "cost": 3.3e8,  "sps": 44000.0, "click": 0.0, "icon": "res://assets/alcon.png"},
	{"id": "juan",     "name": "Juan",     "desc": "Está muy enojado y produce de bronca", "cost": 5.0e9,  "sps": 260000.0, "click": 0.0, "icon": "res://assets/juan.png"},
	{"id": "cerdo",    "name": "Cerdo",    "desc": "Se llama Ester y hoza puntos del barro", "cost": 7.5e10, "sps": 1.6e6, "click": 0.0, "icon": "res://assets/pig.png"},
	{"id": "chatarrero", "name": "El Chatarrero", "desc": "Compra chatarra y la vende como Sabinga", "cost": 2.9e11, "sps": 4.0e6, "click": 0.0, "icon": "res://assets/chatarrero.png"},
	{"id": "dragon",   "name": "Dragón",   "desc": "Duerme sobre una montaña de Sabinga",  "cost": 1.1e12, "sps": 1.0e7, "click": 0.0, "icon": "res://assets/dragon.png"},
	{"id": "ovni",     "name": "Ovni",     "desc": "Abduce puntos de otros planetas",      "cost": 1.6e13, "sps": 6.5e7, "click": 0.0, "icon": "res://assets/ovni.png"},
	{"id": "papu",     "name": "El Papu",  "desc": "Presenta los Sabinga Awards",          "cost": 2.4e14, "sps": 4.0e8, "click": 0.0, "icon": "res://assets/elpapu.png"},
	{"id": "hacker",   "name": "sABINGA",    "desc": "El Sabinga del año: hacker experto que hackea Sabinga de la deepweb", "cost": 3.6e15, "sps": 2.6e9, "click": 0.0, "icon": "res://assets/hacker.png"},
	{"id": "bot",      "name": "BasingaBOT", "desc": "Un robot que consigue Sabinga conectándose a Discord", "cost": 5.4e16, "sps": 1.7e10, "click": 0.0, "icon": "res://assets/bot.png"},
]

# ---------------------------------------------------------------------------
# Mejoras globales: se compran por niveles y afectan a todo.
#   cost = precio del nivel 1; growth = multiplicador de precio por nivel
#   max  = nivel máximo (0 = sin tope). El efecto se aplica en game.gd -> _recalc()
#   values = efecto por nivel en cada tier (1 a 5); el %d del desc muestra ese número
#   tier_max = (opcional) nivel máximo del tier 2 en adelante: los x por click se
#              multiplican entre sí, sin tope un click valdría más que toda la producción
# ---------------------------------------------------------------------------
const GLOBALS := [
	{"id": "vela",    "name": "Vela negra",       "desc": "+%d Suerte: más modificadores y más rarezas", "values": [1, 2, 3, 4, 5],         "cost": 500.0,  "growth": 4.0, "max": 0,  "icon": "res://assets/black-candle.png"},
	{"id": "hueso",   "name": "Sabinga Cola",        "desc": "Te da fuerza para tocar la calavera: x%d Sabinga por click", "values": [2, 3, 4, 5, 6],         "cost": 200.0,  "growth": 8.0, "max": 0, "tier_max": 1, "icon": "res://assets/sabinga-cola.png"},
	{"id": "amuleto", "name": "Amuleto Sabinga",  "desc": "+%d%% a toda la producción",                  "values": [10, 25, 50, 100, 200],  "cost": 1000.0, "growth": 5.0, "max": 0,  "icon": "res://assets/amuleto-sabinga2.png"},
	{"id": "trebol",  "name": "Trébol de tres hojas", "desc": "Tal vez te dé suerte... +%d%% de probabilidad de crítico", "values": [1, 2, 4, 7, 10],        "cost": 2000.0, "growth": 3.0, "max": 10, "icon": "res://assets/trevol.png"},
	{"id": "reloj",   "name": "Reloj de arena",   "desc": "+%d%% de producción mientras no jugás",       "values": [10, 15, 20, 25, 30],    "cost": 5000.0, "growth": 4.0, "max": 5,  "icon": "res://assets/hourglass.png"},
]
## Tiers: las mismas mejoras con números más altos. El tier 1 está siempre; los demás
## los abre cada uno su nodo del árbol ("tier2" a "tier5"). Se ven de bronce, plata, oro, diamante
## y cósmico, como los niveles de la calavera (metal.gdshaderinc).
const TIERS := 5
const TIER_COST := 10000.0         # cada tier cuesta x10.000 más que el anterior
## GLOBALS x 5 tiers. Cada tier es una mejora global más; ids "vela", "vela:2", ... "vela:5"
static var ALL_GLOBALS := _build_globals()
## Ids viejos de partidas guardadas -> ids nuevos
const LEGACY_IDS := {"becario": "geko", "cripta": "taco", "ritual": "pez", "calavera": "catboy"}

# ---------------------------------------------------------------------------
# Modificadores: cada unidad comprada tira uno.
#   weight = peso en el sorteo (más alto = más común)
#   rarity = 0 normal, 1 común, 2 raro, 3 legendario (la Suerte favorece rarity >= 2)
#   mult   = multiplicador sobre la producción/click de ESA unidad
#   unlock = (opcional) nodo del árbol de renacer que lo habilita; sin él no sale
# El efecto especial de cada uno se aplica en game.gd -> _recalc()
# ---------------------------------------------------------------------------
const MODIFIERS := {
	"normal":     {"name": "Normal",     "color": Color("c8c8c8"), "weight": 0,  "rarity": 0, "mult": 1.0,  "desc": "Sin modificador"},
	"brillante":  {"name": "Brillante",  "color": Color("7ee081"), "weight": 40, "rarity": 1, "mult": 2.0,  "desc": "x2 producción"},
	"afortunado": {"name": "Afortunado", "color": Color("ffa94d"), "weight": 14, "rarity": 1, "mult": 1.0,  "desc": "+2% prob. de crítico (x10)"},
	"maldito":    {"name": "Maldito",    "color": Color("ff5a5a"), "weight": 10, "rarity": 1, "mult": 0.5,  "desc": "x0.5 producción, pero +1 Suerte"},
	"dorado":     {"name": "Dorado",     "color": Color("ffd34d"), "weight": 15, "rarity": 2, "mult": 5.0,  "desc": "x5 producción"},
	"sinergico":  {"name": "Sinérgico",  "color": Color("5ad1ff"), "weight": 10, "rarity": 2, "mult": 1.0,  "desc": "+5% a TODA tu producción"},
	"resonante":  {"name": "Resonante",  "color": Color("b18cff"), "weight": 9,  "rarity": 2, "mult": 1.0,  "desc": "Cada click suma 3 s de su producción"},
	"sabinga":    {"name": "SABINGA",    "color": Color("ff6ad5"), "weight": 2,  "rarity": 3, "mult": 30.0, "desc": "x30 producción"},
	"espectral":  {"name": "Espectral",  "color": Color("a8fff0"), "weight": 8,  "rarity": 2, "mult": 4.0,  "desc": "x4 producción y +2% de crítico", "unlock": "espectral"},
	"cosmico":    {"name": "Cósmico",    "color": Color("6a7bff"), "weight": 2,  "rarity": 3, "mult": 1.0,  "desc": "+25% a TODA tu producción",       "unlock": "cosmico"},
	"ancestral":  {"name": "Ancestral",  "color": Color("ff8a3d"), "weight": 1,  "rarity": 3, "mult": 75.0, "desc": "x75 producción",                  "unlock": "ancestral"},
}

# ---------------------------------------------------------------------------
# Materiales: otro sorteo de cada unidad comprada, aparte del modificador (los dos se
# multiplican). El índice es el material de la unidad; cada uno sale recién con su nodo
# ("metal1" a "metal5"). chance = probabilidad por unidad; el aspecto es metal.gdshaderinc.
# ---------------------------------------------------------------------------
const METALS := [
	{"name": "",                 "color": Color("c8c8c8"), "chance": 0.0,   "mult": 1.0},
	{"name": "Bronce",           "color": Color("d98a52"), "chance": 0.25,  "mult": 3.0},
	{"name": "Plata",            "color": Color("c4d2e8"), "chance": 0.15,  "mult": 6.0},
	{"name": "Oro",              "color": Color("ffd34d"), "chance": 0.08,  "mult": 12.0},
	{"name": "Diamante",         "color": Color("7fe6ff"), "chance": 0.04,  "mult": 25.0},
	{"name": "Material cósmico", "color": Color("c77dff"), "chance": 0.015, "mult": 75.0},
]

# ---------------------------------------------------------------------------
# Renacer: al renacer perdés puntos, unidades y mejoras globales, y ganás
# Puntos de Renacer con lo ganado en esta vida. Dentro de una vida cada punto
# cuesta más que el anterior (REBIRTH_BASE * REBIRTH_GROWTH^k, k = puntos de esta
# vida). Además cada nivel comprado del árbol los encarece x REBIRTH_PER_LEVEL (todos menos
# Renacer fértil, que los abarata) y cada renacer hecho x REBIRTH_PER_REBIRTH.
# Una vida de menos de REBIRTH_FULL_SECONDS cobra solo (tiempo / total)^2 de sus puntos: los
# precios solos no frenan renacer a cada rato, porque los primeros puntos siempre son baratos.
#
# El árbol: cada nodo tiene niveles. Nivel n+1 cuesta cost * growth^n.
#   max = nivel máximo; req = aparece y se puede comprar con AL MENOS UNO de estos en nivel 1+
#   El ícono es assets/perks/<id>.png (los arma art-src/perks/make.py con los sprites del juego).
#   El efecto por nivel se aplica en game.gd (busca perk_level).
#   pos = px desde el centro del árbol. max 0 = niveles infinitos.
#   star = estrella misteriosa: pide al máximo toda su rama (los nodos que cuelgan del mismo hijo de Renacido).
# ---------------------------------------------------------------------------
const REBIRTH_ICON := "res://assets/rebirth-point.png"
const REBIRTH_BASE := 100000.0
const REBIRTH_GROWTH := 1.25
const REBIRTH_PER_LEVEL := 1.2
const REBIRTH_PER_REBIRTH := 1.1
const REBIRTH_FULL_SECONDS := 1200.0
## Cuánto multiplica el click cada nivel de la calavera (nodos calavera1 a calavera5).
const SKULL_MULT := [2.0, 2.0, 3.0, 3.0, 5.0]
const TREE := [
	{"id": "renacido",  "name": "Renacido",          "desc": "+20% a toda la producción",                         "cost": 2,  "growth": 2.5, "max": 5, "req": [],                       "pos": Vector2(0, 0)},
	# Producción y sinergias entre productores
	{"id": "medula",    "name": "Médula",            "desc": "+50% a toda la producción",                         "cost": 3,  "growth": 2.8, "max": 5, "req": ["renacido"],             "pos": Vector2(-210, 0)},
	{"id": "taco_pez",  "name": "Taco de pescado",   "desc": "Los Tacos producen +2% por cada Pez ballena",       "cost": 6,  "growth": 2.6, "max": 3,  "req": ["medula"],                 "pos": Vector2(-365, -150)},
	{"id": "legado",    "name": "Legado",            "desc": "x2 toda la producción",                             "cost": 20, "growth": 3.0, "max": 3,  "req": ["medula"],               "pos": Vector2(-400, 10)},
	{"id": "geko_ajolote", "name": "Primos lejanos", "desc": "Los Gekos producen +2 por segundo por cada Ajolote", "cost": 8, "growth": 2.6, "max": 3,  "req": ["medula"],            "pos": Vector2(-360, 165)},
	{"id": "mariachi_cal", "name": "Serenata felina", "desc": "Los Mariachis producen +10% por cada Catboy", "cost": 15, "growth": 2.8, "max": 3, "req": ["legado", "geko_ajolote", "taco_pez"], "pos": Vector2(-590, 0)},
	{"id": "halcon_geko",   "name": "Ojo de halcón",     "desc": "Los Halcones producen +4% por cada Geko",   "cost": 18, "growth": 2.7, "max": 3, "req": ["mariachi_cal"], "pos": Vector2(-740, -140)},
	{"id": "juan_ruido",    "name": "Ruido infernal",    "desc": "Juan produce +10% por cada Mariachi (el ruido lo enfurece)", "cost": 20, "growth": 2.7, "max": 3, "req": ["mariachi_cal"], "pos": Vector2(-775, 15)},
	{"id": "cerdo_taco",    "name": "Chicharrón",        "desc": "Los Cerdos producen +4% por cada Taco",     "cost": 20, "growth": 2.7, "max": 3, "req": ["mariachi_cal"], "pos": Vector2(-730, 165)},
	{"id": "dragon_halcon", "name": "Tesoro del dragón", "desc": "Los Dragones producen +6% por cada Halcón", "cost": 26, "growth": 2.8, "max": 3, "req": ["halcon_geko"], "pos": Vector2(-900, -205)},
	{"id": "ovni_cerdo",    "name": "Abducción",         "desc": "Los Ovnis producen +4% por cada Cerdo",     "cost": 26, "growth": 2.8, "max": 3, "req": ["cerdo_taco"], "pos": Vector2(-895, 215)},
	{"id": "papu_awards",   "name": "Sabinga Awards",    "desc": "Cada El Papu da +1% a toda la producción",  "cost": 40, "growth": 2.5, "max": 3, "req": ["juan_ruido", "dragon_halcon", "ovni_cerdo"], "pos": Vector2(-950, 0)},
	{"id": "ofrenda_catboy", "name": "Pacto felino", "desc": "Los Catboys producen +4% por cada Ofrenda",  "cost": 12, "growth": 2.6, "max": 3, "req": ["taco_pez"], "pos": Vector2(-530, -265)},
	{"id": "ofrenda_suerte", "name": "Pata de cabra", "desc": "Las Ofrendas producen +5% por cada punto de Suerte", "cost": 12, "growth": 2.6, "max": 3, "req": ["geko_ajolote"], "pos": Vector2(-520, 290)},
	# Materiales de los productores: cada nodo suma el suyo al sorteo de cada compra (METALS)
	{"id": "metal1", "name": "Productores de bronce", "desc": "Cada productor que comprás tiene 25% de chance de salir de bronce: x3 su producción", "cost": 25, "growth": 1.0, "max": 1, "req": ["ofrenda_catboy"], "pos": Vector2(-680, -345)},
	{"id": "metal2", "name": "Productores de plata", "desc": "Cada productor que comprás tiene 15% de chance de salir de plata: x6 su producción", "cost": 70, "growth": 1.0, "max": 1, "req": ["metal1"], "pos": Vector2(-830, -400)},
	{"id": "metal3", "name": "Productores de oro", "desc": "Cada productor que comprás tiene 8% de chance de salir de oro: x12 su producción", "cost": 180, "growth": 1.0, "max": 1, "req": ["metal2"], "pos": Vector2(-990, -375)},
	{"id": "metal4", "name": "Productores de diamante", "desc": "Cada productor que comprás tiene 4% de chance de salir de diamante: x25 su producción", "cost": 400, "growth": 1.0, "max": 1, "req": ["metal3"], "pos": Vector2(-1110, -275)},
	{"id": "metal5", "name": "Productores cósmicos", "desc": "Cada productor que comprás tiene 1.5% de chance de salir de material cósmico: x75 su producción", "cost": 900, "growth": 1.0, "max": 1, "req": ["metal4"], "pos": Vector2(-1090, -145)},
	# Click: los golpes a la calavera y sus niveles (cada "Calavera de" le cambia el aspecto: skull.gdshader)
	{"id": "puno",      "name": "Puño de hueso",     "desc": "x2 Sabinga por click",                              "cost": 4,  "growth": 2.0, "max": 5,  "req": ["renacido"],               "pos": Vector2(0, -160)},
	{"id": "dedo_geko", "name": "Dedos pegajosos",   "desc": "Cada Dedo da +0.2 por click por cada Geko",         "cost": 5,  "growth": 2.6, "max": 3,  "req": ["puno"],               "pos": Vector2(-170, -245)},
	{"id": "critico",   "name": "Golpe letal",       "desc": "+100% al máximo de crítico. Pasando el 100% los críticos se acumulan: x20, x30, x40...", "cost": 10, "growth": 2.0, "max": 5, "req": ["puno"], "pos": Vector2(170, -245)},
	{"id": "impulso",   "name": "Envión",             "desc": "Cada click suma 1% de tu producción por segundo", "cost": 12, "growth": 2.4, "max": 5, "req": ["dedo_geko"], "pos": Vector2(-190, -380)},
	{"id": "calavera1", "name": "Calavera de bronce", "desc": "La calavera sube de nivel: x2 Sabinga por click", "cost": 10, "growth": 1.0, "max": 1, "req": ["puno"], "pos": Vector2(0, -305)},
	{"id": "calavera2", "name": "Calavera de plata", "desc": "La calavera sube de nivel: x2 Sabinga por click", "cost": 30, "growth": 1.0, "max": 1, "req": ["calavera1"], "pos": Vector2(185, -385)},
	{"id": "calavera3", "name": "Calavera de oro", "desc": "La calavera sube de nivel: x3 Sabinga por click", "cost": 80, "growth": 1.0, "max": 1, "req": ["calavera2"], "pos": Vector2(35, -450)},
	{"id": "calavera4", "name": "Calavera de diamante", "desc": "La calavera sube de nivel: x3 Sabinga por click", "cost": 200, "growth": 1.0, "max": 1, "req": ["calavera3"], "pos": Vector2(-125, -510)},
	{"id": "calavera5", "name": "Calavera cósmica", "desc": "La calavera sube de nivel: x5 Sabinga por click", "cost": 450, "growth": 1.0, "max": 1, "req": ["calavera4"], "pos": Vector2(55, -580)},
	# Modificadores
	{"id": "ojo",       "name": "Ojo de Sabinga",    "desc": "+2 Suerte",                                         "cost": 3,  "growth": 2.2, "max": 5, "req": ["renacido"],             "pos": Vector2(0, 165)},
	{"id": "estrella",  "name": "Buena estrella",    "desc": "+6% de probabilidad de modificador",                "cost": 4,  "growth": 2.4, "max": 3,  "req": ["ojo"],                  "pos": Vector2(-150, 242)},
	{"id": "exorcismo", "name": "Exorcismo",         "desc": "El modificador Maldito ya no sale (se apaga y se prende en Opciones)",                 "cost": 6,  "growth": 1.0, "max": 1,  "req": ["ojo"],                  "pos": Vector2(150, 242)},
	{"id": "espectral", "name": "Velo espectral",    "desc": "Desbloquea el modificador Espectral",               "cost": 8,  "growth": 1.0, "max": 1,  "req": ["estrella"],             "pos": Vector2(-190, 378)},
	{"id": "cosmico",   "name": "Polvo cósmico",     "desc": "Desbloquea el modificador Cósmico",                 "cost": 10, "growth": 1.0, "max": 1,  "req": ["exorcismo"],            "pos": Vector2(185, 373)},
	{"id": "fortuna",   "name": "Fortuna",           "desc": "+100% de peso a los modificadores raros y legendarios", "cost": 8, "growth": 2.6, "max": 3, "req": ["espectral", "cosmico"],  "pos": Vector2(0, 345)},
	{"id": "ancestral", "name": "Sangre ancestral",  "desc": "Desbloquea el modificador Ancestral",               "cost": 30, "growth": 1.0, "max": 1,  "req": ["fortuna"],              "pos": Vector2(-5, 485)},
	# Utilidad
	{"id": "bolsillo",  "name": "Bolsillo de hueso", "desc": "Empezás cada vida con más Sabinga (1K, 10K, 100K...)", "cost": 2, "growth": 2.0, "max": 4,  "req": ["renacido"],             "pos": Vector2(210, 0)},
	{"id": "regateo",   "name": "Regateo",           "desc": "Las mejoras de producción cuestan 10% menos",        "cost": 4,  "growth": 2.6, "max": 3,  "req": ["bolsillo"],             "pos": Vector2(345, -130)},
	{"id": "fertil",    "name": "Renacer fértil",    "desc": "+50% Puntos de Renacer",                            "cost": 6,  "growth": 3.0, "max": 5, "req": ["regateo"],              "pos": Vector2(490, -215)},
	{"id": "eco",       "name": "Eco del más allá",  "desc": "Las mejoras globales cuestan 20% menos",             "cost": 8,  "growth": 2.6, "max": 3,  "req": ["fertil"],               "pos": Vector2(650, -165)},
	{"id": "tier2",     "name": "Globales tier 2",   "desc": "Desbloquea las mejoras globales tier 2 en la tienda", "cost": 15,  "growth": 1.0, "max": 1, "req": ["eco"],   "pos": Vector2(770, -275)},
	{"id": "tier3",     "name": "Globales tier 3",   "desc": "Desbloquea las mejoras globales tier 3 en la tienda", "cost": 38,  "growth": 1.0, "max": 1, "req": ["tier2"], "pos": Vector2(930, -305)},
	{"id": "tier4",     "name": "Globales tier 4",   "desc": "Desbloquea las mejoras globales tier 4 en la tienda", "cost": 94,  "growth": 1.0, "max": 1, "req": ["tier3"], "pos": Vector2(1060, -205)},
	{"id": "tier5",     "name": "Globales tier 5",   "desc": "Desbloquea las mejoras globales tier 5 en la tienda", "cost": 234, "growth": 1.0, "max": 1, "req": ["tier4"], "pos": Vector2(930, -125)},
	# Taco dorado
	{"id": "antojo",    "name": "Antojo",            "desc": "El taco dorado aparece 30% más seguido",            "cost": 4,  "growth": 2.4, "max": 3,  "req": ["bolsillo"],             "pos": Vector2(350, 125)},
	{"id": "festin",    "name": "Festín",            "desc": "El bono del taco dorado dura +35 s",                "cost": 6,  "growth": 2.6, "max": 3,  "req": ["antojo"],               "pos": Vector2(465, 255)},
	{"id": "memoria",   "name": "Memoria",           "desc": "+50% de producción mientras no jugás",              "cost": 6,  "growth": 2.8, "max": 2,  "req": ["festin"],               "pos": Vector2(640, 330)},
	{"id": "taquero",   "name": "Taquero",           "desc": "Desbloquea un botón en la franja de los Tacos para pagar y que aparezca un taco dorado", "cost": 10, "growth": 1.0, "max": 1, "req": ["antojo"], "pos": Vector2(510, 45)},
	{"id": "delivery",  "name": "Delivery",          "desc": "El Taquero tarda 25% menos en traer otro taco dorado", "cost": 20, "growth": 2.0, "max": 2, "req": ["taquero"], "pos": Vector2(680, -15)},
	{"id": "mil_manos", "name": "Mil manos",         "desc": "Nuevo bono del taco dorado: la calavera se clickea sola", "cost": 12, "growth": 1.0, "max": 1, "req": ["taquero", "festin"],  "pos": Vector2(720, 135)},
	{"id": "taco_suerte", "name": "Taco de la suerte", "desc": "Nuevo bono del taco dorado: todo sale con modificador", "cost": 15, "growth": 1.0, "max": 1, "req": ["mil_manos", "memoria"], "pos": Vector2(880, 235)},
	# Estrellas misteriosas: una al final de cada rama. Se abren con toda la rama al máximo y no tienen tope.
	{"id": "hermandad",   "name": "Hermandad Sabinga", "desc": "Cada productor distinto que tenés da +10% a toda la producción", "cost": 50, "growth": 1.5, "max": 0, "star": true, "req": ["papu_awards", "ofrenda_catboy", "ofrenda_suerte", "metal5"], "pos": Vector2(-1140, -5)},
	{"id": "dedo_eterno", "name": "Dedo eterno",      "desc": "Mantené presionada la calavera (o espacio) y se clickea sola: 10 clicks por segundo, +5 por cada nivel extra", "cost": 50, "growth": 1.5, "max": 0, "star": true, "req": ["calavera5"], "pos": Vector2(0, -715)},
	{"id": "coleccion",   "name": "Colección cósmica", "desc": "Cada calidad que descubriste da +1% a toda la producción", "cost": 50, "growth": 1.5, "max": 0, "star": true, "req": ["ancestral"], "pos": Vector2(0, 640)},
	{"id": "herencia",    "name": "Herencia eterna",  "desc": "Cada vez que renaciste da +5% a toda la producción", "cost": 50, "growth": 1.5, "max": 0, "star": true, "req": ["tier5", "taco_suerte", "delivery"], "pos": Vector2(1140, 5)},
]

# ---------------------------------------------------------------------------
# Taco dorado: cada tanto aparece en la pantalla; al clickearlo da un bono.
# ---------------------------------------------------------------------------
# Cada taco dorado da UNO de estos bonos al azar. Los que tienen "unlock" salen
# solo después de comprar ese nodo del árbol; los de "minigame" no los da el taco sino
# ese minijuego. seconds = duración (+35 s por nivel
# de Festín); 0 = instantáneo. Si agarrás dos tacos, los bonos corren a la vez
# (y si se repite el mismo, se suma el tiempo). El efecto se aplica en game.gd.
const POWERUPS := {
	"frenesi": {"name": "Frenesí",         "desc": "x20 Sabinga por click",                         "seconds": 60.0, "color": Color("ffd34d")},
	"lluvia":  {"name": "Lluvia de salsa", "desc": "x7 a toda la producción",                       "seconds": 45.0, "color": Color("ff8a3d")},
	"botin":   {"name": "Botín de taco",   "desc": "Ganás al instante 15 minutos de producción",    "seconds": 0.0,  "color": Color("7ee081")},
	"manos":   {"name": "Mil manos",       "desc": "La calavera se clickea sola 10 veces por segundo", "seconds": 30.0, "color": Color("5ad1ff"), "unlock": "mil_manos"},
	"suerte":  {"name": "Taco de la suerte", "desc": "Todas las compras salen con modificador y los raros x3", "seconds": 60.0, "color": Color("ff6ad5"), "unlock": "taco_suerte"},
	"serenata": {"name": "Serenata",       "desc": "x%d a la producción y los clicks",              "seconds": 60.0, "color": Color("ffa94d"), "minigame": true},
	"sacrificio": {"name": "Sacrificio",   "desc": "x%s a la producción y los clicks",              "seconds": 60.0, "color": Color("ff5a5a"), "minigame": true},
	"torre":   {"name": "Torre de panqueques", "desc": "x%s a la producción y los clicks",          "seconds": 60.0, "color": Color("f2b25c"), "minigame": true},
	"premio":  {"name": "Sabinga Award",   "desc": "%s produce x3",                                 "seconds": 90.0, "color": Color("ffe9a0"), "minigame": true},
}
const FRENZY_MULT := 20.0
const RAIN_MULT := 7.0
const LOOT_SECONDS := 900.0        # Botín: 15 min de producción (mínimo 100 clicks)
const AUTO_CLICKS := 10.0          # Mil manos: clicks por segundo
const SUMMON_COOLDOWN := 300.0     # Taquero: segundos entre invocaciones (-25 % por nivel de Delivery)
const SUMMON_SECONDS := 300.0      # Taquero: cuesta 5 minutos de producción (mínimo 1.000)
const TACO_EVERY := Vector2(60.0, 150.0)   # segundos entre apariciones (al azar); Antojo lo acorta
const TACO_LIFE := 12.0            # segundos que se queda si no lo clickeás

# ---------------------------------------------------------------------------
# Minijuegos: cada uno es de un productor y aparece cuando tenés al menos uno.
#   Ovni: cada tanto se lleva una unidad; si lo clickeás, la devuelve con mejor calidad.
#   Los otros se abren con el botón de su franja; después hay que esperar cooldown segundos.
# ---------------------------------------------------------------------------
const UFO_EVERY := Vector2(90.0, 180.0)
const UFO_LIFE := 9.0
const MINIGAMES := {
	"ofrenda":  {"button": "Sacrificar",     "cooldown": 300.0},   # sin pantalla: es solo el botón
	"pancakes": {"button": "Atrapar panqueques", "cooldown": 300.0},
	"mariachi": {"button": "Tocar serenata", "cooldown": 180.0},
	"hacker":   {"button": "Hackear",        "cooldown": 300.0},
	"papu":     {"button": "Sabinga Awards", "cooldown": 300.0},
}
## Serenata: [aciertos mínimos, multiplicador], del mejor al peor. Menos que el último: nada.
const SERENATA_PRIZES := [[0.95, 5], [0.75, 3], [0.5, 2]]
## Hackeos: apostás minutos de producción; si tipeás el código a tiempo los recuperás x2.
const HACKS := [
	{"name": "Cuenta de Discord",   "minutes": 1.0,  "length": 6,  "seconds": 7.0},
	{"name": "Servidor del Papu",   "minutes": 5.0,  "length": 10, "seconds": 9.0},
	{"name": "Banco de la deepweb", "minutes": 15.0, "length": 16, "seconds": 12.0},
]
const AWARD_MULT := 3.0
const SACRIFICE_BONUS := 0.1        # lo que suma cada Ofrenda sacrificada
const PANCAKE_BONUS := 0.1          # lo que suma cada panqueque de la torre


static func gen(id: String) -> Dictionary:
	for g in GENERATORS:
		if g.id == id:
			return g
	return {}


## "Geko", o "Geko de bronce" si la unidad es de un material.
static func unit_name(unit: Dictionary) -> String:
	var metal: int = unit.get("metal", 0)
	return gen(unit.gen).name + (" de " + METALS[metal].name.to_lower() if metal > 0 else "")


static func perk(id: String) -> Dictionary:
	for p in TREE:
		if p.id == id:
			return p
	return {}


## Rama de un nodo: el hijo de Renacido del que cuelga ("" para Renacido).
static func branch(id: String) -> String:
	var p := perk(id)
	if p.req.is_empty():
		return ""
	return id if p.req[0] == "renacido" else branch(p.req[0])


static func global(id: String) -> Dictionary:
	for g in ALL_GLOBALS:
		if g.id == id:
			return g
	return {}


static func tier_id(base_id: String, tier: int) -> String:
	return base_id if tier == 1 else "%s:%d" % [base_id, tier]


static func _build_globals() -> Array:
	var all := []
	for tier in range(1, TIERS + 1):
		for g in GLOBALS:
			var t: Dictionary = g.duplicate()
			t.id = tier_id(g.id, tier)
			t.tier = tier
			t.desc = g.desc % g.values[tier - 1]
			t.cost = g.cost * pow(TIER_COST, tier - 1)
			if tier > 1:
				t.name = "%s tier %d" % [g.name, tier]
				t["max"] = g.get("tier_max", g["max"])
			all.append(t)
	return all


## 1234567 -> "1.23M". Después de Dc (10^33) siguen AA, AB... AZ, BA...
static func fmt(n: float) -> String:
	if n < 100.0:
		return ("%.1f" % n).trim_suffix(".0")
	if n < 1000.0:
		return "%d" % int(n)
	var suffixes := ["", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc"]
	var i := 0
	while n >= 1000.0:
		n /= 1000.0
		i += 1
	var k := i - suffixes.size()
	return "%.2f%s" % [n, suffixes[i] if k < 0 else char(65 + k / 26) + char(65 + k % 26)]
