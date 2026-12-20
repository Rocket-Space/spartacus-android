# FASE 0 — Auditoría técnica actualizada

Fecha: 2026-12-20
Repositorio: Rocket-Space/spartacus-android
Rama: main
Commit auditado: 4f936fc10f3ca1bdbda8022e1cfed4f50ed7c895
Árbol Git: 4f936fc10f3ca1bdbda8022e1cfed4f50ed7c895

## 1. Resultado ejecutivo

El repositorio contiene ahora:
- un prototipo visual estático del Ludus reconstruido a partir de una captura publicada del juego;
- un archivo JSON separado con los datos exactos de esa captura y su procedencia;
- investigación histórica adicional, referencias visuales y un registro de fuentes;
- un workflow que exportó y verificó un APK Android ARM64 para este commit.

No contiene todavía una reconstrucción jugable, un cliente original recuperado ni recursos originales del juego integrados. El APK es una compilación de vista previa de la reconstrucción visual, no una versión de juego terminada.

La inspección recursiva del árbol Git terminó sin truncamiento: 34 entradas, 23 archivos y 11 directorios.

## 2. Inventario real

| Ruta | Contenido / estado |
|---|---|
| .github/workflows/android-apk.yml | Workflow de importación, exportación, verificación y subida del artefacto |
| project.godot | Configuración Godot |
| export_presets.cfg | Preset Android ARM64 |
| game/scenes/main.tscn | Única escena del juego |
| game/scripts/main.gd | UI estática de referencia del Ludus; sin simulación de reglas |
| game/data/mechanics_status.json | Registro de mecánicas documentadas y pendientes |
| game/data/reference_snapshots.json | Captura de referencia estructurada, separada de datos de partida |
| docs/FASE0_AUDITORIA.md | Auditoría histórica con correcciones posteriores |
| docs/FASE0_AUDITORIA_ACTUALIZADA.md | Esta auditoría |
| docs/INVESTIGACION_MECANICAS.md | Investigación inicial |
| docs/FASE1_HALLAZGOS_ADICIONALES.md | Evidencia comunitaria, versiones y corrección de SWF |
| docs/FASE1_EVIDENCIA_ARTE_Y_CAPTURAS.md | Capturas de mayo de 2011, portfolio y créditos de producción |
| docs/REFERENCIAS_VISUALES.md | Referencias de Ludus, combate, entrenamiento, equipamiento y reclutamiento |
| docs/ESTADO_DE_EVIDENCIA.md | Política de clasificación y procedencia |
| evidence/asset_registry.csv | Registro de assets y referencias |
| evidence/research_sources.csv | Índice de fuentes históricas y falsos positivos |
| PRESERVATION_SOURCE/ | Dossier e inventario de preservación |

## 3. Funcionalidad comprobable en el código

La escena principal crea una interfaz de referencia basada en la captura de Gameyum:
https://www.gameyum.com/facebook-games/106888-clash-with-other-gladiators-spartacus-on-facebook/

El archivo game/data/reference_snapshots.json registra los valores que se ven en esa única captura:
- House of Lamacraft.
- XP Level 2.
- Energy 2/15.
- Denarii 20.
- Influence 63.
- Gladiator Victor.
- Speed 3/15.
- Brawn 6/10.
- Vitality 12/52.

El origen no muestra una fecha exacta de captura. Los valores están marcados como snapshot de referencia, no como valores iniciales del juego ni balance canónico.

La interfaz presenta cabecera de recursos, panel del gladiador, espacios de roster, acceso visual a Arenas/Ludus News y barra social. El retrato, los aliados y parte de los espacios son placeholders identificados como tales.

Las acciones TRAIN, EQUIP, SELL, BUY GLADIATOR y las acciones sociales están desactivadas. No se modifica economía, energía ni atributos. No hay combate, progresión, guardado, tienda o sistema social funcional.

## 4. Recursos y autenticidad

No hay recursos extraídos del cliente original en el árbol Git:
- SWF/FLA original: ninguno.
- Sprites, fondos, texturas e iconos originales: ninguno.
- Audio, música, voces y efectos originales: ninguno.
- Animaciones originales: ninguna.
- Vídeo de gameplay descargado: ninguno.
- XML/JSON originales del cliente: ninguno.

Sí hay referencias visuales publicadas por terceros:
- Ludus/roster de DonanımHaber.
- Ludus y equipamiento de Gameyum.
- Combate en español de Juego Social (octubre de 2011).
- Reclutamiento, arena y entrenamiento de Download.com.vn (septiembre de 2012).
- Tres capturas de mayo de 2011 embebidas en un artículo de Inside Social Games; localizadas, pero sus bytes no se descargaron ni hashearon.
- Portfolio de artista que declara haber trabajado en el juego; referencia, no asset reutilizable.

La URL yo033.swf se había confundido con un posible teaser. Se ha demostrado que la misma URL se incrustó como reproductor Springboard en cobertura de Dead or Alive: Paradise. Está reclasificada como reproductor genérico no relacionado; no es cliente ni teaser verificado de Spartacus.

