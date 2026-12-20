# Archivo visual de gladiadores

## Objetivo

Reconstruir apariencias del juego de Facebook de 2011 a partir de capturas del propio juego, incluidas las publicadas por jugadores y comunidades. No se usan actores de la serie ni arte romano genérico como sustituto de los modelos originales.

## Implementación

- Catálogo JSON versionado con ocho fuentes visuales y sus URL, cobertura y restricciones de uso.
- Nueve perfiles identificados por fuentes: Gannicus, Varro, Caburus, Oenomaus, Pericles, Mars, Ashur, Scorpion y Champion.
- Procedencias mencionadas por una reseña contemporánea: cartaginesa, tracia y romana.
- Escena Godot `appearance_archive.tscn` con perfiles, estados de evidencia y botones para abrir las fuentes.
- Etiquetado independiente de referencia localizada, inspección pendiente y geometría posterior reconstruida.

## Fuentes principales

- [Donanimhaber — Ludus](https://store.donanimhaber.com/45/21/a2/4521a27ff040dcf4e1305db7736288be.png)
- [Gameyum — captura del Ludus](https://img.bhs4.com/e0/b/e0b007e23b61b196af7ed2bb112c4047c3d0f819_large.jpg)
- [TuExpertoJuegos — capturas de marzo de 2011](https://www.tuexpertojuegos.com/2011/03/14/spartacus-gods-of-the-arena-juega-gratis-al-juego-de-spartacus-en-facebook/)
- [Inside Social Games / Large Animal Games — capturas de mayo de 2011](https://social-networking-games.blogspot.com/2011/05/large-animal-games-6waves-starz-look-to.html)
- [Juego Social — captura de combate](https://3.bp.blogspot.com/-ueqP6YgtUN0/Tqg_LkzlIoI/AAAAAAAABOE/fpnIouLpxqs/s1600/spartacus_juego_social.jpg)
- [Download.com.vn — reclutamiento](https://st.download.com.vn/Data/image/2012/Thang9/01/Spartacus-The-Game-3.jpg)
- [Portfolio del artista colaborador](https://www.deviantart.com/nightmaregk13/art/Spartacus-The-Game---artwork-compilation-331246405)

Las capturas de terceros se usan como referencias enlazadas; no se incorporan al APK ni se redistribuyen.

## Flujo de reconstrucción

1. Abrir y conservar las capturas originales con URL, fecha y atribución.
2. Recortar retratos para análisis y agruparlos por identidad/versión.
3. Comparar frontal, laterales, sienes, patillas, coronilla y nuca.
4. Construir geometría de cabello usando contornos visibles.
5. Completar la parte trasera sólo cuando no exista una vista posterior; etiquetarla como `RECONSTRUIDO`.
6. Separar cara, pelo, vello facial, tono de piel, complexión y equipo.
7. Asignar perfiles fijos cuando la evidencia sea suficiente.

## Pendiente

Esta entrega cataloga fuentes y perfiles, pero todavía no integra recortes de retratos ni mallas 3D de caras o peinados. Las identidades están vinculadas a referencias; sus rasgos concretos aún no han sido inspeccionados píxel por píxel. No se inventan cortes de pelo ni rasgos faciales.

La reseña de septiembre de 2011 indica que los gladiadores tenían apariencias diferentes, que no existía personalización cosmética aparte del equipo y que se mencionaban nacidos en Cartago, Tracia y Roma. Por fidelidad, el archivo representa perfiles fijos, no un editor libre.
