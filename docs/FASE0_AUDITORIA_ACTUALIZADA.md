# FASE 0 — Auditoría técnica actualizada

Fecha: 2026-12-20
Repositorio: Rocket-Space/spartacus-android
Rama: main
Commit auditado: 0deaf9339f065fad1c78d335c41e35c1bb9193e5
Árbol Git: dd7b42bf95afa2939b157b53b9eaa38b19c0ac5b

## 1. Resultado ejecutivo

El repositorio contiene un prototipo de gestión muy temprano y una canalización CI que ya exporta y verifica un APK Android ARM64. No contiene todavía una reconstrucción jugable ni recursos originales verificados.

La inspección recursiva del árbol Git terminó sin truncamiento: 30 entradas, 19 archivos y 11 directorios.

## 2. Inventario real

| Ruta | Contenido / estado |
|---|---|
| .github/workflows/android-apk.yml | Workflow de importación, exportación, verificación y publicación de artefacto |
| project.godot | Configuración Godot |
| export_presets.cfg | Preset Android ARM64 |
| game/scenes/main.tscn | Única escena del juego |
| game/scripts/main.gd | Único script principal; prototipo de UI y economía provisional |
| game/data/mechanics_status.json | Registro de mecánicas documentadas y pendientes |
| docs/FASE0_AUDITORIA.md | Auditoría anterior, histórica |
| docs/INVESTIGACION_MECANICAS.md | Investigación documental inicial |
| docs/FASE1_HALLAZGOS_ADICIONALES.md | Evidencia comunitaria adicional de febrero de 2011 |
| docs/REFERENCIAS_VISUALES.md | Referencias estáticas de terceros |
| docs/ESTADO_DE_EVIDENCIA.md | Política de clasificación de recursos |
| evidence/asset_registry.csv | Registro de assets todavía no recuperados |
| PRESERVATION_SOURCE/ | Dossier documental e inventario inicial |

No existen en el árbol inspeccionado directorios con recursos de juego recuperados, archivos SWF/FLA, imágenes de arte del juego, audio, fuentes, animaciones, vídeos de gameplay, pruebas automatizadas ni módulos funcionales separados.

## 3. Funcionalidad comprobable en el código

La escena principal instancia una interfaz mediante GDScript. El script:
- muestra navegación entre Ludus, Gladiadores y Arena;
- presenta Denarii, Energía e Influencia;
- muestra un gladiador de prueba;
- permite aumentar Speed y nivel mediante un botón de entrenamiento;
- permite reclutar gladiadores de prueba con un coste fijo.

Estas acciones son prototipo local, no reglas originales verificadas. El código asigna valores provisionales como 500 Denarii, 10 Energía, 0 Influencia, estadísticas iniciales 5 y coste de reclutamiento 250. No hay evidencia primaria que valide esos números. No existe combate implementado, sistema de equipamiento, durabilidad, arenas, divisiones, recompensas, intervención, muerte/salvamento, aliados funcionales ni guardado persistente.

La pantalla Arena reconoce expresamente que está pendiente de evidencia y no simula un combate.

## 4. Recursos y autenticidad

No se encontró ningún recurso del cliente original en el árbol Git auditado:
- SWF/FLA: ninguno.
- Sprites, fondos, texturas e iconos: ninguno.
- Audio, música, voces y efectos: ninguno.
- Animaciones: ninguna.
- Gameplay capturado en vídeo: ninguno.
- XML/JSON originales de cliente: ninguno.

Las capturas enlazadas en docs/REFERENCIAS_VISUALES.md son referencias publicadas por terceros. No están descargadas en el repositorio ni son assets reutilizables verificados.

Clasificación actual:
- ORIGINAL_VERIFICADO: 0 recursos.
- RECUPERADO_PARCIAL: 0 recursos.
- REFERENCIA: URLs y documentación externa.
- RECONSTRUIDO: prototipo GDScript y escenas actuales.
- PLACEHOLDER: gladiador de prueba, cifras provisionales y textos genéricos.

