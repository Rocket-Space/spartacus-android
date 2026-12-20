# FASE 1 — Investigación de sistemas a partir de fuentes históricas

Fecha: 2026-12-20  
Juego: *Spartacus: Gods of the Arena* (Facebook, 2011)

## Alcance y criterio

Esta documentación resume fuentes contemporáneas al lanzamiento. Son fuentes históricas secundarias y no sustituyen una captura ejecutable ni el análisis del cliente original. Se asigna confianza por corroboración, no por precisión de implementación.

## Hechos con respaldo documental

| Sistema | Hallazgo | Confianza | Fuente |
|---|---|---:|---|
| Fantasía principal | El jugador administra un Ludus/casa de gladiadores y desarrolla una plantilla para competir en arenas | Alta | Starz/PR Newswire; Multichannel News |
| Plantilla | Se anunció una escuela con hasta nueve gladiadores | Alta | Multichannel News, 04-01-2011 |
| Reclutamiento | Se adquieren luchadores/esclavos y se elige cuál entra en cada combate | Alta | Gamezebo; TuexpertoJuegos |
| Entrenamiento | Speed, Brawn y Vitality son atributos entrenables | Alta | Gamezebo walkthrough; Gameyum |
| Energía | Cada combate consume energía; también limita actividades de entrenamiento/reparación según las guías | Media-alta | Gamezebo walkthrough; Gameyum |
| Combate | La lucha se presenta como secuencia animada mayormente automática; el jugador no controla ataques directamente | Alta | Gamezebo review; TuexpertoJuegos |
| Público | Durante el combate se pulsa Cheer cuando el gladiador ataca/bloquea y Jeer cuando recibe golpes; influye en la recompensa del público | Alta | Gamezebo walkthrough; TuexpertoJuegos |
| Derrota | Un gladiador puede morir tras perder; existe opción de salvarlo usando Influence | Alta | TuexpertoJuegos; Gameyum |
| Economía | Las victorias otorgan Denarii y/o Influence; Influence se usa para intervenciones y otros beneficios | Alta | Gamezebo walkthrough; TuexpertoJuegos |
| Equipo | Armas, armaduras y escudos modifican estadísticas; el equipo tiene usos/desgaste y puede repararse | Media-alta | Gamezebo walkthrough; Gameyum |
| Intervenciones | Guía Gamezebo menciona curar al propio gladiador, sabotear/embotar el arma rival y envenenar al oponente a cambio de Influence | Media | Gamezebo walkthrough |
| Progresión | Las arenas contienen divisiones; ganar una cantidad requerida de combates permite avanzar y desbloquear premios/arenas | Media-alta | Gamezebo walkthrough; Gameyum |
| Social | Aliados pueden ayudar a curar gladiadores y enviar regalos; existen operaciones de compra/venta entre amigos | Media-alta | TuexpertoJuegos; Gamezebo review; guía de jugadores |
| Monetización | Créditos de Facebook permitían comprar recursos/puntuaciones | Media | TuexpertoJuegos |

## Flujo de juego reconstruible con evidencia

1. Gestionar el Ludus y adquirir gladiadores.
2. Entrenar atributos y preparar equipo.
3. Elegir arena/división y seleccionar un gladiador apto.
4. Pagar energía para entrar en combate.
5. Observar la secuencia automática y reaccionar con Cheer/Jeer para influir en el favor del público.
6. Obtener recompensas de combate y progreso.
7. Gestionar desgaste del equipo, heridas, muerte/salvación y entrenamiento.
8. Avanzar por divisiones y arenas de mayor dificultad.

Este flujo es una síntesis de documentación de época, no una afirmación de que se hayan recuperado las escenas o reglas internas originales.

## Incógnitas que no deben inventarse

- Fórmulas de ataque, defensa, daño, probabilidad y matchmaking.
- Valores iniciales, límites, curvas de experiencia y costes exactos.
- Catálogo íntegro de armas, armaduras, escudos y sus estadísticas.
- Animaciones, sprites, fondos, audio y orden exacto de eventos.
- Secuencia completa de pantallas, diálogos y transiciones.
- Reglas de las funciones sociales después del cierre de Facebook.
- Reglas exactas de cada arena y divisiones.
- Comportamiento de la versión final respecto de cambios introducidos después de las guías.

## Implicaciones para la reconstrucción

La prioridad de fidelidad no es implementar un combate de acción controlado directamente. La evidencia indica un combate automático/animado con interacción temporal de público. La arquitectura debe separar:

- Simulación determinista de combate.
- Reproducción/representación de eventos de combate.
- Ventana temporal de Cheer/Jeer y cálculo de favor/recompensa.
- Estado de salud, heridas y muerte/salvación.
- Equipamiento con estadísticas, durabilidad y reparación.
- Progresión por arenas/divisiones.

Mientras no existan valores originales, los parámetros numéricos deberán marcarse como reconstruidos y mantenerse en datos configurables, no codificados como hechos históricos.

## Fuentes consultadas

1. Starz / PR Newswire, 4 enero 2011 — anuncio oficial del juego social: https://www.prnewswire.com/news-releases/starz-digital-media-preps-for-return-of-spartacus-with-new-facebook-social-game-multimedia-ipad-script-app-112843584.html
2. Multichannel News, 4 enero 2011 — anuncio de la plantilla de hasta nueve gladiadores: https://www.nexttv.com/news/starz-throws-spartacus-game-facebook-arena-362537
3. Gamezebo, 23 febrero 2011 — walkthrough con entrenamiento, arenas, energía, público, intervenciones y equipo: https://www.gamezebo.com/walkthroughs/spartacus-gods-of-the-arena-walkthrough/
4. Gamezebo — review con combate automático, animación y aspectos sociales: https://www.gamezebo.com/reviews/spartacus-gods-of-the-arena-review/
5. TuexpertoJuegos, 14 marzo 2011 — descripción contemporánea en español del Ludus, combate, Cheer/Jeer, muerte, equipo y funciones sociales: https://www.tuexpertojuegos.com/2011/03/14/spartacus-gods-of-the-arena-juega-gratis-al-juego-de-spartacus-en-facebook/
6. Gameyum — reseña con atributos, desgaste, divisiones y economía: https://www.gameyum.com/facebook-games/106888-clash-with-other-gladiators-spartacus-on-facebook/
7. Guía comunitaria de 2011: https://spartacusthegamestrategy.blogspot.com/

## Estado

Investigación documental inicial completada. La fidelidad de implementación sigue limitada por la ausencia de cliente original, capturas directas completas y datos extraídos.
