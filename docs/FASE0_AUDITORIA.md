# FASE 0 — Auditoría técnica y de preservación

Fecha de auditoría: 2026-12-20  
Repositorio: `Rocket-Space/spartacus-android`  
Rama inspeccionada: `main`  
Commit inspeccionado: `ee3f623b0561ef2ef6f03b06dcb1a9cb2e9b9614`

## 1. Resultado ejecutivo

El repositorio contiene un prototipo de interfaz/gestión escrito en GDScript, documentación de preservación, un registro de evidencias y un workflow de exportación Android. No contiene todavía una reconstrucción jugable del original.

El árbol Git recursivo fue inspeccionado íntegramente y no está truncado. Se encontraron 19 entradas, contando directorios y archivos.

## 2. Inventario del repositorio

| Ruta | Estado observado |
|---|---|
| `.github/workflows/android-apk.yml` | Workflow Android existente |
| `PRESERVATION_SOURCE/00_DOCUMENTACION/README_PRINCIPAL.md` | Dossier de preservación |
| `PRESERVATION_SOURCE/09_INVENTARIO/inventario_inicial.csv` | Referencias promocionales y secundarias |
| `docs/ANDROID_BUILD.md` | Instrucciones de exportación |
| `docs/ESTADO_DE_EVIDENCIA.md` | Estado previo de evidencias |
| `docs/PLAN_RECONSTRUCCION.md` | Plan previo |
| `evidence/asset_registry.csv` | Registro inicial de assets |
| `export_presets.cfg` | Preset Android ARM64 |
| `game/data/mechanics_status.json` | Mecánicas con estado de verificación |
| `game/scenes/main.tscn` | Escena raíz |
| `game/scripts/main.gd` | Prototipo de Ludus |

## 3. Recursos y procedencia

No se encontró ningún archivo SWF, imagen, textura, sprite, fuente, audio, música, vídeo de gameplay, animación, XML de configuración ni paquete de datos original en el árbol Git.

El dossier cita `yo033.swf` como teaser promocional de CDN y declara expresamente que no está verificado como cliente del juego. No se debe tratar como cliente ejecutable ni como evidencia de gameplay.

Los vídeos de STARZ citados en el inventario son referencias promocionales oficiales, no capturas del videojuego. Las guías Gamezebo y de jugadores son referencias secundarias.

### Clasificación al cierre de la auditoría

- **A — ORIGINAL VERIFICADO:** ninguno localizado en el repositorio.
- **B — ORIGINAL RECUPERADO PARCIALMENTE:** ninguno localizado.
- **C — RECONSTRUCCIÓN:** código del prototipo actual y futuros recursos creados expresamente.
- **D — PLACEHOLDER:** gladiador de prueba y textos/valores provisionales del prototipo.

No se atribuye procedencia original a ningún elemento del prototipo.

## 4. Mecánicas documentadas, no confirmadas en detalle

El dossier registra como referencias secundarias: gestión del Ludus/Lanista, reclutamiento con Denarii, entrenamiento Speed/Brawn/Vitality, energía, influencia, equipamiento, combates observados, interacción con público, aliados, visitas, regalos y progresión/desbloqueo de arenas.

Siguen sin evidencia primaria: reglas exactas, fórmulas de combate, atributos completos, catálogo de gladiadores, HUD, secuencias, economía detallada, misiones, contenido audiovisual y navegación exacta.

## 5. Defectos técnicos detectados

1. El árbol inspeccionado no contenía `project.godot`, aunque README y workflow presuponen que existe.
2. El workflow previo usaba un contenedor `barichello/godot-ci:4.3.0`; la última ejecución consultada falló durante la inicialización del contenedor. Los pasos de checkout, validación y exportación quedaron omitidos.
3. El prototipo sólo implementa navegación Ludus/Gladiadores/Arena, entrenamiento y reclutamiento de prueba.
4. No existe sistema de combate, persistencia, migraciones ni pruebas automatizadas en el código inspeccionado.
5. No existe Release publicada en el repositorio en el momento de la auditoría.

