# Sabinga Clicker

Incremental tipo Cookie Clicker hecho en Godot 4.5 (GDScript). Le pegás a la calavera (click izquierdo, derecho o espacio), juntás Sabinga Points y comprás mejoras. Cada mejora que comprás puede salir con un **modificador** aleatorio.

## Cómo abrirlo
1. Abrí Godot 4.5 o más nuevo → **Import** → elegí `project.godot`.
2. Dale F5.

La partida se guarda sola cada 30 s y al cerrar (`user://sabinga_save.json`). Si no jugás un rato, seguís produciendo al 50% (con un tope de 8 h).

## Estructura
| Archivo | Qué hace |
|---|---|
| `scripts/data.gd` | **Balance**: generadores, modificadores, pesos y precios. Para cambiar números, tocá solo este archivo. |
| `scripts/game.gd` | Autoload `Game`: puntos, unidades, sorteo de modificadores, cálculo de producción y guardado. |
| `scripts/main.gd` | La UI (la arma por código). |
| `scripts/skull.gd` | La calavera, dibujada con `_draw()`. Si querés usar un sprite, cambiala por un `TextureRect`/`TextureButton`. |
| `scripts/skull_bg.gd` | El fondo oscuro de cripta detrás de la calavera. |
| `scripts/reveal.gd` | La revelación en el centro de la pantalla cuando sale una calidad por primera vez. |
| `scripts/outline.gdshader`, `scripts/fx.gd` | El contorno brillante del color de la calidad de cada unidad, y el oro del taco dorado. |
| `scripts/finger_ring.gd` | El anillo de dedos esqueleto que clickean la calavera (solo visual). |
| `scripts/rebirth_tree.gd` | La pantalla del árbol de renacer: comprar nodos y renacer. |
| `scripts/star_node.gd` | Una estrella (nodo) del árbol: flota, titila y crece con el cursor. |
| `scripts/minigame.gd` | Base de los minijuegos: `serenata.gd` (Mariachi), `hackeo.gd` (sABINGA) y `awards.gd` (El Papu). |
| `scripts/ufo.gd` | El Ovni que se lleva una unidad. |
| `scripts/space_bg.gd` | El fondo de espacio del árbol de renacer. |
| `scripts/sfx.gd` | Sonidos y música (autoload `Sfx`); todos los botones suenan solos. Volumen en buses "Music" y "SFX", guardado en `user://settings.cfg`. |
| `scripts/options.gd` | Panel de Opciones: volumen y el botón Trucos (apretalo y escribí `admin`: plata x10.000.000). |
| `assets/scenes/*.png` | Fondos de las franjas del centro (260×72, se ven a 2×). Hechos con pixelcore desde `art-src/<escena>/brief.json`. Para regenerarlos, copiá `assets/engine` del skill (`skills-lock.json`) a `art-src/<escena>/engine`. |
| `assets/theme.tres` | Estilo de las letras de todo el juego (borde oscuro y colores de los botones). |
| `assets/perks/*.png` | Íconos del árbol, uno por nodo (`<id>.png`). Los arma `python art-src/perks/make.py` combinando los sprites del juego. |
| `tests/smoke.gd` | Prueba sin ventana: `godot --headless --path . -s res://tests/smoke.gd` |

## La mecánica de modificadores
Cada unidad comprada se guarda por separado como `{"gen": "cripta", "mod": "dorado"}`. No hay un simple contador de criptas: cada una tiene su propio modificador.

Cuando comprás algo, el sorteo tiene dos pasos:
1. **¿Sale con modificador?** Probabilidad base del 25 %, +4 % por cada punto de Suerte (tope 85 %).
2. **¿Cuál?** Sorteo ponderado por `weight`. Cada punto de Suerte sube un 15 % el peso de los modificadores raros (rareza ≥ 2).

Las **mejoras globales** (`GLOBALS` en `data.gd`) se compran por niveles y afectan a todo; su efecto va en `Game._recalc()`. Los nodos "Globales tier 2" a "tier 5" abren cada uno su tier: las mismas mejoras con números más altos (`values`), con ids como `vela:2`.

**Críticos acumulados:** el máximo es 50 % y lo sube el nodo "Golpe letal". Pasando el 100 % hay un crítico seguro y el resto es la chance del siguiente; cada uno suma otro x10 (x20, x30...).

**Renacer:** cambia todo lo de esta vida (puntos, unidades y mejoras globales) por Puntos de Renacer, pagados con lo ganado en esta vida. Dentro de una vida cada punto cuesta más que el anterior (`REBIRTH_BASE * REBIRTH_GROWTH^k`, desde 100K), así que conviene renacer seguido; cada renacer hecho los abarata un 10 %. Los nodos del árbol tienen niveles (nivel n+1 cuesta `cost * growth^n`) y aparecen recién cuando comprás uno que los desbloquea. El árbol arranca en el centro y abre cuatro ramas (`pos` en px desde Renacido): sinergias, click (con los niveles de la calavera, que le cambian el aspecto con `scripts/skull.gdshader`), utilidad y modificadores. Al final de cada una hay una estrella misteriosa (`star`) que se abre con toda su rama al máximo y no tiene tope de nivel (`max` 0): **Dedo eterno** (mantener presionada la calavera o espacio la clickea sola), **Colección cósmica** (+1 % por calidad descubierta), **Hermandad Sabinga** (+10 % por productor distinto) y **Herencia eterna** (+5 % por renacer hecho).

**Taco dorado** (`scripts/golden_taco.gd`): cada 1 a 2,5 minutos aparece en la pantalla; si lo clickeás, da un bono al azar de `POWERUPS` en `data.gd` (dos se desbloquean en el árbol). Varios bonos corren a la vez; el mismo repetido suma tiempo. El nodo Taquero agrega en la franja de los Tacos un botón para pagar y que aparezca uno, con espera. En Opciones → Trucos: `admin` (plata x10.000.000), `taco` (aparece un taco dorado), `ovni` (viene el Ovni), `pondis` (todo el árbol al máximo). Se gastan en el árbol (`TREE` en `data.gd`; cada nodo pide alguno de sus `req`). Los modificadores con `unlock` solo salen después de comprar ese nodo. El árbol y las calidades descubiertas se conservan. La Suerte sale de las **Velas negras** (se compran en la tienda) y de las unidades **Malditas**. Las Malditas producen menos, pero mejoran las compras que vienen.

**Minijuegos** (números en `MINIGAMES`, `HACKS`, `SERENATA_PRIZES` y `UFO_*` de `data.gd`; la lógica en `game.gd`):
- **Ovni:** cada 1,5 a 3 minutos se lleva una unidad; si lo clickeás, la devuelve con una calidad de más rareza. Si se escapa no perdés nada.
- **Serenata** (Mariachi): ritmo con flechas, D F J K o click. 50 % de aciertos da x2 a todo por 60 s, 75 % x3 y 95 % x5.
- **Hackeo** (sABINGA): apostás 1, 5 o 15 minutos de producción y tipeás un código a tiempo para ganar otro tanto.
- **Sabinga Awards** (El Papu): elegís entre tres nominados quién produce x3 por 90 s.

Para agregar un modificador nuevo, sumalo a `MODIFIERS` en `data.gd`. Si solo multiplica la producción, alcanza con eso. Si tiene un efecto especial, agregá un caso en el `match` de `Game._recalc()`.