Clasificación actual:
- ORIGINAL_VERIFICADO integrado: 0.
- RECUPERADO_PARCIAL integrado: 0.
- REFERENCIA: capturas, artículos, portfolio y documentación externa indexados.
- RECONSTRUIDO: UI estática del Ludus.
- PLACEHOLDER: retrato, aliados, espacios sin arte y acciones desactivadas.

## 5. Estado real de Android CI

Workflow: .github/workflows/android-apk.yml
Motor CI: Godot 4.3.stable.official.77dcf97d8
Plataforma: Ubuntu 22.04
Java: Temurin 17
Preset: Android ARM64, paquete org.rocketspace.spartacus

Ejecución que valida el commit auditado:
- Run: 50604366212 (run #43)
- Commit: 4f936fc10f3ca1bdbda8022e1cfed4f50ed7c895
- Resultado: SUCCESS

Pasos completados:
1. Preparación de Java y Android SDK.
2. Instalación de Godot 4.3 y export templates.
3. Validación de estructura.
4. Importación y análisis de scripts.
5. Exportación APK.
6. Verificación de integridad ZIP del APK.
7. Verificación de librerías ARM64.
8. Firma de depuración.
9. Subida del artefacto.

SHA-256 del APK:
a504516c5f3be2c3598baa34ad6ef9fceee38f3808ff38aba9af169d12cbc47b

Artefacto de GitHub Actions:
- ID: 17357451608
- Nombre: Spartacus-Gods-of-the-Arena-Android
- Tamaño del ZIP: 23,904,442 bytes
- SHA-256 del ZIP: 3c268c2cd1c672197a6d0e2e290e53944e32c029fe4c1b59beb56fc88b654bbb
- Expira: 2027-01-19

La validación CI no prueba instalación, arranque, renderizado correcto ni interacción táctil en un dispositivo físico. La firma es de depuración. La publicación de GitHub Release fue omitida, como corresponde a un push normal sin tag.

## 6. Problemas y riesgos

1. El snapshot usado por la pantalla es de una captura sin fecha exacta; no debe mezclarse con datos de 2012.
2. La versión histórica objetivo aún no está fijada (beta enero, lanzamiento enero, estado febrero, mayo/octubre 2011 o build regional/tardío).
3. El juego dependía de servicios sociales/servidor; no se ha definido una estrategia de preservación de backend ni una especificación offline.
4. No hay recursos originales integrados ni licencias de redistribución confirmadas para las referencias.
5. No se ha recuperado un SWF/FLA de cliente.
6. No se ha localizado un gameplay completo verificable en vídeo.
7. No se han recuperado archivos de audio del juego; un comentario de jugador describe música ambiental, pero no identifica pistas.
8. No hay sistemas funcionales de combate, economía, entrenamiento, equipo, arenas, progresión o guardado.
9. No hay prueba de instalación/ejecución en Android físico.

## 7. Trabajo validado en esta iteración

- Auditoría del árbol Git y del estado real del prototipo.
- Índice de fuentes históricas restaurado y ampliado.
- Capturas de Ludus, equipamiento, combate, reclutamiento, arena y entrenamiento catalogadas por fuente/fecha.
- Portfolio de artista y créditos de producción catalogados.
- Pista yo033.swf descartada correctamente.
- Valores de un único snapshot documentados en JSON.
- UI estática de Ludus implementada sin simular mecánicas no verificadas.
- Importación, análisis, exportación y verificación ARM64 completados en CI.

No se declara completada la reconstrucción del juego ni la validación en dispositivo.

## 8. Próximas tareas bloqueantes

1. Elegir y documentar una versión histórica objetivo a partir de la evidencia cronológica.
2. Recuperar los bytes de las capturas de mayo de 2011 y guardar hashes, sin redistribuirlas en el APK.
3. Investigar los dos vídeos referenciados por el artículo húngaro de febrero de 2011: promo del juego y tutorial de carga de imagen de perfil; verificar su contenido antes de clasificarlos como gameplay.
4. Continuar la búsqueda del cliente SWF/FLA y de builds regionales (incluida Sina Weibo).
5. Investigar música y efectos del juego de forma independiente de la banda sonora televisiva.
6. Completar un mapa de pantallas y transiciones para la versión objetivo.
7. Implementar la siguiente pantalla sólo después de documentar su referencia y estados.
8. Añadir pruebas automatizadas para datos y reglas confirmadas.
9. Instalar el APK de vista previa en Android ARM64 y comprobar renderizado, orientación, escalado y entrada táctil.

## 9. Criterio de aceptación

Una pantalla o sistema sólo se considerará reconstruido cuando:
- tenga referencias históricas identificadas;
- se documente la versión/fecha de la evidencia;
- sus recursos tengan clasificación y procedencia;
- su comportamiento esté descrito por evidencia;
- exista una prueba reproducible;
- las incertidumbres restantes estén visibles.

Compilar el APK no equivale a completar una fase de reconstrucción histórica.