## 6. Corrección inicial aplicada

Se añadió `project.godot` con Godot 4.3, escena principal existente, resolución base 1280×720 y renderer Compatibility para Android.

Esta corrección restablece la configuración mínima del proyecto, pero no demuestra todavía que la exportación Android funcione.

## 7. Integridad

Los hashes SHA de Git para los archivos existentes se conservan en el historial Git. No se calcularon hashes SHA-256 de binarios originales porque no se localizaron binarios originales en el repositorio.

No se modificó ni eliminó ningún recurso original.

## 8. Próximas acciones

1. Reparar y ejecutar CI sin contenedor incompatible.
2. Validar importación Godot y exportación APK ARM64.
3. Incorporar pruebas automatizadas para lógica de juego.
4. Implementar persistencia versionada y sistemas jugables.
5. Continuar investigación de evidencia primaria y recuperar recursos sólo con procedencia y autorización adecuadas.

## 9. Limitación de acceso al paquete de preservación

La auditoría de esta sesión se realizó sobre el repositorio conectado y sus archivos accesibles. El ZIP mencionado en conversaciones anteriores no está adjunto como archivo accesible en esta sesión ni aparece en la búsqueda de archivos de Library; por ello no se afirma haber vuelto a extraerlo ni calcular hashes de su contenido. El inventario previo del repositorio afirma que el dossier inicial era documental y no incluía assets del cliente.

## 10. Estructura documentada del ZIP de preservación

La inspección del paquete en la conversación previa registró 29 directorios organizados así:

- `00_DOCUMENTACION/`: `informacion_del_juego`, `mecanicas`, `interfaz`, `mapa_de_navegacion`.
- `01_INTERFAZ/`: `menus`, `botones`, `ventanas`, `iconos`, `fondos`.
- `02_PERSONAJES/`: `gladiadores`, `enemigos`, `personajes_secundarios`, `retratos`.
- `03_EQUIPAMIENTO/`: `armas`, `escudos`, `armaduras`, `mejoras`.
- `04_ESCENARIOS/`: `ludus`, `arena`, `interiores`, `fondos`.
- `05_ANIMACIONES/`: `combate`, `personajes`, `efectos`, `transiciones`.
- `06_AUDIO/`: `musica`, `efectos`, `ambiente`, `voces`.
- `07_VIDEOS/`: `gameplay`, `combates`, `menus`.
- `08_RECURSOS_ORIGINALES/`: `SWF`, `XML`, `JSON`, `OTROS`.
- `09_INVENTARIO/`: `archivos_recuperados.csv`, `archivos_pendientes.csv`, `referencias_visuales`.

El paquete fue descrito como un dossier estructurado de investigación y preservación, no como un volcado completo del cliente. La evidencia disponible indica que no contenía los binarios originales del juego, sprites, música, efectos, animaciones ni un SWF cliente verificado. La mención de carpetas temáticas no implica que contuvieran assets.

La sesión actual no tiene acceso a los bytes del ZIP para recalcular el hash global ni reextraerlo. El inventario Git se limita a los archivos que sí están versionados en el repositorio.


## Corrección de procedencia: yo033.swf (20-12-2026)

La atribución anterior de yo033.swf como teaser promocional de Spartacus no está respaldada. Se localizó la misma URL incrustada en un artículo de VidaExtra del 28 de enero de 2010 sobre Dead or Alive: Paradise, donde se identifica como reproductor Springboard para un vídeo de ese juego: https://www.vidaextra.com/deportes/dead-or-alive-paradise-tecmo-sigue-a-lo-suyo-ensenando-carne-y-vicio

Por tanto, yo033.swf se reclasifica como reproductor genérico de vídeo no relacionado. No es cliente SWF ni evidencia de contenido promocional de Spartacus. El cliente original de Spartacus continúa sin localizarse.
