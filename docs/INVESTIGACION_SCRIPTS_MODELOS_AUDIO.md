# Investigación de scripts, arte, modelos y audio originales

Fecha de corte: 2026-12-20.

## Identidad exacta del juego

Objetivo de preservación: **Spartacus: Gods of the Arena / Spartacus: The Game**, aplicación de Facebook `apps.facebook.com/spartacusgame`, lanzada en enero de 2011. No confundir con **Spartacus: Vengeance The Game**, el producto posterior que se lanzó en 2012 y reutilizó la plataforma Toga. La secuela no es un sustituto del cliente ni de los assets del juego de 2011.

Fuentes:
- Anuncio de Starz del 04-ene-2011: https://www.prnewswire.com/news-releases/starz-digital-media-preps-for-return-of-spartacus-with-new-facebook-social-game-multimedia-ipad-script-app-112843584.html
- Guía contemporánea de Gamezebo (23-feb-2011): https://www.gamezebo.com/game/spartacus-gods-of-the-arena/
- Página histórica de la aplicación: https://apps.facebook.com/spartacusgame/

## Scripts / cliente Flash

### Evidencia confirmada
- El juego de 2011 era un juego social de Facebook.
- Un perfil profesional de producción artística/UI de Large Animal Games describe el trabajo en Spartacus: The Game y el diseño de animaciones/cinemáticas de batalla y arte de armas/equipamiento: https://zerply.com/mattdoering
- Un artista que afirma haber trabajado en Spartacus: The Game para Large Animal Games publicó una compilación de arte en 2012: https://www.deviantart.com/nightmaregk13/art/Spartacus-The-Game---artwork-compilation-331246405
- El perfil profesional de diseño UI también identifica interfaces Flash para Spartacus Vengeance: The Game; esto apoya la tecnología Flash en la franquicia, pero no demuestra que se haya recuperado el cliente SWF del juego de 2011.

### No recuperado
No se ha localizado un paquete de cliente verificable con SWF principal, FLA, scripts ActionScript, XML de datos, bibliotecas SWF ni bundle de recursos de la aplicación original. Tampoco se ha encontrado código fuente del servidor Toga. No inventar ni reconstruir estos archivos con nombres que aparenten ser originales.

El archivo `yo033.swf` queda rechazado como falso positivo: era un reproductor Springboard incrustado en una página no relacionada con Spartacus.

Próximas búsquedas reproducibles:
1. Recuperar snapshots de `apps.facebook.com/spartacusgame/` y sus redirecciones en Internet Archive.
2. Seguir referencias de dominios/CDN que aparezcan en HTML histórico, manifiestos y capturas de red archivadas.
3. Buscar por los identificadores históricos de Facebook, título de aplicación y nombres de productor, no solo por “Spartacus SWF”.
4. Si aparece un SWF, validar su metadata, cadenas internas, referencias a CDN y recursos antes de aceptarlo como cliente original.

## Arte de gladiadores y equipamiento

### Pista de producción de alto valor
El portfolio de NightmareGK13 (publicado 07-oct-2012) declara que el autor trabajó durante el verano para Large Animal Games en Spartacus The Game y nombra seis conjuntos:
- Pericles Set
- Mars Set
- Ashur's Set
- Scorpion Set
- Champion Set
- Egyptian and his Set

El autor aclara que la compilación publicada usa capturas tomadas dentro del juego porque no estaba seguro de poder publicar el arte fuente. Por tanto:
- es una referencia primaria de producción y nomenclatura;
- no equivale a los PNG/PSD originales;
- no se debe extraer, redistribuir ni integrar el collage sin permiso;
- conviene solicitar autorización o archivos fuente al artista/estudio.

### Diseñador de armas
El portfolio profesional de Matt Doering registra trabajo en Large Animal Games y Spartacus: The Game; especifica diseño de animaciones/cinemáticas de batalla, arte de armas y equipamiento de gladiadores y coordinación de entregas de gear assets:
https://zerply.com/mattdoering

