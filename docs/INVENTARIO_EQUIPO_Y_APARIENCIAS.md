# Inventario histórico del equipo y apariencia de gladiadores

## Estado de evidencia

La guía comunitaria del 6 de febrero de 2011 publica una tabla de equipo con ataque/defensa, peso, coste y usos. La guía la presenta como la lista de objetos del juego tras el cambio a durabilidad limitada. Es una fuente contemporánea de jugador, confianza media, no una extracción del cliente ni garantía de que cubra todas las actualizaciones.

Fuente: https://spartacusthegamestrategy.blogspot.com/2011/02/limited-use-dealing-with-this-major.html

La reseña de septiembre de 2011 confirma que el mercado también ofrecía cascos, pero no enumera modelos ni atributos. No se ha encontrado evidencia equivalente de botas.

## Catálogo transcrito

### Armas (12)

| Objeto | Ataque | Peso | Coste | Usos |
|---|---:|---|---:|---:|
| Wood Gladius | 1 | Light | 2 Denarii | 5 |
| Wood Sica | 3 | Light | 16 Denarii | 4 |
| Wood Spatha | 3 | Light | 35 Denarii | 5 |
| Copper Gladius | 5 | Light | 95 Denarii | 9 |
| Copper Sica | 7 | Light | 120 Denarii | 7 |
| Copper Spatha | 7 | Heavy | 154 Denarii | 9 |
| Iron Gladius | 9 | Heavy | 300 Denarii | 14 |
| Iron Sica | 11 | Heavy | 325 Denarii | 12 |
| Iron Spatha | 11 | Very Heavy | 360 Denarii | 14 |
| Bronze Gladius | 13 | Light | 1120 Denarii | 18 |
| Bronze Sica | 15 | Very Light | 1260 Denarii | 16 |
| Bronze Spatha | 15 | Light | 1340 Denarii | 18 |

### Armaduras (5)

| Objeto | Defensa | Peso | Coste | Usos |
|---|---:|---|---:|---:|
| Linen Armor | 2 | Very Light | 64 Denarii | 8 |
| Leather Armor | 4 | Light | 128 Denarii | 13 |
| Copper Armor | 6 | Heavy | 490 Denarii | 17 |
| Bronze Armor | 8 | Heavy | 1149 Denarii | 21 |
| Bronze Protectorate | 11 | Heavy | 2094 Denarii | 25 |

### Escudos (10)

| Objeto | Ataque/Defensa | Peso | Coste | Usos |
|---|---:|---|---:|---:|
| Wood Parma | 0/1 | Light | 12 Denarii | 10 |
| Wood Scutum | 0/3 | Heavy | 38 Denarii | 10 |
| Copper Parma | 1/2 | Light | 64 Denarii | 14 |
| Copper Scutum | 0/4 | Very Heavy | 160 Denarii | 14 |
| Iron Parma | 1/3 | Heavy | 144 Denarii | 18 |
| Iron Scutum | 0/6 | Very Heavy | 480 Denarii | 18 |
| Spiked Iron Scutum | 2/6 | Very Heavy | 720 Denarii | 20 |
| Bronze Parma | 1/5 | Very Light | 694 Denarii | 27 |
| Bronze Scutum | 0/8 | Heavy | 996 Denarii | 21 |
| Spiked Bronze Scutum | 3/8 | Very Heavy | 150 Influence | 21 |

El coste por uso está guardado en JSON. Los valores de peso se transcriben literalmente. La teoría del jugador de que el peso modifica Speed no está demostrada y no se convierte en regla.

## Cascos y botas

- **Cascos:** existencia confirmada por una reseña de septiembre de 2011. Nombres, imágenes individuales, stats, costes y durabilidad pendientes. No rellenar con cascos romanos genéricos.
- **Botas:** sin evidencia suficiente de que existiera una ranura de botas. No crear esa categoría como contenido original hasta encontrar una captura o fuente primaria.

Reseña: https://zireael07.wordpress.com/2011/09/15/spartacus-the-game-on-facebook-review/

## Apariencias, caras, pelo y procedencia

La misma reseña indica que los gladiadores tenían apariencias diferentes, pero que no había personalización cosmética aparte del equipo. También menciona gladiadores nacidos en Cartago, Tracia y Roma.

Consecuencia para la reconstrucción:
1. Cada gladiador tendrá un perfil visual predefinido y estable.
2. Cara, cabello, vello facial, tono de piel y complexión se asignarán a perfiles concretos sólo cuando existan referencias visuales.
3. El origen geográfico se almacenará como dato histórico descriptivo, no como modificador racial de estadísticas.
4. No se presentará un editor de caras/peinados como función original. Un selector adicional, si se desea en una edición preservativa, deberá etiquetarse como extensión no original y mantenerse desactivable.
5. Las variantes de pelo/cara aún necesitan capturas individuales de la versión elegida. No se inventará un catálogo de peinados "originales" a partir de estereotipos históricos.

Fuente: https://zireael07.wordpress.com/2011/09/15/spartacus-the-game-on-facebook-review/

## Progresión de arenas y combates

Evidencia contemporánea:
- Paestum era la única arena disponible al principio.
- Una división estaba compuesta por cinco combates.
- Completar divisiones aumentaba el máximo de estadísticas.
- Las fuentes de jugadores mencionan Paestum, Pompeii, Neapolis, Capua y Roma como progresión.

No están verificados todos los números de división, el orden exacto de cada rival, los requisitos de desbloqueo ni el arte de un supuesto mapa de caminos. La implementación debe reconstruir el flujo de arena/división/combate, no inventar un mapa de rutas.

Fuentes:
- https://zireael07.wordpress.com/2011/09/15/spartacus-the-game-on-facebook-review/
- https://spartacusthegamestrategy.blogspot.com/2011/02/
- https://www.gameyum.com/facebook-games/106888-clash-with-other-gladiators-spartacus-on-facebook/

## Política de implementación

El catálogo está separado del balance activo. Antes de programar tienda, durabilidad o estadísticas hay que fijar una versión histórica objetivo. Cada objeto conserva su fuente, fecha y nivel de confianza. Los datos ausentes quedan explícitamente pendientes.
