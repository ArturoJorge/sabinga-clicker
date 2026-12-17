# Sabinga Clicker

Incremental tipo Cookie Clicker hecho en Godot 4.8 (GDScript). Le pegás a la calavera, juntás Sabinga Points y comprás mejoras. Cada unidad que comprás puede salir con un **modificador** aleatorio.

## Cómo jugarlo
1. Abrí Godot 4.8 o más nuevo → **Import** → elegí `project.godot`.
2. Dale F5.

- **Pegarle a la calavera:** click izquierdo, click derecho o espacio.
- **Comprar de a varias:** x1, x10, x100 o Máx.
- **Guardado:** solo, cada 30 s y al cerrar (`user://sabinga_save.json`). Mientras no jugás seguís produciendo al 50 % (se puede mejorar), con un tope de 8 h.
- **Opciones:** volumen, Malditos sí o no (con el nodo Exorcismo), trucos y reiniciar la partida.

## Mecánicas

### Modificadores
Cada unidad se guarda por separado, como `{"gen": "taco", "mod": "dorado", "metal": 2}`, con su propio modificador y su material. El sorteo de cada compra tiene dos pasos:
1. **¿Sale con modificador?** 12 % de base, +2,5 % por punto de Suerte, con un tope de 60 %. El nodo Buena estrella suma aparte, por encima del tope.
2. **¿Cuál?** Sorteo ponderado por `weight`. Cada punto de Suerte sube un 15 % el peso de los raros y legendarios (rareza ≥ 2).

La Suerte sale de las **Velas negras** (tienda), del nodo **Ojo de Sabinga** y de las unidades **Malditas**, que producen la mitad pero mejoran las compras que vienen. Los modificadores con `unlock` solo salen después de comprar su nodo del árbol.

### Materiales
Además del modificador, cada unidad comprada sortea de qué material sale. Los abren los nodos "Productores de bronce" a "cósmicos", y multiplican junto con el modificador:

| Material | Chance | Producción |
|---|---|---|
| Bronce | 25 % | x3 |
| Plata | 15 % | x6 |
| Oro | 8 % | x12 |
| Diamante | 4 % | x25 |
| Cósmico | 1,5 % | x75 |

### Mejoras globales
Se compran por niveles y afectan a todo. Los nodos "Globales tier 2" a "tier 5" abren las mismas mejoras con números más altos. Cada tier se ve de un material: bronce, plata, oro, diamante y cósmico.

### Críticos acumulados
Un crítico vale x10. La chance máxima es 50 % y la sube el nodo Golpe letal. Pasando el 100 % hay un crítico seguro y el resto es la chance del siguiente; cada uno suma otro x10 (x20, x30...). Desde el 100 % el número ya no dice "¡CRÍTICO!": cambia de color según cuántos salieron.

### Renacer
Cambia los puntos, las unidades y las mejoras globales de esta vida por Puntos de Renacer. Dentro de una vida cada punto cuesta más que el anterior (desde 100K, x1,25 cada uno). Además:
- Cada nivel comprado del árbol encarece los puntos un 20 % (menos Renacer fértil, que los abarata) y cada renacer hecho, un 10 %.
- Una vida de menos de 20 minutos cobra solo una parte: (minutos / 20)². A los 10 minutos, un cuarto. El tiempo sin jugar también cuenta.

El árbol y las calidades descubiertas se conservan.

Los puntos se gastan en el árbol, que abre cuatro ramas: sinergias, click (con los niveles de la calavera), utilidad y modificadores. Al final de cada una hay una estrella misteriosa, sin tope de nivel, que se abre con toda su rama al máximo:
- **Hermandad Sabinga:** +10 % por cada productor distinto.
- **Dedo eterno:** mantener presionada la calavera o espacio la clickea sola.
- **Herencia eterna:** +5 % por cada renacer hecho.
- **Colección cósmica:** +1 % por cada calidad descubierta.

### Taco dorado
Aparece cada 1 a 2,5 minutos; si lo clickeás, da un bono al azar (dos se desbloquean en el árbol). Varios bonos corren a la vez, y el mismo repetido suma tiempo. Con el nodo Taquero podés pagar para que aparezca uno.