Esta es una pista concreta para localizar arte fuente y documentación de producción. No es evidencia de que los archivos estén públicamente disponibles.

### Catálogo histórico
`game/data/equipment_catalog_2011_02.json` registra 12 armas, 5 armaduras y 10 escudos a partir de una guía contemporánea del 06-feb-2011. Las formas documentadas incluyen:
- Gladius, Sica y Spatha.
- Variantes de madera, cobre, hierro y bronce.
- Parma y Scutum, incluidas variantes con púas.

Los nombres, precios, ataque/defensa, peso y usos son evidencia de la guía; no son geometría visual ni modelos originales. Cascos aparecen mencionados en una revisión de 2011, pero faltan nombres/estadísticas completas en la tabla de febrero. No se inventa un catálogo de botas.

### ¿El juego original utilizaba modelos 3D?
Las capturas de interfaz y combate localizadas muestran personajes y equipamiento como ilustraciones 2D renderizadas dentro de la interfaz. No se ha encontrado evidencia de que el cliente de 2011 utilizara mallas 3D exportables. Por eso, Blender se usa aquí para crear una base geométrica y previsualizaciones temporales; el objetivo de fidelidad visual final probablemente requiera reconstruir sprites/ilustraciones 2D y sus animaciones, no sustituirlos por modelos 3D genéricos. Referencias: https://st.download.com.vn/Data/image/2012/Thang9/01/Spartacus-The-Game-3.jpg y https://st.download.com.vn/Data/image/2012/Thang9/01/Spartacus-The-Game-4.jpg.

### Modelos Blender generados por este proyecto
`tools/blender/generate_equipment.py` genera 22 mallas low-poly GLB y sus vistas previas PNG:
- 12 armas (3 formas × 4 materiales).
- 10 escudos documentados.
Todos quedan clasificados como `RECONSTRUCTED`. Son reconstrucciones geométricas propias a partir de nombres/categorías; **no son modelos extraídos del juego**. La carpeta `recursos/modelos/reconstruidos/` no debe mezclarse con una futura carpeta `original_verificado/`.

## Música y sonido

### Evidencia de que había música
En un artículo/video publicado el 02-feb-2011 sobre el juego, un comentario de un jugador dice que lo estaba jugando y que tenía “muy buena música” ambiental y buenas arenas:
https://www.sorozatjunkie.hu/2011/02/02/delelotti-videok-3-spartacus-gods-of-the-arena-the-game/

Esto es evidencia contemporánea de que el juego tenía música; no identifica compositor, título, archivo, duración ni formato.

### Lo que no se debe confundir
- El soundtrack de la serie de TV compuesto por Joseph LoDuca no está confirmado como soundtrack del cliente Facebook.
- La música de los vídeos promocionales/tráilers no demuestra que se utilizara en el juego.
- No se debe copiar música de la serie o de YouTube al APK etiquetándola como original del juego.

### Próximos objetivos de recuperación
1. Localizar vídeos de gameplay grabados desde la aplicación, no promos.
2. Buscar audio en snapshots del CDN o en paquetes Flash recuperados.
3. Si se consigue una captura de gameplay, extraer la pista solo como evidencia de referencia y registrar URL, fecha, duración, SHA-256 y confianza.
4. Mantener música original como `PENDING` hasta recuperar el archivo o una grabación verificable.

## Estado resumido

| Área | Estado | Próximo paso |
|---|---|---|
| Cliente SWF / ActionScript | No recuperado | Internet Archive, CDN, referencias de Toga y nombres de aplicación |
| Arte original de gladiadores | Portfolio de producción localizado, fuentes no disponibles | Pedir autorización/archivos al artista o estudio |
| Armas y equipamiento | Catálogo histórico localizado; 3D original no localizado | Recuperar sprites originales; Blender solo como reconstrucción temporal |
| Música | Existencia reportada por jugador; archivo no localizado | Gameplay capturado o audio de cliente/servidor |
| Vídeo gameplay | Capturas de interfaz y promo localizadas; gameplay completo pendiente | Buscar grabaciones de jugadores y no tráilers |