## 5. Estado real de Android CI

Workflow: .github/workflows/android-apk.yml
Motor instalado en CI: Godot 4.3.stable.official.77dcf97d8
Plataforma de ejecución: Ubuntu 22.04
Java: Temurin 17
Preset: Android ARM64, paquete org.rocketspace.spartacus

Ejecución verificada: 50603539080
Commit: 01056cb7def5f9434dbe836ff0e669ff2a982ac4
Resultado: success

Pasos observados como correctos:
1. Preparación de Java y Android SDK.
2. Instalación de Godot 4.3 y export templates.
3. Importación del proyecto y análisis de scripts.
4. Exportación APK.
5. Integridad ZIP del APK.
6. Presencia de lib/arm64-v8a/libgodot_android.so y libc++_shared.so.
7. Firma de depuración y subida del artefacto.

SHA-256 del APK exportado en esa ejecución:
b1a2e5c3ddcf5588afae123b27165c46ad6745ebe5ba8934d766a424151fed2c

Artefacto ZIP de Actions:
ID 17356379153
Digest SHA-256 del ZIP: d8641381f695032e962c65903e09303383223d84d50f50c03544da24035a6dbf

Esta validación no prueba instalación, arranque ni funcionamiento en un dispositivo físico. La firma es de depuración y no debe considerarse una distribución de producción.

La ejecución 50604012687, disparada por el commit de investigación 0deaf93, estaba en curso al momento de redactar esta auditoría. No se atribuye resultado hasta comprobarla.

## 6. Problemas y riesgos

1. El prototipo presenta números de economía y atributos sin procedencia histórica; deben permanecer explícitamente marcados como placeholders o retirarse de cualquier simulación que pretenda ser fiel.
2. La estructura del proyecto aún no separa sistemas, datos históricos, assets por procedencia y pruebas.
3. No hay persistencia ni pruebas funcionales.
4. No existe una secuencia de combate que pueda compararse con capturas históricas.
5. No se ha verificado un SWF cliente original.
6. No se ha localizado gameplay en vídeo verificable ni audio original del juego.
7. Las guías de jugadores describen diferentes momentos de balance; hace falta seleccionar y documentar una versión histórica objetivo antes de fijar valores.
8. No hay prueba de instalación/ejecución en Android físico.
9. No hay GitHub Release publicada; el APK actual es un artefacto temporal de Actions.

## 7. Conservación del trabajo existente

No se eliminó ni sobrescribió código o recurso existente. Esta auditoría complementa el informe anterior porque su SHA de commit y recuento de árbol corresponden a un estado histórico previo.

## 8. Próximas tareas bloqueantes

1. Continuar la búsqueda archivística de cliente, rutas CDN, app IDs, metadatos y capturas de Facebook.
2. Recuperar y catalogar evidencia visual por pantalla, con fecha, fuente y hash.
3. Localizar material de gameplay del cliente y separar falsos positivos televisivos.
4. Investigar audio del juego de forma independiente de la banda sonora televisiva.
5. Definir una versión histórica objetivo (beta enero, lanzamiento público enero o estado documentado de febrero de 2011).
6. Diseñar modelos de datos con procedencia y confianza; no implementar fórmulas sin evidencia.
7. Sustituir gradualmente el prototipo por sistemas verificables, empezando por la interfaz Ludus/roster basada en capturas.
8. Añadir pruebas automatizadas para reglas confirmadas y escenarios de regresión.
9. Probar instalación y arranque en dispositivo Android ARM64 real cuando haya dispositivo disponible.

## 9. Criterio de aceptación

Una pantalla o sistema sólo se considerará reconstruido cuando:
- tenga una o más referencias históricas identificadas;
- se documente la versión/fecha de la evidencia;
- sus recursos tengan clasificación y procedencia;
- su comportamiento esté descrito por evidencia;
- exista una prueba reproducible;
- las incertidumbres restantes estén visibles.

Compilar el APK no equivale a completar una fase de reconstrucción histórica.
