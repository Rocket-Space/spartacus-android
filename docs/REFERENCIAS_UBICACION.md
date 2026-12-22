# Mapa de ubicación de elementos en las referencias visuales

Referencias descargadas en `recursos/referencias/externas/`. Uso: análisis visual e instrucciones de reconstrucción. No se incorporan al APK.

## Versiones
- 2011: REF-001 (Ludus/roster), REF-002 (Equipamiento), REF-003 (Ludus principal), REF-004 (Combate, oct-2011, español).
- 2012: REF-005 (Reclutamiento), REF-006 (Arena/odds), REF-007 (Entrenamiento). No mezclar valores con las de 2011.

## Cabecera persistente (todas las pantallas)
- Arriba izquierda: logo SPARTACUS con "AN ORIGINAL SERIES BY STARZ".
- Barra superior: tarjeta de casa con avatar cuadrado, nombre de la casa, rating por estrellas, energía (rayo, p. ej. 8:52).
- Centro/derecha: XP y nivel, Denarios (monedas), Influencia (emoji), con botones ADD junto a cada recurso.
- Navegación social superior: SEND GIFTS / PLAY / INVITE FRIENDS (2011), ENVIAR OBSEQUIOS / JUGAR / INVITAR A AMIGOS / INSTRUCCIONES (español, REF-004).

## Lobby / Ludus principal (REF-001, REF-003)
- Fondo: patio ilustrado del Ludus (edificaciones romanas, arena de entrenamiento a la derecha).
- Título "YOUR GLADIATORS" / tarjetas de gladiadores en cuadrícula (retrato, insignia de nivel, nombre, barra de temporizador).
- Tarjeta de gladiador seleccionado (REF-003): retrato grande, SPEED/BRAWN/VITALITY con valores y máximos, botones TRAIN / EQUIP / SELL.
- Ranuras bloqueadas con candado; botón BUY GLADIATOR.
- Botones grandes a la derecha: FIGHT (REF-001), ARENAS - "FIGHT YOUR WAY TO ROME" y LUDUS NEWS (REF-003).
- Barra social inferior: SEND GIFTS, ADD ALLIES ("TO INCREASE YOUR MAX ENERGY"), fila de aliados (Lucretia + INVITE).

## Sección de arena (REF-006; combate REF-004)
- Pantalla de enfrentamiento: gladiador propio a la izquierda (Spartacus, Legends of the Arena) vs. oponente a la derecha (Thracian Slave), cada uno con Attack/Defense, SPEED/BRAWN/VITALITY y barras.
- Centro: "99% OVERALL ODDS OF VICTORY", desglose (Speed +7%, Brawn +9%, Vitality +7%, Attack +13%, Defense +18%, Lighter Gear +3%, Legends Bonus +2%), FIGHT PURSE, botón FIGHT, CHANGE ARENA, IMPROVE ODDS.
- Abajo: acciones de intervención con coste: HEAL YOUR HERO (40), GROIN PUNCH (15), SAND IN THE EYES (15), DUAL WEAPON (30), POISON OPPONENT (60).
- Combate en curso (REF-004): "DRAKE VS JULIAN", barras de vida por luchador, texto narrativo de acción ("JULIAN REALIZA UN ATAQUE") sobre ilustración cinematográfica a sangre.

## Lugar de entrenamiento (REF-007)
- Pestañas: VITALITY / BRAWN / SPEED; botón EQUIP GLADIATOR.
- Categorías temporizadas: BATH (Vitality +2, 00:00:30), REST (Vitality +10, 00:10:00), MEDICAL CARE (Vitality +35, 10:00:00), cada una con coste en energía y START TRAINING.
- Opciones instantáneas: EXTRA PRAISE (+10), NIGHT WITH LOVER (+50), INCREASE MAX (+1), con coste en Denarios o Influencia.
- Panel izquierdo: gladiador seleccionado con flechas para cambiar, Attack/Defense, stats y barras.

## Equipamiento / Arsenal (REF-002)
- Pestañas WEAPON / ARMOR / SHIELD y paginación 1-4.
- Tarjetas de objeto: nombre, imagen, ATTACK, USES, estado (EQUIPPED / NEW / candado), botón BUY.
- Ejemplos: Copper Clad Gladius, Hammer of Venus, Legendary Spatha, Legendary Gladius, Legendary Sica, Wood Gladius.
- Personaje a la izquierda con armadura puesta y stats; botón RETURN TO LUDUS.

## Reclutamiento (REF-005)
- Título "RECRUIT A GLADIATOR", paginación 1-8, tarjetas Gannicus / Varro / Caburus con ATTACK, DEFENSE, SPEED/BRAWN/VITALITY y precio en Denarios (550, 400, 700), botón BUY.

## Video GAME-001 (tutorial oficial del juego real)
Archivo: `recursos/referencias/externas/GAME-001_spartacus_facebook_game_njJ0P4YKD3Y.mp4` (170 s, YouTube `njJ0P4YKD3Y`, seansmachinima1). Fotogramas cada 10 s en `recursos/referencias/externas/frames/`.
- frame_002: Lobby del Ludus. Overlay de Lucretia con instrucciones y flecha a BUY GLADIATOR. Cabecera social, botones ARENAS y LUDUS NEWS a la derecha, fondo del patio, barra de aliados inferior.
- frame_006: Reclutamiento. Título RECRUIT A GLADIATOR, tarjetas "Thracian Slave" con ATTACK/DEFENSE, SPEED/BRAWN/VITALITY, precio y BUY; diálogo de Lucretia; RETURN TO LUDUS.
- frame_010: Entrenamiento. Pestañas VITALITY/BRAWN/SPEED, diálogo del DOCTORE, MEDICAL CARE +35 (08:00:00), BATH +10 instantáneo, NIGHT WITH LOVER +50, INCREASE MAX +1, costes en energía/denarios.
- frame_014: Arena. Ryan vs Shri Sheshtra, probabilidad 22, botón FIGHT, CHANGE ARENA, IMPROVE ODDS y acciones inferiores (HEAL YOUR HERO 40, GROIN PUNCH 15, SAND IN THE EYES 15, DUAL WEAPON 30, POISON OPPONENT 60).

## Iconos y botones clave para reconstruir
- FIGHT (grande, ámbar), ARENAS, LUDUS NEWS, TRAIN, EQUIP, SELL, BUY GLADIATOR, BUY, RETURN TO LUDUS, START TRAINING, ADD (recursos), CHANGE ARENA, IMPROVE ODDS, acciones de intervención.
- Iconos: denario (moneda), influencia (cara), energía (rayo), candado, estrellas de rating, pestañas de equipamiento, pestañas de entrenamiento.