### Minijuegos
Cada uno aparece cuando tenés su productor:
- **Ovni:** cada 1,5 a 3 minutos se lleva una unidad; si lo clickeás, la devuelve con una calidad de más rareza. Si se escapa no perdés nada.
- **Serenata** (Mariachi): ritmo con flechas, D F J K o click. 50 % de aciertos da x2 a todo por 60 s, 75 % x3 y 95 % x5.
- **Hackeo** (sABINGA): apostás 1, 5 o 15 minutos de producción y tipeás un código a tiempo para ganar otro tanto.
- **Lluvia de panqueques** (Panqueques): 30 segundos agarrando panqueques con un plato (mouse, flechas o A D). Cada uno de la torre suma +10 % a todo por 60 s.
- **Sacrificio** (Ofrenda): perdés la mitad de tus Ofrendas, primero las de peor calidad, y cada una suma +10 % a todo por 60 s.
- **Sabinga Awards** (El Papu): elegís entre tres nominados quién produce x3 por 90 s.

### Trucos
En Opciones → Trucos, apretá el botón y escribí: `admin` (plata x10.000.000), `taco` (aparece un taco dorado), `ovni` (viene el Ovni) o `pondis` (todo el árbol al máximo).

## Código

| Archivo | Qué hace |
|---|---|
| `scripts/data.gd` | **Balance**: productores, mejoras globales, modificadores, árbol, bonos y minijuegos. |
| `scripts/game.gd` | Autoload `Game`: puntos, unidades, sorteo, cálculo de producción (`_recalc()`) y guardado. |
| `scripts/main.gd` | La UI (la arma por código). |
| `scripts/skull.gd`, `scripts/skull.gdshader` | La calavera y sus niveles. |
| `scripts/metal.gdshaderinc` | Bronce, plata, oro, diamante y cósmico, para la calavera, los productores y las mejoras globales. |
| `scripts/skull_bg.gd`, `scripts/space_bg.gd` | Los fondos: la cripta de la calavera y el espacio del árbol. |
| `scripts/finger_ring.gd` | El anillo de dedos esqueleto que clickean la calavera (solo visual). |
| `scripts/reveal.gd` | La revelación cuando sale una calidad por primera vez. |
| `scripts/outline.gdshader`, `scripts/fx.gd` | El contorno del color de la calidad y el oro del taco dorado. |
| `scripts/rebirth_tree.gd`, `scripts/star_node.gd` | La pantalla del árbol de renacer y sus nodos. |
| `scripts/golden_taco.gd`, `scripts/ufo.gd` | El taco dorado y el Ovni. |
| `scripts/minigame.gd` | Base de los minijuegos: `serenata.gd`, `hackeo.gd`, `pancakes.gd` y `awards.gd`. |
| `scripts/sfx.gd` | Autoload `Sfx`: sonidos, música y volumen (guardado en `user://settings.cfg`). |
| `scripts/options.gd` | Panel de Opciones. |
| `assets/theme.tres` | Estilo de las letras y los botones de todo el juego. |
| `assets/scenes/*.png` | Fondos de las franjas (260×72, se ven a 2×), hechos con pixelcore. |
| `assets/perks/*.png` | Íconos del árbol, uno por nodo (`<id>.png`). |

### Cambiar cosas
- **Balance:** casi todos los números están en `data.gd`; los de base de modificadores, críticos y producción offline, al principio de `game.gd`.
- **Modificador nuevo:** sumalo a `MODIFIERS` en `data.gd`. Si solo multiplica la producción, alcanza con eso. Si tiene un efecto especial, agregá un caso en el `match` de `Game._recalc()`.
- **Íconos del árbol:** `python art-src/perks/make.py` (necesita Pillow) los arma combinando los sprites del juego.
- **Fondos:** salen de `art-src/<escena>/`. Para regenerarlos, copiá `assets/engine` del skill pixelcore (versión en `skills-lock.json`) a `art-src/<escena>/engine`.

### Probar
```
godot --headless --path . --import
godot --headless --path . -s res://tests/smoke.gd
```
El primer comando hace falta solo la primera vez, después de clonar.

**Ojo:** la prueba borra tu partida guardada. Antes de correrla, hacé una copia de `sabinga_save.json` (en Windows está en `%APPDATA%\Godot\app_userdata\Sabinga Clicker`).
